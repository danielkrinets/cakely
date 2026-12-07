import Foundation
import Darwin

/// Thread-safe counters the UI polls while a scan runs.
final class ScanCounters {
    struct Snapshot { var files = 0, folders = 0, denied = 0; var bytes: Int64 = 0; var path = "" }
    private let lock = NSLock()
    private var s = Snapshot()

    func add(files: Int, folders: Int, bytes: Int64, path: String) {
        lock.lock(); s.files += files; s.folders += folders; s.bytes += bytes; s.path = path; lock.unlock()
    }
    func addDenied() { lock.lock(); s.denied += 1; lock.unlock() }
    var snapshot: Snapshot { lock.lock(); defer { lock.unlock() }; return s }
}

/// Recursive scanner built on getattrlistbulk(2): one system call returns names and
/// metadata for a whole batch of directory entries. A fixed pool of worker threads
/// pulls directories from a shared stack, so concurrency is bounded.
///
/// Rules (see docs/phase-1-research-architecture.md):
/// - symbolic links are never followed;
/// - other mounted volumes are not entered (except the paired Data volume when scanning "/");
/// - hard-linked files are counted once;
/// - unreadable folders are marked and counted, the scan continues.
final class DiskScanner {
    let rootPath: String
    let counters = ScanCounters()

    private let cond = NSCondition()
    private var stack: [(Node, String)] = []
    private var active = 0
    private var cancelled = false
    private var allowedDevices: Set<Int32> = []
    private var skippedPaths: Set<String> = []
    private var seenHardLinks = Set<UInt64>()
    private let linkLock = NSLock()
    private let workerCount: Int

    private static let packageExtensions: Set<String> = [
        "app", "bundle", "framework", "plugin", "appex", "kext", "photoslibrary", "fcpbundle", "logicx",
        "xcodeproj", "xcworkspace", "xcassets", "sparsebundle", "pages", "numbers", "key", "band", "imovielibrary",
        "musiclibrary", "tvlibrary", "rtfd", "playground", "xcarchive",
    ]

    init(rootPath: String, workers: Int = min(8, max(2, ProcessInfo.processInfo.activeProcessorCount))) {
        self.rootPath = rootPath
        self.workerCount = workers
    }

    var isCancelled: Bool { cond.lock(); defer { cond.unlock() }; return cancelled }

    func cancel() {
        cond.lock(); cancelled = true; cond.broadcast(); cond.unlock()
    }

    /// Blocking. Call from a background thread. Returns the aggregated tree
    /// (partial if cancelled).
    func run() -> Node {
        let root = Node(name: rootPath, kind: .folder, modified: 0)
        var st = stat()
        if lstat(rootPath, &st) == 0 {
            allowedDevices.insert(st.st_dev)
            root.modifiedTime = Double(st.st_mtimespec.tv_sec)
        }
        if rootPath == "/" {
            // "/" is the read-only system volume; user data lives on the Data volume
            // and is reachable through firmlinks (/Users, /Applications, ...).
            var data = stat()
            if lstat("/System/Volumes/Data", &data) == 0 { allowedDevices.insert(data.st_dev) }
            // Walking /System/Volumes would count the Data volume a second time.
            skippedPaths.insert("/System/Volumes")
        }

        stack = [(root, rootPath)]
        let group = DispatchGroup()
        for _ in 0..<workerCount {
            group.enter()
            let t = Thread { [self] in worker(); group.leave() }
            t.qualityOfService = .userInitiated
            t.stackSize = 1 << 20
            t.start()
        }
        group.wait()
        root.aggregate()
        return root
    }

    private func worker() {
        let bufferSize = 256 * 1024
        let buffer = UnsafeMutableRawPointer.allocate(byteCount: bufferSize, alignment: 16)
        defer { buffer.deallocate() }

        while true {
            cond.lock()
            while stack.isEmpty && active > 0 && !cancelled { cond.wait() }
            if cancelled || stack.isEmpty {
                cond.broadcast()
                cond.unlock()
                return
            }
            let (dir, path) = stack.removeLast()
            active += 1
            cond.unlock()

            let subfolders = read(dir, path: path, buffer: buffer, bufferSize: bufferSize)

            cond.lock()
            stack.append(contentsOf: subfolders)
            active -= 1
            cond.broadcast()
            cond.unlock()
        }
    }

    // MARK: - Reading one directory

