import SwiftUI
import AppKit

enum ChartStyle: String { case blocks, pie }

enum TreemapColorMode: String, CaseIterable, Identifiable {
    case type, hierarchy, age, size
    var id: String { rawValue }
    var title: String {
        switch self {
        case .type: String(localized: "Color by file type")
        case .hierarchy: String(localized: "Color by folder")
        case .age: String(localized: "Color by age")
        case .size: String(localized: "Color by size")
        }
    }
}

/// Soft, neutral design tokens: solid colors, no materials, no shadows.
enum Flat {
    static let content = Color.dynamic(light: 0xFFFFFF, dark: 0x131314)
    static let sidebar = Color.dynamic(light: 0xF0F1F4, dark: 0x1E1F20)
    static let fill = Color.dynamic(light: 0xE9EAEE, dark: 0x252628)
    static let hover = Color.dynamic(light: 0xE6E7EB, dark: 0x2A2B2D)
    static let selected = Color.dynamic(light: 0xDADCE1, dark: 0x38393C)
    static let line = Color.dynamic(light: 0xE3E4E8, dark: 0x333436)
    static let track = Color.dynamic(light: 0xE3E4E8, dark: 0x333436)
    static let ink = Color.dynamic(light: 0x1F1F1F, dark: 0xE3E3E3)
    /// Accent colour chosen in Settings → Theme.
    static var bar: Color { Accent.current.color }
}

/// Theme accents. Each has a deeper tone for light mode and a softer one for dark mode.
enum Accent: String, CaseIterable, Identifiable {
    case blue, teal, green, orange, pink, purple
    var id: String { rawValue }
    var title: String {
        switch self {
        case .blue: String(localized: "Blue")
        case .teal: String(localized: "Teal")
        case .green: String(localized: "Green")
        case .orange: String(localized: "Orange")
        case .pink: String(localized: "Pink")
        case .purple: String(localized: "Purple")
        }
    }
    static var current: Accent { Accent(rawValue: UserDefaults.standard.string(forKey: "accent") ?? "") ?? .blue }
    var color: Color {
        switch self {
        case .blue: Color.dynamic(light: 0x3B6FD8, dark: 0x8AB4F8)
        case .teal: Color.dynamic(light: 0x0F8A7E, dark: 0x6FD3C4)
        case .green: Color.dynamic(light: 0x2E8B3E, dark: 0x8BD49A)
        case .orange: Color.dynamic(light: 0xC8661A, dark: 0xF6B06B)
        case .pink: Color.dynamic(light: 0xC2397A, dark: 0xF49AC1)
        case .purple: Color.dynamic(light: 0x7048C8, dark: 0xBBA2F6)
        }
    }
}

extension Color {
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        func ns(_ hex: UInt32) -> NSColor {
            NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return Color(nsColor: NSColor(name: nil) { app in
            app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? ns(dark) : ns(light)
        })
    }
}

/// Finished scan of one disk or folder.
struct ScanResult {
    let root: Node
    let url: URL
    let date: Date
    let duration: TimeInterval
    let cancelled: Bool
}

/// Live progress of a running scan, polled from the scanner's counters.
@Observable
final class ScanProgress {
    let target: String
    let expectedBytes: Int64?
    let started = Date()
    var files = 0
    var folders = 0
    var denied = 0
    var bytes: Int64 = 0
    var path = ""
    @ObservationIgnored let scanner: DiskScanner
    @ObservationIgnored private var timer: Timer?

    init(target: String, scanner: DiskScanner, expectedBytes: Int64?) {
        self.target = target
        self.scanner = scanner
        self.expectedBytes = expectedBytes
        timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self] _ in self?.poll() }
    }

    var fraction: Double? {
        guard let e = expectedBytes, e > 0 else { return nil }
        return min(0.99, Double(bytes) / Double(e))
    }

    private func poll() {
        let s = scanner.counters.snapshot
        files = s.files; folders = s.folders; denied = s.denied; bytes = s.bytes; path = s.path
    }

    func stopPolling() { timer?.invalidate(); timer = nil; poll() }
}

