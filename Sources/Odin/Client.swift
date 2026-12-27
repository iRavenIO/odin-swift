import Foundation

/// A client of one Odin installation for an app on a user's device.
///
/// ```swift
/// let odin = try OdinClient(baseURL: url, clientId: "cli_...", redirectURL: URL(string: "com.example.app:/callback"))
/// try await odin.auth.ready()
/// if odin.auth.user == nil { try await odin.auth.signIn() }
/// let usage = try await HuginnRaw.getMyUsage(over: odin.http)
/// ```
///
/// It takes no key, because an app on a device cannot keep one. It is not named `Odin`, because a type with the name of
/// its module hides the module.
public struct OdinClient: Sendable, Hidden {
    /// The address of the installation, without a slash at the end.
    public let baseURL: URL
    /// The client of this app at the installation.
    public let clientId: String
    /// The sign-in of the user.
    public let auth: Auth
    /// How much the traces of this client send at most.
    public let capture: Capture
    private(set) var sender: Sender

    /// What the functions of the generated layer (`HeimdallRaw` and the others) call. Its calls carry the token of the
    /// signed-in user.
    public var http: any RawHTTP { sender }

    /// Makes a client. It sends nothing yet. Throws an `OdinError` with the reason `invalidUse` for a wrong option.
    ///
    /// - Parameters:
    ///   - baseURL: The address of the installation: https, or http for this machine itself.
    ///   - clientId: The client of this app, `cli_...`.
    ///   - redirectURL: Where the installation sends the user back, as registered with the client: an own scheme with a
    ///     dot in it (`com.example.app:/callback`), or an https address. Only `Auth.signIn()` needs it.
    ///   - scopes: Scopes to ask for besides `openid profile email offline_access`, such as `huginn.call`.
    ///   - timeout: The limit of a call over all its tries, waits and the whole answer included. For a stream: until it
    ///     begins, and after that the longest silence.
    ///   - maxAnswerBytes: The largest answer that is taken whole.
    ///   - maxEventBytes: The largest event of a stream.
    ///   - capture: `.facts` sends no content in the traces and scores of this client, and asks the model gateway to keep
    ///     none of its calls. Nothing takes that back.
    ///   - tokenStore: Where the session is kept.
    ///   - webSignIn: Shows the sign-in pages.
    ///   - passkeySheet: Asks for a passkey in a direct sign-in.
    public init(baseURL: URL, clientId: String, redirectURL: URL? = nil, scopes: [String] = [], timeout: Duration = .seconds(60),
                maxAnswerBytes: Int = 100_000_000, maxEventBytes: Int = 10_000_000, capture: Capture = .content,
                tokenStore: any TokenStore = KeychainStore.shared, webSignIn: any WebSignIn = SystemWebSignIn(),
                passkeySheet: any PasskeySheet = SystemPasskeySheet()) throws {
        try self.init(baseURL: baseURL, clientId: clientId, redirectURL: redirectURL, scopes: scopes, timeout: timeout,
                      maxAnswerBytes: maxAnswerBytes, maxEventBytes: maxEventBytes, capture: capture, tokenStore: tokenStore, webSignIn: webSignIn,
                      passkeySheet: passkeySheet, timing: SystemTiming())
    }

    init(baseURL: URL, clientId: String, redirectURL: URL? = nil, scopes: [String] = [], timeout: Duration = .seconds(60),
         maxAnswerBytes: Int = 100_000_000, maxEventBytes: Int = 10_000_000, capture: Capture = .content, tokenStore: any TokenStore,
         webSignIn: any WebSignIn, passkeySheet: any PasskeySheet = SystemPasskeySheet(), timing: any Timing) throws {
        let (base, host) = try Self.address(baseURL)
        // `odin` is in the audience of every token, so a client of that name could not tell its own.
        guard isPlain(clientId, atMost: 128), clientId != "odin" else { throw OdinError(reason: .invalidUse, message: "Not a client id") }
        try Self.check(timeout)
        guard maxAnswerBytes > 0, maxEventBytes > 0 else {
            throw OdinError(reason: .invalidUse, message: "maxAnswerBytes and maxEventBytes must be larger than 0")
        }
        let session = Session.shared(base: base.absoluteString, clientId: clientId, store: tokenStore, timing: timing)
        self.baseURL = base
        self.clientId = clientId
        self.capture = capture
        auth = try Auth(session: session, host: host, redirect: redirectURL, scopes: scopes, web: webSignIn, sheet: passkeySheet, timing: timing)
        sender = Sender(base: base.absoluteString, timeout: timeout, maxAnswerBytes: maxAnswerBytes, maxEventBytes: maxEventBytes,
                        tokens: session, timing: timing, facts: capture == .facts)
    }

    /// The same client with another time limit.
    public func withTimeout(_ timeout: Duration) throws -> OdinClient {
        try Self.check(timeout)
        var other = self
        other.sender.timeout = timeout
        return other
    }

    private static func check(_ timeout: Duration) throws {
        guard timeout > .zero, timeout <= .seconds(604_800) else {
            throw OdinError(reason: .invalidUse, message: "timeout must be larger than 0 and at most 7 days")
        }
    }

    /// The address without a slash at the end, and its host. No message here holds the address: it may carry a password.
    private static func address(_ url: URL) throws -> (URL, String) {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: true), let scheme = parts.scheme?.lowercased(),
              let host = parts.host?.lowercased(), !host.isEmpty, parts.user == nil, parts.password == nil, parts.query == nil,
              parts.fragment == nil else {
            throw OdinError(reason: .invalidUse, message: "baseURL must be an address without credentials, query and fragment")
        }
        guard scheme == "https" || (scheme == "http" && isThisMachine(host)) else {
            throw OdinError(reason: .invalidUse, message: "baseURL must be https; http is for this machine itself alone")
        }
        parts.scheme = scheme
        parts.host = host
        while parts.percentEncodedPath.hasSuffix("/") { parts.percentEncodedPath.removeLast() }
        guard let base = parts.url else { throw OdinError(reason: .invalidUse, message: "baseURL is not an address") }
        return (base, host)
    }

    private static func isThisMachine(_ host: String) -> Bool {
        if ["localhost", "::1", "[::1]"].contains(host) { return true }
        let numbers = host.split(separator: ".", omittingEmptySubsequences: false)
        return numbers.count == 4 && numbers.first == "127" && numbers.allSatisfy { $0.count <= 3 && UInt8($0) != nil && $0.utf8.allSatisfy { (0x30...0x39).contains($0) } }
    }
}
