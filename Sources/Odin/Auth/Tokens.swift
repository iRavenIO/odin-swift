import Foundation

/// Who is signed in, for display. The products check the token themselves.
///
/// A print of it shows the id alone.
public struct User: Sendable, Hashable, Hidden {
    /// The id, `usr_...`.
    public let id: String
    /// The name, as it was at the sign-in. Empty when it is not known.
    public let name: String
    /// The ids of the groups. Empty until the first renewal after a start of the app.
    public let groups: [String]
    /// The attributes that an admin lets into tokens. Empty until the first renewal after a start of the app.
    public let attributes: [String: JSONValue]

    /// The id.
    public var description: String { "User(\(id))" }
}

/// The payload of a token. Its signature is not checked: the token comes straight from the installation over TLS, and
/// the products check it at each call.
struct Claims {
    private let fields: [String: JSONValue]

    init(_ token: Secret) {
        let parts = token.reveal().split(separator: ".", omittingEmptySubsequences: false)
        let data = parts.count == 3 ? Data(base64url: String(parts[1])) : nil
        fields = data.flatMap { try? decoded([String: JSONValue].self, from: $0) } ?? [:]
    }

    subscript(_ name: String) -> JSONValue? { fields[name] }

    func text(_ name: String) -> String { fields[name]?.string ?? "" }

    /// A list of texts, or nil when it is anything else.
    func texts(_ name: String) -> [String]? {
        guard let items = fields[name]?.array else { return nil }
        let texts = items.compactMap(\.string)
        return texts.count == items.count ? texts : nil
    }
}

/// An answer of the token route, or of the end of a direct sign-in.
struct Tokens: Sendable {
    let access: Secret
    let refresh: Secret
    let identity: Secret?
    let life: Duration

    init(_ answer: HeimdallRaw.Tokens) throws {
        guard isPlain(answer.accessToken), isPlain(answer.refreshToken), answer.expiresIn > 0 else {
            throw OdinError(reason: .unexpectedAnswer, message: "The installation answered without usable tokens")
        }
        access = Secret(answer.accessToken)
        refresh = Secret(answer.refreshToken)
        identity = answer.idToken.map { Secret($0) }
        life = .seconds(min(answer.expiresIn, 86_400))
    }

    private static func refused(_ what: String) -> OdinError {
        OdinError(reason: .tokenRefused, message: "A token was refused: \(what)")
    }

    /// Whose access token this is. It must be for the platform and for this application: `odin` alone says nothing,
    /// because it is in the token of every application.
    func subject(for clientId: String) throws -> String {
        let claims = Claims(access)
        guard let audience = claims.texts("aud"), audience.contains("odin"), audience.contains(clientId) else { throw Self.refused("audience") }
        let subject = claims.text("sub")
        guard isPlain(subject, atMost: 128) else { throw Self.refused("subject") }
        return subject
    }

    /// OpenID Connect Core 3.1.3.7. Gives the name.
    func identify(_ subject: String, issuer: String, clientId: String, nonce: String, now: Date) throws -> String {
        guard let identity else { throw Self.refused("no identity token") }
        let claims = Claims(identity)
        guard claims.text("iss") == issuer else { throw Self.refused("issuer") }
        guard claims["aud"] == .string(clientId) || claims["aud"] == .array([.string(clientId)]),
              claims["azp"] == nil || claims["azp"] == .string(clientId) else { throw Self.refused("audience") }
        guard let expiry = claims["exp"]?.number, expiry + 60 > now.timeIntervalSince1970 else { throw Self.refused("expiry") }
        guard equalInConstantTime(claims.text("nonce"), nonce) else { throw Self.refused("nonce") }
        guard claims.text("sub") == subject else { throw Self.refused("subject") }
        return claims.text("name")
    }

    /// The user as this access token says.
    func user(_ subject: String, name: String) -> User {
        let claims = Claims(access)
        return User(id: subject, name: name, groups: claims.texts("groups") ?? [], attributes: claims["attrs"]?.object ?? [:])
    }
}

/// What is kept between two starts of the app.
struct Kept: Codable {
    let refresh: String
    let id: String
    let name: String
    /// Made at the sign-in and kept by every renewal, so that two sessions of one user can be told apart.
    let mark: String?

    init(refresh: Secret, user: User, mark: String? = nil) {
        self.refresh = refresh.reveal()
        id = user.id
        name = user.name
        self.mark = mark
    }

    var owner: Owner { Owner(id: id, mark: mark) }

    init?(_ secret: Secret) {
        guard let kept = try? decoded(Kept.self, from:Data(secret.reveal().utf8)),
              isPlain(kept.refresh), isPlain(kept.id, atMost: 128) else { return nil }
        self = kept
    }

    func secret() throws -> Secret { Secret(String(decoding: try JSONEncoder().encode(self), as: UTF8.self)) }
}

extension Kept: Hidden {}

/// Whose session it is, and which of theirs.
struct Owner: Equatable {
    let id: String
    let mark: String?
}
