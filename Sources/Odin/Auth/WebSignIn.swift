import AuthenticationServices
import Foundation

/// Shows the sign-in pages of the installation. `SystemWebSignIn` does it with the system's sheet.
public protocol WebSignIn: Sendable {
    /// Opens `address` in a browser and returns the address the browser came back to, which is one of `callback`.
    /// Throws `OdinError` with the reason `signInCancelled` when the user closes the browser.
    func open(_ address: URL, callback: URL) async throws -> URL
}

/// Where the installation sends the user back, as registered with the client.
struct Redirect: Sendable {
    let url: URL

    /// An own scheme with a dot in it, such as `com.example.app:/callback`, or an https address. The system's sheet
    /// can return to no other.
    init(_ url: URL) throws {
        let text = url.absoluteString
        let parts = URLComponents(string: text)
        let scheme = text.prefix { $0 != ":" }
        let own = scheme.contains(".") && scheme == scheme.lowercased() && text.dropFirst(scheme.count).hasPrefix(":/")
            && !text.dropFirst(scheme.count).hasPrefix("://")
        let web = scheme == "https" && !(parts?.host ?? "").isEmpty
        guard let parts, own || web, parts.query == nil, parts.fragment == nil, parts.user == nil, parts.password == nil else {
            throw OdinError(reason: .invalidUse, message:
                "redirectURL must be https, or an own scheme with a dot and one slash (com.example.app:/callback), without a query")
        }
        self.url = url
    }

    /// The code that the browser came back with. The address must be the one that was registered, and the state the
    /// one of this sign-in.
    func code(in answer: URL, state: String) throws -> String {
        let refused = { (words: String) in OdinError(reason: .signInRefused, message: words) }
        guard let got = URLComponents(url: answer, resolvingAgainstBaseURL: false),
              let ours = URLComponents(url: url, resolvingAgainstBaseURL: false),
              got.scheme?.lowercased() == ours.scheme, got.host?.lowercased() == ours.host?.lowercased(), got.port == ours.port,
              got.percentEncodedPath == ours.percentEncodedPath, got.user == nil, got.password == nil,
              got.fragment == nil else { throw refused("The browser came back to another address") }
        let items = got.queryItems ?? []
        func only(_ name: String) -> String? {
            let found = items.filter { $0.name == name }
            return found.count == 1 ? found.first?.value : nil
        }
        guard let given = only("state"), equalInConstantTime(given, state) else {
            throw refused("The answer does not belong to this sign-in")
        }
        guard !items.contains(where: { $0.name == "error" }) else {
            let known = ["access_denied", "invalid_request", "invalid_scope", "login_required", "provider_not_enabled", "provider_unavailable"]
            throw OdinError(code: only("error").flatMap { known.contains($0) ? $0 : nil } ?? "", reason: .signInRefused,
                            message: "The sign-in was refused")
        }
        guard let code = only("code"), isPlain(code, atMost: 512) else { throw refused("The answer holds no code") }
        return code
    }
}

/// The system's web sign-in sheet.
///
/// The sheet keeps no cookies, so the installation asks for the password or the passkey each time, and a sign-out
/// leaves nothing behind in a browser. An https `redirectURL` needs iOS 17.4 or macOS 14.4 and an associated domain;
/// an own scheme needs neither.
public struct SystemWebSignIn: WebSignIn {
    /// Gives the window over which the sheet opens.
    public typealias Anchor = @MainActor @Sendable () -> ASPresentationAnchor?
    private let anchor: Anchor

    /// Opens the sheet over the window that `anchor` gives. Without it, over the window that is in front.
    public init(anchor: @escaping Anchor = { frontWindow() }) { self.anchor = anchor }

    /// Opens the sheet.
    @MainActor public func open(_ address: URL, callback: URL) async throws -> URL {
        guard let window = anchor() else { throw OdinError(reason: .invalidUse, message: "There is no window to open the sign-in over") }
        let sheet = Sheet(window)
        return try await withTaskCancellationHandler {
            try await sheet.open(address, callback)
        } onCancel: {
            Task { @MainActor in sheet.cancel() }
        }
    }
}

/// The window in front, for the sheets of the system. Nil when the app has none.
@MainActor public func frontWindow() -> ASPresentationAnchor? {
    #if os(macOS)
    return NSApplication.shared.keyWindow ?? NSApplication.shared.mainWindow
    #else
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    return windows.first(where: \.isKeyWindow) ?? windows.first
    #endif
}

@MainActor private final class Sheet: NSObject, ASWebAuthenticationPresentationContextProviding {
    private let window: ASPresentationAnchor
    private var session: ASWebAuthenticationSession?
    private var waiting: CheckedContinuation<URL, any Error>?
    private var cancelled = false

    init(_ window: ASPresentationAnchor) { self.window = window }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { window }

    func open(_ address: URL, _ callback: URL) async throws -> URL {
        if cancelled { throw CancellationError() }
        let done: @Sendable (URL?, (any Error)?) -> Void = { url, error in
            let closed = (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin
            Task { @MainActor in self.finish(url, closed: closed) }
        }
        let session: ASWebAuthenticationSession
        if callback.scheme != "https" {
            session = ASWebAuthenticationSession(url: address, callbackURLScheme: callback.scheme, completionHandler: done)
        } else if #available(iOS 17.4, macOS 14.4, *), let host = callback.host() {
            session = ASWebAuthenticationSession(url: address, callback: .https(host: host, path: callback.path()), completionHandler: done)
        } else {
            throw OdinError(reason: .invalidUse, message: "An https redirectURL needs iOS 17.4 or macOS 14.4")
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = true
        self.session = session
        return try await withCheckedThrowingContinuation { waiting in
            self.waiting = waiting
            if !session.start() { finish(nil, closed: false) }
        }
    }

    func cancel() {
        cancelled = true
        session?.cancel()
        let waiting = take()
        waiting?.resume(throwing: CancellationError())
    }

    private func finish(_ url: URL?, closed: Bool) {
        let waiting = take()
        if let url {
            waiting?.resume(returning: url)
        } else {
            waiting?.resume(throwing: OdinError(reason: closed ? .signInCancelled : .signInRefused,
                                                message: closed ? "The user closed the sign-in" : "The sign-in sheet did not open or failed"))
        }
    }

    private func take() -> CheckedContinuation<URL, any Error>? {
        defer { waiting = nil; session = nil }
        return waiting
    }
}
