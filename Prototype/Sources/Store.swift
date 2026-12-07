import StoreKit
import SwiftUI

/// Cakely is a paid Mac App Store app (no trial, no in-app purchase).
///
/// Protection model:
/// 1. The App Store encrypts the binary with FairPlay DRM; it only runs for the Apple ID that bought it.
/// 2. On launch, Release builds also ask StoreKit for the AppTransaction — Apple's signed
///    statement that this copy was obtained from the App Store. If Apple's signature does not
///    verify, the app shows a blocking screen. Network or StoreKit errors never block a paying
///    user: only an explicit failed verification does.
@Observable
final class CopyCheck {
    enum State { case checking, genuine, notFromAppStore }

    private(set) var state: State = .checking

    init() { Task { await verify() } }

    @MainActor
    func verify(refresh: Bool = false) async {
        #if DEBUG || DIRECT_DISTRIBUTION
        state = .genuine // local and DMG builds have no App Store receipt
        #else
        do {
            let result = refresh ? try await AppTransaction.refresh() : try await AppTransaction.shared
            switch result {
            case .verified: state = .genuine
            case .unverified: state = .notFromAppStore
            }
        } catch {
            state = .genuine // offline or temporary failure: do not punish the user
        }
        #endif
    }
}

/// Things you will want to change before release live here.
enum AppInfo {
    /// TODO: replace with your real support page before submitting to the App Store.
    static let supportPage = "https://example.com/cakely/support"

    static var supportURL: URL? {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let os = ProcessInfo.processInfo.operatingSystemVersion
        var c = URLComponents(string: supportPage)
        c?.queryItems = [
            URLQueryItem(name: "app", value: version),
            URLQueryItem(name: "macos", value: "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"),
        ]
        return c?.url
    }
}
