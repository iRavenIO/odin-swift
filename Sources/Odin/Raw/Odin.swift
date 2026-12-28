// Made by Scripts/gen.swift from api/odin.yaml. Do not edit.
import Foundation

public enum OdinRaw {
    /// Who caused an event. Left out when nobody did.
    public struct Actor: Odin.RawModel {
        public var id: Swift.String
        public var kind: Swift.String
        public init(id v_id: Swift.String, kind v_kind: Swift.String) {
            self.id = v_id
            self.kind = v_kind
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case id = "id"
            case kind = "kind"
        }
    }

    public struct Alert: Odin.RawModel {
        public var acknowledgedBy: Swift.String?
        public var count: Swift.Int
        /// Ids, numbers, switches and names only.
        public var data: [Swift.String: Odin.JSONValue]
        public var firstAt: Swift.String
        public var id: Swift.String
        /// The console has its words, keyed by this.
        public var key: Swift.String
        public var lastAt: Swift.String
        public var product: Swift.String
        public var severity: Severity
        public var state: State
        public init(acknowledgedBy v_acknowledgedBy: Swift.String?, count v_count: Swift.Int, data v_data: [Swift.String: Odin.JSONValue], firstAt v_firstAt: Swift.String, id v_id: Swift.String, key v_key: Swift.String, lastAt v_lastAt: Swift.String, product v_product: Swift.String, severity v_severity: Severity, state v_state: State) {
            self.acknowledgedBy = v_acknowledgedBy
            self.count = v_count
            self.data = v_data
            self.firstAt = v_firstAt
            self.id = v_id
            self.key = v_key
            self.lastAt = v_lastAt
            self.product = v_product
            self.severity = v_severity
            self.state = v_state
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case acknowledgedBy = "acknowledged_by"
            case count = "count"
            case data = "data"
            case firstAt = "first_at"
            case id = "id"
            case key = "key"
            case lastAt = "last_at"
            case product = "product"
            case severity = "severity"
            case state = "state"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(acknowledgedBy, forKey: .acknowledgedBy)
            try c.encode(count, forKey: .count)
            try c.encode(data, forKey: .data)
            try c.encode(firstAt, forKey: .firstAt)
            try c.encode(id, forKey: .id)
            try c.encode(key, forKey: .key)
            try c.encode(lastAt, forKey: .lastAt)
            try c.encode(product, forKey: .product)
            try c.encode(severity, forKey: .severity)
            try c.encode(state, forKey: .state)
        }
        public struct Severity: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let info = Self(rawValue: "info")
            public static let warning = Self(rawValue: "warning")
            public static let critical = Self(rawValue: "critical")
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let `open` = Self(rawValue: "open")
            public static let acknowledged = Self(rawValue: "acknowledged")
            public static let closed = Self(rawValue: "closed")
        }
    }

    public struct AlertPage: Odin.RawModel {
        public var alerts: [OdinRaw.Alert]
        public var nextCursor: Swift.String?
        public init(alerts v_alerts: [OdinRaw.Alert], nextCursor v_nextCursor: Swift.String?) {
            self.alerts = v_alerts
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case alerts = "alerts"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(alerts, forKey: .alerts)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct CheckAddressAnswer: Odin.RawModel {
        public var ok: Swift.Bool
        public init(ok v_ok: Swift.Bool) {
            self.ok = v_ok
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ok = "ok"
        }
    }

    public struct ConfirmStepAnswer: Odin.RawModel {
        public var steps: [Swift.String: OdinRaw.Step]
        public init(steps v_steps: [Swift.String: OdinRaw.Step]) {
            self.steps = v_steps
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case steps = "steps"
        }
    }

    public struct ConfirmStepBody: Odin.RawModel {
        public var done: Swift.Bool
        public init(done v_done: Swift.Bool) {
            self.done = v_done
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case done = "done"
        }
    }

    public struct ConfirmStepStep: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let keyServiceWarning = Self(rawValue: "key_service_warning")
        public static let brand = Self(rawValue: "brand")
    }

    public struct Document: Odin.RawModel {
        public var empty: Swift.Bool
        public var label: Swift.String
        public var mediaType: Swift.String
        public var name: Swift.String
        public var size: Swift.Int
        public var updatedAt: Swift.String?
        public var updatedBy: Swift.String?
        public var version: Swift.Int
        public init(empty v_empty: Swift.Bool, label v_label: Swift.String, mediaType v_mediaType: Swift.String, name v_name: Swift.String, size v_size: Swift.Int, updatedAt v_updatedAt: Swift.String?, updatedBy v_updatedBy: Swift.String?, version v_version: Swift.Int) {
            self.empty = v_empty
            self.label = v_label
            self.mediaType = v_mediaType
            self.name = v_name
            self.size = v_size
            self.updatedAt = v_updatedAt
            self.updatedBy = v_updatedBy
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case empty = "empty"
            case label = "label"
            case mediaType = "media_type"
            case name = "name"
            case size = "size"
            case updatedAt = "updated_at"
            case updatedBy = "updated_by"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(empty, forKey: .empty)
            try c.encode(label, forKey: .label)
            try c.encode(mediaType, forKey: .mediaType)
            try c.encode(name, forKey: .name)
            try c.encode(size, forKey: .size)
            try c.encode(updatedAt, forKey: .updatedAt)
            try c.encode(updatedBy, forKey: .updatedBy)
            try c.encode(version, forKey: .version)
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
            public var requestId: Swift.String
            public init(code v_code: Swift.String, details v_details: [Swift.String: Odin.JSONValue]? = nil, message v_message: Swift.String, requestId v_requestId: Swift.String) {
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

    public struct Event: Odin.RawModel {
        public var actor: OdinRaw.Actor?
        public var at: Swift.String
        /// The data of the message, as its publisher wrote it
        public var data: Odin.JSONValue
        public var id: Swift.String
        public var type: Swift.String
        public init(actor v_actor: OdinRaw.Actor? = nil, at v_at: Swift.String, data v_data: Odin.JSONValue, id v_id: Swift.String, type v_type: Swift.String) {
            self.actor = v_actor
            self.at = v_at
            self.data = v_data
            self.id = v_id
            self.type = v_type
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case actor = "actor"
            case at = "at"
            case data = "data"
            case id = "id"
            case type = "type"
        }
    }

    public struct EventPage: Odin.RawModel {
        public var events: [OdinRaw.Event]
        public var nextCursor: Swift.String?
        public init(events v_events: [OdinRaw.Event], nextCursor v_nextCursor: Swift.String?) {
            self.events = v_events
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case events = "events"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(events, forKey: .events)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct FinishInstallationAnswer: Odin.RawModel {
        public var state: State
        public init(state v_state: State) {
            self.state = v_state
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case state = "state"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let installed = Self(rawValue: "installed")
        }
    }

    public struct GetBrandAnswer: Odin.RawModel {
        public var color: Swift.String?
        /// Shown on dark grounds; without it the first logo is used. Empty when there is none.
        public var logoDarkUrl: Swift.String?
        public var logoUrl: Swift.String?
        public var name: Swift.String?
        public init(color v_color: Swift.String? = nil, logoDarkUrl v_logoDarkUrl: Swift.String? = nil, logoUrl v_logoUrl: Swift.String? = nil, name v_name: Swift.String? = nil) {
            self.color = v_color
            self.logoDarkUrl = v_logoDarkUrl
            self.logoUrl = v_logoUrl
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case color = "color"
            case logoDarkUrl = "logo_dark_url"
            case logoUrl = "logo_url"
            case name = "name"
        }
    }

    public struct Installation: Odin.RawModel {
        /// The products that are on.
        public var products: [ProductsItem]
        public var requiredMissing: [Swift.String]?
        public var state: State
        public var steps: [Swift.String: OdinRaw.Step]?
        /// For a member, while an upgrade runs.
        public var upgrade: Upgrade?
        public var version: Swift.String
        public init(products v_products: [ProductsItem], requiredMissing v_requiredMissing: [Swift.String]? = nil, state v_state: State, steps v_steps: [Swift.String: OdinRaw.Step]? = nil, upgrade v_upgrade: Upgrade? = nil, version v_version: Swift.String) {
            self.products = v_products
            self.requiredMissing = v_requiredMissing
            self.state = v_state
            self.steps = v_steps
            self.upgrade = v_upgrade
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case products = "products"
            case requiredMissing = "required_missing"
            case state = "state"
            case steps = "steps"
            case upgrade = "upgrade"
            case version = "version"
        }
        public struct ProductsItem: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let heimdall = Self(rawValue: "heimdall")
            public static let odin = Self(rawValue: "odin")
            public static let huginn = Self(rawValue: "huginn")
            public static let saga = Self(rawValue: "saga")
            public static let muninn = Self(rawValue: "muninn")
            public static let vor = Self(rawValue: "vor")
            public static let yggdrasil = Self(rawValue: "yggdrasil")
            public static let draupnir = Self(rawValue: "draupnir")
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let fresh = Self(rawValue: "fresh")
            public static let setup = Self(rawValue: "setup")
            public static let installed = Self(rawValue: "installed")
        }
        /// For a member, while an upgrade runs.
        public struct Upgrade: Odin.RawModel {
            public var finishing: [FinishingItem]
            public var services: [ServicesItem]
            public var step: Step
            public var to: Swift.String
            public init(finishing v_finishing: [FinishingItem], services v_services: [ServicesItem], step v_step: Step, to v_to: Swift.String) {
                self.finishing = v_finishing
                self.services = v_services
                self.step = v_step
                self.to = v_to
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case finishing = "finishing"
                case services = "services"
                case step = "step"
                case to = "to"
            }
            public struct FinishingItem: Odin.RawModel {
                public var done: Swift.Int
                public var product: Swift.String
                public var state: State
                public var total: Swift.Int
                public init(done v_done: Swift.Int, product v_product: Swift.String, state v_state: State, total v_total: Swift.Int) {
                    self.done = v_done
                    self.product = v_product
                    self.state = v_state
                    self.total = v_total
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case done = "done"
                    case product = "product"
                    case state = "state"
                    case total = "total"
                }
                public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let waiting = Self(rawValue: "waiting")
                    public static let running = Self(rawValue: "running")
                    public static let failed = Self(rawValue: "failed")
                    public static let done = Self(rawValue: "done")
                }
            }
            public struct ServicesItem: Odin.RawModel {
                public var copies: Swift.Int
                public var onNew: Swift.Int
                public var product: Swift.String
                public var service: Swift.String
                public init(copies v_copies: Swift.Int, onNew v_onNew: Swift.Int, product v_product: Swift.String, service v_service: Swift.String) {
                    self.copies = v_copies
                    self.onNew = v_onNew
                    self.product = v_product
                    self.service = v_service
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case copies = "copies"
                    case onNew = "on_new"
                    case product = "product"
                    case service = "service"
                }
            }
            public struct Step: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let roll = Self(rawValue: "roll")
                public static let finish = Self(rawValue: "finish")
            }
        }
    }

    public struct LastTest: Odin.RawModel {
        public var at: Swift.String
        public var cause: Cause?
        public var ok: Swift.Bool
        public init(at v_at: Swift.String, cause v_cause: Cause? = nil, ok v_ok: Swift.Bool) {
            self.at = v_at
            self.cause = v_cause
            self.ok = v_ok
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case cause = "cause"
            case ok = "ok"
        }
        public struct Cause: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let noAddress = Self(rawValue: "no_address")
            public static let refused = Self(rawValue: "refused")
            public static let wrongCredentials = Self(rawValue: "wrong_credentials")
            public static let timeout = Self(rawValue: "timeout")
            public static let notAllowed = Self(rawValue: "not_allowed")
            public static let failed = Self(rawValue: "failed")
        }
    }

    public struct Limits: Odin.RawModel {
        public var allowed: [Swift.String]?
        public var format: Swift.String?
        public var max: Swift.Int?
        public var maxItems: Swift.Int?
        public var min: Swift.Int?
        public init(allowed v_allowed: [Swift.String]?, format v_format: Swift.String?, max v_max: Swift.Int?, maxItems v_maxItems: Swift.Int?, min v_min: Swift.Int?) {
            self.allowed = v_allowed
            self.format = v_format
            self.max = v_max
            self.maxItems = v_maxItems
            self.min = v_min
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allowed = "allowed"
            case format = "format"
            case max = "max"
            case maxItems = "max_items"
            case min = "min"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(allowed, forKey: .allowed)
            try c.encode(format, forKey: .format)
            try c.encode(max, forKey: .max)
            try c.encode(maxItems, forKey: .maxItems)
            try c.encode(min, forKey: .min)
        }
    }

    public struct ListAlertsState: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let `open` = Self(rawValue: "open")
        public static let acknowledged = Self(rawValue: "acknowledged")
        public static let closed = Self(rawValue: "closed")
    }

    public struct ListDocumentVersionsAnswer: Odin.RawModel {
        public var versions: [OdinRaw.Document]
        public init(versions v_versions: [OdinRaw.Document]) {
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case versions = "versions"
        }
    }

    public struct ListDocumentsAnswer: Odin.RawModel {
        public var documents: [OdinRaw.Document]
        public init(documents v_documents: [OdinRaw.Document]) {
            self.documents = v_documents
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case documents = "documents"
        }
    }

    public struct ListWebhookDeliveriesAnswer: Odin.RawModel {
        public var deliveries: [OdinRaw.WebhookDelivery]
        public init(deliveries v_deliveries: [OdinRaw.WebhookDelivery]) {
            self.deliveries = v_deliveries
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case deliveries = "deliveries"
        }
    }

    public struct ListWebhooksAnswer: Odin.RawModel {
        public var webhooks: [OdinRaw.Webhook]
        public init(webhooks v_webhooks: [OdinRaw.Webhook]) {
            self.webhooks = v_webhooks
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case webhooks = "webhooks"
        }
    }

    public struct NewWebhookSecretAnswer: Odin.RawModel {
        public var secret: Swift.String
        public init(secret v_secret: Swift.String) {
            self.secret = v_secret
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case secret = "secret"
        }
    }

    public struct PingInstallationAnswer: Odin.RawModel {
        public var value: Swift.String
        public init(value v_value: Swift.String) {
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case value = "value"
        }
    }

    public struct Product: Odin.RawModel {
        /// Whether the installation has the product
        public var enabled: Swift.Bool
        public init(enabled v_enabled: Swift.Bool) {
            self.enabled = v_enabled
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
        }
    }

    /// The optional products by name. More can come.
    public struct Products: Odin.RawModel {
        public var brokkr: OdinRaw.Product
        public var forseti: OdinRaw.Product
        public init(brokkr v_brokkr: OdinRaw.Product, forseti v_forseti: OdinRaw.Product) {
            self.brokkr = v_brokkr
            self.forseti = v_forseti
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case brokkr = "brokkr"
            case forseti = "forseti"
        }
    }

    public struct Resource: Odin.RawModel {
        /// A secret field is only {"is_set": true or false}.
        public var fields: [Swift.String: Odin.JSONValue]
        public var kind: Kind
        public var lastTest: OdinRaw.LastTest?
        public var name: Swift.String
        public var status: Status
        public init(fields v_fields: [Swift.String: Odin.JSONValue], kind v_kind: Kind, lastTest v_lastTest: OdinRaw.LastTest?, name v_name: Swift.String, status v_status: Status) {
            self.fields = v_fields
            self.kind = v_kind
            self.lastTest = v_lastTest
            self.name = v_name
            self.status = v_status
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case fields = "fields"
            case kind = "kind"
            case lastTest = "last_test"
            case name = "name"
            case status = "status"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(fields, forKey: .fields)
            try c.encode(kind, forKey: .kind)
            try c.encode(lastTest, forKey: .lastTest)
            try c.encode(name, forKey: .name)
            try c.encode(status, forKey: .status)
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let boot = Self(rawValue: "boot")
            public static let setting = Self(rawValue: "setting")
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let ok = Self(rawValue: "ok")
            public static let unset = Self(rawValue: "unset")
            public static let failing = Self(rawValue: "failing")
        }
    }

    /// The fields of the resource by their names. A boot resource takes none.
    public typealias ResourceFields = [Swift.String: Odin.JSONValue]

    public struct ResourceList: Odin.RawModel {
        public var resources: [OdinRaw.Resource]
        public init(resources v_resources: [OdinRaw.Resource]) {
            self.resources = v_resources
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case resources = "resources"
        }
    }

    public struct ResourceTest: Odin.RawModel {
        public var notes: [Swift.String: Odin.JSONValue]
        public var ok: Swift.Bool
        public init(notes v_notes: [Swift.String: Odin.JSONValue], ok v_ok: Swift.Bool) {
            self.notes = v_notes
            self.ok = v_ok
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case notes = "notes"
            case ok = "ok"
        }
    }

    public struct Setting: Odin.RawModel {
        public var `default`: Odin.JSONValue
        public var isSet: Swift.Bool
        public var limits: OdinRaw.Limits
        public var locked: Swift.Bool
        public var name: Swift.String
        public var product: Swift.String
        public var type: TypeValue
        public var updatedAt: Swift.String?
        public var updatedBy: Swift.String?
        public var value: Odin.JSONValue
        public var version: Swift.Int
        public var writeRole: WriteRole
        public init(`default` v_default: Odin.JSONValue, isSet v_isSet: Swift.Bool, limits v_limits: OdinRaw.Limits, locked v_locked: Swift.Bool, name v_name: Swift.String, product v_product: Swift.String, type v_type: TypeValue, updatedAt v_updatedAt: Swift.String?, updatedBy v_updatedBy: Swift.String?, value v_value: Odin.JSONValue, version v_version: Swift.Int, writeRole v_writeRole: WriteRole) {
            self.`default` = v_default
            self.isSet = v_isSet
            self.limits = v_limits
            self.locked = v_locked
            self.name = v_name
            self.product = v_product
            self.type = v_type
            self.updatedAt = v_updatedAt
            self.updatedBy = v_updatedBy
            self.value = v_value
            self.version = v_version
            self.writeRole = v_writeRole
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case `default` = "default"
            case isSet = "is_set"
            case limits = "limits"
            case locked = "locked"
            case name = "name"
            case product = "product"
            case type = "type"
            case updatedAt = "updated_at"
            case updatedBy = "updated_by"
            case value = "value"
            case version = "version"
            case writeRole = "write_role"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(`default`, forKey: .`default`)
            try c.encode(isSet, forKey: .isSet)
            try c.encode(limits, forKey: .limits)
            try c.encode(locked, forKey: .locked)
            try c.encode(name, forKey: .name)
            try c.encode(product, forKey: .product)
            try c.encode(type, forKey: .type)
            try c.encode(updatedAt, forKey: .updatedAt)
            try c.encode(updatedBy, forKey: .updatedBy)
            try c.encode(value, forKey: .value)
            try c.encode(version, forKey: .version)
            try c.encode(writeRole, forKey: .writeRole)
        }
        public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let bool = Self(rawValue: "bool")
            public static let number = Self(rawValue: "number")
            public static let text = Self(rawValue: "text")
            public static let list = Self(rawValue: "list")
            public static let map = Self(rawValue: "map")
            public static let secret = Self(rawValue: "secret")
        }
        public struct WriteRole: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let admin = Self(rawValue: "admin")
            public static let owner = Self(rawValue: "owner")
        }
    }

    public struct SettingList: Odin.RawModel {
        public var settings: [OdinRaw.Setting]
        public init(settings v_settings: [OdinRaw.Setting]) {
            self.settings = v_settings
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case settings = "settings"
        }
    }

    public struct SettingWrite: Odin.RawModel {
        public var ifVersion: Swift.Int
        public var value: Odin.JSONValue
        public init(ifVersion v_ifVersion: Swift.Int, value v_value: Odin.JSONValue) {
            self.ifVersion = v_ifVersion
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ifVersion = "if_version"
            case value = "value"
        }
    }

    public struct Step: Odin.RawModel {
        public var at: Swift.String?
        public var done: Swift.Bool
        /// set by the deployment
        public var locked: Swift.Bool
        public init(at v_at: Swift.String?, done v_done: Swift.Bool, locked v_locked: Swift.Bool) {
            self.at = v_at
            self.done = v_done
            self.locked = v_locked
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case done = "done"
            case locked = "locked"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(at, forKey: .at)
            try c.encode(done, forKey: .done)
            try c.encode(locked, forKey: .locked)
        }
    }

    public struct TestWebhookAnswer: Odin.RawModel {
        public var durationMs: Swift.Int
        public var status: Swift.Int
        public init(durationMs v_durationMs: Swift.Int, status v_status: Swift.Int) {
            self.durationMs = v_durationMs
            self.status = v_status
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case durationMs = "duration_ms"
            case status = "status"
        }
    }

    public struct Webhook: Odin.RawModel {
        public var createdAt: Swift.String
        /// Who made it, or last changed its address or switched it on.
        public var createdBy: Swift.String
        public var enabled: Swift.Bool
        public var failingSince: Swift.String?
        public var id: Swift.String
        /// The address was written by somebody with odin.settings.write, so a private one is called while odin.net.allow_private is on.
        public var mayReachInside: Swift.Bool
        /// Only in the answer that made the endpoint.
        public var secret: Swift.String?
        public var types: [Swift.String]
        public var url: Swift.String
        /// True when url holds only the scheme and the host, for a caller without odin.webhooks.write.
        public var urlShortened: Swift.Bool
        public var version: Swift.Int
        public init(createdAt v_createdAt: Swift.String, createdBy v_createdBy: Swift.String, enabled v_enabled: Swift.Bool, failingSince v_failingSince: Swift.String?, id v_id: Swift.String, mayReachInside v_mayReachInside: Swift.Bool, secret v_secret: Swift.String? = nil, types v_types: [Swift.String], url v_url: Swift.String, urlShortened v_urlShortened: Swift.Bool, version v_version: Swift.Int) {
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.enabled = v_enabled
            self.failingSince = v_failingSince
            self.id = v_id
            self.mayReachInside = v_mayReachInside
            self.secret = v_secret
            self.types = v_types
            self.url = v_url
            self.urlShortened = v_urlShortened
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case createdBy = "created_by"
            case enabled = "enabled"
            case failingSince = "failing_since"
            case id = "id"
            case mayReachInside = "may_reach_inside"
            case secret = "secret"
            case types = "types"
            case url = "url"
            case urlShortened = "url_shortened"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(createdBy, forKey: .createdBy)
            try c.encode(enabled, forKey: .enabled)
            try c.encode(failingSince, forKey: .failingSince)
            try c.encode(id, forKey: .id)
            try c.encode(mayReachInside, forKey: .mayReachInside)
            try c.encodeIfPresent(secret, forKey: .secret)
            try c.encode(types, forKey: .types)
            try c.encode(url, forKey: .url)
            try c.encode(urlShortened, forKey: .urlShortened)
            try c.encode(version, forKey: .version)
        }
    }

    public struct WebhookChange: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var types: [Swift.String]?
        public var url: Swift.String?
        public var version: Swift.Int
        public init(enabled v_enabled: Swift.Bool? = nil, types v_types: [Swift.String]? = nil, url v_url: Swift.String? = nil, version v_version: Swift.Int) {
            self.enabled = v_enabled
            self.types = v_types
            self.url = v_url
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case types = "types"
            case url = "url"
            case version = "version"
        }
    }

    public struct WebhookDelivery: Odin.RawModel {
        public var at: Swift.String
        /// 0 for a caller without odin.settings.write when the webhook may reach inside.
        public var durationMs: Swift.Int
        public var id: Swift.String
        /// 0 when nothing answered.
        public var status: Swift.Int
        public var tries: Swift.Int
        public init(at v_at: Swift.String, durationMs v_durationMs: Swift.Int, id v_id: Swift.String, status v_status: Swift.Int, tries v_tries: Swift.Int) {
            self.at = v_at
            self.durationMs = v_durationMs
            self.id = v_id
            self.status = v_status
            self.tries = v_tries
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case durationMs = "duration_ms"
            case id = "id"
            case status = "status"
            case tries = "tries"
        }
    }

    public struct WebhookNew: Odin.RawModel {
        public var types: [Swift.String]
        public var url: Swift.String
        public init(types v_types: [Swift.String], url v_url: Swift.String) {
            self.types = v_types
            self.url = v_url
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case types = "types"
            case url = "url"
        }
    }

    /// Acknowledges an open alert. Of one that is acknowledged or closed nothing changes. Needs odin.alerts.write.
    public static func acknowledgeAlert(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> OdinRaw.Alert {
        let request = Odin.RawRequest(method: "POST", path: "/odin/v1/alerts/\(try Odin.PathValue.encode(p_id))/acknowledge")
        return try await http.send(request).json((OdinRaw.Alert).self)
    }

    /// Changes the address, the types or the switch over the version that was read. Switching on clears failing_since. Needs odin.webhooks.write, and a recent proof unless it only switches off or changes nothing.
    public static func changeWebhook(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: OdinRaw.WebhookChange) async throws -> OdinRaw.Webhook {
        var request = Odin.RawRequest(method: "PATCH", path: "/odin/v1/webhooks/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OdinRaw.Webhook).self)
    }

    /// Asks this installation through its public address. Owner only.
    public static func checkAddress(over http: any Odin.RawHTTP) async throws -> CheckAddressAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/odin/v1/install/check-address")
        return try await http.send(request).json((CheckAddressAnswer).self)
    }

    /// Confirms a step that is only a confirmation. Owner only.
    public static func confirmStep(over http: any Odin.RawHTTP, step p_step: ConfirmStepStep, body p_body: ConfirmStepBody) async throws -> ConfirmStepAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/odin/v1/install/steps/\(try Odin.PathValue.encode(p_step.rawValue))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ConfirmStepAnswer).self)
    }

    /// Makes an endpoint. The secret is in this answer only. Needs odin.webhooks.write and a recent proof, as PUT of a setting does.
    public static func createWebhook(over http: any Odin.RawHTTP, body p_body: OdinRaw.WebhookNew) async throws -> OdinRaw.Webhook {
        var request = Odin.RawRequest(method: "POST", path: "/odin/v1/webhooks")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OdinRaw.Webhook).self)
    }

    /// Takes a setting back to its default. Needs odin.settings.write and the write_role of the setting. Of a resource (odin.resource.*) only the field that switches it off is taken back, endpoint of a store and host of mail; every other field answers 403 forbidden. A recent proof is asked for as by PUT.
    public static func deleteSetting(over http: any Odin.RawHTTP, name p_name: Swift.String, ifVersion p_ifVersion: Swift.Int) async throws -> OdinRaw.Setting {
        var query: [Foundation.URLQueryItem] = []
        query.append(Foundation.URLQueryItem(name: "if_version", value: Swift.String(p_ifVersion)))
        let request = Odin.RawRequest(method: "DELETE", path: "/odin/v1/settings/\(try Odin.PathValue.encode(p_name))", query: query)
        return try await http.send(request).json((OdinRaw.Setting).self)
    }

    /// Removes an endpoint and the list of its deliveries. Needs odin.webhooks.write and a recent proof.
    public static func deleteWebhook(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/odin/v1/webhooks/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Empties a document. Its version rises. Needs odin.documents.write.
    /// - ifMatch:
    /// The version that was read, in quotes; "0" for a document never written.
    /// - above:
    /// The new version is one more than the larger of the present one and this number. For an installation that was restored from an old copy.
    public static func emptyDocument(over http: any Odin.RawHTTP, name p_name: Swift.String, ifMatch p_ifMatch: Swift.String, above p_above: Swift.Int? = nil) async throws -> OdinRaw.Document {
        var query: [Foundation.URLQueryItem] = []
        if let p_above { query.append(Foundation.URLQueryItem(name: "above", value: Swift.String(p_above))) }
        var headers: [Swift.String: Swift.String] = [:]
        headers["If-Match"] = p_ifMatch
        let request = Odin.RawRequest(method: "DELETE", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))", query: query, headers: headers)
        return try await http.send(request).json((OdinRaw.Document).self)
    }

    /// Moves to installed. Owner only.
    public static func finishInstallation(over http: any Odin.RawHTTP) async throws -> FinishInstallationAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/odin/v1/install/finish")
        return try await http.send(request).json((FinishInstallationAnswer).self)
    }

    /// The installation's name, logos and colour. Public, cacheable for 60 seconds.
    public static func getBrand(over http: any Odin.RawHTTP) async throws -> GetBrandAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/brand")
        return try await http.send(request).json((GetBrandAnswer).self)
    }

    /// The state of the installation; for the signed-in owner also each step. Public.
    public static func getInstallation(over http: any Odin.RawHTTP) async throws -> OdinRaw.Installation {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/install")
        return try await http.send(request).json((OdinRaw.Installation).self)
    }

    /// The public settings of the portal, without their prefix. Public, cacheable for 60 seconds.
    public static func getPortal(over http: any Odin.RawHTTP) async throws -> [Swift.String: Odin.JSONValue] {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/portal")
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Which optional products are on. Public, cacheable for 5 minutes. Only a false that was read means off; an answer that cannot be read means unknown, and a client that enforces policy must then close.
    public static func getProducts(over http: any Odin.RawHTTP) async throws -> OdinRaw.Products {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/products")
        return try await http.send(request).json((OdinRaw.Products).self)
    }

    /// One setting. Needs odin.settings.read.
    public static func getSetting(over http: any Odin.RawHTTP, name p_name: Swift.String) async throws -> OdinRaw.Setting {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/settings/\(try Odin.PathValue.encode(p_name))")
        return try await http.send(request).json((OdinRaw.Setting).self)
    }

    /// The alerts: the open ones first, then the newest. An alert that changes its state between two pages can be on both or on neither. Needs odin.alerts.read.
    /// - cursor:
    /// next_cursor of the page before.
    /// - limit:
    /// The most alerts of a page, 50 by default.
    public static func listAlerts(over http: any Odin.RawHTTP, state p_state: ListAlertsState? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> OdinRaw.AlertPage {
        var query: [Foundation.URLQueryItem] = []
        if let p_state { query.append(Foundation.URLQueryItem(name: "state", value: p_state.rawValue)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/alerts", query: query)
        return try await http.send(request).json((OdinRaw.AlertPage).self)
    }

    /// The last ten versions of a document, the newest first. Needs odin.documents.write.
    public static func listDocumentVersions(over http: any Odin.RawHTTP, name p_name: Swift.String) async throws -> ListDocumentVersionsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))/versions")
        return try await http.send(request).json((ListDocumentVersionsAnswer).self)
    }

    /// The documents that the deployment names. Needs odin.documents.write.
    public static func listDocuments(over http: any Odin.RawHTTP) async throws -> ListDocumentsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents")
        return try await http.send(request).json((ListDocumentsAnswer).self)
    }

    /// The record of events, newest first. Needs odin.events.read.
    /// - type:
    /// The beginning of a type, for example heimdall.user.
    /// - actor:
    /// The id of who caused the event.
    /// - id:
    /// An id that is anywhere in the data.
    /// - from:
    /// The oldest time, RFC 3339. By default 24 hours before to. At most 31 days before to.
    /// - to:
    /// The newest time, RFC 3339. By default now.
    /// - cursor:
    /// next_cursor of the page before.
    /// - limit:
    /// The most events of a page, 50 by default.
    public static func listEvents(over http: any Odin.RawHTTP, type p_type: Swift.String? = nil, actor p_actor: Swift.String? = nil, id p_id: Swift.String? = nil, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> OdinRaw.EventPage {
        var query: [Foundation.URLQueryItem] = []
        if let p_type { query.append(Foundation.URLQueryItem(name: "type", value: p_type)) }
        if let p_actor { query.append(Foundation.URLQueryItem(name: "actor", value: p_actor)) }
        if let p_id { query.append(Foundation.URLQueryItem(name: "id", value: p_id)) }
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/events", query: query)
        return try await http.send(request).json((OdinRaw.EventPage).self)
    }

    /// Every outside system with its fields and status. Needs odin.settings.read.
    public static func listResources(over http: any Odin.RawHTTP) async throws -> OdinRaw.ResourceList {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/resources")
        return try await http.send(request).json((OdinRaw.ResourceList).self)
    }

    /// Every setting of a product, or of every product. Needs odin.settings.read.
    public static func listSettings(over http: any Odin.RawHTTP, product p_product: Swift.String? = nil) async throws -> OdinRaw.SettingList {
        var query: [Foundation.URLQueryItem] = []
        if let p_product { query.append(Foundation.URLQueryItem(name: "product", value: p_product)) }
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/settings", query: query)
        return try await http.send(request).json((OdinRaw.SettingList).self)
    }

    /// The last 100 calls, newest first. Needs odin.webhooks.read.
    public static func listWebhookDeliveries(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> ListWebhookDeliveriesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/webhooks/\(try Odin.PathValue.encode(p_id))/deliveries")
        return try await http.send(request).json((ListWebhookDeliveriesAnswer).self)
    }

    /// The webhook endpoints. Needs odin.webhooks.read.
    public static func listWebhooks(over http: any Odin.RawHTTP) async throws -> ListWebhooksAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/webhooks")
        return try await http.send(request).json((ListWebhooksAnswer).self)
    }

    /// Replaces the secret. The old one stops at once. Needs odin.webhooks.write and a recent proof.
    public static func newWebhookSecret(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> NewWebhookSecretAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/odin/v1/webhooks/\(try Odin.PathValue.encode(p_id))/secret")
        return try await http.send(request).json((NewWebhookSecretAnswer).self)
    }

    /// The value kept for n, for the check of the address. Public.
    public static func pingInstallation(over http: any Odin.RawHTTP, n p_n: Swift.String) async throws -> PingInstallationAnswer {
        var query: [Foundation.URLQueryItem] = []
        query.append(Foundation.URLQueryItem(name: "n", value: p_n))
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/install/ping", query: query)
        return try await http.send(request).json((PingInstallationAnswer).self)
    }

    /// Writes the content of a document, up to 256 KiB. Needs odin.documents.write.
    /// - ifMatch:
    /// The version that was read, in quotes; "0" for a document never written.
    /// - above:
    /// The new version is one more than the larger of the present one and this number. For an installation that was restored from an old copy.
    public static func putDocument(over http: any Odin.RawHTTP, name p_name: Swift.String, ifMatch p_ifMatch: Swift.String, above p_above: Swift.Int? = nil, body p_body: Foundation.Data) async throws -> OdinRaw.Document {
        var query: [Foundation.URLQueryItem] = []
        if let p_above { query.append(Foundation.URLQueryItem(name: "above", value: Swift.String(p_above))) }
        var headers: [Swift.String: Swift.String] = [:]
        headers["If-Match"] = p_ifMatch
        var request = Odin.RawRequest(method: "PUT", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))", query: query, headers: headers)
        request.body = Odin.RawBody.bytes(p_body, as: "application/octet-stream")
        return try await http.send(request).json((OdinRaw.Document).self)
    }

    /// Test, and save only when the test passed. Every field that is not locked; a secret left out stays as it is. Needs odin.resources.write. Needs a recent proof, as PUT of a setting does.
    public static func putResource(over http: any Odin.RawHTTP, name p_name: Swift.String, body p_body: OdinRaw.ResourceFields) async throws -> OdinRaw.Resource {
        var request = Odin.RawRequest(method: "PUT", path: "/odin/v1/resources/\(try Odin.PathValue.encode(p_name))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OdinRaw.Resource).self)
    }

    /// Writes a setting over the version if_version names, 0 for one never written. Needs odin.settings.write and the write_role of the setting. A field of a resource (odin.resource.*) is refused: PUT /odin/v1/resources/{name} writes it. Unless the setting changes only looks or words, this needs a proof of the person less than 10 minutes old: else forbidden with the reason sign_in_again, the route of Heimdall that takes a proof in proof_at and help in words, or with the reason heimdall_too_old when the token cannot say it.
    public static func putSetting(over http: any Odin.RawHTTP, name p_name: Swift.String, body p_body: OdinRaw.SettingWrite) async throws -> OdinRaw.Setting {
        var request = Odin.RawRequest(method: "PUT", path: "/odin/v1/settings/\(try Odin.PathValue.encode(p_name))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OdinRaw.Setting).self)
    }

    /// The content of a document. Every signed-in person may read it, also from an application that the owner marked as own.
    public static func readDocument(over http: any Odin.RawHTTP, name p_name: Swift.String, ifNoneMatch p_ifNoneMatch: Swift.String? = nil) async throws -> Foundation.Data {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_ifNoneMatch { headers["If-None-Match"] = p_ifNoneMatch }
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))", headers: headers)
        return try await http.send(request).body
    }

    /// The content of one version. Needs odin.documents.write.
    public static func readDocumentVersion(over http: any Odin.RawHTTP, name p_name: Swift.String, version p_version: Swift.Int) async throws -> Foundation.Data {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))/versions/\(try Odin.PathValue.encode(Swift.String(p_version)))")
        return try await http.send(request).body
    }

    /// The content of one version. Needs odin.documents.write.
    public static func readDocumentVersion_stream(over http: any Odin.RawHTTP, name p_name: Swift.String, version p_version: Swift.Int) async throws -> Odin.ByteStream {
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))/versions/\(try Odin.PathValue.encode(Swift.String(p_version)))")
        return try await http.stream(request)
    }

    /// The content of a document. Every signed-in person may read it, also from an application that the owner marked as own.
    public static func readDocument_stream(over http: any Odin.RawHTTP, name p_name: Swift.String, ifNoneMatch p_ifNoneMatch: Swift.String? = nil) async throws -> Odin.ByteStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_ifNoneMatch { headers["If-None-Match"] = p_ifNoneMatch }
        let request = Odin.RawRequest(method: "GET", path: "/odin/v1/documents/\(try Odin.PathValue.encode(p_name))", headers: headers)
        return try await http.stream(request)
    }

    /// Test a resource with the fields given; the others are the stored ones. A stored secret is used only for the stored host, port and encryption. Needs odin.settings.write.
    public static func testResource(over http: any Odin.RawHTTP, name p_name: Swift.String, body p_body: OdinRaw.ResourceFields) async throws -> OdinRaw.ResourceTest {
        var request = Odin.RawRequest(method: "POST", path: "/odin/v1/resources/\(try Odin.PathValue.encode(p_name))/test")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OdinRaw.ResourceTest).self)
    }

    /// Sends one event of the type odin.webhook.test now. status is 0 when nothing answered. Needs odin.webhooks.write.
    public static func testWebhook(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> TestWebhookAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/odin/v1/webhooks/\(try Odin.PathValue.encode(p_id))/test")
        return try await http.send(request).json((TestWebhookAnswer).self)
    }
}
