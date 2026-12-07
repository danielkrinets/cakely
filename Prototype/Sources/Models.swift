import SwiftUI

// MARK: - File categories

enum FileCategory: String, CaseIterable, Identifiable {
    case video, image, audio, document, archive, application, development, system, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .video: String(localized: "Video", comment: "File category")
        case .image: String(localized: "Images")
        case .audio: String(localized: "Audio", comment: "File category")
        case .document: String(localized: "Documents")
        case .archive: String(localized: "Archives & Disk Images")
        case .application: String(localized: "Apps")
        case .development: String(localized: "Development")
        case .system: String(localized: "System", comment: "File category")
        case .other: String(localized: "Other", comment: "File category")
        }
    }

    var singular: String {
        switch self {
        case .video: String(localized: "Video", comment: "File category")
        case .image: String(localized: "Image")
        case .audio: String(localized: "Audio", comment: "File category")
        case .document: String(localized: "Document")
        case .archive: String(localized: "Archive")
        case .application: String(localized: "App")
        case .development: String(localized: "Development file")
        case .system: String(localized: "System file")
        case .other: String(localized: "File")
        }
    }

    var symbol: String {
        switch self {
        case .video: "film"
        case .image: "photo"
        case .audio: "waveform"
        case .document: "doc.text"
        case .archive: "archivebox"
        case .application: "app.dashed"
        case .development: "chevron.left.forwardslash.chevron.right"
        case .system: "gearshape"
        case .other: "doc"
        }
    }

    /// Restrained, distinguishable palette that works in light and dark appearance.
    var color: Color {
        switch self {
        case .video: Color(red: 0.86, green: 0.36, blue: 0.40)
        case .image: Color(red: 0.95, green: 0.62, blue: 0.29)
        case .audio: Color(red: 0.75, green: 0.45, blue: 0.85)
        case .document: Color(red: 0.30, green: 0.58, blue: 0.92)
        case .archive: Color(red: 0.62, green: 0.50, blue: 0.38)
        case .application: Color(red: 0.32, green: 0.72, blue: 0.62)
        case .development: Color(red: 0.45, green: 0.52, blue: 0.95)
        case .system: Color(red: 0.55, green: 0.58, blue: 0.62)
        case .other: Color(red: 0.62, green: 0.62, blue: 0.58)
        }
    }

    private static let byExtension: [String: FileCategory] = {
        var m: [String: FileCategory] = [:]
        func put(_ c: FileCategory, _ exts: String) { exts.split(separator: " ").forEach { m[String($0)] = c } }
        put(.video, "mp4 mov m4v avi mkv webm wmv flv mpg mpeg 3gp mts fcpbundle braw r3d")
        put(.image, "jpg jpeg png heic heif gif tif tiff bmp webp svg psd raw dng cr2 cr3 nef arw orf raf photoslibrary ai sketch fig")
        put(.audio, "mp3 m4a aac wav flac aif aiff alac ogg opus caf logicx band")
        put(.document, "pdf doc docx xls xlsx ppt pptx pages numbers key txt rtf md csv epub odt ods odp")
        put(.archive, "zip rar 7z tar gz tgz bz2 xz zst dmg iso pkg xip sparseimage sparsebundle img vmdk qcow2 ipsw")
        put(.application, "app appex framework dylib bundle plugin")
        put(.development, "swift m mm h c cc cpp hpp js mjs ts tsx jsx py rb go rs java kt json yml yaml toml o a class jar xcodeproj xcworkspace xcassets map wasm lock")
        put(.system, "plist db sqlite sqlite3 sqlite-wal log cache kext tmp")
        return m
    }()

    static func of(name: String) -> FileCategory {
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return .other }
        return byExtension[name[name.index(after: dot)...].lowercased()] ?? .other
    }
}

// MARK: - Tree node

/// One file or folder of a scan. Plain class (not observable) to stay cheap for
/// hundreds of thousands of objects; the UI refreshes through AppModel.treeVersion.
final class Node: Identifiable {
    enum Kind: UInt8 { case file, folder, package, symlink }

    struct Flags: OptionSet {
        let rawValue: UInt8
        static let denied = Flags(rawValue: 1 << 0)      // could not be read
        static let restricted = Flags(rawValue: 1 << 1)  // SIP-protected
        static let hidden = Flags(rawValue: 1 << 2)
        static let hardLink = Flags(rawValue: 1 << 3)    // extra link to an already counted file
        static let dataless = Flags(rawValue: 1 << 4)    // iCloud file not downloaded
    }

    var id: ObjectIdentifier { ObjectIdentifier(self) }

    /// For the root node this is the full path; for others the file name.
    let name: String
    let kind: Kind
    let category: FileCategory
    var size: Int64 = 0
    var allocated: Int64 = 0
    var modifiedTime: Double
    var fileCount: Int32 = 0
    var folderCount: Int32 = 0
    var deniedCount: Int32 = 0
    var flags: Flags = []
    var children: [Node]?
    unowned(unsafe) var parent: Node?