    private func read(_ dir: Node, path: String, buffer: UnsafeMutableRawPointer, bufferSize: Int) -> [(Node, String)] {
        let fd = open(path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW)
        guard fd >= 0 else {
            dir.flags.insert(.denied)
            counters.addDenied()
            return []
        }
        defer { close(fd) }

        var request = attrlist()
        request.bitmapcount = u_short(ATTR_BIT_MAP_COUNT)
        request.commonattr = attrgroup_t(truncatingIfNeeded: ATTR_CMN_RETURNED_ATTRS) | attrgroup_t(ATTR_CMN_NAME)
            | attrgroup_t(ATTR_CMN_DEVID) | attrgroup_t(ATTR_CMN_OBJTYPE) | attrgroup_t(ATTR_CMN_MODTIME)
            | attrgroup_t(ATTR_CMN_FLAGS) | attrgroup_t(ATTR_CMN_FILEID) | attrgroup_t(ATTR_CMN_ERROR)
        request.fileattr = attrgroup_t(ATTR_FILE_LINKCOUNT) | attrgroup_t(ATTR_FILE_ALLOCSIZE) | attrgroup_t(ATTR_FILE_DATALENGTH)

        var subfolders: [(Node, String)] = []
        var kids: [Node] = []
        var files = 0, bytes: Int64 = 0
        let prefix = path == "/" ? "/" : path + "/"

        while !isCancelled {
            let count = withUnsafeMutablePointer(to: &request) {
                getattrlistbulk(fd, $0, buffer, bufferSize, 0)
            }
            if count < 0 { dir.flags.insert(.denied); counters.addDenied(); break }
            if count == 0 { break }

            var entry = buffer
            for _ in 0..<Int(count) {
                let length = Int(entry.load(as: UInt32.self))
                defer { entry += length }
                guard let e = Entry(entry) else { continue }
                if e.error != 0 || e.name.isEmpty || e.name == "." || e.name == ".." { continue }

                switch e.type {
                case 2: // VDIR
                    let childPath = prefix + e.name
                    if skippedPaths.contains(childPath) { continue }
                    if !allowedDevices.contains(e.device) { continue } // another mounted volume
                    let ext = (e.name as NSString).pathExtension.lowercased()
                    let node = Node(name: e.name, kind: DiskScanner.packageExtensions.contains(ext) ? .package : .folder,
                                    modified: e.modified)
                    node.parent = dir
                    if e.flags & UInt32(SF_RESTRICTED) != 0 { node.flags.insert(.restricted) }
                    if e.flags & UInt32(UF_HIDDEN) != 0 || e.name.hasPrefix(".") { node.flags.insert(.hidden) }
                    kids.append(node)
                    subfolders.append((node, childPath))
                case 1, 5: // VREG, VLNK
                    let node = Node(name: e.name, kind: e.type == 5 ? .symlink : .file, modified: e.modified)
                    node.parent = dir
                    var counted = true
                    if e.type == 1, e.linkCount > 1 {
                        linkLock.lock()
                        counted = seenHardLinks.insert(e.fileID).inserted
                        linkLock.unlock()
                    }
                    if counted {
                        node.size = e.logical
                        node.allocated = e.allocated
                    } else {
                        node.flags.insert(.hardLink)
                    }
                    if e.flags & UInt32(SF_RESTRICTED) != 0 { node.flags.insert(.restricted) }
                    if e.flags & UInt32(UF_HIDDEN) != 0 || e.name.hasPrefix(".") { node.flags.insert(.hidden) }
                    if e.flags & UInt32(SF_DATALESS) != 0 { node.flags.insert(.dataless) }
                    kids.append(node)
                    files += 1
                    bytes += node.allocated
                default:
                    continue // sockets, fifos, devices
                }
            }
        }

        dir.children = kids
        counters.add(files: files, folders: subfolders.count, bytes: bytes, path: path)
        return subfolders
    }
}

/// One packed record from getattrlistbulk. Attributes appear in ascending bit order,
/// only those flagged in the returned-attributes set, each 4-byte aligned.
private struct Entry {
    var name = ""
    var device: Int32 = 0
    var type: UInt32 = 0
    var modified: Double = 0
    var flags: UInt32 = 0
    var fileID: UInt64 = 0
    var error: UInt32 = 0
    var linkCount: UInt32 = 1
    var allocated: Int64 = 0
    var logical: Int64 = 0

    init?(_ base: UnsafeMutableRawPointer) {
        var p = UnsafeRawPointer(base) + 4
        let returned = p.loadUnaligned(as: attribute_set_t.self)
        p += MemoryLayout<attribute_set_t>.size
        let common = returned.commonattr
        let file = returned.fileattr

        func has(_ group: attrgroup_t, _ bit: Int32) -> Bool { group & attrgroup_t(truncatingIfNeeded: bit) != 0 }

        if has(common, ATTR_CMN_NAME) {
            let ref = p.loadUnaligned(as: attrreference_t.self)
            let namePtr = (p + Int(ref.attr_dataoffset)).assumingMemoryBound(to: CChar.self)
            name = String(cString: namePtr)
            p += MemoryLayout<attrreference_t>.size
        }
        if has(common, ATTR_CMN_DEVID) { device = p.loadUnaligned(as: Int32.self); p += 4 }
        if has(common, ATTR_CMN_OBJTYPE) { type = p.loadUnaligned(as: UInt32.self); p += 4 }
        if has(common, ATTR_CMN_MODTIME) {
            let ts = p.loadUnaligned(as: timespec.self)
            modified = Double(ts.tv_sec)
            p += MemoryLayout<timespec>.size
        }
        if has(common, ATTR_CMN_FLAGS) { flags = p.loadUnaligned(as: UInt32.self); p += 4 }
        if has(common, ATTR_CMN_FILEID) { fileID = p.loadUnaligned(as: UInt64.self); p += 8 }
        if has(common, ATTR_CMN_ERROR) { error = p.loadUnaligned(as: UInt32.self); p += 4 }

        if has(file, ATTR_FILE_LINKCOUNT) { linkCount = p.loadUnaligned(as: UInt32.self); p += 4 }
        if has(file, ATTR_FILE_ALLOCSIZE) { allocated = p.loadUnaligned(as: Int64.self); p += 8 }
        if has(file, ATTR_FILE_DATALENGTH) { logical = p.loadUnaligned(as: Int64.self); p += 8 }
    }
}
