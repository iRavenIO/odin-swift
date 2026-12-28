// Made by Scripts/gen.swift from api/heimdall.yaml. Do not edit.
import Foundation

public enum HeimdallRaw {
    public struct AddClientBody: Odin.RawModel {
        public var allowedOrigins: [Swift.String]?
        public var directSignin: Swift.Bool?
        public var kind: Kind
        public var logoutUris: [Swift.String]?
        public var name: Swift.String
        /// The installation's own app: its own screens give all its scopes without a page of consent. Only the owner sets it, on a public client with direct_signin; every change of such a client is then the owner's.
        public var ownApp: Swift.Bool?
        public var redirectUris: [Swift.String]
        /// What the application may ask for: openid, email, profile, offline_access, huginn.call, muninn.user, forseti.effective, brokkr.index, and the scopes that the deployment declares for applications. Holds openid.
        public var scopes: [Swift.String]?
        public init(allowedOrigins v_allowedOrigins: [Swift.String]? = nil, directSignin v_directSignin: Swift.Bool? = nil, kind v_kind: Kind, logoutUris v_logoutUris: [Swift.String]? = nil, name v_name: Swift.String, ownApp v_ownApp: Swift.Bool? = nil, redirectUris v_redirectUris: [Swift.String], scopes v_scopes: [Swift.String]? = nil) {
            self.allowedOrigins = v_allowedOrigins
            self.directSignin = v_directSignin
            self.kind = v_kind
            self.logoutUris = v_logoutUris
            self.name = v_name
            self.ownApp = v_ownApp
            self.redirectUris = v_redirectUris
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedOrigins = "allowed_origins"
            case directSignin = "direct_signin"
            case kind = "kind"
            case logoutUris = "logout_uris"
            case name = "name"
            case ownApp = "own_app"
            case redirectUris = "redirect_uris"
            case scopes = "scopes"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let `public` = Self(rawValue: "public")
            public static let confidential = Self(rawValue: "confidential")
        }
    }

    public struct AddGroupBody: Odin.RawModel {
        public var name: Swift.String
        public init(name v_name: Swift.String) {
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
        }
    }

    public struct AddPasskeyBody: Odin.RawModel {
        public var credential: [Swift.String: Odin.JSONValue]
        public var name: Swift.String
        public init(credential v_credential: [Swift.String: Odin.JSONValue], name v_name: Swift.String) {
            self.credential = v_credential
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credential = "credential"
            case name = "name"
        }
    }

