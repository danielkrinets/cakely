import AppKit

/// Real volume information read through URL resource values.
struct VolumeInfo: Identifiable, Hashable {
    let id: URL
    let name: String
    let total: Int64
    let available: Int64
    let availableImportant: Int64
    let fsType: String
    let isInternal: Bool
    let isRemovable: Bool
    let isLocal: Bool
    let isRoot: Bool

    var used: Int64 { max(0, total - available) }
    /// Space the system can reclaim on demand (purgeable caches, etc.).
    var purgeable: Int64 { max(0, availableImportant - available) }
    var fractionUsed: Double { total > 0 ? Double(used) / Double(total) : 0 }

    var kindTitle: String {
        if !isLocal { return String(localized: "Network volume") }
        if isRoot { return String(localized: "System disk") }
        if isInternal { return String(localized: "Built-in disk") }
        return isRemovable ? String(localized: "USB drive or memory card") : String(localized: "External disk")
    }

    var symbol: String {
        if !isLocal { return "server.rack" }
        if isInternal { return "internaldrive" }
        return isRemovable ? "sdcard" : "externaldrive"
    }
}

enum VolumeProvider {
    static let keys: [URLResourceKey] = [
        .volumeNameKey, .volumeTotalCapacityKey, .volumeAvailableCapacityKey,
        .volumeAvailableCapacityForImportantUsageKey, .volumeTypeNameKey,
        .volumeIsInternalKey, .volumeIsRemovableKey, .volumeIsLocalKey, .volumeIsRootFileSystemKey,
    ]

    static func load() -> [VolumeInfo] {
        let urls = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: keys,
                                                         options: [.skipHiddenVolumes]) ?? []
        let vols: [VolumeInfo] = urls.compactMap { url in
            guard let v = try? url.resourceValues(forKeys: Set(keys)),
                  let total = v.volumeTotalCapacity, total > 0 else { return nil }
            return VolumeInfo(
                id: url,
                name: v.volumeName ?? url.lastPathComponent,
                total: Int64(total),
                available: Int64(v.volumeAvailableCapacity ?? 0),
                availableImportant: v.volumeAvailableCapacityForImportantUsage ?? Int64(v.volumeAvailableCapacity ?? 0),
                fsType: (v.volumeTypeName ?? "—").uppercased(),
                isInternal: v.volumeIsInternal ?? false,
                isRemovable: v.volumeIsRemovable ?? false,
                isLocal: v.volumeIsLocal ?? true,
                isRoot: v.volumeIsRootFileSystem ?? false)
        }
        return vols.sorted { ($0.isRoot ? 0 : 1, $0.name) < ($1.isRoot ? 0 : 1, $1.name) }
    }
}