    init(name: String, kind: Kind, modified: Double) {
        self.name = name
        self.kind = kind
        self.category = kind == .folder ? .other : FileCategory.of(name: name)
        self.modifiedTime = modified
        if kind == .folder || kind == .package { children = [] }
    }

    var isFolder: Bool { kind == .folder || kind == .package }
    var isPackage: Bool { kind == .package }
    var isRestricted: Bool { flags.contains(.restricted) }
    var modified: Date { Date(timeIntervalSince1970: modifiedTime) }

    var ext: String {
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return "" }
        return String(name[name.index(after: dot)...]).lowercased()
    }

    var displayName: String {
        guard parent == nil else { return name }
        return name == "/" ? "Macintosh HD" : (name as NSString).lastPathComponent
    }

    var path: String {
        guard let parent else { return name }
        let p = parent.path
        return p == "/" ? "/" + name : p + "/" + name
    }

    var url: URL { URL(fileURLWithPath: path, isDirectory: isFolder) }

    var ancestry: [Node] {
        var chain: [Node] = []
        var n: Node? = self
        while let cur = n { chain.append(cur); n = cur.parent }
        return chain.reversed()
    }

    var typeDescription: String {
        switch kind {
        case .folder: return String(localized: "Folder")
        case .package: return category == .other ? String(localized: "Package (.\(ext))") : "\(category.singular) (.\(ext))"
        case .symlink: return String(localized: "Link to another file")
        case .file: return ext.isEmpty ? category.singular : "\(category.singular) (.\(ext))"
        }
    }

    var symbol: String {
        switch kind {
        case .folder: "folder"
        case .package: category == .other ? "shippingbox" : category.symbol
        case .symlink: "arrowshape.turn.up.right"
        case .file: category.symbol
        }
    }

    var fractionOfParent: Double {
        guard let p = parent, p.size > 0 else { return 1 }
        return Double(size) / Double(p.size)
    }

    /// Bottom-up totals; children end up sorted by size, largest first.
    func aggregate() {
        guard var kids = children else { return }
        var s: Int64 = 0, a: Int64 = 0, files: Int32 = 0, folders: Int32 = 0
        var denied: Int32 = flags.contains(.denied) ? 1 : 0
        var newest = modifiedTime
        let future = Date().timeIntervalSince1970 + 86_400 // ignore clock-skewed dates
        for k in kids {
            k.aggregate()
            s += k.size
            a += k.allocated
            if k.isFolder {
                folders += 1 + k.folderCount
                files += k.fileCount
                denied += k.deniedCount
            } else {
                files += 1
            }
            if k.modifiedTime < future { newest = max(newest, k.modifiedTime) }
        }
        kids.sort { $0.size > $1.size }
        children = kids
        size = s; allocated = a; fileCount = files; folderCount = folders; deniedCount = denied
        modifiedTime = newest
    }

    /// Detach from the tree and subtract totals from every ancestor.
    func removeFromParent() {
        guard let p = parent else { return }
        p.children?.removeAll { $0 === self }
        let files = isFolder ? fileCount : 1
        let folders = isFolder ? folderCount + 1 : 0
        var a: Node? = p
        while let cur = a {
            cur.size -= size
            cur.allocated -= allocated
            cur.fileCount -= files
            cur.folderCount -= folders
            a = cur.parent
        }
        p.children?.sort { $0.size > $1.size }
    }
}

// MARK: - Formatting (user's current locale)

enum Fmt {
    /// Decimal units, like Finder: 1 GB = 1,000,000,000 bytes.
    private static let byteFormatter: ByteCountFormatter = {
        let f = ByteCountFormatter()
        f.countStyle = .file
        f.allowsNonnumericFormatting = false // "0 bytes", not "Zero KB"
        return f
    }()

    static func bytes(_ v: Int64) -> String { byteFormatter.string(fromByteCount: v) }

    static func percent(_ v: Double) -> String {
        if v > 0 && v < 0.001 { return "<" + 0.001.formatted(.percent.precision(.fractionLength(1))) }
        return v.formatted(.percent.precision(.fractionLength(v < 0.1 ? 1 : 0)))
    }
    static func count(_ v: Int) -> String { v.formatted(.number) }

    /// "yesterday", "3 weeks ago", "2 years ago".
    static func shortDate(_ d: Date) -> String {
        d.formatted(Date.RelativeFormatStyle(presentation: .named, unitsStyle: .wide))
    }

    /// "5 sec", "2 min, 5 sec".
    static func duration(_ t: TimeInterval) -> String {
        Duration.seconds(Int64(t.rounded())).formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated))
    }
}