@Observable
final class AppModel {
    var volumes: [VolumeInfo] = []
    /// Extra folders the user chose to scan (paths).
    var folders: [String] = []
    /// Path of the disk or folder shown on the right.
    var selectedTarget: String? {
        didSet { if let t = selectedTarget { UserDefaults.standard.set(t, forKey: "lastTarget") } }
    }
    var results: [String: ScanResult] = [:]
    var current: Node?
    var selected: Node?
    var scan: ScanProgress?
    /// A saved scan is being read from disk for this target.
    var loadingTarget: String?
    var colorMode: TreemapColorMode = .type
    var chartStyle: ChartStyle = ChartStyle(rawValue: UserDefaults.standard.string(forKey: "chartStyle") ?? "") ?? .blocks {
        didSet { UserDefaults.standard.set(chartStyle.rawValue, forKey: "chartStyle") }
    }
    /// True while the list/chart border is being dragged: charts reuse their layout instead of rebuilding it.
    var isResizingSplit = false
    /// Bumped whenever the tree changes, so views that read nodes redraw.
    var treeVersion = 0

    var trashCandidates: [Node] = []
    var showTrashConfirm = false
    var toast: String?

    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var accessed: [URL] = []
    @ObservationIgnored private let defaults = UserDefaults.standard
    @ObservationIgnored private let saveQueue = DispatchQueue(label: "cakely.save", qos: .utility)