    public struct AddUserBody: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]?
        public var displayName: Swift.String
        public var email: Swift.String
        public var emailVerified: Swift.Bool?
        public var groups: [Swift.String]?
        public var password: Swift.String?
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, displayName v_displayName: Swift.String, email v_email: Swift.String, emailVerified v_emailVerified: Swift.Bool? = nil, groups v_groups: [Swift.String]? = nil, password v_password: Swift.String? = nil) {
            self.attributes = v_attributes
            self.displayName = v_displayName
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.groups = v_groups
            self.password = v_password
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case displayName = "display_name"
            case email = "email"
            case emailVerified = "email_verified"
            case groups = "groups"
            case password = "password"
        }
    }

    public struct ChangeClientBody: Odin.RawModel {
        public var allowedOrigins: [Swift.String]?
        public var directSignin: Swift.Bool?
        public var enabled: Swift.Bool?
        public var kind: Kind?
        public var logoutUris: [Swift.String]?
        public var name: Swift.String?
        /// The installation's own app: its own screens give all its scopes without a page of consent. Only the owner sets it, on a public client with direct_signin; every change of such a client is then the owner's.
        public var ownApp: Swift.Bool?
        public var redirectUris: [Swift.String]?
        /// What the application may ask for: openid, email, profile, offline_access, huginn.call, muninn.user, forseti.effective, brokkr.index, and the scopes that the deployment declares for applications. Holds openid.
        public var scopes: [Swift.String]?
        public var version: Swift.Int
        public init(allowedOrigins v_allowedOrigins: [Swift.String]? = nil, directSignin v_directSignin: Swift.Bool? = nil, enabled v_enabled: Swift.Bool? = nil, kind v_kind: Kind? = nil, logoutUris v_logoutUris: [Swift.String]? = nil, name v_name: Swift.String? = nil, ownApp v_ownApp: Swift.Bool? = nil, redirectUris v_redirectUris: [Swift.String]? = nil, scopes v_scopes: [Swift.String]? = nil, version v_version: Swift.Int) {
            self.allowedOrigins = v_allowedOrigins
            self.directSignin = v_directSignin
            self.enabled = v_enabled
            self.kind = v_kind
            self.logoutUris = v_logoutUris
            self.name = v_name
            self.ownApp = v_ownApp
            self.redirectUris = v_redirectUris
            self.scopes = v_scopes
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedOrigins = "allowed_origins"
            case directSignin = "direct_signin"
            case enabled = "enabled"
            case kind = "kind"
            case logoutUris = "logout_uris"
            case name = "name"
            case ownApp = "own_app"
            case redirectUris = "redirect_uris"
            case scopes = "scopes"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let `public` = Self(rawValue: "public")
            public static let confidential = Self(rawValue: "confidential")
        }
    }

    public struct ChangeEmailBody: Odin.RawModel {
        public var email: Swift.String
        public var password: Swift.String?
        public init(email v_email: Swift.String, password v_password: Swift.String? = nil) {
            self.email = v_email
            self.password = v_password
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case email = "email"
            case password = "password"
        }
    }

    public struct ChangeMeAnswer: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]?
        public var createdAt: Swift.String?
        public var displayName: Swift.String?
        public var email: Swift.String?
        public var emailVerified: Swift.Bool?
        public var groups: [GroupsItem]?
        public var hasPassword: Swift.Bool?
        public var hasTotp: Swift.Bool?
        public var id: Swift.String?
        public var locale: Swift.String?
        public var role: Swift.String?
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, createdAt v_createdAt: Swift.String? = nil, displayName v_displayName: Swift.String? = nil, email v_email: Swift.String? = nil, emailVerified v_emailVerified: Swift.Bool? = nil, groups v_groups: [GroupsItem]? = nil, hasPassword v_hasPassword: Swift.Bool? = nil, hasTotp v_hasTotp: Swift.Bool? = nil, id v_id: Swift.String? = nil, locale v_locale: Swift.String? = nil, role v_role: Swift.String? = nil) {
            self.attributes = v_attributes
            self.createdAt = v_createdAt
            self.displayName = v_displayName
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.groups = v_groups
            self.hasPassword = v_hasPassword
            self.hasTotp = v_hasTotp
            self.id = v_id
            self.locale = v_locale
            self.role = v_role
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case createdAt = "created_at"
            case displayName = "display_name"
            case email = "email"
            case emailVerified = "email_verified"
            case groups = "groups"
            case hasPassword = "has_password"
            case hasTotp = "has_totp"
            case id = "id"
            case locale = "locale"
            case role = "role"
        }
        public struct GroupsItem: Odin.RawModel {
            public var id: Swift.String?
            public var name: Swift.String?
            public init(id v_id: Swift.String? = nil, name v_name: Swift.String? = nil) {
                self.id = v_id
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case name = "name"
            }
        }
    }

    public struct ChangeMeBody: Odin.RawModel {
        public var displayName: Swift.String?
        public var locale: Swift.String?
        public init(displayName v_displayName: Swift.String? = nil, locale v_locale: Swift.String? = nil) {
            self.displayName = v_displayName
            self.locale = v_locale
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case displayName = "display_name"
            case locale = "locale"
        }
    }

    public struct ChangePasswordBody: Odin.RawModel {
        public var current: Swift.String?
        public var new: Swift.String
        public init(current v_current: Swift.String? = nil, new v_new: Swift.String) {
            self.current = v_current
            self.new = v_new
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case current = "current"
            case new = "new"
        }
    }

    public struct ChangeProviderAnswer: Odin.RawModel {
        public var allowedDomains: [Swift.String]?
        public var clientId: Swift.String?
        public var enabled: Swift.Bool?
        public var id: Swift.String?
        public var issuer: Swift.String?
        public var joinVerifiedEmail: Swift.Bool?
        public var kind: Kind?
        public var name: Swift.String?
        public var scopes: Swift.String?
        public var version: Swift.Int?
        public init(allowedDomains v_allowedDomains: [Swift.String]? = nil, clientId v_clientId: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, id v_id: Swift.String? = nil, issuer v_issuer: Swift.String? = nil, joinVerifiedEmail v_joinVerifiedEmail: Swift.Bool? = nil, kind v_kind: Kind? = nil, name v_name: Swift.String? = nil, scopes v_scopes: Swift.String? = nil, version v_version: Swift.Int? = nil) {
            self.allowedDomains = v_allowedDomains
            self.clientId = v_clientId
            self.enabled = v_enabled
            self.id = v_id
            self.issuer = v_issuer
            self.joinVerifiedEmail = v_joinVerifiedEmail
            self.kind = v_kind
            self.name = v_name
            self.scopes = v_scopes
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedDomains = "allowed_domains"
            case clientId = "client_id"
            case enabled = "enabled"
            case id = "id"
            case issuer = "issuer"
            case joinVerifiedEmail = "join_verified_email"
            case kind = "kind"
            case name = "name"
            case scopes = "scopes"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let google = Self(rawValue: "google")
            public static let apple = Self(rawValue: "apple")
            public static let microsoft = Self(rawValue: "microsoft")
            public static let github = Self(rawValue: "github")
            public static let oidc = Self(rawValue: "oidc")
        }
    }

    public struct ChangeProviderBody: Odin.RawModel {
        public var allowedDomains: [Swift.String]?
        public var clientId: Swift.String?
        public var clientSecret: Swift.String?
        public var enabled: Swift.Bool?
        public var issuer: Swift.String?
        public var joinVerifiedEmail: Swift.Bool?
        public var kind: Kind?
        public var name: Swift.String?
        public var scopes: Swift.String?
        public var version: Swift.Int
        public init(allowedDomains v_allowedDomains: [Swift.String]? = nil, clientId v_clientId: Swift.String? = nil, clientSecret v_clientSecret: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, issuer v_issuer: Swift.String? = nil, joinVerifiedEmail v_joinVerifiedEmail: Swift.Bool? = nil, kind v_kind: Kind? = nil, name v_name: Swift.String? = nil, scopes v_scopes: Swift.String? = nil, version v_version: Swift.Int) {
            self.allowedDomains = v_allowedDomains
            self.clientId = v_clientId
            self.clientSecret = v_clientSecret
            self.enabled = v_enabled
            self.issuer = v_issuer
            self.joinVerifiedEmail = v_joinVerifiedEmail
            self.kind = v_kind
            self.name = v_name
            self.scopes = v_scopes
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedDomains = "allowed_domains"
            case clientId = "client_id"
            case clientSecret = "client_secret"
            case enabled = "enabled"
            case issuer = "issuer"
            case joinVerifiedEmail = "join_verified_email"
            case kind = "kind"
            case name = "name"
            case scopes = "scopes"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let google = Self(rawValue: "google")
            public static let apple = Self(rawValue: "apple")
            public static let microsoft = Self(rawValue: "microsoft")
            public static let github = Self(rawValue: "github")
            public static let oidc = Self(rawValue: "oidc")
        }
    }

    public struct ChangeUserBody: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]?
        public var displayName: Swift.String?
        public var groups: [Swift.String]?
        /// Keys of the installation that the person made, to revoke with a suspension. Needs heimdall.keys.write.
        public var revokeKeys: [Swift.String]?
        public var status: Status?
        public var version: Swift.Int
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, displayName v_displayName: Swift.String? = nil, groups v_groups: [Swift.String]? = nil, revokeKeys v_revokeKeys: [Swift.String]? = nil, status v_status: Status? = nil, version v_version: Swift.Int) {
            self.attributes = v_attributes
            self.displayName = v_displayName
            self.groups = v_groups
            self.revokeKeys = v_revokeKeys
            self.status = v_status
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case displayName = "display_name"
            case groups = "groups"
            case revokeKeys = "revoke_keys"
            case status = "status"
            case version = "version"
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let active = Self(rawValue: "active")
            public static let suspended = Self(rawValue: "suspended")
        }
    }

    public struct ChooseNewPasswordBody: Odin.RawModel {
        public var password: Swift.String
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(password v_password: Swift.String, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.password = v_password
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case password = "password"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct Client: Odin.RawModel {
        public var allowedOrigins: [Swift.String]
        public var directSignin: Swift.Bool
        public var enabled: Swift.Bool
        public var firstParty: Swift.Bool
        public var id: Swift.String
        public var kind: Kind
        public var logoutUris: [Swift.String]
        public var name: Swift.String
        public var ownApp: Swift.Bool
        public var redirectUris: [Swift.String]
        public var scopes: [Swift.String]
        public var secret: Swift.String?
        public var tool: Swift.Bool
        public var version: Swift.Int
        public init(allowedOrigins v_allowedOrigins: [Swift.String], directSignin v_directSignin: Swift.Bool, enabled v_enabled: Swift.Bool, firstParty v_firstParty: Swift.Bool, id v_id: Swift.String, kind v_kind: Kind, logoutUris v_logoutUris: [Swift.String], name v_name: Swift.String, ownApp v_ownApp: Swift.Bool, redirectUris v_redirectUris: [Swift.String], scopes v_scopes: [Swift.String], secret v_secret: Swift.String? = nil, tool v_tool: Swift.Bool, version v_version: Swift.Int) {
            self.allowedOrigins = v_allowedOrigins
            self.directSignin = v_directSignin
            self.enabled = v_enabled
            self.firstParty = v_firstParty
            self.id = v_id
            self.kind = v_kind
            self.logoutUris = v_logoutUris
            self.name = v_name
            self.ownApp = v_ownApp
            self.redirectUris = v_redirectUris
            self.scopes = v_scopes
            self.secret = v_secret
            self.tool = v_tool
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedOrigins = "allowed_origins"
            case directSignin = "direct_signin"
            case enabled = "enabled"
            case firstParty = "first_party"
            case id = "id"
            case kind = "kind"
            case logoutUris = "logout_uris"
            case name = "name"
            case ownApp = "own_app"
            case redirectUris = "redirect_uris"
            case scopes = "scopes"
            case secret = "secret"
            case tool = "tool"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let `public` = Self(rawValue: "public")
            public static let confidential = Self(rawValue: "confidential")
        }
    }

    public struct ConfirmTOTPAnswer: Odin.RawModel {
        public var recoveryCodes: [Swift.String]?
        public init(recoveryCodes v_recoveryCodes: [Swift.String]? = nil) {
            self.recoveryCodes = v_recoveryCodes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case recoveryCodes = "recovery_codes"
        }
    }

    public struct ConfirmTOTPBody: Odin.RawModel {
        public var code: Swift.String
        public init(code v_code: Swift.String) {
            self.code = v_code
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
        }
    }

    public enum ConsentSignInAnswer: Odin.RawModel {
        case transaction(HeimdallRaw.Transaction)
        case redirect(HeimdallRaw.Redirect)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (HeimdallRaw.Transaction).init(from: decoder) { self = .transaction(v); return }
            if let v = try? (HeimdallRaw.Redirect).init(from: decoder) { self = .redirect(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .transaction(let v): try v.encode(to: encoder)
            case .redirect(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
    }

    public struct ConsentSignInBody: Odin.RawModel {
        public var allow: Swift.Bool
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(allow v_allow: Swift.Bool, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.allow = v_allow
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allow = "allow"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct CreateFirstOwnerAnswer: Odin.RawModel {
        public var user: Swift.String?
        public init(user v_user: Swift.String? = nil) {
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case user = "user"
        }
    }

    public struct CreateFirstOwnerBody: Odin.RawModel {
        public var displayName: Swift.String
        public var email: Swift.String
        public var password: Swift.String
        public var setupCode: Swift.String
        public init(displayName v_displayName: Swift.String, email v_email: Swift.String, password v_password: Swift.String, setupCode v_setupCode: Swift.String) {
            self.displayName = v_displayName
            self.email = v_email
            self.password = v_password
            self.setupCode = v_setupCode
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case displayName = "display_name"
            case email = "email"
            case password = "password"
            case setupCode = "setup_code"
        }
    }

    public struct CreateInviteAnswer: Odin.RawModel {
        public var createdAt: Swift.String?
        public var createdBy: Swift.String?
        public var email: Swift.String?
        public var expiresAt: Swift.String?
        public var id: Swift.String?
        public var role: Swift.String?
        public var usedAt: Swift.String?
        public init(createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, email v_email: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, id v_id: Swift.String? = nil, role v_role: Swift.String? = nil, usedAt v_usedAt: Swift.String? = nil) {
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.email = v_email
            self.expiresAt = v_expiresAt
            self.id = v_id
            self.role = v_role
            self.usedAt = v_usedAt
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case createdBy = "created_by"
            case email = "email"
            case expiresAt = "expires_at"
            case id = "id"
            case role = "role"
            case usedAt = "used_at"
        }
    }

    public struct CreateInviteBody: Odin.RawModel {
        public var email: Swift.String
        /// The language of the mail.
        public var locale: Swift.String?
        public var role: Role?
        public init(email v_email: Swift.String, locale v_locale: Swift.String? = nil, role v_role: Role? = nil) {
            self.email = v_email
            self.locale = v_locale
            self.role = v_role
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case email = "email"
            case locale = "locale"
            case role = "role"
        }
        public struct Role: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let admin = Self(rawValue: "admin")
            public static let developer = Self(rawValue: "developer")
            public static let reader = Self(rawValue: "reader")
            public static let manager = Self(rawValue: "manager")
        }
    }

    public struct CreateKeyAnswer: Odin.RawModel {
        /// The key client the key belongs to. It is no client that signs people in.
        public var client: Swift.String?
        public var createdAt: Swift.String?
        public var createdBy: Swift.String?
        public var expiresAt: Swift.String?
        public var hint: Swift.String?
        public var id: Swift.String?
        public var lastUsedOn: Swift.String?
        public var name: Swift.String?
        public var ownerUser: Swift.String?
        public var revokedAt: Swift.String?
        public var scopes: [Swift.String]?
        public var secret: Swift.String?
        public init(client v_client: Swift.String? = nil, createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, hint v_hint: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedOn v_lastUsedOn: Swift.String? = nil, name v_name: Swift.String? = nil, ownerUser v_ownerUser: Swift.String? = nil, revokedAt v_revokedAt: Swift.String? = nil, scopes v_scopes: [Swift.String]? = nil, secret v_secret: Swift.String? = nil) {
            self.client = v_client
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.expiresAt = v_expiresAt
            self.hint = v_hint
            self.id = v_id
            self.lastUsedOn = v_lastUsedOn
            self.name = v_name
            self.ownerUser = v_ownerUser
            self.revokedAt = v_revokedAt
            self.scopes = v_scopes
            self.secret = v_secret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case createdAt = "created_at"
            case createdBy = "created_by"
            case expiresAt = "expires_at"
            case hint = "hint"
            case id = "id"
            case lastUsedOn = "last_used_on"
            case name = "name"
            case ownerUser = "owner_user"
            case revokedAt = "revoked_at"
            case scopes = "scopes"
            case secret = "secret"
        }
    }

    public struct CreateKeyBody: Odin.RawModel {
        /// The key client the key belongs to for life: a new one by name, or one that is there by id. A key that joins one reaches everything that belongs to it in every service, so only an owner or an administrator may give an id. A name that is taken is refused.
        public var client: Client?
        public var expiresAt: Swift.String?
        public var name: Swift.String
        public var scopes: [Swift.String]
        public init(client v_client: Client? = nil, expiresAt v_expiresAt: Swift.String? = nil, name v_name: Swift.String, scopes v_scopes: [Swift.String]) {
            self.client = v_client
            self.expiresAt = v_expiresAt
            self.name = v_name
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case expiresAt = "expires_at"
            case name = "name"
            case scopes = "scopes"
        }
        /// The key client the key belongs to for life: a new one by name, or one that is there by id. A key that joins one reaches everything that belongs to it in every service, so only an owner or an administrator may give an id. A name that is taken is refused.
        public struct Client: Odin.RawModel {
            public var id: Swift.String?
            public var name: Swift.String?
            public init(id v_id: Swift.String? = nil, name v_name: Swift.String? = nil) {
                self.id = v_id
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case name = "name"
            }
        }
    }

    public struct CreateOwnKeyAnswer: Odin.RawModel {
        /// The key client the key belongs to. It is no client that signs people in.
        public var client: Swift.String?
        public var createdAt: Swift.String?
        public var createdBy: Swift.String?
        public var expiresAt: Swift.String?
        public var hint: Swift.String?
        public var id: Swift.String?
        public var lastUsedOn: Swift.String?
        public var name: Swift.String?
        public var ownerUser: Swift.String?
        public var revokedAt: Swift.String?
        public var scopes: [Swift.String]?
        public var secret: Swift.String?
        public init(client v_client: Swift.String? = nil, createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, hint v_hint: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedOn v_lastUsedOn: Swift.String? = nil, name v_name: Swift.String? = nil, ownerUser v_ownerUser: Swift.String? = nil, revokedAt v_revokedAt: Swift.String? = nil, scopes v_scopes: [Swift.String]? = nil, secret v_secret: Swift.String? = nil) {
            self.client = v_client
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.expiresAt = v_expiresAt
            self.hint = v_hint
            self.id = v_id
            self.lastUsedOn = v_lastUsedOn
            self.name = v_name
            self.ownerUser = v_ownerUser
            self.revokedAt = v_revokedAt
            self.scopes = v_scopes
            self.secret = v_secret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case createdAt = "created_at"
            case createdBy = "created_by"
            case expiresAt = "expires_at"
            case hint = "hint"
            case id = "id"
            case lastUsedOn = "last_used_on"
            case name = "name"
            case ownerUser = "owner_user"
            case revokedAt = "revoked_at"
            case scopes = "scopes"
            case secret = "secret"
        }
    }

    public struct CreateOwnKeyBody: Odin.RawModel {
        public var expiresAt: Swift.String?
        public var name: Swift.String
        /// of huginn.call, muninn.user, forseti.effective, brokkr.index, brokkr.offer, saga.ingest and vor.send; huginn.call when left out. brokkr.offer offers a version at Brokkr and is refused with 403 to a user who may not publish there; no application may have it. forseti.effective reads the policy that holds for the user, brokkr.index the skills that are shared with them. saga.ingest sends records of calls, vor.send the records of a device, and neither reads content; no application may have these two. Also the scopes that the deployment declares for such keys
        public var scopes: [Swift.String]?
        public init(expiresAt v_expiresAt: Swift.String? = nil, name v_name: Swift.String, scopes v_scopes: [Swift.String]? = nil) {
            self.expiresAt = v_expiresAt
            self.name = v_name
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case expiresAt = "expires_at"
            case name = "name"
            case scopes = "scopes"
        }
    }

    public struct CreateProviderAnswer: Odin.RawModel {
        public var allowedDomains: [Swift.String]?
        public var clientId: Swift.String?
        public var enabled: Swift.Bool?
        public var id: Swift.String?
        public var issuer: Swift.String?
        public var joinVerifiedEmail: Swift.Bool?
        public var kind: Kind?
        public var name: Swift.String?
        public var scopes: Swift.String?
        public var version: Swift.Int?
        public init(allowedDomains v_allowedDomains: [Swift.String]? = nil, clientId v_clientId: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, id v_id: Swift.String? = nil, issuer v_issuer: Swift.String? = nil, joinVerifiedEmail v_joinVerifiedEmail: Swift.Bool? = nil, kind v_kind: Kind? = nil, name v_name: Swift.String? = nil, scopes v_scopes: Swift.String? = nil, version v_version: Swift.Int? = nil) {
            self.allowedDomains = v_allowedDomains
            self.clientId = v_clientId
            self.enabled = v_enabled
            self.id = v_id
            self.issuer = v_issuer
            self.joinVerifiedEmail = v_joinVerifiedEmail
            self.kind = v_kind
            self.name = v_name
            self.scopes = v_scopes
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedDomains = "allowed_domains"
            case clientId = "client_id"
            case enabled = "enabled"
            case id = "id"
            case issuer = "issuer"
            case joinVerifiedEmail = "join_verified_email"
            case kind = "kind"
            case name = "name"
            case scopes = "scopes"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let google = Self(rawValue: "google")
            public static let apple = Self(rawValue: "apple")
            public static let microsoft = Self(rawValue: "microsoft")
            public static let github = Self(rawValue: "github")
            public static let oidc = Self(rawValue: "oidc")
        }
    }

    public struct CreateProviderBody: Odin.RawModel {
        public var allowedDomains: [Swift.String]?
        public var clientId: Swift.String
        public var clientSecret: Swift.String
        public var enabled: Swift.Bool?
        public var issuer: Swift.String?
        public var joinVerifiedEmail: Swift.Bool?
        public var kind: Kind
        public var name: Swift.String
        public var scopes: Swift.String?
        public init(allowedDomains v_allowedDomains: [Swift.String]? = nil, clientId v_clientId: Swift.String, clientSecret v_clientSecret: Swift.String, enabled v_enabled: Swift.Bool? = nil, issuer v_issuer: Swift.String? = nil, joinVerifiedEmail v_joinVerifiedEmail: Swift.Bool? = nil, kind v_kind: Kind, name v_name: Swift.String, scopes v_scopes: Swift.String? = nil) {
            self.allowedDomains = v_allowedDomains
            self.clientId = v_clientId
            self.clientSecret = v_clientSecret
            self.enabled = v_enabled
            self.issuer = v_issuer
            self.joinVerifiedEmail = v_joinVerifiedEmail
            self.kind = v_kind
            self.name = v_name
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowedDomains = "allowed_domains"
            case clientId = "client_id"
            case clientSecret = "client_secret"
            case enabled = "enabled"
            case issuer = "issuer"
            case joinVerifiedEmail = "join_verified_email"
            case kind = "kind"
            case name = "name"
            case scopes = "scopes"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let google = Self(rawValue: "google")
            public static let apple = Self(rawValue: "apple")
            public static let microsoft = Self(rawValue: "microsoft")
            public static let github = Self(rawValue: "github")
            public static let oidc = Self(rawValue: "oidc")
        }
    }

    public struct DeleteMeBody: Odin.RawModel {
        public var password: Swift.String?
        public init(password v_password: Swift.String? = nil) {
            self.password = v_password
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case password = "password"
        }
    }

    public struct Error: Odin.RawModel {
        public var error: Error
        public init(error v_error: Error) {
            self.error = v_error
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case error = "error"
        }
        public struct Error: Odin.RawModel {
            public var code: Swift.String
            public var details: [Swift.String: Odin.JSONValue]?
            public var message: Swift.String
            public var requestId: Swift.String?
            public init(code v_code: Swift.String, details v_details: [Swift.String: Odin.JSONValue]? = nil, message v_message: Swift.String, requestId v_requestId: Swift.String? = nil) {
                self.code = v_code
                self.details = v_details
                self.message = v_message
                self.requestId = v_requestId
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case code = "code"
                case details = "details"
                case message = "message"
                case requestId = "request_id"
            }
        }
    }

    public struct ExportMeAnswer: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]?
        public var groups: [GroupsItem]?
        public var identities: [IdentitiesItem]?
        public var passkeys: [Swift.String]?
        public var user: [Swift.String: Odin.JSONValue]?
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, groups v_groups: [GroupsItem]? = nil, identities v_identities: [IdentitiesItem]? = nil, passkeys v_passkeys: [Swift.String]? = nil, user v_user: [Swift.String: Odin.JSONValue]? = nil) {
            self.attributes = v_attributes
            self.groups = v_groups
            self.identities = v_identities
            self.passkeys = v_passkeys
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case groups = "groups"
            case identities = "identities"
            case passkeys = "passkeys"
            case user = "user"
        }
        public struct GroupsItem: Odin.RawModel {
            public var id: Swift.String?
            public var name: Swift.String?
            public init(id v_id: Swift.String? = nil, name v_name: Swift.String? = nil) {
                self.id = v_id
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case name = "name"
            }
        }
        public struct IdentitiesItem: Odin.RawModel {
            public var createdAt: Swift.String?
            public var provider: Swift.String?
            public init(createdAt v_createdAt: Swift.String? = nil, provider v_provider: Swift.String? = nil) {
                self.createdAt = v_createdAt
                self.provider = v_provider
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case createdAt = "created_at"
                case provider = "provider"
            }
        }
    }

    public enum FinishSignInAnswer: Odin.RawModel {
        case tokens(HeimdallRaw.Tokens)
        case redirect(HeimdallRaw.Redirect)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (HeimdallRaw.Tokens).init(from: decoder) { self = .tokens(v); return }
            if let v = try? (HeimdallRaw.Redirect).init(from: decoder) { self = .redirect(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .tokens(let v): try v.encode(to: encoder)
            case .redirect(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
    }

    public struct FinishSignInBody: Odin.RawModel {
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct ForgotPasswordBody: Odin.RawModel {
        public var clientId: Swift.String
        public var email: Swift.String
        /// The language of the mail for a person who has chosen none.
        public var locale: Swift.String?
        public init(clientId v_clientId: Swift.String, email v_email: Swift.String, locale v_locale: Swift.String? = nil) {
            self.clientId = v_clientId
            self.email = v_email
            self.locale = v_locale
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case clientId = "client_id"
            case email = "email"
            case locale = "locale"
        }
    }

    public struct GetAppleAppsAnswer: Odin.RawModel {
        public var webcredentials: Webcredentials
        public init(webcredentials v_webcredentials: Webcredentials) {
            self.webcredentials = v_webcredentials
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case webcredentials = "webcredentials"
        }
        public struct Webcredentials: Odin.RawModel {
            public var apps: [Swift.String]
            public init(apps v_apps: [Swift.String]) {
                self.apps = v_apps
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case apps = "apps"
            }
        }
    }

    public struct GetKeyAnswer: Odin.RawModel {
        /// The key client the key belongs to. It is no client that signs people in.
        public var client: Swift.String?
        public var createdAt: Swift.String?
        public var createdBy: Swift.String?
        public var expiresAt: Swift.String?
        public var hint: Swift.String?
        public var id: Swift.String?
        public var lastUsedOn: Swift.String?
        public var name: Swift.String?
        public var ownerUser: Swift.String?
        public var revokedAt: Swift.String?
        public var scopes: [Swift.String]?
        public init(client v_client: Swift.String? = nil, createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, hint v_hint: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedOn v_lastUsedOn: Swift.String? = nil, name v_name: Swift.String? = nil, ownerUser v_ownerUser: Swift.String? = nil, revokedAt v_revokedAt: Swift.String? = nil, scopes v_scopes: [Swift.String]? = nil) {
            self.client = v_client
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.expiresAt = v_expiresAt
            self.hint = v_hint
            self.id = v_id
            self.lastUsedOn = v_lastUsedOn
            self.name = v_name
            self.ownerUser = v_ownerUser
            self.revokedAt = v_revokedAt
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case createdAt = "created_at"
            case createdBy = "created_by"
            case expiresAt = "expires_at"
            case hint = "hint"
            case id = "id"
            case lastUsedOn = "last_used_on"
            case name = "name"
            case ownerUser = "owner_user"
            case revokedAt = "revoked_at"
            case scopes = "scopes"
        }
    }

    public struct GetMemberCardAnswer: Odin.RawModel {
        public var displayName: Swift.String
        public var email: Swift.String
        public var id: Swift.String
        public init(displayName v_displayName: Swift.String, email v_email: Swift.String, id v_id: Swift.String) {
            self.displayName = v_displayName
            self.email = v_email
            self.id = v_id
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case displayName = "display_name"
            case email = "email"
            case id = "id"
        }
    }

    public struct GetUserinfoAnswer: Odin.RawModel {
        public var email: Swift.String?
        public var emailVerified: Swift.Bool?
        public var name: Swift.String?
        public var role: Swift.String?
        public var sub: Swift.String
        public init(email v_email: Swift.String? = nil, emailVerified v_emailVerified: Swift.Bool? = nil, name v_name: Swift.String? = nil, role v_role: Swift.String? = nil, sub v_sub: Swift.String) {
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.name = v_name
            self.role = v_role
            self.sub = v_sub
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case email = "email"
            case emailVerified = "email_verified"
            case name = "name"
            case role = "role"
            case sub = "sub"
        }
    }

    public struct Group: Odin.RawModel {
        public var createdAt: Swift.String
        public var id: Swift.String
        public var members: Swift.Int
        public var name: Swift.String
        public init(createdAt v_createdAt: Swift.String, id v_id: Swift.String, members v_members: Swift.Int, name v_name: Swift.String) {
            self.createdAt = v_createdAt
            self.id = v_id
            self.members = v_members
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case id = "id"
            case members = "members"
            case name = "name"
        }
    }

    public struct Jwk: Odin.RawModel {
        public var alg: Swift.String
        public var crv: Swift.String
        public var kid: Swift.String
        public var kty: Swift.String
        public var use: Swift.String
        public var x: Swift.String
        public var y: Swift.String
        public init(alg v_alg: Swift.String, crv v_crv: Swift.String, kid v_kid: Swift.String, kty v_kty: Swift.String, use v_use: Swift.String, x v_x: Swift.String, y v_y: Swift.String) {
            self.alg = v_alg
            self.crv = v_crv
            self.kid = v_kid
            self.kty = v_kty
            self.use = v_use
            self.x = v_x
            self.y = v_y
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case alg = "alg"
            case crv = "crv"
            case kid = "kid"
            case kty = "kty"
            case use = "use"
            case x = "x"
            case y = "y"
        }
    }

    public struct JwkSet: Odin.RawModel {
        public var keys: [HeimdallRaw.Jwk]
        public init(keys v_keys: [HeimdallRaw.Jwk]) {
            self.keys = v_keys
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keys = "keys"
        }
    }

    public struct Key: Odin.RawModel {
        /// The key client the key belongs to. It is no client that signs people in.
        public var client: Swift.String?
        public var createdAt: Swift.String
        public var createdBy: Swift.String
        public var expiresAt: Swift.String?
        public var hint: Swift.String
        public var id: Swift.String
        public var lastUsedOn: Swift.String?
        public var name: Swift.String
        public var ownerUser: Swift.String?
        public var revokedAt: Swift.String?
        public var scopes: [Swift.String]
        public init(client v_client: Swift.String?, createdAt v_createdAt: Swift.String, createdBy v_createdBy: Swift.String, expiresAt v_expiresAt: Swift.String?, hint v_hint: Swift.String, id v_id: Swift.String, lastUsedOn v_lastUsedOn: Swift.String?, name v_name: Swift.String, ownerUser v_ownerUser: Swift.String?, revokedAt v_revokedAt: Swift.String?, scopes v_scopes: [Swift.String]) {
            self.client = v_client
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.expiresAt = v_expiresAt
            self.hint = v_hint
            self.id = v_id
            self.lastUsedOn = v_lastUsedOn
            self.name = v_name
            self.ownerUser = v_ownerUser
            self.revokedAt = v_revokedAt
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case createdAt = "created_at"
            case createdBy = "created_by"
            case expiresAt = "expires_at"
            case hint = "hint"
            case id = "id"
            case lastUsedOn = "last_used_on"
            case name = "name"
            case ownerUser = "owner_user"
            case revokedAt = "revoked_at"
            case scopes = "scopes"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(client, forKey: .client)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(createdBy, forKey: .createdBy)
            try c.encode(expiresAt, forKey: .expiresAt)
            try c.encode(hint, forKey: .hint)
            try c.encode(id, forKey: .id)
            try c.encode(lastUsedOn, forKey: .lastUsedOn)
            try c.encode(name, forKey: .name)
            try c.encode(ownerUser, forKey: .ownerUser)
            try c.encode(revokedAt, forKey: .revokedAt)
            try c.encode(scopes, forKey: .scopes)
        }
    }

    public struct KeyClient: Odin.RawModel {
        public var createdAt: Swift.String
        public var createdBy: Swift.String
        public var id: Swift.String
        public var liveKeys: Swift.Int
        public var name: Swift.String
        public init(createdAt v_createdAt: Swift.String, createdBy v_createdBy: Swift.String, id v_id: Swift.String, liveKeys v_liveKeys: Swift.Int, name v_name: Swift.String) {
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.id = v_id
            self.liveKeys = v_liveKeys
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case createdBy = "created_by"
            case id = "id"
            case liveKeys = "live_keys"
            case name = "name"
        }
    }

    public struct KeyScope: Odin.RawModel {
        public var roles: [Swift.String]
        public var scope: Swift.String
        /// file: declared by the deployment
        public var source: Source
        public var strong: Swift.Bool
        public init(roles v_roles: [Swift.String], scope v_scope: Swift.String, source v_source: Source, strong v_strong: Swift.Bool) {
            self.roles = v_roles
            self.scope = v_scope
            self.source = v_source
            self.strong = v_strong
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case roles = "roles"
            case scope = "scope"
            case source = "source"
            case strong = "strong"
        }
        /// file: declared by the deployment
        public struct Source: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let code = Self(rawValue: "code")
            public static let file = Self(rawValue: "file")
        }
    }

    public struct LinkIdentityAnswer: Odin.RawModel {
        public var url: Swift.String?
        public init(url v_url: Swift.String? = nil) {
            self.url = v_url
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case url = "url"
        }
    }

    public struct LinkIdentityBody: Odin.RawModel {
        public var provider: Swift.String
        public init(provider v_provider: Swift.String) {
            self.provider = v_provider
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case provider = "provider"
        }
    }

    public struct ListClientsAnswer: Odin.RawModel {
        public var clients: [HeimdallRaw.Client]
        public init(clients v_clients: [HeimdallRaw.Client]) {
            self.clients = v_clients
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case clients = "clients"
        }
    }

    public struct ListGroupsAnswer: Odin.RawModel {
        public var groups: [HeimdallRaw.Group]
        public init(groups v_groups: [HeimdallRaw.Group]) {
            self.groups = v_groups
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case groups = "groups"
        }
    }

    public struct ListIdentitiesAnswer: Odin.RawModel {
        /// The providers that are switched on and not linked yet.
        public var available: [AvailableItem]?
        public var identities: [IdentitiesItem]?
        public init(available v_available: [AvailableItem]? = nil, identities v_identities: [IdentitiesItem]? = nil) {
            self.available = v_available
            self.identities = v_identities
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case available = "available"
            case identities = "identities"
        }
        public struct AvailableItem: Odin.RawModel {
            public var id: Swift.String?
            public var kind: Swift.String?
            public var name: Swift.String?
            public init(id v_id: Swift.String? = nil, kind v_kind: Swift.String? = nil, name v_name: Swift.String? = nil) {
                self.id = v_id
                self.kind = v_kind
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case kind = "kind"
                case name = "name"
            }
        }
        public struct IdentitiesItem: Odin.RawModel {
            public var createdAt: Swift.String?
            public var id: Swift.String?
            public var lastUsedAt: Swift.String?
            public var provider: Provider?
            public init(createdAt v_createdAt: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedAt v_lastUsedAt: Swift.String? = nil, provider v_provider: Provider? = nil) {
                self.createdAt = v_createdAt
                self.id = v_id
                self.lastUsedAt = v_lastUsedAt
                self.provider = v_provider
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case createdAt = "created_at"
                case id = "id"
                case lastUsedAt = "last_used_at"
                case provider = "provider"
            }
            public struct Provider: Odin.RawModel {
                public var id: Swift.String?
                public var kind: Swift.String?
                public var name: Swift.String?
                public init(id v_id: Swift.String? = nil, kind v_kind: Swift.String? = nil, name v_name: Swift.String? = nil) {
                    self.id = v_id
                    self.kind = v_kind
                    self.name = v_name
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case id = "id"
                    case kind = "kind"
                    case name = "name"
                }
            }
        }
    }

    public struct ListInvitesAnswer: Odin.RawModel {
        public var invites: [InvitesItem]?
        public var nextCursor: Swift.String?
        public init(invites v_invites: [InvitesItem]? = nil, nextCursor v_nextCursor: Swift.String? = nil) {
            self.invites = v_invites
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case invites = "invites"
            case nextCursor = "next_cursor"
        }
        public struct InvitesItem: Odin.RawModel {
            public var createdAt: Swift.String?
            public var createdBy: Swift.String?
            public var email: Swift.String?
            public var expiresAt: Swift.String?
            public var id: Swift.String?
            public var role: Swift.String?
            public var usedAt: Swift.String?
            public init(createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, email v_email: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, id v_id: Swift.String? = nil, role v_role: Swift.String? = nil, usedAt v_usedAt: Swift.String? = nil) {
                self.createdAt = v_createdAt
                self.createdBy = v_createdBy
                self.email = v_email
                self.expiresAt = v_expiresAt
                self.id = v_id
                self.role = v_role
                self.usedAt = v_usedAt
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case createdAt = "created_at"
                case createdBy = "created_by"
                case email = "email"
                case expiresAt = "expires_at"
                case id = "id"
                case role = "role"
                case usedAt = "used_at"
            }
        }
    }

    public struct ListKeyClientsAnswer: Odin.RawModel {
        public var keyClients: [HeimdallRaw.KeyClient]
        public init(keyClients v_keyClients: [HeimdallRaw.KeyClient]) {
            self.keyClients = v_keyClients
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keyClients = "key_clients"
        }
    }

    public struct ListKeyScopesAnswer: Odin.RawModel {
        public var scopes: [HeimdallRaw.KeyScope]
        public init(scopes v_scopes: [HeimdallRaw.KeyScope]) {
            self.scopes = v_scopes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case scopes = "scopes"
        }
    }

    public struct ListKeysAnswer: Odin.RawModel {
        public var keys: [KeysItem]?
        public var nextCursor: Swift.String?
        public init(keys v_keys: [KeysItem]? = nil, nextCursor v_nextCursor: Swift.String? = nil) {
            self.keys = v_keys
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keys = "keys"
            case nextCursor = "next_cursor"
        }
        public struct KeysItem: Odin.RawModel {
            /// The key client the key belongs to. It is no client that signs people in.
            public var client: Swift.String?
            public var createdAt: Swift.String?
            public var createdBy: Swift.String?
            public var expiresAt: Swift.String?
            public var hint: Swift.String?
            public var id: Swift.String?
            public var lastUsedOn: Swift.String?
            public var name: Swift.String?
            public var ownerUser: Swift.String?
            public var revokedAt: Swift.String?
            public var scopes: [Swift.String]?
            public init(client v_client: Swift.String? = nil, createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, hint v_hint: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedOn v_lastUsedOn: Swift.String? = nil, name v_name: Swift.String? = nil, ownerUser v_ownerUser: Swift.String? = nil, revokedAt v_revokedAt: Swift.String? = nil, scopes v_scopes: [Swift.String]? = nil) {
                self.client = v_client
                self.createdAt = v_createdAt
                self.createdBy = v_createdBy
                self.expiresAt = v_expiresAt
                self.hint = v_hint
                self.id = v_id
                self.lastUsedOn = v_lastUsedOn
                self.name = v_name
                self.ownerUser = v_ownerUser
                self.revokedAt = v_revokedAt
                self.scopes = v_scopes
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case client = "client"
                case createdAt = "created_at"
                case createdBy = "created_by"
                case expiresAt = "expires_at"
                case hint = "hint"
                case id = "id"
                case lastUsedOn = "last_used_on"
                case name = "name"
                case ownerUser = "owner_user"
                case revokedAt = "revoked_at"
                case scopes = "scopes"
            }
        }
    }

    public struct ListKeysOwner: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let installation = Self(rawValue: "installation")
        public static let user = Self(rawValue: "user")
    }

    public struct ListMadeKeysAnswer: Odin.RawModel {
        public var keys: [KeysItem]
        public init(keys v_keys: [KeysItem]) {
            self.keys = v_keys
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keys = "keys"
        }
        public struct KeysItem: Odin.RawModel {
            public var actsForUsers: Swift.Bool
            public var key: HeimdallRaw.Key
            public init(actsForUsers v_actsForUsers: Swift.Bool, key v_key: HeimdallRaw.Key) {
                self.actsForUsers = v_actsForUsers
                self.key = v_key
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case actsForUsers = "acts_for_users"
                case key = "key"
            }
        }
    }

    public struct ListMembersAnswer: Odin.RawModel {
        public var members: [MembersItem]?
        public var nextCursor: Swift.String?
        public init(members v_members: [MembersItem]? = nil, nextCursor v_nextCursor: Swift.String? = nil) {
            self.members = v_members
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case members = "members"
            case nextCursor = "next_cursor"
        }
        public struct MembersItem: Odin.RawModel {
            public var addedAt: Swift.String?
            public var addedBy: Swift.String?
            public var role: Swift.String?
            public var user: User?
            public init(addedAt v_addedAt: Swift.String? = nil, addedBy v_addedBy: Swift.String? = nil, role v_role: Swift.String? = nil, user v_user: User? = nil) {
                self.addedAt = v_addedAt
                self.addedBy = v_addedBy
                self.role = v_role
                self.user = v_user
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case addedAt = "added_at"
                case addedBy = "added_by"
                case role = "role"
                case user = "user"
            }
            public struct User: Odin.RawModel {
                public var attributes: [Swift.String: Odin.JSONValue]?
                public var createdAt: Swift.String?
                public var displayName: Swift.String?
                public var email: Swift.String?
                public var emailVerified: Swift.Bool?
                public var groups: [Swift.String]?
                public var id: Swift.String?
                public var lastSigninAt: Swift.String?
                public var locale: Swift.String?
                public var role: Swift.String?
                public var status: Swift.String?
                public var version: Swift.Int?
                public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, createdAt v_createdAt: Swift.String? = nil, displayName v_displayName: Swift.String? = nil, email v_email: Swift.String? = nil, emailVerified v_emailVerified: Swift.Bool? = nil, groups v_groups: [Swift.String]? = nil, id v_id: Swift.String? = nil, lastSigninAt v_lastSigninAt: Swift.String? = nil, locale v_locale: Swift.String? = nil, role v_role: Swift.String? = nil, status v_status: Swift.String? = nil, version v_version: Swift.Int? = nil) {
                    self.attributes = v_attributes
                    self.createdAt = v_createdAt
                    self.displayName = v_displayName
                    self.email = v_email
                    self.emailVerified = v_emailVerified
                    self.groups = v_groups
                    self.id = v_id
                    self.lastSigninAt = v_lastSigninAt
                    self.locale = v_locale
                    self.role = v_role
                    self.status = v_status
                    self.version = v_version
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case attributes = "attributes"
                    case createdAt = "created_at"
                    case displayName = "display_name"
                    case email = "email"
                    case emailVerified = "email_verified"
                    case groups = "groups"
                    case id = "id"
                    case lastSigninAt = "last_signin_at"
                    case locale = "locale"
                    case role = "role"
                    case status = "status"
                    case version = "version"
                }
            }
        }
    }

    public struct ListOwnKeysAnswer: Odin.RawModel {
        public var keys: [KeysItem]?
        public var nextCursor: Swift.String?
        public init(keys v_keys: [KeysItem]? = nil, nextCursor v_nextCursor: Swift.String? = nil) {
            self.keys = v_keys
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keys = "keys"
            case nextCursor = "next_cursor"
        }
        public struct KeysItem: Odin.RawModel {
            /// The key client the key belongs to. It is no client that signs people in.
            public var client: Swift.String?
            public var createdAt: Swift.String?
            public var createdBy: Swift.String?
            public var expiresAt: Swift.String?
            public var hint: Swift.String?
            public var id: Swift.String?
            public var lastUsedOn: Swift.String?
            public var name: Swift.String?
            public var ownerUser: Swift.String?
            public var revokedAt: Swift.String?
            public var scopes: [Swift.String]?
            public var secret: Swift.String?
            public init(client v_client: Swift.String? = nil, createdAt v_createdAt: Swift.String? = nil, createdBy v_createdBy: Swift.String? = nil, expiresAt v_expiresAt: Swift.String? = nil, hint v_hint: Swift.String? = nil, id v_id: Swift.String? = nil, lastUsedOn v_lastUsedOn: Swift.String? = nil, name v_name: Swift.String? = nil, ownerUser v_ownerUser: Swift.String? = nil, revokedAt v_revokedAt: Swift.String? = nil, scopes v_scopes: [Swift.String]? = nil, secret v_secret: Swift.String? = nil) {
                self.client = v_client
                self.createdAt = v_createdAt
                self.createdBy = v_createdBy
                self.expiresAt = v_expiresAt
                self.hint = v_hint
                self.id = v_id
                self.lastUsedOn = v_lastUsedOn
                self.name = v_name
                self.ownerUser = v_ownerUser
                self.revokedAt = v_revokedAt
                self.scopes = v_scopes
                self.secret = v_secret
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case client = "client"
                case createdAt = "created_at"
                case createdBy = "created_by"
                case expiresAt = "expires_at"
                case hint = "hint"
                case id = "id"
                case lastUsedOn = "last_used_on"
                case name = "name"
                case ownerUser = "owner_user"
                case revokedAt = "revoked_at"
                case scopes = "scopes"
                case secret = "secret"
            }
        }
    }

    public struct ListPasskeysAnswer: Odin.RawModel {
        public var passkeys: [[Swift.String: Odin.JSONValue]]?
        public init(passkeys v_passkeys: [[Swift.String: Odin.JSONValue]]? = nil) {
            self.passkeys = v_passkeys
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case passkeys = "passkeys"
        }
    }

    public struct ListProvidersAnswer: Odin.RawModel {
        public var providers: [ProvidersItem]?
        public init(providers v_providers: [ProvidersItem]? = nil) {
            self.providers = v_providers
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case providers = "providers"
        }
        public struct ProvidersItem: Odin.RawModel {
            public var allowedDomains: [Swift.String]?
            public var clientId: Swift.String?
            public var enabled: Swift.Bool?
            public var id: Swift.String?
            public var issuer: Swift.String?
            public var joinVerifiedEmail: Swift.Bool?
            public var kind: Kind?
            public var name: Swift.String?
            public var scopes: Swift.String?
            public var version: Swift.Int?
            public init(allowedDomains v_allowedDomains: [Swift.String]? = nil, clientId v_clientId: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, id v_id: Swift.String? = nil, issuer v_issuer: Swift.String? = nil, joinVerifiedEmail v_joinVerifiedEmail: Swift.Bool? = nil, kind v_kind: Kind? = nil, name v_name: Swift.String? = nil, scopes v_scopes: Swift.String? = nil, version v_version: Swift.Int? = nil) {
                self.allowedDomains = v_allowedDomains
                self.clientId = v_clientId
                self.enabled = v_enabled
                self.id = v_id
                self.issuer = v_issuer
                self.joinVerifiedEmail = v_joinVerifiedEmail
                self.kind = v_kind
                self.name = v_name
                self.scopes = v_scopes
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case allowedDomains = "allowed_domains"
                case clientId = "client_id"
                case enabled = "enabled"
                case id = "id"
                case issuer = "issuer"
                case joinVerifiedEmail = "join_verified_email"
                case kind = "kind"
                case name = "name"
                case scopes = "scopes"
                case version = "version"
            }
            public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let google = Self(rawValue: "google")
                public static let apple = Self(rawValue: "apple")
                public static let microsoft = Self(rawValue: "microsoft")
                public static let github = Self(rawValue: "github")
                public static let oidc = Self(rawValue: "oidc")
            }
        }
    }

    public struct ListSessionsAnswer: Odin.RawModel {
        public var sessions: [SessionsItem]?
        public init(sessions v_sessions: [SessionsItem]? = nil) {
            self.sessions = v_sessions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case sessions = "sessions"
        }
        public struct SessionsItem: Odin.RawModel {
            public var client: Client?
            public var createdAt: Swift.String?
            public var current: Swift.Bool?
            public var id: Swift.String?
            public var lastSeenAt: Swift.String?
            public var ua: Swift.String?
            public init(client v_client: Client? = nil, createdAt v_createdAt: Swift.String? = nil, current v_current: Swift.Bool? = nil, id v_id: Swift.String? = nil, lastSeenAt v_lastSeenAt: Swift.String? = nil, ua v_ua: Swift.String? = nil) {
                self.client = v_client
                self.createdAt = v_createdAt
                self.current = v_current
                self.id = v_id
                self.lastSeenAt = v_lastSeenAt
                self.ua = v_ua
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case client = "client"
                case createdAt = "created_at"
                case current = "current"
                case id = "id"
                case lastSeenAt = "last_seen_at"
                case ua = "ua"
            }
            public struct Client: Odin.RawModel {
                public var id: Swift.String?
                public var name: Swift.String?
                public init(id v_id: Swift.String? = nil, name v_name: Swift.String? = nil) {
                    self.id = v_id
                    self.name = v_name
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case id = "id"
                    case name = "name"
                }
            }
        }
    }

    public struct ListUserAttributesAnswer: Odin.RawModel {
        public var attributes: [AttributesItem]
        public init(attributes v_attributes: [AttributesItem]) {
            self.attributes = v_attributes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
        }
        public struct AttributesItem: Odin.RawModel {
            public var label: Swift.String
            public var name: Swift.String
            public var type: TypeValue
            public init(label v_label: Swift.String, name v_name: Swift.String, type v_type: TypeValue) {
                self.label = v_label
                self.name = v_name
                self.type = v_type
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case label = "label"
                case name = "name"
                case type = "type"
            }
            public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let boolean = Self(rawValue: "boolean")
                public static let text = Self(rawValue: "text")
                public static let number = Self(rawValue: "number")
            }
        }
    }

    public struct ListUserKeysAnswer: Odin.RawModel {
        public var keys: [HeimdallRaw.Key]
        public var nextCursor: Swift.String?
        public init(keys v_keys: [HeimdallRaw.Key], nextCursor v_nextCursor: Swift.String?) {
            self.keys = v_keys
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case keys = "keys"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(keys, forKey: .keys)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct ListUserSessionsAnswer: Odin.RawModel {
        public var sessions: [SessionsItem]
        public init(sessions v_sessions: [SessionsItem]) {
            self.sessions = v_sessions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case sessions = "sessions"
        }
        public struct SessionsItem: Odin.RawModel {
            public var client: Client
            public var createdAt: Swift.String
            public var current: Swift.Bool
            public var id: Swift.String
            public var lastSeenAt: Swift.String
            public var ua: Swift.String
            public init(client v_client: Client, createdAt v_createdAt: Swift.String, current v_current: Swift.Bool, id v_id: Swift.String, lastSeenAt v_lastSeenAt: Swift.String, ua v_ua: Swift.String) {
                self.client = v_client
                self.createdAt = v_createdAt
                self.current = v_current
                self.id = v_id
                self.lastSeenAt = v_lastSeenAt
                self.ua = v_ua
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case client = "client"
                case createdAt = "created_at"
                case current = "current"
                case id = "id"
                case lastSeenAt = "last_seen_at"
                case ua = "ua"
            }
            public struct Client: Odin.RawModel {
                public var id: Swift.String
                public var name: Swift.String
                public init(id v_id: Swift.String, name v_name: Swift.String) {
                    self.id = v_id
                    self.name = v_name
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case id = "id"
                    case name = "name"
                }
            }
        }
    }

    public struct ListUsersAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var users: [HeimdallRaw.UserListed]
        public init(nextCursor v_nextCursor: Swift.String?, users v_users: [HeimdallRaw.UserListed]) {
            self.nextCursor = v_nextCursor
            self.users = v_users
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case users = "users"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(users, forKey: .users)
        }
    }

    public struct NewTOTPAnswer: Odin.RawModel {
        public var secret: Swift.String
        public var uri: Swift.String
        public init(secret v_secret: Swift.String, uri v_uri: Swift.String) {
            self.secret = v_secret
            self.uri = v_uri
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case secret = "secret"
            case uri = "uri"
        }
    }

    public struct OAuthError: Odin.RawModel {
        public var error: Swift.String
        public var errorDescription: Swift.String?
        public init(error v_error: Swift.String, errorDescription v_errorDescription: Swift.String? = nil) {
            self.error = v_error
            self.errorDescription = v_errorDescription
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case error = "error"
            case errorDescription = "error_description"
        }
    }

    public struct PassSecondFactorBody: Odin.RawModel {
        public var code: Swift.String
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(code v_code: Swift.String, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.code = v_code
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct PasskeyCreationOptionsBody: Odin.RawModel {
        /// A time-based or recovery code, in place of a sign-in not older than 10 minutes.
        public var code: Swift.String?
        public init(code v_code: Swift.String? = nil) {
            self.code = v_code
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
        }
    }

    public struct PasskeyRequestOptionsBody: Odin.RawModel {
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct PostTokenBody: Odin.RawModel {
        public var clientId: Swift.String?
        public var clientSecret: Swift.String?
        public var code: Swift.String?
        public var codeVerifier: Swift.String?
        public var grantType: GrantType
        public var redirectUri: Swift.String?
        public var refreshToken: Swift.String?
        /// With refresh_token. Less than was granted, for this access token only; more is invalid_scope.
        public var scope: Swift.String?
        public init(clientId v_clientId: Swift.String? = nil, clientSecret v_clientSecret: Swift.String? = nil, code v_code: Swift.String? = nil, codeVerifier v_codeVerifier: Swift.String? = nil, grantType v_grantType: GrantType, redirectUri v_redirectUri: Swift.String? = nil, refreshToken v_refreshToken: Swift.String? = nil, scope v_scope: Swift.String? = nil) {
            self.clientId = v_clientId
            self.clientSecret = v_clientSecret
            self.code = v_code
            self.codeVerifier = v_codeVerifier
            self.grantType = v_grantType
            self.redirectUri = v_redirectUri
            self.refreshToken = v_refreshToken
            self.scope = v_scope
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case clientId = "client_id"
            case clientSecret = "client_secret"
            case code = "code"
            case codeVerifier = "code_verifier"
            case grantType = "grant_type"
            case redirectUri = "redirect_uri"
            case refreshToken = "refresh_token"
            case scope = "scope"
        }
        public struct GrantType: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let authorizationCode = Self(rawValue: "authorization_code")
            public static let refreshToken = Self(rawValue: "refresh_token")
        }
    }

    public struct ProveBody: Odin.RawModel {
        public var code: Swift.String?
        public var password: Swift.String?
        public init(code v_code: Swift.String? = nil, password v_password: Swift.String? = nil) {
            self.code = v_code
            self.password = v_password
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case password = "password"
        }
    }

    public struct PutMemberAnswer: Odin.RawModel {
        public var addedAt: Swift.String?
        public var addedBy: Swift.String?
        public var role: Swift.String?
        public var user: User?
        public init(addedAt v_addedAt: Swift.String? = nil, addedBy v_addedBy: Swift.String? = nil, role v_role: Swift.String? = nil, user v_user: User? = nil) {
            self.addedAt = v_addedAt
            self.addedBy = v_addedBy
            self.role = v_role
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case addedAt = "added_at"
            case addedBy = "added_by"
            case role = "role"
            case user = "user"
        }
        public struct User: Odin.RawModel {
            public var attributes: [Swift.String: Odin.JSONValue]?
            public var createdAt: Swift.String?
            public var displayName: Swift.String?
            public var email: Swift.String?
            public var emailVerified: Swift.Bool?
            public var groups: [Swift.String]?
            public var id: Swift.String?
            public var lastSigninAt: Swift.String?
            public var locale: Swift.String?
            public var role: Swift.String?
            public var status: Swift.String?
            public var version: Swift.Int?
            public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, createdAt v_createdAt: Swift.String? = nil, displayName v_displayName: Swift.String? = nil, email v_email: Swift.String? = nil, emailVerified v_emailVerified: Swift.Bool? = nil, groups v_groups: [Swift.String]? = nil, id v_id: Swift.String? = nil, lastSigninAt v_lastSigninAt: Swift.String? = nil, locale v_locale: Swift.String? = nil, role v_role: Swift.String? = nil, status v_status: Swift.String? = nil, version v_version: Swift.Int? = nil) {
                self.attributes = v_attributes
                self.createdAt = v_createdAt
                self.displayName = v_displayName
                self.email = v_email
                self.emailVerified = v_emailVerified
                self.groups = v_groups
                self.id = v_id
                self.lastSigninAt = v_lastSigninAt
                self.locale = v_locale
                self.role = v_role
                self.status = v_status
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case attributes = "attributes"
                case createdAt = "created_at"
                case displayName = "display_name"
                case email = "email"
                case emailVerified = "email_verified"
                case groups = "groups"
                case id = "id"
                case lastSigninAt = "last_signin_at"
                case locale = "locale"
                case role = "role"
                case status = "status"
                case version = "version"
            }
        }
    }

    public struct PutMemberBody: Odin.RawModel {
        public var revokeKeys: [Swift.String]?
        public var role: Role
        public init(revokeKeys v_revokeKeys: [Swift.String]? = nil, role v_role: Role) {
            self.revokeKeys = v_revokeKeys
            self.role = v_role
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case revokeKeys = "revoke_keys"
            case role = "role"
        }
        public struct Role: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let admin = Self(rawValue: "admin")
            public static let developer = Self(rawValue: "developer")
            public static let reader = Self(rawValue: "reader")
            public static let manager = Self(rawValue: "manager")
        }
    }

    public struct ReadSignInTransactionBody: Odin.RawModel {
        public var transaction: Swift.String
        /// Required in mode direct.
        public var transactionSecret: Swift.String?
        public init(transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct Redirect: Odin.RawModel {
        public var redirectTo: Swift.String
        public init(redirectTo v_redirectTo: Swift.String) {
            self.redirectTo = v_redirectTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case redirectTo = "redirect_to"
        }
    }

    public struct RegisterBody: Odin.RawModel {
        public var displayName: Swift.String
        public var email: Swift.String
        public var invite: Swift.String?
        /// The person's language, such as fr. It is kept with the person, and the mails come in it.
        public var locale: Swift.String?
        public var password: Swift.String
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(displayName v_displayName: Swift.String, email v_email: Swift.String, invite v_invite: Swift.String? = nil, locale v_locale: Swift.String? = nil, password v_password: Swift.String, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.displayName = v_displayName
            self.email = v_email
            self.invite = v_invite
            self.locale = v_locale
            self.password = v_password
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case displayName = "display_name"
            case email = "email"
            case invite = "invite"
            case locale = "locale"
            case password = "password"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct RemoveIdentityBody: Odin.RawModel {
        public var code: Swift.String?
        public init(code v_code: Swift.String? = nil) {
            self.code = v_code
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
        }
    }

    public struct RemoveMemberBody: Odin.RawModel {
        public var revokeKeys: [Swift.String]?
        public init(revokeKeys v_revokeKeys: [Swift.String]? = nil) {
            self.revokeKeys = v_revokeKeys
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case revokeKeys = "revoke_keys"
        }
    }

    /// The code of a time-based second factor, for a sign-in that is not recent.
    public struct RemovePasskeyBody: Odin.RawModel {
        public var code: Swift.String?
        public init(code v_code: Swift.String? = nil) {
            self.code = v_code
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
        }
    }

    public struct RemoveTOTPBody: Odin.RawModel {
        public var code: Swift.String?
        public init(code v_code: Swift.String? = nil) {
            self.code = v_code
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
        }
    }

    public struct RemoveUserBody: Odin.RawModel {
        public var revokeKeys: [Swift.String]?
        public init(revokeKeys v_revokeKeys: [Swift.String]? = nil) {
            self.revokeKeys = v_revokeKeys
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case revokeKeys = "revoke_keys"
        }
    }

    public struct RenameGroupBody: Odin.RawModel {
        public var name: Swift.String
        public init(name v_name: Swift.String) {
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
        }
    }

    public struct ResendVerificationBody: Odin.RawModel {
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct ResetPasswordBody: Odin.RawModel {
        public var password: Swift.String
        public var token: Swift.String
        public init(password v_password: Swift.String, token v_token: Swift.String) {
            self.password = v_password
            self.token = v_token
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case password = "password"
            case token = "token"
        }
    }

    public struct RevokeTokenBody: Odin.RawModel {
        public var clientId: Swift.String?
        public var clientSecret: Swift.String?
        public var token: Swift.String
        public var tokenTypeHint: Swift.String?
        public init(clientId v_clientId: Swift.String? = nil, clientSecret v_clientSecret: Swift.String? = nil, token v_token: Swift.String, tokenTypeHint v_tokenTypeHint: Swift.String? = nil) {
            self.clientId = v_clientId
            self.clientSecret = v_clientSecret
            self.token = v_token
            self.tokenTypeHint = v_tokenTypeHint
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case clientId = "client_id"
            case clientSecret = "client_secret"
            case token = "token"
            case tokenTypeHint = "token_type_hint"
        }
    }

    public struct SendEmailCodeBody: Odin.RawModel {
        public var email: Swift.String
        /// The language of the mail for a person who has chosen none.
        public var locale: Swift.String?
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(email v_email: Swift.String, locale v_locale: Swift.String? = nil, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.email = v_email
            self.locale = v_locale
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case email = "email"
            case locale = "locale"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct ShowMeAnswer: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]?
        public var createdAt: Swift.String?
        public var displayName: Swift.String?
        public var email: Swift.String?
        public var emailVerified: Swift.Bool?
        public var groups: [GroupsItem]?
        public var hasPassword: Swift.Bool?
        public var hasTotp: Swift.Bool?
        public var id: Swift.String?
        public var locale: Swift.String?
        /// What a manager may do. Empty for every other role.
        public var rights: [Swift.String]?
        public var role: Swift.String?
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue]? = nil, createdAt v_createdAt: Swift.String? = nil, displayName v_displayName: Swift.String? = nil, email v_email: Swift.String? = nil, emailVerified v_emailVerified: Swift.Bool? = nil, groups v_groups: [GroupsItem]? = nil, hasPassword v_hasPassword: Swift.Bool? = nil, hasTotp v_hasTotp: Swift.Bool? = nil, id v_id: Swift.String? = nil, locale v_locale: Swift.String? = nil, rights v_rights: [Swift.String]? = nil, role v_role: Swift.String? = nil) {
            self.attributes = v_attributes
            self.createdAt = v_createdAt
            self.displayName = v_displayName
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.groups = v_groups
            self.hasPassword = v_hasPassword
            self.hasTotp = v_hasTotp
            self.id = v_id
            self.locale = v_locale
            self.rights = v_rights
            self.role = v_role
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case createdAt = "created_at"
            case displayName = "display_name"
            case email = "email"
            case emailVerified = "email_verified"
            case groups = "groups"
            case hasPassword = "has_password"
            case hasTotp = "has_totp"
            case id = "id"
            case locale = "locale"
            case rights = "rights"
            case role = "role"
        }
        public struct GroupsItem: Odin.RawModel {
            public var id: Swift.String?
            public var name: Swift.String?
            public init(id v_id: Swift.String? = nil, name v_name: Swift.String? = nil) {
                self.id = v_id
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case name = "name"
            }
        }
    }

    public struct ShowProofAnswer: Odin.RawModel {
        public var provenAt: Swift.String?
        public var ways: [WaysItem]?
        public init(provenAt v_provenAt: Swift.String? = nil, ways v_ways: [WaysItem]? = nil) {
            self.provenAt = v_provenAt
            self.ways = v_ways
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case provenAt = "proven_at"
            case ways = "ways"
        }
        public struct WaysItem: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let password = Self(rawValue: "password")
            public static let code = Self(rawValue: "code")
            public static let passkey = Self(rawValue: "passkey")
            public static let emailCode = Self(rawValue: "email_code")
            public static let linkByMail = Self(rawValue: "link_by_mail")
            public static let linkByCommand = Self(rawValue: "link_by_command")
        }
    }

    public struct SignInWithPasswordBody: Odin.RawModel {
        public var email: Swift.String
        public var password: Swift.String
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(email v_email: Swift.String, password v_password: Swift.String, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.email = v_email
            self.password = v_password
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case email = "email"
            case password = "password"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct StartSignInBody: Odin.RawModel {
        public var clientId: Swift.String
        public init(clientId v_clientId: Swift.String) {
            self.clientId = v_clientId
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case clientId = "client_id"
        }
    }

    public struct TestProviderAnswer: Odin.RawModel {
        public var code: Swift.String?
        public var ok: Swift.Bool
        public var reason: Swift.String?
        public init(code v_code: Swift.String? = nil, ok v_ok: Swift.Bool, reason v_reason: Swift.String? = nil) {
            self.code = v_code
            self.ok = v_ok
            self.reason = v_reason
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case ok = "ok"
            case reason = "reason"
        }
    }

    public struct Tokens: Odin.RawModel {
        public var accessToken: Swift.String
        public var expiresIn: Swift.Int
        public var idToken: Swift.String?
        public var refreshToken: Swift.String
        public var scope: Swift.String?
        public var tokenType: Swift.String
        public init(accessToken v_accessToken: Swift.String, expiresIn v_expiresIn: Swift.Int, idToken v_idToken: Swift.String? = nil, refreshToken v_refreshToken: Swift.String, scope v_scope: Swift.String? = nil, tokenType v_tokenType: Swift.String) {
            self.accessToken = v_accessToken
            self.expiresIn = v_expiresIn
            self.idToken = v_idToken
            self.refreshToken = v_refreshToken
            self.scope = v_scope
            self.tokenType = v_tokenType
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case accessToken = "access_token"
            case expiresIn = "expires_in"
            case idToken = "id_token"
            case refreshToken = "refresh_token"
            case scope = "scope"
            case tokenType = "token_type"
        }
    }

    /// After a lost answer do not send the step again. Read the transaction, a browser with GET /heimdall/v1/signin/transaction/{id} and a program with POST /heimdall/v1/signin/transaction and its secret, and go on from the state it names. When that answers transaction_expired, as it does after signin/finish, begin a new sign-in.
    public struct Transaction: Odin.RawModel {
        public var client: Client
        public var mode: Mode
        public var registration: Registration
        /// What a scope allows, in one English sentence of plain text that a page escapes, by scope. Only for scopes that the deployment declares.
        public var scopeTexts: [Swift.String: Swift.String]?
        /// What the application asks; empty in mode direct.
        public var scopes: [Swift.String]
        /// new_password: the password that passed was set by somebody else. signin/new-password takes the person's own.
        public var state: State
        public var transaction: Swift.String
        /// Only in the answer of signin/start. Send it with every later call for this transaction.
        public var transactionSecret: Swift.String?
        public var ways: Ways
        public init(client v_client: Client, mode v_mode: Mode, registration v_registration: Registration, scopeTexts v_scopeTexts: [Swift.String: Swift.String]? = nil, scopes v_scopes: [Swift.String], state v_state: State, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil, ways v_ways: Ways) {
            self.client = v_client
            self.mode = v_mode
            self.registration = v_registration
            self.scopeTexts = v_scopeTexts
            self.scopes = v_scopes
            self.state = v_state
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
            self.ways = v_ways
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case client = "client"
            case mode = "mode"
            case registration = "registration"
            case scopeTexts = "scope_texts"
            case scopes = "scopes"
            case state = "state"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
            case ways = "ways"
        }
        public struct Client: Odin.RawModel {
            public var id: Swift.String
            public var name: Swift.String
            /// Only for a client that is not first-party: the host of the return address, with a port that is not the scheme's own, or the scheme of an application's own address.
            public var redirectHost: Swift.String?
            public init(id v_id: Swift.String, name v_name: Swift.String, redirectHost v_redirectHost: Swift.String? = nil) {
                self.id = v_id
                self.name = v_name
                self.redirectHost = v_redirectHost
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case name = "name"
                case redirectHost = "redirect_host"
            }
        }
        public struct Mode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let oidc = Self(rawValue: "oidc")
            public static let direct = Self(rawValue: "direct")
        }
        public struct Registration: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let closed = Self(rawValue: "closed")
            public static let invite = Self(rawValue: "invite")
            public static let `open` = Self(rawValue: "open")
        }
        /// new_password: the password that passed was set by somebody else. signin/new-password takes the person's own.
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let firstFactor = Self(rawValue: "first_factor")
            public static let secondFactor = Self(rawValue: "second_factor")
            public static let newPassword = Self(rawValue: "new_password")
            public static let verifyEmail = Self(rawValue: "verify_email")
            public static let consent = Self(rawValue: "consent")
            public static let ready = Self(rawValue: "ready")
        }
        public struct Ways: Odin.RawModel {
            public var emailCode: Swift.Bool
            public var passkey: Swift.Bool
            public var password: Swift.Bool
            public var providers: [ProvidersItem]
            public init(emailCode v_emailCode: Swift.Bool, passkey v_passkey: Swift.Bool, password v_password: Swift.Bool, providers v_providers: [ProvidersItem]) {
                self.emailCode = v_emailCode
                self.passkey = v_passkey
                self.password = v_password
                self.providers = v_providers
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case emailCode = "email_code"
                case passkey = "passkey"
                case password = "password"
                case providers = "providers"
            }
            public struct ProvidersItem: Odin.RawModel {
                public var id: Swift.String
                public var kind: Swift.String
                public var name: Swift.String
                public init(id v_id: Swift.String, kind v_kind: Swift.String, name v_name: Swift.String) {
                    self.id = v_id
                    self.kind = v_kind
                    self.name = v_name
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case id = "id"
                    case kind = "kind"
                    case name = "name"
                }
            }
        }
    }

    public struct TransferOwnerBody: Odin.RawModel {
        public var user: Swift.String
        public init(user v_user: Swift.String) {
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case user = "user"
        }
    }

    public struct User: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]
        public var createdAt: Swift.String
        public var displayName: Swift.String
        public var email: Swift.String
        public var emailVerified: Swift.Bool
        public var groups: [Swift.String]
        public var id: Swift.String
        public var lastSigninAt: Swift.String?
        public var locale: Swift.String?
        public var role: Swift.String
        public var signIn: SignIn
        public var status: Status
        public var version: Swift.Int
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue], createdAt v_createdAt: Swift.String, displayName v_displayName: Swift.String, email v_email: Swift.String, emailVerified v_emailVerified: Swift.Bool, groups v_groups: [Swift.String], id v_id: Swift.String, lastSigninAt v_lastSigninAt: Swift.String?, locale v_locale: Swift.String?, role v_role: Swift.String, signIn v_signIn: SignIn, status v_status: Status, version v_version: Swift.Int) {
            self.attributes = v_attributes
            self.createdAt = v_createdAt
            self.displayName = v_displayName
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.groups = v_groups
            self.id = v_id
            self.lastSigninAt = v_lastSigninAt
            self.locale = v_locale
            self.role = v_role
            self.signIn = v_signIn
            self.status = v_status
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case createdAt = "created_at"
            case displayName = "display_name"
            case email = "email"
            case emailVerified = "email_verified"
            case groups = "groups"
            case id = "id"
            case lastSigninAt = "last_signin_at"
            case locale = "locale"
            case role = "role"
            case signIn = "sign_in"
            case status = "status"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(attributes, forKey: .attributes)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(displayName, forKey: .displayName)
            try c.encode(email, forKey: .email)
            try c.encode(emailVerified, forKey: .emailVerified)
            try c.encode(groups, forKey: .groups)
            try c.encode(id, forKey: .id)
            try c.encode(lastSigninAt, forKey: .lastSigninAt)
            try c.encode(locale, forKey: .locale)
            try c.encode(role, forKey: .role)
            try c.encode(signIn, forKey: .signIn)
            try c.encode(status, forKey: .status)
            try c.encode(version, forKey: .version)
        }
        public struct SignIn: Odin.RawModel {
            public var passkeys: Swift.Int
            public var password: Swift.Bool
            /// Somebody else set the password, and it still waits for its first use.
            public var passwordGiven: Swift.Bool
            public var providers: [Swift.String]
            public var totp: Swift.Bool
            public init(passkeys v_passkeys: Swift.Int, password v_password: Swift.Bool, passwordGiven v_passwordGiven: Swift.Bool, providers v_providers: [Swift.String], totp v_totp: Swift.Bool) {
                self.passkeys = v_passkeys
                self.password = v_password
                self.passwordGiven = v_passwordGiven
                self.providers = v_providers
                self.totp = v_totp
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case passkeys = "passkeys"
                case password = "password"
                case passwordGiven = "password_given"
                case providers = "providers"
                case totp = "totp"
            }
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let active = Self(rawValue: "active")
            public static let suspended = Self(rawValue: "suspended")
            public static let deleted = Self(rawValue: "deleted")
        }
    }

    public struct UserListed: Odin.RawModel {
        public var attributes: [Swift.String: Odin.JSONValue]
        public var createdAt: Swift.String
        public var displayName: Swift.String
        public var email: Swift.String
        public var emailVerified: Swift.Bool
        public var groups: [Swift.String]
        public var id: Swift.String
        public var lastSigninAt: Swift.String?
        public var locale: Swift.String?
        public var role: Swift.String
        public var status: Status
        public var version: Swift.Int
        public init(attributes v_attributes: [Swift.String: Odin.JSONValue], createdAt v_createdAt: Swift.String, displayName v_displayName: Swift.String, email v_email: Swift.String, emailVerified v_emailVerified: Swift.Bool, groups v_groups: [Swift.String], id v_id: Swift.String, lastSigninAt v_lastSigninAt: Swift.String?, locale v_locale: Swift.String?, role v_role: Swift.String, status v_status: Status, version v_version: Swift.Int) {
            self.attributes = v_attributes
            self.createdAt = v_createdAt
            self.displayName = v_displayName
            self.email = v_email
            self.emailVerified = v_emailVerified
            self.groups = v_groups
            self.id = v_id
            self.lastSigninAt = v_lastSigninAt
            self.locale = v_locale
            self.role = v_role
            self.status = v_status
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case attributes = "attributes"
            case createdAt = "created_at"
            case displayName = "display_name"
            case email = "email"
            case emailVerified = "email_verified"
            case groups = "groups"
            case id = "id"
            case lastSigninAt = "last_signin_at"
            case locale = "locale"
            case role = "role"
            case status = "status"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(attributes, forKey: .attributes)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(displayName, forKey: .displayName)
            try c.encode(email, forKey: .email)
            try c.encode(emailVerified, forKey: .emailVerified)
            try c.encode(groups, forKey: .groups)
            try c.encode(id, forKey: .id)
            try c.encode(lastSigninAt, forKey: .lastSigninAt)
            try c.encode(locale, forKey: .locale)
            try c.encode(role, forKey: .role)
            try c.encode(status, forKey: .status)
            try c.encode(version, forKey: .version)
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let active = Self(rawValue: "active")
            public static let suspended = Self(rawValue: "suspended")
            public static let deleted = Self(rawValue: "deleted")
        }
    }

    public struct VerifyAddressBody: Odin.RawModel {
        public var password: Swift.String?
        public var token: Swift.String
        public var transaction: Swift.String?
        public var transactionSecret: Swift.String?
        public init(password v_password: Swift.String? = nil, token v_token: Swift.String, transaction v_transaction: Swift.String? = nil, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.password = v_password
            self.token = v_token
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case password = "password"
            case token = "token"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct VerifyEmailCodeBody: Odin.RawModel {
        /// The eight digits of the mail.
        public var code: Swift.String
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(code v_code: Swift.String, transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.code = v_code
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    public struct VerifyPasskeyBody: Odin.RawModel {
        public var credential: [Swift.String: Odin.JSONValue]
        public var transaction: Swift.String
        public var transactionSecret: Swift.String?
        public init(credential v_credential: [Swift.String: Odin.JSONValue], transaction v_transaction: Swift.String, transactionSecret v_transactionSecret: Swift.String? = nil) {
            self.credential = v_credential
            self.transaction = v_transaction
            self.transactionSecret = v_transactionSecret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credential = "credential"
            case transaction = "transaction"
            case transactionSecret = "transaction_secret"
        }
    }

    /// Register a client. A confidential one gets its secret in this answer only.
    public static func addClient(over http: any Odin.RawHTTP, body p_body: AddClientBody) async throws -> HeimdallRaw.Client {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/clients")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Client).self)
    }

    /// Make a group. At most 1000.
    public static func addGroup(over http: any Odin.RawHTTP, body p_body: AddGroupBody) async throws -> HeimdallRaw.Group {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/groups")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Group).self)
    }

    /// Add a passkey.
    public static func addPasskey(over http: any Odin.RawHTTP, body p_body: AddPasskeyBody) async throws -> [Swift.String: Odin.JSONValue] {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/passkeys")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Make an account. Without a password a link to set one is mailed. Attributes and groups also need users.write. brokkr_publish is written by a signed-in person only, never by a key, and by a manager only with the right for it.
    public static func addUser(over http: any Odin.RawHTTP, body p_body: AddUserBody) async throws -> HeimdallRaw.User {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/users")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.User).self)
    }

    /// Change a client over a version. enabled false ends its sessions and consents. A first-party or tool client is refused. A client marked own_app is changed by the owner only, and taking the mark off ends its sessions. A client made confidential gets a secret in this answer.
    public static func changeClient(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeClientBody) async throws -> HeimdallRaw.Client {
        var request = Odin.RawRequest(method: "PATCH", path: "/heimdall/v1/clients/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Client).self)
    }

    /// Mail a link to a new address. Needs the password or a recent sign-in.
    public static func changeEmail(over http: any Odin.RawHTTP, body p_body: ChangeEmailBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/email")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Change the display name and the language.
    public static func changeMe(over http: any Odin.RawHTTP, body p_body: ChangeMeBody) async throws -> ChangeMeAnswer {
        var request = Odin.RawRequest(method: "PATCH", path: "/heimdall/v1/me")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ChangeMeAnswer).self)
    }

    /// Change or set the password, and end every other session.
    public static func changePassword(over http: any Odin.RawHTTP, body p_body: ChangePasswordBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/password")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Change a provider. Its kind and issuer stay.
    public static func changeProvider(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeProviderBody) async throws -> ChangeProviderAnswer {
        var request = Odin.RawRequest(method: "PATCH", path: "/heimdall/v1/providers/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ChangeProviderAnswer).self)
    }

    /// Change a user over a version. Suspending ends every sign-in and stops the keys. brokkr_publish is written by a signed-in person only, never by a key, and by a manager only with the right for it.
    public static func changeUser(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeUserBody) async throws -> HeimdallRaw.User {
        var request = Odin.RawRequest(method: "PATCH", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.User).self)
    }

    /// Choose a password in place of one that somebody else set, and go on with the sign-in.
    /// A refused password is 400 with the details field, min, max and reason: password_rules, or same_password for the one that was given.
    public static func chooseNewPassword(over http: any Odin.RawHTTP, body p_body: ChooseNewPasswordBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/new-password")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Confirm the secret. Answers the recovery codes, once.
    public static func confirmTOTP(over http: any Odin.RawHTTP, body p_body: ConfirmTOTPBody) async throws -> ConfirmTOTPAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/totp/confirm")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ConfirmTOTPAnswer).self)
    }

    /// Allow or refuse the client what it asks.
    public static func consentSignIn(over http: any Odin.RawHTTP, body p_body: ConsentSignInBody) async throws -> ConsentSignInAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/consent")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ConsentSignInAnswer).self)
    }

    /// Make the first owner of a fresh installation, with the setup code.
    public static func createFirstOwner(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateFirstOwnerBody) async throws -> CreateFirstOwnerAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/install/first-owner", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateFirstOwnerAnswer).self)
    }

    /// Invite an address. The link with the token is mailed, once.
    public static func createInvite(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateInviteBody) async throws -> CreateInviteAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/invites", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateInviteAnswer).self)
    }

    /// Make a key of the installation. A signed-in member with heimdall.keys.write who holds every scope asked for. brokkr.offer needs act_for_user beside it.
    public static func createKey(over http: any Odin.RawHTTP, body p_body: CreateKeyBody) async throws -> CreateKeyAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/keys")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateKeyAnswer).self)
    }

    /// Make a key that acts as the caller. Needs a recent sign-in.
    public static func createOwnKey(over http: any Odin.RawHTTP, body p_body: CreateOwnKeyBody) async throws -> CreateOwnKeyAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/keys")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateOwnKeyAnswer).self)
    }

    /// Add an outside sign-in provider, at most 20.
    public static func createProvider(over http: any Odin.RawHTTP, body p_body: CreateProviderBody) async throws -> CreateProviderAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/providers")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateProviderAnswer).self)
    }

    /// Withdraw an invitation.
    public static func deleteInvite(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/invites/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Delete the account. Needs the password or a recent sign-in; the owner is refused.
    public static func deleteMe(over http: any Odin.RawHTTP, body p_body: DeleteMeBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Remove a provider. Its identities stay, unusable.
    public static func deleteProvider(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/providers/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// End every session but this one.
    public static func endOtherSessions(over http: any Odin.RawHTTP) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/sessions")
        _ = try await http.send(request)
    }

    /// End one of the caller's own sessions.
    public static func endSession(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/sessions/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Sign the user out everywhere.
    public static func endUserSessions(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))/sessions")
        _ = try await http.send(request)
    }

    /// Everything held about the caller, as one document.
    public static func exportMe(over http: any Odin.RawHTTP) async throws -> ExportMeAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/export")
        return try await http.send(request).json((ExportMeAnswer).self)
    }

    /// Make the session of a ready sign-in.
    public static func finishSignIn(over http: any Odin.RawHTTP, body p_body: FinishSignInBody) async throws -> FinishSignInAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/finish")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((FinishSignInAnswer).self)
    }

    /// Ask for a link that sets a new password.
    public static func forgotPassword(over http: any Odin.RawHTTP, body p_body: ForgotPasswordBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/password/forgot")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// The apps of Apple's systems that may use the passkeys of this address.
    /// The setting heimdall.apps.apple. Apple's servers ask for it, without a sign-in and without a redirect.
    public static func getAppleApps(over http: any Odin.RawHTTP) async throws -> GetAppleAppsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/.well-known/apple-app-site-association")
        return try await http.send(request).json((GetAppleAppsAnswer).self)
    }

    /// The OpenID Connect discovery document.
    public static func getDiscovery(over http: any Odin.RawHTTP) async throws -> [Swift.String: Odin.JSONValue] {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/.well-known/openid-configuration")
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// The public keys that access tokens are signed with.
    public static func getJwks(over http: any Odin.RawHTTP) async throws -> HeimdallRaw.JwkSet {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/.well-known/jwks.json")
        return try await http.send(request).json((HeimdallRaw.JwkSet).self)
    }

    /// One key, of the installation or of a user, revoked or not. Its string is never given. A signed-in member with heimdall.keys.read.
    public static func getKey(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> GetKeyAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/keys/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((GetKeyAnswer).self)
    }

    /// Who an active member is. For any person signed in to a first-party page; no key and no application.
    public static func getMemberCard(over http: any Odin.RawHTTP, user p_user: Swift.String) async throws -> GetMemberCardAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/members/\(try Odin.PathValue.encode(p_user))/card")
        return try await http.send(request).json((GetMemberCardAnswer).self)
    }

    /// Where a sign-in of mode oidc stands, for the browser that began it. One of mode direct answers as unknown.
    public static func getSignInTransaction(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HeimdallRaw.Transaction {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/signin/transaction/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Who the bearer of an access token is.
    /// The token of another application needs the scope openid.
    public static func getUserinfo(over http: any Odin.RawHTTP) async throws -> GetUserinfoAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/userinfo")
        return try await http.send(request).json((GetUserinfoAnswer).self)
    }

    /// Begin to link a provider to the caller's account.
    /// Needs a sign-in not older than 10 minutes. The answer sets the cookie __Host-odin_txn, so a page asks for it with its own cookies and then sends this same browser to url. The provider sends the browser back, and it ends at <base>/account/security, with refused=<code> when nothing was linked: identity_taken (it belongs to another account), domain_not_allowed, forbidden (the person said no), transaction_expired or provider_unavailable.
    public static func linkIdentity(over http: any Odin.RawHTTP, body p_body: LinkIdentityBody) async throws -> LinkIdentityAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/identities")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((LinkIdentityAnswer).self)
    }

    /// Every client. No secret is shown.
    public static func listClients(over http: any Odin.RawHTTP) async throws -> ListClientsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/clients")
        return try await http.send(request).json((ListClientsAnswer).self)
    }

    /// Every group with the number of its members.
    public static func listGroups(over http: any Odin.RawHTTP) async throws -> ListGroupsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/groups")
        return try await http.send(request).json((ListGroupsAnswer).self)
    }

    /// The caller's identities at outside providers.
    public static func listIdentities(over http: any Odin.RawHTTP) async throws -> ListIdentitiesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/identities")
        return try await http.send(request).json((ListIdentitiesAnswer).self)
    }

    /// The invitations, newest first. No token is ever listed.
    public static func listInvites(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> ListInvitesAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/invites", query: query)
        return try await http.send(request).json((ListInvitesAnswer).self)
    }

    /// What installation keys belong to, by name, each with the number of its keys that work. These are no clients that sign people in. A signed-in member with heimdall.keys.read.
    public static func listKeyClients(over http: any Odin.RawHTTP) async throws -> ListKeyClientsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/key-clients")
        return try await http.send(request).json((ListKeyClientsAnswer).self)
    }

    /// Every scope a key of the installation may hold, by name, with the roles that may give it. A signed-in member with heimdall.keys.read.
    public static func listKeyScopes(over http: any Odin.RawHTTP) async throws -> ListKeyScopesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/key-scopes")
        return try await http.send(request).json((ListKeyScopesAnswer).self)
    }

    /// The keys, newest first. No key's string is ever listed. A signed-in member with heimdall.keys.read.
    public static func listKeys(over http: any Odin.RawHTTP, owner p_owner: ListKeysOwner? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> ListKeysAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_owner { query.append(Foundation.URLQueryItem(name: "owner", value: p_owner.rawValue)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/keys", query: query)
        return try await http.send(request).json((ListKeysAnswer).self)
    }

    /// Installation keys the person made, not revoked, those that act for users marked. A signed-in user with keys.read.
    public static func listMadeKeys(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> ListMadeKeysAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/members/\(try Odin.PathValue.encode(p_id))/keys")
        return try await http.send(request).json((ListMadeKeysAnswer).self)
    }

    /// The members, newest first.
    public static func listMembers(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> ListMembersAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/members", query: query)
        return try await http.send(request).json((ListMembersAnswer).self)
    }

    /// The caller's own keys.
    public static func listOwnKeys(over http: any Odin.RawHTTP) async throws -> ListOwnKeysAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/keys")
        return try await http.send(request).json((ListOwnKeysAnswer).self)
    }

    /// The signed-in user's passkeys.
    public static func listPasskeys(over http: any Odin.RawHTTP) async throws -> ListPasskeysAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/passkeys")
        return try await http.send(request).json((ListPasskeysAnswer).self)
    }

    /// The outside sign-in providers. No secret is ever listed.
    public static func listProviders(over http: any Odin.RawHTTP) async throws -> ListProvidersAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/providers")
        return try await http.send(request).json((ListProvidersAnswer).self)
    }

    /// The caller's sessions.
    public static func listSessions(over http: any Odin.RawHTTP) async throws -> ListSessionsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/sessions")
        return try await http.send(request).json((ListSessionsAnswer).self)
    }

    /// The attributes of a user that the deployment describes, for a page that shows them.
    public static func listUserAttributes(over http: any Odin.RawHTTP) async throws -> ListUserAttributesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/user-attributes")
        return try await http.send(request).json((ListUserAttributesAnswer).self)
    }

    /// The keys of the user. No secret is shown.
    public static func listUserKeys(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> ListUserKeysAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))/keys")
        return try await http.send(request).json((ListUserKeysAnswer).self)
    }

    /// Where the user is signed in.
    public static func listUserSessions(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> ListUserSessionsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))/sessions")
        return try await http.send(request).json((ListUserSessionsAnswer).self)
    }

    /// Users, the newest first. Also attr.<name>=<value>. The deleted only with status=deleted.
    public static func listUsers(over http: any Odin.RawHTTP, q p_q: Swift.String? = nil, status p_status: Swift.String? = nil, group p_group: Swift.String? = nil, role p_role: Swift.String? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.String? = nil) async throws -> ListUsersAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_q { query.append(Foundation.URLQueryItem(name: "q", value: p_q)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status)) }
        if let p_group { query.append(Foundation.URLQueryItem(name: "group", value: p_group)) }
        if let p_role { query.append(Foundation.URLQueryItem(name: "role", value: p_role)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: p_limit)) }
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/users", query: query)
        return try await http.send(request).json((ListUsersAnswer).self)
    }

    /// Replace the secret of a confidential client. The new one is in this answer only.
    public static func newClientSecret(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HeimdallRaw.Client {
        let request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/clients/\(try Odin.PathValue.encode(p_id))/secret")
        return try await http.send(request).json((HeimdallRaw.Client).self)
    }

    /// A new secret for a time-based code. Shown once.
    public static func newTOTP(over http: any Odin.RawHTTP) async throws -> NewTOTPAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/totp")
        return try await http.send(request).json((NewTOTPAnswer).self)
    }

    /// Pass the second factor with a time-based code or a recovery code.
    public static func passSecondFactor(over http: any Odin.RawHTTP, body p_body: PassSecondFactorBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/totp")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// WebAuthn creation options.
    public static func passkeyCreationOptions(over http: any Odin.RawHTTP, body p_body: PasskeyCreationOptionsBody? = nil) async throws -> [Swift.String: Odin.JSONValue] {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/passkeys/options")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// WebAuthn request options for a sign-in.
    public static func passkeyRequestOptions(over http: any Odin.RawHTTP, body p_body: PasskeyRequestOptionsBody) async throws -> [Swift.String: Odin.JSONValue] {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/passkey/options")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Exchange a code, or renew a session (OAuth 2.0 token endpoint).
    /// A confidential client proves its secret by HTTP Basic or by client_secret. A parameter given twice is refused. A failure is answered in the OAuth form, except one made before the route is reached (rate limit), which has the usual form. Answers are never to be kept.
    public static func postToken(over http: any Odin.RawHTTP, body p_body: PostTokenBody) async throws -> HeimdallRaw.Tokens {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/token")
        var form: [Foundation.URLQueryItem] = []
        if let v = p_body.clientId { form.append(Foundation.URLQueryItem(name: "client_id", value: v)) }
        if let v = p_body.clientSecret { form.append(Foundation.URLQueryItem(name: "client_secret", value: v)) }
        if let v = p_body.code { form.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let v = p_body.codeVerifier { form.append(Foundation.URLQueryItem(name: "code_verifier", value: v)) }
        form.append(Foundation.URLQueryItem(name: "grant_type", value: p_body.grantType.rawValue))
        if let v = p_body.redirectUri { form.append(Foundation.URLQueryItem(name: "redirect_uri", value: v)) }
        if let v = p_body.refreshToken { form.append(Foundation.URLQueryItem(name: "refresh_token", value: v)) }
        if let v = p_body.scope { form.append(Foundation.URLQueryItem(name: "scope", value: v)) }
        request.body = Odin.RawBody.form(form)
        return try await http.send(request).json((HeimdallRaw.Tokens).self)
    }

    /// The signed-in person proves again who they are, with one of the two; with the code or a recovery code where the account has one. It begins no session.
    public static func prove(over http: any Odin.RawHTTP, body p_body: ProveBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/me/proof")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Give a user a role or change it. Never the role owner. A lowered role ends the sessions.
    public static func putMember(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: PutMemberBody) async throws -> PutMemberAnswer {
        var request = Odin.RawRequest(method: "PUT", path: "/heimdall/v1/members/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((PutMemberAnswer).self)
    }

    /// Where a sign-in stands, for a program that holds its secret.
    public static func readSignInTransaction(over http: any Odin.RawHTTP, body p_body: ReadSignInTransactionBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/transaction")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Make an account. The answer is the same for every address.
    public static func register(over http: any Odin.RawHTTP, body p_body: RegisterBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/register")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Delete a client with its sessions and consents. 409 in_use for a first-party or tool client.
    public static func removeClient(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/clients/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Delete a group and its memberships.
    public static func removeGroup(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/groups/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Unlink a provider, unless it is the last way to sign in.
    public static func removeIdentity(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RemoveIdentityBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/identities/\(try Odin.PathValue.encode(p_id))")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Remove a key client that has no key that works. Its id is never used again. An owner or an administrator.
    public static func removeKeyClient(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/key-clients/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove a member and end the sessions. The owner cannot be removed.
    public static func removeMember(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RemoveMemberBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/members/\(try Odin.PathValue.encode(p_id))")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Revoke one of the caller's own keys.
    public static func removeOwnKey(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/keys/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove a passkey, unless it is the last way to sign in.
    public static func removePasskey(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RemovePasskeyBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/passkeys/\(try Odin.PathValue.encode(p_id))")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Remove the time-based code, with a code or right after a sign-in.
    public static func removeTOTP(over http: any Odin.RawHTTP, body p_body: RemoveTOTPBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/me/totp")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Delete an account, as deleteMe does. revoke_keys names installation keys the user made (needs keys.write).
    public static func removeUser(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RemoveUserBody? = nil) async throws {
        var request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        _ = try await http.send(request)
    }

    /// Rename a group.
    public static func renameGroup(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RenameGroupBody) async throws -> HeimdallRaw.Group {
        var request = Odin.RawRequest(method: "PATCH", path: "/heimdall/v1/groups/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Group).self)
    }

    /// Mail the verification link again. The answer is the same whether there is an account or not.
    public static func resendVerification(over http: any Odin.RawHTTP, body p_body: ResendVerificationBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/register/resend")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Set a new password; every session of the user ends.
    public static func resetPassword(over http: any Odin.RawHTTP, body p_body: ResetPasswordBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/password/reset")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Revoke a key. Safe to repeat. A signed-in member with heimdall.keys.write.
    public static func revokeKey(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/keys/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// End the session of a refresh token.
    /// A confidential client proves its secret by HTTP Basic or by client_secret.
    public static func revokeToken(over http: any Odin.RawHTTP, body p_body: RevokeTokenBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/revoke")
        var form: [Foundation.URLQueryItem] = []
        if let v = p_body.clientId { form.append(Foundation.URLQueryItem(name: "client_id", value: v)) }
        if let v = p_body.clientSecret { form.append(Foundation.URLQueryItem(name: "client_secret", value: v)) }
        form.append(Foundation.URLQueryItem(name: "token", value: p_body.token))
        if let v = p_body.tokenTypeHint { form.append(Foundation.URLQueryItem(name: "token_type_hint", value: v)) }
        request.body = Odin.RawBody.form(form)
        _ = try await http.send(request)
    }

    /// Revoke a key of the user.
    public static func revokeUserKey(over http: any Odin.RawHTTP, id p_id: Swift.String, key p_key: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))/keys/\(try Odin.PathValue.encode(p_key))")
        _ = try await http.send(request)
    }

    /// Mail a code to an address. The answer is the same for every address.
    public static func sendEmailCode(over http: any Odin.RawHTTP, body p_body: SendEmailCodeBody) async throws {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/email-code/send")
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// The caller's own account.
    public static func showMe(over http: any Odin.RawHTTP) async throws -> ShowMeAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me")
        return try await http.send(request).json((ShowMeAnswer).self)
    }

    /// When the person last proved who they are, and what they can prove it with again.
    public static func showProof(over http: any Odin.RawHTTP) async throws -> ShowProofAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/me/proof")
        return try await http.send(request).json((ShowProofAnswer).self)
    }

    /// One user.
    public static func showUser(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HeimdallRaw.User {
        let request = Odin.RawRequest(method: "GET", path: "/heimdall/v1/users/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HeimdallRaw.User).self)
    }

    /// Sign in with an address and a password.
    public static func signInWithPassword(over http: any Odin.RawHTTP, body p_body: SignInWithPasswordBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/password")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Start a sign-in of a client that signs users in directly.
    public static func startSignIn(over http: any Odin.RawHTTP, body p_body: StartSignInBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/start")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Fetch the discovery document and the keys.
    public static func testProvider(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> TestProviderAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/providers/\(try Odin.PathValue.encode(p_id))/test")
        return try await http.send(request).json((TestProviderAnswer).self)
    }

    /// The owner, after a sign-in less than 10 minutes old, hands the role on and becomes admin.
    public static func transferOwner(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: TransferOwnerBody) async throws {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/members/transfer-owner", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        _ = try await http.send(request)
    }

    /// Use the link that verifies an address. It needs proof: the cookie or secret of the registration, the password, or for a change of address the signed-in user (token or browser cookie). Without it 403 password_required and the link stays good.
    public static func verifyAddress(over http: any Odin.RawHTTP, body p_body: VerifyAddressBody) async throws -> HeimdallRaw.Transaction? {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/register/verify")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).jsonOrNothing((HeimdallRaw.Transaction).self)
    }

    /// Pass the first factor with the mailed code.
    public static func verifyEmailCode(over http: any Odin.RawHTTP, body p_body: VerifyEmailCodeBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/email-code/verify")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }

    /// Pass the first factor with a passkey. credential is a PublicKeyCredential as JSON.
    public static func verifyPasskey(over http: any Odin.RawHTTP, body p_body: VerifyPasskeyBody) async throws -> HeimdallRaw.Transaction {
        var request = Odin.RawRequest(method: "POST", path: "/heimdall/v1/signin/passkey/verify")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HeimdallRaw.Transaction).self)
    }
}
