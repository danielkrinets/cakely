import SwiftUI

@main
struct CakelyApp: App {
    @State private var model = AppModel()
    @State private var copyCheck = CopyCheck()
    @AppStorage("appearance") private var appearance = "dark"
    @AppStorage("accent") private var accent = Accent.blue.rawValue

    private var scheme: ColorScheme? { appearance == "light" ? .light : appearance == "dark" ? .dark : nil }

    var body: some Scene {
        WindowGroup("Cakely") {
            RootView()
                .id(accent) // redraw everything with the new accent colour
                .environment(model)
                .environment(copyCheck)
                .tint(Flat.bar)
                .environment(\.layoutDirection, AppLayout.direction)
                .preferredColorScheme(scheme)
                .frame(minWidth: 1000, minHeight: 640)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1360, height: 880)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Scan") { model.requestScan() }
                    .keyboardShortcut("r")
                Button("Scan Another Folder…") { model.chooseFolderAndScan() }
                    .keyboardShortcut("o")
                Button("Go Up One Level") { model.goUp() }
                    .keyboardShortcut(.upArrow, modifiers: .command)
            }
            CommandGroup(after: .toolbar) {
                Picker("Theme", selection: $appearance) {
                    Text(String(localized: "menu.theme.dark", defaultValue: "Dark", comment: "View menu → Theme")).tag("dark")
                    Text(String(localized: "menu.theme.light", defaultValue: "Light", comment: "View menu → Theme")).tag("light")
                    Text("Match System").tag("system")
                }
            }
            #if DEBUG
            CommandMenu("Debug") {
                // Renders the window into a PNG in the app's temporary folder (used for README screenshots).
                Button("Save Window Snapshot") { DebugSnapshot.save() }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            #endif
            CommandGroup(replacing: .help) {
                Button("Cakely Support") { if let u = AppInfo.supportURL { NSWorkspace.shared.open(u) } }
            }
        }

        Settings {
            SettingsView()
                .environment(model)
                .environment(\.layoutDirection, AppLayout.direction)
                .tint(Flat.bar)
                .preferredColorScheme(scheme)
        }
    }
}

// MARK: - Hover: one behaviour for every clickable element

struct Hoverable: ViewModifier {
    var selected = false
    var radius: CGFloat?   // nil = capsule

    @State private var hover = false

    func body(content: Content) -> some View {
        let shape = radius.map { AnyShape(RoundedRectangle(cornerRadius: $0, style: .continuous)) } ?? AnyShape(Capsule())
        content
            .background(selected ? Flat.selected : hover ? Flat.hover : Color.clear, in: shape)
            .contentShape(shape)
            .onHover { hover = $0 }
            .onDisappear { hover = false }
            .animation(.easeOut(duration: 0.12), value: hover)
    }
}

extension View {
    func hoverable(selected: Bool = false, radius: CGFloat? = nil) -> some View {
        modifier(Hoverable(selected: selected, radius: radius))
    }
}

