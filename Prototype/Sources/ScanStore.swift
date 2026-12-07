import Foundation
import CryptoKit

/// Saves finished scans to disk so the app opens with the last result instead of scanning again.
///
/// Format (LZFSE-compressed): magic "CKS1", date, duration, cancelled flag, root path,
/// then every node in pre-order: name, kind, flags, size, allocated, modified, counts, child count.
/// Stored in the app's own container: ~/Library/Containers/app.cakely.mac/Data/Library/Application Support/Cakely/Scans.
enum ScanStore {
    private static let magic: [UInt8] = Array("CKS1".utf8)

    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Cakely/Scans", isDirectory: true)
    }

    static func fileURL(for key: String) -> URL {
        let hash = SHA256.hash(data: Data(key.utf8)).prefix(12).map { String(format: "%02x", $0) }.joined()
        return directory.appendingPathComponent(hash + ".cakescan")
    }

    static func exists(_ key: String) -> Bool { FileManager.default.fileExists(atPath: fileURL(for: key).path) }

    static func deleteAll() { try? FileManager.default.removeItem(at: directory) }

    static var totalSize: Int64 {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return files.reduce(0) { $0 + Int64((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
    }

    // MARK: Save

    /// Walks the tree into a byte buffer. Must run where nobody mutates the tree (main thread,
    /// or the scan thread before the result is handed over); writing to disk can then go anywhere.
    static func encode(_ r: ScanResult) -> Data {
        var w = Writer()
        w.bytes(magic)
        w.f64(r.date.timeIntervalSince1970)
        w.f64(r.duration)
        w.u8(r.cancelled ? 1 : 0)
        w.string(r.url.path)
        write(r.root, &w)
        return Data(w.buf)
    }

    static func store(_ encoded: Data, key: String) throws {
        let compressed = try (encoded as NSData).compressed(using: .lzfse) as Data
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try compressed.write(to: fileURL(for: key), options: .atomic)
    }

    private static func write(_ n: Node, _ w: inout Writer) {
        w.string(n.name)
        w.u8(n.kind.rawValue)
        w.u8(n.flags.rawValue)
        w.i64(n.size)
        w.i64(n.allocated)
        w.f64(n.modifiedTime)
        w.i32(n.fileCount)
        w.i32(n.folderCount)
        w.i32(n.deniedCount)
        if let kids = n.children {
            w.u32(UInt32(kids.count))
            for k in kids { write(k, &w) }
        } else {
            w.u32(UInt32.max) // not a container
        }
    }

    // MARK: Load

    static func load(key: String) throws -> ScanResult {
        let raw = try Data(contentsOf: fileURL(for: key))
        let data = try (raw as NSData).decompressed(using: .lzfse) as Data
        return try data.withUnsafeBytes { (p: UnsafeRawBufferPointer) -> ScanResult in
            var r = Reader(p: p)
            guard try r.bytes(4) == magic else { throw CocoaError(.fileReadCorruptFile) }
            let date = Date(timeIntervalSince1970: try r.f64())
            let duration = try r.f64()
            let cancelled = try r.u8() == 1
            let path = try r.string()
            let root = try read(&r, parent: nil)
            return ScanResult(root: root, url: URL(fileURLWithPath: path), date: date, duration: duration, cancelled: cancelled)
        }
    }

    private static func read(_ r: inout Reader, parent: Node?) throws -> Node {
        let name = try r.string()
        guard let kind = Node.Kind(rawValue: try r.u8()) else { throw CocoaError(.fileReadCorruptFile) }
        let flags = Node.Flags(rawValue: try r.u8())
        let size = try r.i64(), allocated = try r.i64(), modified = try r.f64()
        let files = try r.i32(), folders = try r.i32(), denied = try r.i32()
        let n = Node(name: name, kind: kind, modified: modified)
        n.flags = flags; n.size = size; n.allocated = allocated
        n.fileCount = files; n.folderCount = folders; n.deniedCount = denied
        n.parent = parent
        let count = try r.u32()
        if count != UInt32.max {
            var kids: [Node] = []
            kids.reserveCapacity(Int(count))
            for _ in 0..<count { kids.append(try read(&r, parent: n)) }
            n.children = kids
        } else {
            n.children = nil
        }
        return n
    }
}

private struct Writer {
    var buf: [UInt8] = []
    init() { buf.reserveCapacity(1 << 20) }
    mutating func bytes(_ b: [UInt8]) { buf.append(contentsOf: b) }
    mutating func u8(_ v: UInt8) { buf.append(v) }
    mutating func raw<T>(_ v: T) { withUnsafeBytes(of: v) { buf.append(contentsOf: $0) } }
    mutating func u32(_ v: UInt32) { raw(v.littleEndian) }
    mutating func i32(_ v: Int32) { raw(v.littleEndian) }
    mutating func i64(_ v: Int64) { raw(v.littleEndian) }
    mutating func f64(_ v: Double) { raw(v.bitPattern.littleEndian) }
    mutating func string(_ s: String) {
        let u = Array(s.utf8)
        u32(UInt32(u.count)); buf.append(contentsOf: u)
    }
}

private struct Reader {
    let p: UnsafeRawBufferPointer
    var i = 0
    private mutating func take(_ n: Int) throws -> UnsafeRawBufferPointer {
        guard i + n <= p.count else { throw CocoaError(.fileReadCorruptFile) }
        defer { i += n }
        return UnsafeRawBufferPointer(rebasing: p[i..<(i + n)])
    }
    mutating func bytes(_ n: Int) throws -> [UInt8] { Array(try take(n)) }
    mutating func u8() throws -> UInt8 { try take(1)[0] }
    mutating func u32() throws -> UInt32 { UInt32(littleEndian: try take(4).loadUnaligned(as: UInt32.self)) }
    mutating func i32() throws -> Int32 { Int32(littleEndian: try take(4).loadUnaligned(as: Int32.self)) }
    mutating func i64() throws -> Int64 { Int64(littleEndian: try take(8).loadUnaligned(as: Int64.self)) }
    mutating func f64() throws -> Double { Double(bitPattern: UInt64(littleEndian: try take(8).loadUnaligned(as: UInt64.self))) }
    mutating func string() throws -> String {
        let n = Int(try u32())
        return String(decoding: try take(n), as: UTF8.self)
    }
}
