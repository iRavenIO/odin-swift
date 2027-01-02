import Foundation

/// One sign-in with the app's own screens, through Heimdall's direct API. An admin must allow it for the client.
///
/// Call a way of signing in, look at `step`, go on until it is `.ready`, and then call `finish()`. It lives ten minutes
/// at the installation. A sign-in through an outside provider is not possible this way: use `Auth.signIn(provider:)`.
public actor DirectSignIn: Hidden {
    private static let life = Duration.seconds(600)

    /// What comes next.
    public enum Step: Sendable, Hashable {
        /// A password, a code by mail or a passkey.
        case firstFactor
        /// The time-based code of the user.
        case secondFactor
        /// Somebody else set the password that passed. The user must choose an own one: call `newPassword(_:)`.
        case newPassword
        /// The user must open the link in the mail to them. Then call `refresh()`.
        case verifyEmail
        /// Nothing is left: call `finish()`.
        case ready
        /// Something this version of the library does not know.
        case other(String)
    }

    /// The ways of signing in that the installation has switched on.
    public struct Ways: Sendable, Hashable {
        /// Email address and password.
        public let password: Bool
        /// A code by mail.
        public let emailCode: Bool
        /// A passkey.
        public let passkey: Bool
        /// The outside providers, such as Apple. Their sign-in is not a step here: it begins with `odin.auth.signIn(provider:)`,
        /// in the browser of the system.
        public let providers: [Provider]
    }

    /// An outside provider that people can sign in with.
    public struct Provider: Sendable, Hashable, Identifiable {
        public let id: String
        /// The name that the installation gave it.
        public let name: String
        /// Such as `apple`, `google`, `microsoft`, `github` or `oidc`.
        public let kind: String
    }

    private enum Finish { case notYet, running, done }

    /// What comes next.
    public private(set) var step: Step
    /// The ways of the first factor.
    public nonisolated let ways: Ways

    private let session: Session
    private let sheet: any PasskeySheet
    private let host: String
    private let transaction: String
    private let secret: Secret
    private let signOuts: Int
    private let end: Duration
    private var finishing = Finish.notYet

    init(session: Session, sheet: any PasskeySheet, host: String) async throws {
        self.session = session
        self.sheet = sheet
        self.host = host
        signOuts = await session.signOuts
        end = session.timing.now + Self.life
        let begun = try await HeimdallRaw.startSignIn(over: session.http(), body: .init(clientId: session.clientId))
        guard let secret = begun.transactionSecret else {
            throw OdinError(reason: .unexpectedAnswer, message: "The installation answered without the secret of the sign-in")
        }
        self.secret = Secret(secret)
        transaction = begun.transaction
        step = Self.step(begun)
        ways = Ways(password: begun.ways.password, emailCode: begun.ways.emailCode, passkey: begun.ways.passkey,
                    providers: begun.ways.providers.map { Provider(id: $0.id, name: $0.name, kind: $0.kind) })
    }

    private static func step(_ transaction: HeimdallRaw.Transaction) -> Step {
        switch transaction.state {
        case .firstFactor: .firstFactor
        case .secondFactor: .secondFactor
        case .newPassword: .newPassword
        case .verifyEmail: .verifyEmail
        case .ready: .ready
        default: .other(transaction.state.rawValue)
        }
    }

    private func moved(_ transaction: HeimdallRaw.Transaction) -> Step {
        step = Self.step(transaction)
        return step
    }

    /// No error repeats the secret of the sign-in, or what the user gave.
    private func http(hiding given: String...) -> any RawHTTP { session.http(hiding: [secret] + given.map { Secret($0) }) }

    /// Signs in with an address and a password.
    @discardableResult public func password(_ password: String, email: String) async throws -> Step {
        moved(try await HeimdallRaw.signInWithPassword(over: http(hiding: password), body: .init(
            email: email, password: password, transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Has a code sent to an address. It never says whether the address is known.
    public func sendCode(to email: String) async throws {
        try await HeimdallRaw.sendEmailCode(over: http(), body: .init(
            email: email, transaction: transaction, transactionSecret: secret.reveal()))
    }

    /// Signs in with the code of the mail.
    @discardableResult public func code(_ code: String) async throws -> Step {
        moved(try await HeimdallRaw.verifyEmailCode(over: http(hiding: code), body: .init(
            code: code, transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Signs in with a passkey, in the system's sheet.
    @discardableResult public func passkey() async throws -> Step {
        let options = try await HeimdallRaw.passkeyRequestOptions(over: http(), body: .init(
            transaction: transaction, transactionSecret: secret.reveal()))["publicKey"]?.object
        guard let challenge = options?["challenge"]?.string.flatMap({ Data(base64url: $0) }), challenge.count >= 16 else {
            throw OdinError(reason: .unexpectedAnswer, message: "The installation gave no challenge for a passkey")
        }
        // A passkey belongs to the host of the installation. Another name would ask for that of somebody else.
        guard options?["rpId"]?.string == host else {
            throw OdinError(reason: .signInRefused, message: "The passkey was asked for another host than the installation")
        }
        let proof = try await sheet.sign(challenge, for: host)
        return moved(try await HeimdallRaw.verifyPasskey(over: http(hiding: proof.signature.base64url), body: .init(
            credential: proof.json, transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Passes the second factor with the user's time-based code or a recovery code.
    @discardableResult public func secondFactor(_ code: String) async throws -> Step {
        moved(try await HeimdallRaw.passSecondFactor(over: http(hiding: code), body: .init(
            code: code, transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Chooses the user's own password in place of one that somebody else set, and goes on with the sign-in.
    ///
    /// A password that is refused is an error with the status 400. The `reason` in its `details` is `password_rules`, with
    /// the lengths `min` and `max`, or `same_password` for the one that was given. The step stays, so call it again with
    /// another one. With `transaction_expired` a new sign-in is needed.
    @discardableResult public func newPassword(_ password: String) async throws -> Step {
        moved(try await HeimdallRaw.chooseNewPassword(over: http(hiding: password), body: .init(
            password: password, transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Asks where the sign-in stands, for example after the user opened the link of a mail.
    @discardableResult public func refresh() async throws -> Step {
        moved(try await HeimdallRaw.readSignInTransaction(over: http(), body: .init(
            transaction: transaction, transactionSecret: secret.reveal())))
    }

    /// Signs the user in. It goes on to its end when the calling task is cancelled, so that no session stays behind
    /// that nobody knows of.
    ///
    /// When the installation refuses or does not answer, for example because a step is missing or after too many calls,
    /// it may be called again until the ten minutes are over. Once the tokens have come it is over, whatever became of
    /// them. One call at a time.
    public func finish() async throws -> User {
        switch finishing {
        case .running: throw OdinError(reason: .invalidUse, message: "This sign-in is being finished")
        case .done: throw OdinError(reason: .invalidUse, message: "This sign-in is finished")
        case .notYet: break
        }
        guard session.timing.now < end else {
            throw OdinError(code: "transaction_expired", status: 410, message: "The sign-in took too long. Begin a new one.")
        }
        finishing = .running
        let (session, http, signOuts) = (session, http(), signOuts)
        let body = HeimdallRaw.FinishSignInBody(transaction: transaction, transactionSecret: secret.reveal())
        let asked = Task { try await HeimdallRaw.finishSignIn(over: http, body: body) }
        let answer: HeimdallRaw.FinishSignInAnswer
        do {
            answer = try await asked.value
        } catch {
            // With a success the installation has made its session, also when the answer cannot be read.
            finishing = (200...299).contains((error as? OdinError)?.status ?? 0) ? .done : .notYet
            throw error
        }
        finishing = .done
        guard case .tokens(let given) = answer else {
            throw OdinError(reason: .unexpectedAnswer, message: "The installation answered without tokens")
        }
        return try await Task {
            let tokens = try await session.usable(given)
            return try await session.adopt(tokens, after: signOuts) { subject in
                // This way brings no identity token, so the name is asked for. Without an answer it stays empty.
                guard let info = try? await HeimdallRaw.getUserinfo(over: session.http(with: tokens.access)) else { return "" }
                guard info.sub == subject else { throw OdinError(reason: .tokenRefused, message: "A token was refused: subject") }
                return info.name ?? ""
            }
        }.value
    }
}