// MARK: - Root layout: disks | header + folders + blocks

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(CopyCheck.self) private var copyCheck

    var body: some View {
        @Bindable var model = model
        HStack(spacing: 0) {
            Sidebar()
                .frame(width: 250)
            VStack(spacing: 0) {
                HeaderBar()
                if model.scan != nil, model.current == nil {
                    ScanningView()
                } else if model.loadingTarget != nil, model.loadingTarget == model.selectedTarget {
                    VStack(spacing: 12) {
                        ProgressView().controlSize(.large)
                        Text("Opening your last scan…").font(.system(size: 15)).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if model.current != nil {
                    AnalysisView()
                } else {
                    NotScannedView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Flat.content)
        }
        .foregroundStyle(Flat.ink)
        .ignoresSafeArea()
        .confirmationDialog(trashTitle, isPresented: $model.showTrashConfirm, titleVisibility: .visible) {
            Button("Move to Trash", role: .destructive) { model.trashConfirmed() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(trashMessage)
        }
        .overlay {
            if copyCheck.state == .notFromAppStore { NotFromAppStoreView() }
        }
        .overlay(alignment: .bottom) {
            if let t = model.toast {
                Text(t)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Flat.content)
                    .padding(.horizontal, 20).padding(.vertical, 11)
                    .background(Flat.ink, in: Capsule())
                    .padding(.bottom, 30)
            }
        }
    }

    private var trashTitle: String {
        let n = model.trashCandidates.count
        guard n > 0 else { return "" }
        return n == 1 ? String(localized: "Move “\(model.trashCandidates[0].name)” to Trash?")
            : String(localized: "Move \(n) items to Trash?")
    }

    private var trashMessage: String {
        let total = model.trashCandidates.reduce(Int64(0)) { $0 + $1.allocated }
        let list = model.trashCandidates.prefix(5).map { "• " + $0.path }.joined(separator: "\n")
        let more = model.trashCandidates.count > 5 ? "\n" + String(localized: "…and \(model.trashCandidates.count - 5) more") : ""
        return "\(list)\(more)\n\n" + String(localized: "Up to \(Fmt.bytes(total)) will be freed when you empty the Trash. Until then, you can put everything back.")
    }
}

// MARK: - Sidebar

struct Sidebar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 10) {
                Image("Logo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .foregroundStyle(Flat.ink)
                Text("Cakely").font(.system(size: 21, weight: .medium))
            }
            .padding(.horizontal, 14)
            .padding(.top, 48)
            .padding(.bottom, 24)

            sectionTitle("Disks")
            ForEach(model.volumes) { v in
                row(symbol: v.symbol, title: v.name, selected: v.id.path == model.selectedTarget) {
                    model.select(target: v.id.path)
                }
                .help("\(v.kindTitle), \(v.fsType). \(Fmt.bytes(v.available)) free of \(Fmt.bytes(v.total))")
            }

            sectionTitle("Folders").padding(.top, 14)
            ForEach(model.folders, id: \.self) { f in
                row(symbol: "folder", title: (f as NSString).lastPathComponent, selected: f == model.selectedTarget) {
                    model.select(target: f)
                }
                .help(f)
            }
            row(symbol: "plus", title: String(localized: "Choose Folder…"), selected: false) { model.chooseFolderAndScan() }
                .foregroundStyle(.secondary)

            Spacer()

            row(symbol: "questionmark.circle", title: String(localized: "Support"), selected: false) {
                if let u = AppInfo.supportURL { NSWorkspace.shared.open(u) }
            }
            .help("Open the support page in your browser")
            .padding(.bottom, 14)
        }
        .padding(.horizontal, 10)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Flat.sidebar)
    }

    private func sectionTitle(_ t: LocalizedStringKey) -> some View {
        Text(t)
            .font(.system(size: 14))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 14)
            .padding(.bottom, 6)
    }

    private func row(symbol: String, title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol).font(.system(size: 16)).frame(width: 20)
                Text(title).font(.system(size: 15)).lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .hoverable(selected: selected, radius: 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Header

struct HeaderBar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text(model.targetTitle).font(.system(size: 26, weight: .medium)).lineLimit(1)
                if let v = model.volume {
                    SoftBar(fraction: v.fractionUsed, height: 8, warnWhenFull: true).frame(maxWidth: 460)
                    HStack(spacing: 18) {
                        Text("\(Fmt.bytes(v.used)) of \(Fmt.bytes(v.total)) used")
                        Text("\(Fmt.bytes(v.available)) free").foregroundStyle(.secondary)
                    }
                    .font(.system(size: 15))
                    .monospacedDigit()
                } else if let r = model.result {
                    Text("Total \(Fmt.bytes(r.root.allocated)) · \(r.root.name)")
                        .font(.system(size: 15)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                }
                ScanNotes()
            }
            Spacer()
            if let scan = model.scan {
                VStack(alignment: .trailing, spacing: 7) {
                    Text(scan.fraction.map { String(localized: "Scanning… \(Fmt.percent($0))") } ?? String(localized: "Scanning…"))
                        .font(.system(size: 15, weight: .medium)).monospacedDigit()
                    if let f = scan.fraction {
                        SoftBar(fraction: f, height: 6).frame(width: 260)
                    } else {
                        ProgressView().progressViewStyle(.linear).frame(width: 260)
                    }
                    Text("Checked \(scan.files) files · \(Fmt.bytes(scan.bytes))")
                        .font(.system(size: 13)).foregroundStyle(.secondary).monospacedDigit()
                }
                PillButton(title: "Stop", symbol: "stop.fill") { model.cancelScan() }
            } else if model.result != nil {
                PillButton(title: "Scan Again", symbol: "arrow.clockwise") { model.requestScan() }
                    .keyboardShortcut("r")
            }
        }
        .padding(.horizontal, 30)
        .padding(.top, 42)
        .padding(.bottom, 18)
    }
}