    init() {
        reloadVolumes()
        folders = defaults.stringArray(forKey: "folders") ?? []
        // Reopen where the user left off: the last disk or folder they looked at.
        let last = defaults.string(forKey: "lastTarget")
        let known = Set(volumes.map(\.id.path) + folders)
        selectedTarget = last.flatMap { known.contains($0) ? $0 : nil }
            ?? volumes.first(where: \.isRoot)?.id.path ?? volumes.first?.id.path
        let nc = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didMountNotification, NSWorkspace.didUnmountNotification, NSWorkspace.didRenameVolumeNotification] {
            observers.append(nc.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.reloadVolumes() })
        }
        if let t = selectedTarget { loadSaved(t) }
    }

    // MARK: Saved scans

    /// Opens the last saved scan of a disk or folder, so there is no need to scan again after a restart.
    func loadSaved(_ key: String) {
        guard results[key] == nil, scan == nil, loadingTarget == nil, ScanStore.exists(key) else { return }
        loadingTarget = key
        DispatchQueue.global(qos: .userInitiated).async {
            let result = try? ScanStore.load(key: key)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.loadingTarget = nil
                guard let result, self.results[key] == nil else { return }
                self.results[key] = result
                if self.selectedTarget == key { self.current = result.root }
                self.treeVersion += 1
            }
        }
    }

    private func persist(_ key: String) {
        guard let r = results[key] else { return }
        let encoded = ScanStore.encode(r)
        saveQueue.async { try? ScanStore.store(encoded, key: key) }
    }

    func forgetSavedScans() {
        saveQueue.async { ScanStore.deleteAll() }
    }

    func reloadVolumes() { volumes = VolumeProvider.load() }

    // MARK: Selection

    var volume: VolumeInfo? { volumes.first { $0.id.path == selectedTarget } }
    var result: ScanResult? { selectedTarget.flatMap { results[$0] } }

    var targetTitle: String {
        if let v = volume { return v.name }
        return selectedTarget.map { ($0 as NSString).lastPathComponent } ?? ""
    }

    func select(target: String) {
        selectedTarget = target
        current = results[target]?.root
        selected = nil
        loadSaved(target)
    }

    func open(_ n: Node) {
        guard n.isFolder else { NSWorkspace.shared.open(n.url); return }
        current = n
        selected = nil
    }

    /// Go to the parent folder and keep the folder we came from selected, so it is easy to find again.
    func goUp() {
        guard let from = current, let p = from.parent else { return }
        open(p)
        selected = from
    }

    // MARK: Scanning

    /// Ask macOS for access (a standard folder picker), then scan.
    func requestScan() {
        guard scan == nil, let target = selectedTarget else { return }
        if let url = resolveBookmark(for: target) {
            startScan(url: url, key: target)
            return
        }
        guard let url = pickFolder(startingAt: URL(fileURLWithPath: target),
                                   message: String(localized: "To confirm access, select “\(targetTitle)” and click Scan. macOS will let Cakely read only what you select."))
        else { return }
        saveBookmark(for: url)
        let key = url.path
        if key != target, !volumes.contains(where: { $0.id.path == key }) { addFolder(key) }
        selectedTarget = key
        startScan(url: url, key: key)
    }

    func chooseFolderAndScan() {
        guard scan == nil,
              let url = pickFolder(startingAt: realHome, message: String(localized: "Choose a folder to scan."))
        else { return }
        saveBookmark(for: url)
        let key = url.path
        if !volumes.contains(where: { $0.id.path == key }) { addFolder(key) }
        selectedTarget = key
        startScan(url: url, key: key)
    }

    private func addFolder(_ path: String) {
        guard !folders.contains(path) else { return }
        folders.append(path)
        defaults.set(folders, forKey: "folders")
    }

    private func startScan(url: URL, key: String) {
        if url.startAccessingSecurityScopedResource() { accessed.append(url) }
        let scanner = DiskScanner(rootPath: url.path)
        let expected = volumes.first { $0.id.path == key }?.used
        let progress = ScanProgress(target: key, scanner: scanner, expectedBytes: expected)
        scan = progress
        current = nil
        selected = nil
        DispatchQueue.global(qos: .userInitiated).async {
            let started = Date()
            let root = scanner.run()
            let result = ScanResult(root: root, url: url, date: Date(), duration: Date().timeIntervalSince(started),
                                    cancelled: scanner.isCancelled)
            // Encode here, before the tree is shared with the UI.
            let encoded = ScanStore.encode(result)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                progress.stopPolling()
                self.scan = nil
                self.results[key] = result
                if self.selectedTarget == key { self.current = root }
                self.treeVersion += 1
                self.saveQueue.async { try? ScanStore.store(encoded, key: key) }
            }
        }
    }

    func cancelScan() { scan?.scanner.cancel() }

    private var realHome: URL {
        if let pw = getpwuid(getuid()), let dir = pw.pointee.pw_dir { return URL(fileURLWithPath: String(cString: dir)) }
        return URL(fileURLWithPath: NSHomeDirectory())
    }

    private func pickFolder(startingAt: URL, message: String) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.directoryURL = startingAt
        panel.message = message
        panel.prompt = String(localized: "Scan")
        return panel.runModal() == .OK ? panel.url : nil
    }

    // MARK: Security-scoped bookmarks (sandbox: remember access between launches)

    private func saveBookmark(for url: URL) {
        guard let data = try? url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        else { return }
        defaults.set(data, forKey: "bookmark:" + url.path)
    }

    private func resolveBookmark(for path: String) -> URL? {
        guard let data = defaults.data(forKey: "bookmark:" + path) else { return nil }
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &stale)
        else { return nil }
        if stale { saveBookmark(for: url) }
        return url
    }

    // MARK: File actions

    func reveal(_ nodes: [Node]) {
        NSWorkspace.shared.activateFileViewerSelecting(nodes.map(\.url))
    }

    func copyPath(_ nodes: [Node]) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(nodes.map(\.path).joined(separator: "\n"), forType: .string)
        flash(String(localized: "Path copied"))
    }

    func requestTrash(_ nodes: [Node]) {
        let allowed = nodes.filter { n in !n.ancestry.contains { $0.isRestricted } && n.parent != nil }
        if allowed.isEmpty { flash(String(localized: "This is protected by macOS and can’t be deleted")); return }
        trashCandidates = allowed
        showTrashConfirm = true
    }

    func trashConfirmed() {
        var moved = 0, freed: Int64 = 0
        var failures: [String] = []
        for n in trashCandidates {
            do {
                try FileManager.default.trashItem(at: n.url, resultingItemURL: nil)
                moved += 1
                freed += n.allocated
                if selected === n { selected = nil }
                if let c = current, c.ancestry.contains(where: { $0 === n }) { current = n.parent }
                n.removeFromParent()
            } catch {
                failures.append(n.name)
            }
        }
        trashCandidates = []
        treeVersion += 1
        if moved > 0, let key = selectedTarget { persist(key) }
        if failures.isEmpty {
            flash(String(localized: "Moved \(moved) items to Trash. Up to \(Fmt.bytes(freed)) will be freed."))
        } else {
            flash(String(localized: "Couldn’t move \(failures.prefix(3).joined(separator: ", ")). You may not have permission, or the file is in use."))
        }
    }

    func flash(_ text: String) {
        toast = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            if self?.toast == text { self?.toast = nil }
        }
    }
}
