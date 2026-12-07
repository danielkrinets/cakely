import SwiftUI

// MARK: - Settings (only things that really work)

struct SettingsView: View {
    var body: some View {
        TabView {
            ThemeSettings().tabItem { Label("Theme", systemImage: "paintpalette") }
            LanguageSettings().tabItem { Label("Language", systemImage: "globe") }
            DataSettings().tabItem { Label("Data", systemImage: "internaldrive") }
        }
        .frame(width: 560, height: 360)
    }
}

private struct ThemeSettings: View {
    @AppStorage("appearance") private var appearance = "dark"
    @AppStorage("accent") private var accent = Accent.blue.rawValue

    var body: some View {
        Form {
            Picker("Appearance", selection: $appearance) {
                Text("Match System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
            .pickerStyle(.segmented)

            LabeledContent("Accent Color") {
                HStack(spacing: 10) {
                    ForEach(Accent.allCases) { a in
                        Button { accent = a.rawValue } label: {
                            Circle().fill(a.color)
                                .frame(width: 22, height: 22)
                                .overlay(Circle().strokeBorder(Flat.ink, lineWidth: accent == a.rawValue ? 2 : 0).padding(-4))
                                .padding(4)
                        }
                        .buttonStyle(.plain)
                        .help(a.title)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}

/// macOS keeps a per-app language list; Cakely picks it up on the next launch.
private struct LanguageSettings: View {
    @State private var choice = (UserDefaults.standard.stringArray(forKey: "AppleLanguages")?.first).flatMap { code in
        AppLanguages.all.first { code.hasPrefix($0.code) }?.code
    } ?? "system"
    @State private var changed = false

    var body: some View {
        Form {
            Picker("Cakely Language", selection: $choice) {
                Text("Match System").tag("system")
                Divider()
                ForEach(AppLanguages.all, id: \.code) { Text($0.name).tag($0.code) }
            }
            .onChange(of: choice) { _, new in
                if new == "system" { UserDefaults.standard.removeObject(forKey: "AppleLanguages") }
                else { UserDefaults.standard.set([new], forKey: "AppleLanguages") }
                changed = true
            }
            if changed {
                HStack {
                    Text("The language will change after a restart.").foregroundStyle(.secondary)
                    Spacer()
                    Button("Restart") { AppLanguages.relaunch() }
                }
            }
        }
        .formStyle(.grouped)
    }
}

enum AppLanguages {
    /// Names are shown in their own language.
    static let all: [(code: String, name: String)] = [
        ("en", "English"), ("ru", "Русский"), ("es", "Español"), ("fr", "Français"), ("de", "Deutsch"),
        ("pt-BR", "Português (Brasil)"), ("zh-Hans", "简体中文"), ("ja", "日本語"), ("hi", "हिन्दी"),
        ("ar", "العربية"), ("he", "עברית"),
    ]

    static func relaunch() {
        let url = Bundle.main.bundleURL
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, _ in
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }
}

private struct DataSettings: View {
    @Environment(AppModel.self) private var model
    @State private var size = ScanStore.totalSize

    var body: some View {
        Form {
            LabeledContent("Saved Scans", value: Fmt.bytes(size))
            Text("Cakely remembers the last scan of each disk and folder, so you don’t have to scan again after a restart. Everything stays on this Mac.")
                .font(.callout).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Delete Saved Scans", role: .destructive) {
                    model.forgetSavedScans()
                    size = 0
                }
                .disabled(size == 0)
            }
        }
        .formStyle(.grouped)
    }
}