/// Honest notes about what the numbers do and do not include.
private struct ScanNotes: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if model.scan == nil, let r = model.result {
            VStack(alignment: .leading, spacing: 4) {
                if r.cancelled {
                    Label("Scan stopped — showing only what was checked", systemImage: "pause.circle")
                }
                if r.root.deniedCount > 0 {
                    HStack(spacing: 6) {
                        Label("Couldn’t open \(Int(r.root.deniedCount)) folders — the total is incomplete",
                              systemImage: "lock")
                        Button("How to Allow Access") {
                            if let u = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles") {
                                NSWorkspace.shared.open(u)
                            }
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(Flat.bar)
                        .help("System Settings → Privacy & Security → Full Disk Access → turn on Cakely")
                    }
                }
                if let v = model.volume, v.used > r.root.allocated, !r.cancelled {
                    Label("Another \(Fmt.bytes(v.used - r.root.allocated)) is used by the system, Time Machine snapshots, and folders Cakely can’t open",
                          systemImage: "info.circle")
                        .help("This part of the used space doesn’t belong to files Cakely can see.")
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Empty / scanning states

struct NotScannedView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: model.volume?.symbol ?? "folder")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(.tertiary)
            Text("See what’s taking up space").font(.system(size: 22, weight: .medium))
            Text("Cakely measures every folder and shows you the biggest items.\nmacOS will ask you to confirm access — you only need to do this once.")
                .font(.system(size: 15)).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            PillButton(title: "Scan “\(model.targetTitle)”", symbol: "magnifyingglass") { model.requestScan() }
                .keyboardShortcut("r")
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ScanningView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 10) {
            ProgressView().controlSize(.large)
            Text("Measuring folders…").font(.system(size: 18, weight: .medium)).padding(.top, 8)
            if let s = model.scan {
                Text(s.path).font(.system(size: 13)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.middle).frame(maxWidth: 560)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Copy protection screen

struct NotFromAppStoreView: View {
    @Environment(CopyCheck.self) private var copyCheck

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.shield").font(.system(size: 44, weight: .light)).foregroundStyle(.orange)
            Text("This copy of Cakely isn’t from the Mac App Store").font(.system(size: 22, weight: .medium))
            Text("Apple couldn’t confirm that this copy was purchased. Install Cakely from the Mac App Store —\nif you already bought it, you can download it for free from the Purchased tab.")
                .font(.system(size: 15)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            HStack(spacing: 10) {
                PillButton(title: "Check Again", symbol: "arrow.clockwise") {
                    Task { await copyCheck.verify(refresh: true) }
                }
                PillButton(title: "Support", symbol: "questionmark.circle") {
                    if let u = AppInfo.supportURL { NSWorkspace.shared.open(u) }
                }
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Flat.content)
        .foregroundStyle(Flat.ink)
    }
}

// MARK: - Soft primitives

struct SoftBar: View {
    let fraction: Double
    var height: CGFloat = 4
    /// Turn red when almost full (for disk capacity, not for folder shares).
    var warnWhenFull = false

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Flat.track)
                Capsule().fill(warnWhenFull && fraction > 0.9 ? Color.red : Flat.bar)
                    .frame(width: max(height, g.size.width * min(1, max(0, fraction))))
            }
        }
        .frame(height: height)
    }
}

struct PillButton: View {
    let title: LocalizedStringKey
    let symbol: String
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 14, weight: .medium))
                Text(title).font(.system(size: 15, weight: .medium))
            }
            .padding(.horizontal, 18)
            .frame(height: 40)
            .background(hover ? Flat.selected : Flat.fill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .animation(.easeOut(duration: 0.12), value: hover)
    }
}

#if DEBUG
enum DebugSnapshot {
    static func save() {
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil }),
              let view = window.contentView?.superview ?? window.contentView,
              let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("cakely-snapshot.png")
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
    }
}
#endif

/// Arabic and Hebrew read right to left: mirror the whole interface for them.
enum AppLayout {
    static let direction: LayoutDirection = {
        let lang = Bundle.main.preferredLocalizations.first ?? "en"
        return Locale.Language(identifier: lang).characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }()
}
