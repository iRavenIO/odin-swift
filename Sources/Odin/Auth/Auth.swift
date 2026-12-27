import CryptoKit
import Foundation

/// The sign-in of a user on this device: `OdinClient.auth`.
///
/// Every client of the app with the same address, client id and token store shares one session.
public struct Auth: Sendable, Hidden {
    private static let scopes = ["openid", "profile", "email", "offline_access"]
    private static let mostScopes = 20

    let session: Session
    private let host: String
    private let redirect: Redirect?
    private let scope: String
    private let web: any WebSignIn
    private let sheet: any PasskeySheet
    private let timing: any Timing

    init(session: Session, host: String, redirect: URL?, scopes: [String], web: any WebSignIn, sheet: any PasskeySheet, timing: any Timing) throws {
        // What Odin takes in a token. A token with another scope is refused everywhere.
        guard scopes.allSatisfy({ (1...64).contains($0.utf8.count) && $0.range(of: "^[a-z0-9._]+\\z", options: .regularExpression) != nil }) else {
            throw OdinError(reason: .invalidUse, message: "scopes: each is 1 to 64 characters of a-z, 0-9, dot and underscore")
        }
        var all = Self.scopes
        for scope in scopes where !all.contains(scope) { all.append(scope) }
        guard all.count <= Self.mostScopes else {
            throw OdinError(reason: .invalidUse, message: "scopes: at most \(Self.mostScopes - Self.scopes.count) besides \(Self.scopes.joined(separator: " "))")
        }
        self.session = session
        self.host = host
        self.redirect = try redirect.map { try Redirect($0) }
        scope = all.joined(separator: " ")
        self.web = web
        self.sheet = sheet
        self.timing = timing
    }

    /// Who is signed in. Nil when nobody is, and until `ready()` has finished.
    public var user: User? { session.user }

    /// Calls `listener` when the user, their groups or their attributes change, and with nil when the session ends.
    /// It is called on a thread of the library and must return soon.
    @discardableResult public func onChange(_ listener: @escaping @Sendable (User?) -> Void) async -> Listening {
        Listening(session: session, number: await session.listen(listener))
    }

    /// Reads the session that is kept and renews it. Call it once when the app starts.
    ///
    /// Without a network the user is given as they were kept, without groups and attributes. Throws when the Keychain
    /// cannot be read, for example while the device is locked; then it is not known whether anybody is signed in.
    ///
    /// The app may share its Keychain with a second copy or an extension. When that one signs the user out or signs
    /// somebody in, the session ends here too, and `user` becomes nil. This client never becomes the other user: it needs
    /// a sign-in, or a new start of the app.
    @discardableResult public func ready() async throws -> User? { try await session.ready() }

    /// Signs a user in through the pages of the installation: the authorization code flow with PKCE.
    ///
    /// Throws an `OdinError` with the reason `signInCancelled` when the user closes the browser. Once the browser came
    /// back, the sign-in goes on to its end also when the calling task is cancelled.
    @discardableResult public func signIn() async throws -> User { try await signIn(through: nil) }

    /// Signs a user in through one outside provider, such as Apple: the browser goes to it at once, also when somebody
    /// is signed in there already. `DirectSignIn.Ways.providers` names those that the installation has switched on.
    ///
    /// Throws as `signIn()`. The error has the code `provider_not_enabled` when the installation does not have this
    /// provider, and `provider_unavailable` when the provider does not answer. An installation before 0.5.3 does not
    /// know the wish and shows its own page with every way.
    @discardableResult public func signIn(provider: DirectSignIn.Provider) async throws -> User {
        try await signIn(through: provider.id)
    }

    private func signIn(through provider: String?) async throws -> User {
        guard let redirect else { throw OdinError(reason: .invalidUse, message: "Signing in through the pages needs redirectURL") }
        let signOuts = try await session.beginSignIn()
        do {
            let user = try await signIn(redirect, provider, signOuts)
            await session.endSignIn()
            return user
        } catch {
            await session.endSignIn()
            throw error
        }
    }

    private func signIn(_ redirect: Redirect, _ provider: String?, _ signOuts: Int) async throws -> User {
        // They live in this call alone, so each is used once.
        let state = try randomBytes(32).base64url, nonce = try randomBytes(32).base64url, verifier = try randomBytes(32).base64url
        let question = encoded([
            URLQueryItem(name: "client_id", value: session.clientId),
            URLQueryItem(name: "redirect_uri", value: redirect.url.absoluteString),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scope),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "nonce", value: nonce),
            URLQueryItem(name: "code_challenge", value: Data(SHA256.hash(data: Data(verifier.utf8))).base64url),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
        ] + (provider.map { [URLQueryItem(name: "provider", value: $0), URLQueryItem(name: "prompt", value: "login")] } ?? []))
        guard let address = URL(string: session.issuer + "/authorize?" + question) else {
            throw OdinError(reason: .invalidUse, message: "Not an address for the sign-in")
        }
        let answer = try await web.open(address, callback: redirect.url)
        let code = try redirect.code(in: answer, state: state)
        let (session, timing) = (session, timing)
        return try await Task {
            let tokens = try await session.grant(.init(
                clientId: session.clientId, code: code, codeVerifier: verifier, grantType: .authorizationCode,
                redirectUri: redirect.url.absoluteString))
            return try await session.adopt(tokens, after: signOuts) { subject in
                try tokens.identify(subject, issuer: session.issuer, clientId: session.clientId, nonce: nonce, now: timing.date)
            }
        }.value
    }

    /// Begins a sign-in with the app's own screens, through Heimdall's direct API.
    public func signInDirectly() async throws -> DirectSignIn {
        try await DirectSignIn(session: session, sheet: sheet, host: host)
    }

    /// Signs the user out: the device forgets the session at once, and then the installation is told to end it.
    ///
    /// Gives true when the installation confirmed it. Without a network the device has forgotten the session all the
    /// same, and the installation lets it end by itself. Throws when the Keychain did not remove what it holds; the
    /// library then does not use it and tries again.
    @discardableResult public func signOut() async throws -> Bool { try await session.signOut() }

    /// Deletes the account of the signed-in user at the installation, for good, and then forgets the session on this device
    /// as `signOut()` does. The client must be one that the owner of the installation marked as its own app.
    ///
    /// The installation asks for a sign-in that is not older than ten minutes. Otherwise it deletes nothing and the error
    /// has the reason `signInAgain`: sign the user in again, see that it is the same user, and call this once more. The
    /// owner of the installation cannot be deleted; that error has the code `forbidden`.
    ///
    /// It is asked for once. When the answer is lost or says too little, the library asks with the refresh token whether
    /// the session has ended. If so, the device forgets it and the error has the code `invalid_grant`: the account is
    /// deleted, or something else ended the session. After any other error the user is still signed in and the account
    /// may still be there; to call this again is safe.
    ///
    /// Gives false when the account is deleted and the Keychain did not remove what it holds. The library then does not
    /// use it and tries again. Once begun, it goes on to its end also when the calling task is cancelled.
    @discardableResult public func deleteAccount() async throws -> Bool { try await session.deleteAccount() }

    /// A listener that was added with `onChange`.
    public struct Listening: Sendable, Hidden {
        let session: Session
        let number: Int

        /// Ends the calls.
        public func stop() async { await session.unlisten(number) }
    }
}
