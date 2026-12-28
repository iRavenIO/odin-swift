// Made by Scripts/gen.swift from api/huginn.yaml. Do not edit.
import Foundation

public enum HuginnRaw {
    public struct CallProviderBody: Odin.RawModel {
        public var model: Swift.String
        public var stream: Swift.Bool?
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Odin.JSONValue]
        public init(model v_model: Swift.String, stream v_stream: Swift.Bool? = nil, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
            self.model = v_model
            self.stream = v_stream
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case model = "model"
            case stream = "stream"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.model = try c.decode((Swift.String).self, forKey: .model)
            self.stream = try c.decodeIfPresent((Swift.Bool).self, forKey: .stream)
            self.additional = try Odin.RawFields.read(decoder, besides: ["model", "stream"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(model, forKey: .model)
            try c.encodeIfPresent(stream, forKey: .stream)
            try Odin.RawFields.write(additional, to: encoder, besides: ["model", "stream"])
        }
    }

    public struct CallProviderOdinTrace: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let facts = Self(rawValue: "facts")
        public static let off = Self(rawValue: "off")
    }

    public struct Ceiling: Odin.RawModel {
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var limitCredits: Swift.Int
        /// the limit while the raise is in force, else null
        public var raisedCredits: Swift.Int?
        public var raisedUntil: Swift.String?
        public var subjectId: Swift.String
        public var subjectKind: Swift.String
        public var version: Swift.Int
        public var warnPercent: Swift.Int
        public var window: Swift.String
        public init(enabled v_enabled: Swift.Bool, id v_id: Swift.String, limitCredits v_limitCredits: Swift.Int, raisedCredits v_raisedCredits: Swift.Int?, raisedUntil v_raisedUntil: Swift.String?, subjectId v_subjectId: Swift.String, subjectKind v_subjectKind: Swift.String, version v_version: Swift.Int, warnPercent v_warnPercent: Swift.Int, window v_window: Swift.String) {
            self.enabled = v_enabled
            self.id = v_id
            self.limitCredits = v_limitCredits
            self.raisedCredits = v_raisedCredits
            self.raisedUntil = v_raisedUntil
            self.subjectId = v_subjectId
            self.subjectKind = v_subjectKind
            self.version = v_version
            self.warnPercent = v_warnPercent
            self.window = v_window
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case id = "id"
            case limitCredits = "limit_credits"
            case raisedCredits = "raised_credits"
            case raisedUntil = "raised_until"
            case subjectId = "subject_id"
            case subjectKind = "subject_kind"
            case version = "version"
            case warnPercent = "warn_percent"
            case window = "window"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(enabled, forKey: .enabled)
            try c.encode(id, forKey: .id)
            try c.encode(limitCredits, forKey: .limitCredits)
            try c.encode(raisedCredits, forKey: .raisedCredits)
            try c.encode(raisedUntil, forKey: .raisedUntil)
            try c.encode(subjectId, forKey: .subjectId)
            try c.encode(subjectKind, forKey: .subjectKind)
            try c.encode(version, forKey: .version)
            try c.encode(warnPercent, forKey: .warnPercent)
            try c.encode(window, forKey: .window)
        }
    }

    public struct Cell: Odin.RawModel {
        public var ceiling: Swift.String
        public var held: Swift.Int
        public var limitCredits: Swift.Int
        public var raisedUntil: Swift.String?
        public var resetsAt: Swift.String
        public var settled: Swift.Int
        public var start: Swift.String
        public var startsAt: Swift.String
        public var window: Swift.String
        public init(ceiling v_ceiling: Swift.String, held v_held: Swift.Int, limitCredits v_limitCredits: Swift.Int, raisedUntil v_raisedUntil: Swift.String?, resetsAt v_resetsAt: Swift.String, settled v_settled: Swift.Int, start v_start: Swift.String, startsAt v_startsAt: Swift.String, window v_window: Swift.String) {
            self.ceiling = v_ceiling
            self.held = v_held
            self.limitCredits = v_limitCredits
            self.raisedUntil = v_raisedUntil
            self.resetsAt = v_resetsAt
            self.settled = v_settled
            self.start = v_start
            self.startsAt = v_startsAt
            self.window = v_window
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ceiling = "ceiling"
            case held = "held"
            case limitCredits = "limit_credits"
            case raisedUntil = "raised_until"
            case resetsAt = "resets_at"
            case settled = "settled"
            case start = "start"
            case startsAt = "starts_at"
            case window = "window"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(ceiling, forKey: .ceiling)
            try c.encode(held, forKey: .held)
            try c.encode(limitCredits, forKey: .limitCredits)
            try c.encode(raisedUntil, forKey: .raisedUntil)
            try c.encode(resetsAt, forKey: .resetsAt)
            try c.encode(settled, forKey: .settled)
            try c.encode(start, forKey: .start)
            try c.encode(startsAt, forKey: .startsAt)
            try c.encode(window, forKey: .window)
        }
    }

    public struct ChangeCeilingBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var limitCredits: Swift.Int?
        public var version: Swift.Int
        public var warnPercent: Swift.Int?
        public init(enabled v_enabled: Swift.Bool? = nil, limitCredits v_limitCredits: Swift.Int? = nil, version v_version: Swift.Int, warnPercent v_warnPercent: Swift.Int? = nil) {
            self.enabled = v_enabled
            self.limitCredits = v_limitCredits
            self.version = v_version
            self.warnPercent = v_warnPercent
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case limitCredits = "limit_credits"
            case version = "version"
            case warnPercent = "warn_percent"
        }
    }

    public struct ChangeGuardBody: Odin.RawModel {
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public var action: Action?
        /// kind pattern: {"detectors": [{"detector": email|phone|card|iban|ip_address}, {"detector": "words", "words": [...]}, {"detector": "regex", "patterns": [RE2, at most 20 of at most 500 characters]}, {"detector": "max_chars", "max": n}]}, each detector once. kind model: {"name", "instruction", "send": last_user_message|all_messages (stage input) or answer (stage output)}
        public var config: [Swift.String: Odin.JSONValue]?
        public var enabled: Swift.Bool?
        public var kind: Kind?
        /// ids of the names it applies to; empty for all
        public var names: [Swift.String]?
        public var onError: OnError?
        public var stage: Stage?
        public var streamMode: StreamMode?
        public var title: Swift.String?
        public var version: Swift.Int
        public init(action v_action: Action? = nil, config v_config: [Swift.String: Odin.JSONValue]? = nil, enabled v_enabled: Swift.Bool? = nil, kind v_kind: Kind? = nil, names v_names: [Swift.String]? = nil, onError v_onError: OnError? = nil, stage v_stage: Stage? = nil, streamMode v_streamMode: StreamMode? = nil, title v_title: Swift.String? = nil, version v_version: Swift.Int) {
            self.action = v_action
            self.config = v_config
            self.enabled = v_enabled
            self.kind = v_kind
            self.names = v_names
            self.onError = v_onError
            self.stage = v_stage
            self.streamMode = v_streamMode
            self.title = v_title
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case action = "action"
            case config = "config"
            case enabled = "enabled"
            case kind = "kind"
            case names = "names"
            case onError = "on_error"
            case stage = "stage"
            case streamMode = "stream_mode"
            case title = "title"
            case version = "version"
        }
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public struct Action: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let mask = Self(rawValue: "mask")
            public static let refuse = Self(rawValue: "refuse")
            public static let flag = Self(rawValue: "flag")
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let pattern = Self(rawValue: "pattern")
            public static let model = Self(rawValue: "model")
        }
        public struct OnError: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let allow = Self(rawValue: "allow")
            public static let refuse = Self(rawValue: "refuse")
        }
        public struct Stage: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let input = Self(rawValue: "input")
            public static let output = Self(rawValue: "output")
        }
        public struct StreamMode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let hold = Self(rawValue: "hold")
            public static let chunk = Self(rawValue: "chunk")
        }
    }

    public struct ChangeLimitBody: Odin.RawModel {
        public var concurrent: Swift.Int?
        public var rpm: Swift.Int?
        public var tpm: Swift.Int?
        public var version: Swift.Int
        public init(concurrent v_concurrent: Swift.Int? = nil, rpm v_rpm: Swift.Int? = nil, tpm v_tpm: Swift.Int? = nil, version v_version: Swift.Int) {
            self.concurrent = v_concurrent
            self.rpm = v_rpm
            self.tpm = v_tpm
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case concurrent = "concurrent"
            case rpm = "rpm"
            case tpm = "tpm"
            case version = "version"
        }
    }

    public struct ChangeModelBody: Odin.RawModel {
        public var contextTokens: Swift.Int?
        public var doors: [Swift.String]?
        public var enabled: Swift.Bool?
        public var outputTokens: Swift.Int?
        public var policy: Swift.String?
        public var retries: Swift.Int?
        public var slug: Swift.String?
        public var version: Swift.Int
        public init(contextTokens v_contextTokens: Swift.Int? = nil, doors v_doors: [Swift.String]? = nil, enabled v_enabled: Swift.Bool? = nil, outputTokens v_outputTokens: Swift.Int? = nil, policy v_policy: Swift.String? = nil, retries v_retries: Swift.Int? = nil, slug v_slug: Swift.String? = nil, version v_version: Swift.Int) {
            self.contextTokens = v_contextTokens
            self.doors = v_doors
            self.enabled = v_enabled
            self.outputTokens = v_outputTokens
            self.policy = v_policy
            self.retries = v_retries
            self.slug = v_slug
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case contextTokens = "context_tokens"
            case doors = "doors"
            case enabled = "enabled"
            case outputTokens = "output_tokens"
            case policy = "policy"
            case retries = "retries"
            case slug = "slug"
            case version = "version"
        }
    }

    public struct ChangeNameBody: Odin.RawModel {
        public var cacheEnabled: Swift.Bool?
        public var cacheScope: Swift.String?
        public var cacheTtlSeconds: Swift.Int?
        public var enabled: Swift.Bool?
        public var models: [ModelsItem]?
        public var name: Swift.String?
        public var policy: Swift.String?
        public var version: Swift.Int
        public var visibleTo: Odin.JSONValue?
        public init(cacheEnabled v_cacheEnabled: Swift.Bool? = nil, cacheScope v_cacheScope: Swift.String? = nil, cacheTtlSeconds v_cacheTtlSeconds: Swift.Int? = nil, enabled v_enabled: Swift.Bool? = nil, models v_models: [ModelsItem]? = nil, name v_name: Swift.String? = nil, policy v_policy: Swift.String? = nil, version v_version: Swift.Int, visibleTo v_visibleTo: Odin.JSONValue? = nil) {
            self.cacheEnabled = v_cacheEnabled
            self.cacheScope = v_cacheScope
            self.cacheTtlSeconds = v_cacheTtlSeconds
            self.enabled = v_enabled
            self.models = v_models
            self.name = v_name
            self.policy = v_policy
            self.version = v_version
            self.visibleTo = v_visibleTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cacheEnabled = "cache_enabled"
            case cacheScope = "cache_scope"
            case cacheTtlSeconds = "cache_ttl_seconds"
            case enabled = "enabled"
            case models = "models"
            case name = "name"
            case policy = "policy"
            case version = "version"
            case visibleTo = "visible_to"
        }
        public struct ModelsItem: Odin.RawModel {
            public var model: Swift.String
            public var priority: Swift.Int?
            public var weight: Swift.Int?
            public init(model v_model: Swift.String, priority v_priority: Swift.Int? = nil, weight v_weight: Swift.Int? = nil) {
                self.model = v_model
                self.priority = v_priority
                self.weight = v_weight
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case model = "model"
                case priority = "priority"
                case weight = "weight"
            }
        }
    }

    public struct ChangeProviderBody: Odin.RawModel {
        public var baseUrl: Swift.String?
        public var budgetCredits: Swift.Int?
        public var budgetWindow: Swift.String?
        public var enabled: Swift.Bool?
        public var name: Swift.String?
        public var options: [Swift.String: Swift.String]?
        public var rpm: Swift.Int?
        public var secret: Swift.String?
        public var tpm: Swift.Int?
        public var version: Swift.Int
        public init(baseUrl v_baseUrl: Swift.String? = nil, budgetCredits v_budgetCredits: Swift.Int? = nil, budgetWindow v_budgetWindow: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, name v_name: Swift.String? = nil, options v_options: [Swift.String: Swift.String]? = nil, rpm v_rpm: Swift.Int? = nil, secret v_secret: Swift.String? = nil, tpm v_tpm: Swift.Int? = nil, version v_version: Swift.Int) {
            self.baseUrl = v_baseUrl
            self.budgetCredits = v_budgetCredits
            self.budgetWindow = v_budgetWindow
            self.enabled = v_enabled
            self.name = v_name
            self.options = v_options
            self.rpm = v_rpm
            self.secret = v_secret
            self.tpm = v_tpm
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case baseUrl = "base_url"
            case budgetCredits = "budget_credits"
            case budgetWindow = "budget_window"
            case enabled = "enabled"
            case name = "name"
            case options = "options"
            case rpm = "rpm"
            case secret = "secret"
            case tpm = "tpm"
            case version = "version"
        }
    }

    public struct ChangeRouteBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var modelId: Swift.String?
        public var priority: Swift.Int?
        public var providerId: Swift.String?
        public var upstreamModel: Swift.String?
        public var version: Swift.Int
        public var weight: Swift.Int?
        public init(enabled v_enabled: Swift.Bool? = nil, modelId v_modelId: Swift.String? = nil, priority v_priority: Swift.Int? = nil, providerId v_providerId: Swift.String? = nil, upstreamModel v_upstreamModel: Swift.String? = nil, version v_version: Swift.Int, weight v_weight: Swift.Int? = nil) {
            self.enabled = v_enabled
            self.modelId = v_modelId
            self.priority = v_priority
            self.providerId = v_providerId
            self.upstreamModel = v_upstreamModel
            self.version = v_version
            self.weight = v_weight
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case modelId = "model_id"
            case priority = "priority"
            case providerId = "provider_id"
            case upstreamModel = "upstream_model"
            case version = "version"
            case weight = "weight"
        }
    }

    public struct ChangeRuleBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var then: Then?
        public var title: Swift.String?
        public var version: Swift.Int
        /// in and not_in are refused on stream, has_tools and has_images (details.field when.<index>)
        public var when: [WhenItem]?
        public init(enabled v_enabled: Swift.Bool? = nil, then v_then: Then? = nil, title v_title: Swift.String? = nil, version v_version: Swift.Int, when v_when: [WhenItem]? = nil) {
            self.enabled = v_enabled
            self.then = v_then
            self.title = v_title
            self.version = v_version
            self.when = v_when
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case then = "then"
            case title = "title"
            case version = "version"
            case when = "when"
        }
        public struct Then: Odin.RawModel {
            /// a short reason code, answered as details.reason of 403 rule_refused
            public var refuse: Swift.String?
            /// The name that serves the call in place of the asked one. It is not checked for who may see it: a rule can lead callers to a name they may not ask for themselves. The answer shows the asked name.
            public var useName: Swift.String?
            public var usePolicy: UsePolicy?
            public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: UsePolicy? = nil) {
                self.refuse = v_refuse
                self.useName = v_useName
                self.usePolicy = v_usePolicy
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case refuse = "refuse"
                case useName = "use_name"
                case usePolicy = "use_policy"
            }
            public struct UsePolicy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let priority = Self(rawValue: "priority")
                public static let split = Self(rawValue: "split")
                public static let cheapest = Self(rawValue: "cheapest")
                public static let fastest = Self(rawValue: "fastest")
                public static let stable = Self(rawValue: "stable")
            }
        }
        public struct WhenItem: Odin.RawModel {
            /// name, door, stream, has_tools, has_images, input_tokens, caller, user.role, user.groups, user.attr.<name>, key.id, tag.<name>
            public var field: Swift.String
            public var op: Op
            public var value: Odin.JSONValue
            public init(field v_field: Swift.String, op v_op: Op, value v_value: Odin.JSONValue) {
                self.field = v_field
                self.op = v_op
                self.value = v_value
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case field = "field"
                case op = "op"
                case value = "value"
            }
            public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let eq = Self(rawValue: "eq")
                public static let ne = Self(rawValue: "ne")
                public static let `in` = Self(rawValue: "in")
                public static let notIn = Self(rawValue: "not_in")
                public static let gt = Self(rawValue: "gt")
                public static let lt = Self(rawValue: "lt")
                public static let exists = Self(rawValue: "exists")
            }
        }
    }

    public struct CreateCeilingBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var limitCredits: Swift.Int
        public var subjectId: Swift.String?
        public var subjectKind: Swift.String
        public var warnPercent: Swift.Int?
        public var window: Swift.String
        public init(enabled v_enabled: Swift.Bool? = nil, limitCredits v_limitCredits: Swift.Int, subjectId v_subjectId: Swift.String? = nil, subjectKind v_subjectKind: Swift.String, warnPercent v_warnPercent: Swift.Int? = nil, window v_window: Swift.String) {
            self.enabled = v_enabled
            self.limitCredits = v_limitCredits
            self.subjectId = v_subjectId
            self.subjectKind = v_subjectKind
            self.warnPercent = v_warnPercent
            self.window = v_window
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case limitCredits = "limit_credits"
            case subjectId = "subject_id"
            case subjectKind = "subject_kind"
            case warnPercent = "warn_percent"
            case window = "window"
        }
    }

    public struct CreateChatCompletionBody: Odin.RawModel {
        public var maxCompletionTokens: Swift.Int?
        public var maxTokens: Swift.Int?
        public var messages: Odin.JSONValue?
        public var model: Swift.String
        public var n: Swift.Int?
        public var stream: Swift.Bool?
        public var streamOptions: StreamOptions?
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Odin.JSONValue]
        public init(maxCompletionTokens v_maxCompletionTokens: Swift.Int? = nil, maxTokens v_maxTokens: Swift.Int? = nil, messages v_messages: Odin.JSONValue? = nil, model v_model: Swift.String, n v_n: Swift.Int? = nil, stream v_stream: Swift.Bool? = nil, streamOptions v_streamOptions: StreamOptions? = nil, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
            self.maxCompletionTokens = v_maxCompletionTokens
            self.maxTokens = v_maxTokens
            self.messages = v_messages
            self.model = v_model
            self.n = v_n
            self.stream = v_stream
            self.streamOptions = v_streamOptions
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case maxCompletionTokens = "max_completion_tokens"
            case maxTokens = "max_tokens"
            case messages = "messages"
            case model = "model"
            case n = "n"
            case stream = "stream"
            case streamOptions = "stream_options"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.maxCompletionTokens = try c.decodeIfPresent((Swift.Int).self, forKey: .maxCompletionTokens)
            self.maxTokens = try c.decodeIfPresent((Swift.Int).self, forKey: .maxTokens)
            self.messages = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .messages)
            self.model = try c.decode((Swift.String).self, forKey: .model)
            self.n = try c.decodeIfPresent((Swift.Int).self, forKey: .n)
            self.stream = try c.decodeIfPresent((Swift.Bool).self, forKey: .stream)
            self.streamOptions = try c.decodeIfPresent((StreamOptions).self, forKey: .streamOptions)
            self.additional = try Odin.RawFields.read(decoder, besides: ["max_completion_tokens", "max_tokens", "messages", "model", "n", "stream", "stream_options"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encodeIfPresent(maxCompletionTokens, forKey: .maxCompletionTokens)
            try c.encodeIfPresent(maxTokens, forKey: .maxTokens)
            try c.encodeIfPresent(messages, forKey: .messages)
            try c.encode(model, forKey: .model)
            try c.encodeIfPresent(n, forKey: .n)
            try c.encodeIfPresent(stream, forKey: .stream)
            try c.encodeIfPresent(streamOptions, forKey: .streamOptions)
            try Odin.RawFields.write(additional, to: encoder, besides: ["max_completion_tokens", "max_tokens", "messages", "model", "n", "stream", "stream_options"])
        }
        public struct StreamOptions: Odin.RawModel {
            public var includeUsage: Swift.Bool?
            /// Further fields. One with the name of a field above is not sent.
            public var additional: [Swift.String: Odin.JSONValue]
            public init(includeUsage v_includeUsage: Swift.Bool? = nil, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
                self.includeUsage = v_includeUsage
                self.additional = v_additional
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case includeUsage = "include_usage"
            }
            public init(from decoder: any Swift.Decoder) throws {
                let c = try decoder.container(keyedBy: CodingKeys.self)
                self.includeUsage = try c.decodeIfPresent((Swift.Bool).self, forKey: .includeUsage)
                self.additional = try Odin.RawFields.read(decoder, besides: ["include_usage"])
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encodeIfPresent(includeUsage, forKey: .includeUsage)
                try Odin.RawFields.write(additional, to: encoder, besides: ["include_usage"])
            }
        }
    }

    public struct CreateChatCompletionOdinTrace: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let facts = Self(rawValue: "facts")
        public static let off = Self(rawValue: "off")
    }

    public struct CreateEmbeddingBody: Odin.RawModel {
        public var input: Odin.JSONValue?
        public var model: Swift.String
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Odin.JSONValue]
        public init(input v_input: Odin.JSONValue? = nil, model v_model: Swift.String, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
            self.input = v_input
            self.model = v_model
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case input = "input"
            case model = "model"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.input = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .input)
            self.model = try c.decode((Swift.String).self, forKey: .model)
            self.additional = try Odin.RawFields.read(decoder, besides: ["input", "model"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encodeIfPresent(input, forKey: .input)
            try c.encode(model, forKey: .model)
            try Odin.RawFields.write(additional, to: encoder, besides: ["input", "model"])
        }
    }

    public struct CreateEmbeddingOdinTrace: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let facts = Self(rawValue: "facts")
        public static let off = Self(rawValue: "off")
    }

    public struct CreateGuardBody: Odin.RawModel {
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public var action: Action
        /// kind pattern: {"detectors": [{"detector": email|phone|card|iban|ip_address}, {"detector": "words", "words": [...]}, {"detector": "regex", "patterns": [RE2, at most 20 of at most 500 characters]}, {"detector": "max_chars", "max": n}]}, each detector once. kind model: {"name", "instruction", "send": last_user_message|all_messages (stage input) or answer (stage output)}
        public var config: [Swift.String: Odin.JSONValue]
        public var enabled: Swift.Bool?
        public var kind: Kind
        /// ids of the names it applies to; empty for all
        public var names: [Swift.String]?
        public var onError: OnError?
        public var stage: Stage
        public var streamMode: StreamMode?
        public var title: Swift.String
        public init(action v_action: Action, config v_config: [Swift.String: Odin.JSONValue], enabled v_enabled: Swift.Bool? = nil, kind v_kind: Kind, names v_names: [Swift.String]? = nil, onError v_onError: OnError? = nil, stage v_stage: Stage, streamMode v_streamMode: StreamMode? = nil, title v_title: Swift.String) {
            self.action = v_action
            self.config = v_config
            self.enabled = v_enabled
            self.kind = v_kind
            self.names = v_names
            self.onError = v_onError
            self.stage = v_stage
            self.streamMode = v_streamMode
            self.title = v_title
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case action = "action"
            case config = "config"
            case enabled = "enabled"
            case kind = "kind"
            case names = "names"
            case onError = "on_error"
            case stage = "stage"
            case streamMode = "stream_mode"
            case title = "title"
        }
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public struct Action: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let mask = Self(rawValue: "mask")
            public static let refuse = Self(rawValue: "refuse")
            public static let flag = Self(rawValue: "flag")
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let pattern = Self(rawValue: "pattern")
            public static let model = Self(rawValue: "model")
        }
        public struct OnError: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let allow = Self(rawValue: "allow")
            public static let refuse = Self(rawValue: "refuse")
        }
        public struct Stage: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let input = Self(rawValue: "input")
            public static let output = Self(rawValue: "output")
        }
        public struct StreamMode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let hold = Self(rawValue: "hold")
            public static let chunk = Self(rawValue: "chunk")
        }
    }

    public struct CreateLimitBody: Odin.RawModel {
        public var concurrent: Swift.Int?
        public var rpm: Swift.Int?
        public var subjectId: Swift.String?
        public var subjectKind: Swift.String
        public var tpm: Swift.Int?
        public init(concurrent v_concurrent: Swift.Int? = nil, rpm v_rpm: Swift.Int? = nil, subjectId v_subjectId: Swift.String? = nil, subjectKind v_subjectKind: Swift.String, tpm v_tpm: Swift.Int? = nil) {
            self.concurrent = v_concurrent
            self.rpm = v_rpm
            self.subjectId = v_subjectId
            self.subjectKind = v_subjectKind
            self.tpm = v_tpm
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case concurrent = "concurrent"
            case rpm = "rpm"
            case subjectId = "subject_id"
            case subjectKind = "subject_kind"
            case tpm = "tpm"
        }
    }

    public struct CreateMessageBody: Odin.RawModel {
        public var maxTokens: Swift.Int?
        public var messages: Odin.JSONValue?
        public var model: Swift.String
        public var stream: Swift.Bool?
        public var system: Odin.JSONValue?
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Odin.JSONValue]
        public init(maxTokens v_maxTokens: Swift.Int? = nil, messages v_messages: Odin.JSONValue? = nil, model v_model: Swift.String, stream v_stream: Swift.Bool? = nil, system v_system: Odin.JSONValue? = nil, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
            self.maxTokens = v_maxTokens
            self.messages = v_messages
            self.model = v_model
            self.stream = v_stream
            self.system = v_system
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case maxTokens = "max_tokens"
            case messages = "messages"
            case model = "model"
            case stream = "stream"
            case system = "system"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.maxTokens = try c.decodeIfPresent((Swift.Int).self, forKey: .maxTokens)
            self.messages = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .messages)
            self.model = try c.decode((Swift.String).self, forKey: .model)
            self.stream = try c.decodeIfPresent((Swift.Bool).self, forKey: .stream)
            self.system = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .system)
            self.additional = try Odin.RawFields.read(decoder, besides: ["max_tokens", "messages", "model", "stream", "system"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encodeIfPresent(maxTokens, forKey: .maxTokens)
            try c.encodeIfPresent(messages, forKey: .messages)
            try c.encode(model, forKey: .model)
            try c.encodeIfPresent(stream, forKey: .stream)
            try c.encodeIfPresent(system, forKey: .system)
            try Odin.RawFields.write(additional, to: encoder, besides: ["max_tokens", "messages", "model", "stream", "system"])
        }
    }

    public struct CreateMessageOdinTrace: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let facts = Self(rawValue: "facts")
        public static let off = Self(rawValue: "off")
    }

    public struct CreateModelBody: Odin.RawModel {
        public var contextTokens: Swift.Int
        public var doors: [Swift.String]
        public var enabled: Swift.Bool?
        public var outputTokens: Swift.Int
        public var policy: Swift.String?
        public var retries: Swift.Int?
        public var slug: Swift.String
        public init(contextTokens v_contextTokens: Swift.Int, doors v_doors: [Swift.String], enabled v_enabled: Swift.Bool? = nil, outputTokens v_outputTokens: Swift.Int, policy v_policy: Swift.String? = nil, retries v_retries: Swift.Int? = nil, slug v_slug: Swift.String) {
            self.contextTokens = v_contextTokens
            self.doors = v_doors
            self.enabled = v_enabled
            self.outputTokens = v_outputTokens
            self.policy = v_policy
            self.retries = v_retries
            self.slug = v_slug
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case contextTokens = "context_tokens"
            case doors = "doors"
            case enabled = "enabled"
            case outputTokens = "output_tokens"
            case policy = "policy"
            case retries = "retries"
            case slug = "slug"
        }
    }

    public struct CreateNameBody: Odin.RawModel {
        public var cacheEnabled: Swift.Bool?
        public var cacheScope: Swift.String?
        public var cacheTtlSeconds: Swift.Int?
        public var enabled: Swift.Bool?
        public var models: [ModelsItem]
        public var name: Swift.String
        public var policy: Swift.String?
        public var visibleTo: Odin.JSONValue?
        public init(cacheEnabled v_cacheEnabled: Swift.Bool? = nil, cacheScope v_cacheScope: Swift.String? = nil, cacheTtlSeconds v_cacheTtlSeconds: Swift.Int? = nil, enabled v_enabled: Swift.Bool? = nil, models v_models: [ModelsItem], name v_name: Swift.String, policy v_policy: Swift.String? = nil, visibleTo v_visibleTo: Odin.JSONValue? = nil) {
            self.cacheEnabled = v_cacheEnabled
            self.cacheScope = v_cacheScope
            self.cacheTtlSeconds = v_cacheTtlSeconds
            self.enabled = v_enabled
            self.models = v_models
            self.name = v_name
            self.policy = v_policy
            self.visibleTo = v_visibleTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cacheEnabled = "cache_enabled"
            case cacheScope = "cache_scope"
            case cacheTtlSeconds = "cache_ttl_seconds"
            case enabled = "enabled"
            case models = "models"
            case name = "name"
            case policy = "policy"
            case visibleTo = "visible_to"
        }
        public struct ModelsItem: Odin.RawModel {
            public var model: Swift.String
            public var priority: Swift.Int?
            public var weight: Swift.Int?
            public init(model v_model: Swift.String, priority v_priority: Swift.Int? = nil, weight v_weight: Swift.Int? = nil) {
                self.model = v_model
                self.priority = v_priority
                self.weight = v_weight
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case model = "model"
                case priority = "priority"
                case weight = "weight"
            }
        }
    }

    public struct CreatePriceBody: Odin.RawModel {
        public var credits: Swift.Int
        public var per: Swift.Int
        public var providerId: Swift.String
        public var tierFrom: Swift.Int?
        public var unit: Swift.String
        public var upstreamModel: Swift.String
        public var validFrom: Swift.String?
        public init(credits v_credits: Swift.Int, per v_per: Swift.Int, providerId v_providerId: Swift.String, tierFrom v_tierFrom: Swift.Int? = nil, unit v_unit: Swift.String, upstreamModel v_upstreamModel: Swift.String, validFrom v_validFrom: Swift.String? = nil) {
            self.credits = v_credits
            self.per = v_per
            self.providerId = v_providerId
            self.tierFrom = v_tierFrom
            self.unit = v_unit
            self.upstreamModel = v_upstreamModel
            self.validFrom = v_validFrom
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case per = "per"
            case providerId = "provider_id"
            case tierFrom = "tier_from"
            case unit = "unit"
            case upstreamModel = "upstream_model"
            case validFrom = "valid_from"
        }
    }

    public struct CreateProviderBody: Odin.RawModel {
        public var baseUrl: Swift.String?
        public var budgetCredits: Swift.Int?
        public var budgetWindow: Swift.String?
        public var driver: Swift.String
        public var enabled: Swift.Bool?
        public var name: Swift.String
        public var options: [Swift.String: Swift.String]?
        public var rpm: Swift.Int?
        public var secret: Swift.String
        public var tpm: Swift.Int?
        public init(baseUrl v_baseUrl: Swift.String? = nil, budgetCredits v_budgetCredits: Swift.Int? = nil, budgetWindow v_budgetWindow: Swift.String? = nil, driver v_driver: Swift.String, enabled v_enabled: Swift.Bool? = nil, name v_name: Swift.String, options v_options: [Swift.String: Swift.String]? = nil, rpm v_rpm: Swift.Int? = nil, secret v_secret: Swift.String, tpm v_tpm: Swift.Int? = nil) {
            self.baseUrl = v_baseUrl
            self.budgetCredits = v_budgetCredits
            self.budgetWindow = v_budgetWindow
            self.driver = v_driver
            self.enabled = v_enabled
            self.name = v_name
            self.options = v_options
            self.rpm = v_rpm
            self.secret = v_secret
            self.tpm = v_tpm
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case baseUrl = "base_url"
            case budgetCredits = "budget_credits"
            case budgetWindow = "budget_window"
            case driver = "driver"
            case enabled = "enabled"
            case name = "name"
            case options = "options"
            case rpm = "rpm"
            case secret = "secret"
            case tpm = "tpm"
        }
    }

    public struct CreateProviderModelAnswer: Odin.RawModel {
        public var models: [HuginnRaw.Model]
        public var routes: [HuginnRaw.Route]
        public init(models v_models: [HuginnRaw.Model], routes v_routes: [HuginnRaw.Route]) {
            self.models = v_models
            self.routes = v_routes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case models = "models"
            case routes = "routes"
        }
    }

    public struct CreateProviderModelBody: Odin.RawModel {
        public var models: [Swift.String]
        public init(models v_models: [Swift.String]) {
            self.models = v_models
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case models = "models"
        }
    }

    public struct CreateResponseBody: Odin.RawModel {
        public var background: Swift.Bool?
        public var input: Odin.JSONValue?
        public var instructions: Odin.JSONValue?
        public var maxOutputTokens: Swift.Int?
        public var model: Swift.String
        public var stream: Swift.Bool?
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Odin.JSONValue]
        public init(background v_background: Swift.Bool? = nil, input v_input: Odin.JSONValue? = nil, instructions v_instructions: Odin.JSONValue? = nil, maxOutputTokens v_maxOutputTokens: Swift.Int? = nil, model v_model: Swift.String, stream v_stream: Swift.Bool? = nil, additional v_additional: [Swift.String: Odin.JSONValue] = [:]) {
            self.background = v_background
            self.input = v_input
            self.instructions = v_instructions
            self.maxOutputTokens = v_maxOutputTokens
            self.model = v_model
            self.stream = v_stream
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case background = "background"
            case input = "input"
            case instructions = "instructions"
            case maxOutputTokens = "max_output_tokens"
            case model = "model"
            case stream = "stream"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.background = try c.decodeIfPresent((Swift.Bool).self, forKey: .background)
            self.input = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .input)
            self.instructions = try c.decodeIfPresent((Odin.JSONValue).self, forKey: .instructions)
            self.maxOutputTokens = try c.decodeIfPresent((Swift.Int).self, forKey: .maxOutputTokens)
            self.model = try c.decode((Swift.String).self, forKey: .model)
            self.stream = try c.decodeIfPresent((Swift.Bool).self, forKey: .stream)
            self.additional = try Odin.RawFields.read(decoder, besides: ["background", "input", "instructions", "max_output_tokens", "model", "stream"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encodeIfPresent(background, forKey: .background)
            try c.encodeIfPresent(input, forKey: .input)
            try c.encodeIfPresent(instructions, forKey: .instructions)
            try c.encodeIfPresent(maxOutputTokens, forKey: .maxOutputTokens)
            try c.encode(model, forKey: .model)
            try c.encodeIfPresent(stream, forKey: .stream)
            try Odin.RawFields.write(additional, to: encoder, besides: ["background", "input", "instructions", "max_output_tokens", "model", "stream"])
        }
    }

    public struct CreateResponseOdinTrace: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let facts = Self(rawValue: "facts")
        public static let off = Self(rawValue: "off")
    }

    public struct CreateRouteBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var modelId: Swift.String
        public var priority: Swift.Int?
        public var providerId: Swift.String
        public var upstreamModel: Swift.String
        public var weight: Swift.Int?
        public init(enabled v_enabled: Swift.Bool? = nil, modelId v_modelId: Swift.String, priority v_priority: Swift.Int? = nil, providerId v_providerId: Swift.String, upstreamModel v_upstreamModel: Swift.String, weight v_weight: Swift.Int? = nil) {
            self.enabled = v_enabled
            self.modelId = v_modelId
            self.priority = v_priority
            self.providerId = v_providerId
            self.upstreamModel = v_upstreamModel
            self.weight = v_weight
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case modelId = "model_id"
            case priority = "priority"
            case providerId = "provider_id"
            case upstreamModel = "upstream_model"
            case weight = "weight"
        }
    }

    public struct CreateRuleBody: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var then: Then
        public var title: Swift.String
        /// in and not_in are refused on stream, has_tools and has_images (details.field when.<index>)
        public var when: [WhenItem]
        public init(enabled v_enabled: Swift.Bool? = nil, then v_then: Then, title v_title: Swift.String, when v_when: [WhenItem]) {
            self.enabled = v_enabled
            self.then = v_then
            self.title = v_title
            self.when = v_when
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case then = "then"
            case title = "title"
            case when = "when"
        }
        public struct Then: Odin.RawModel {
            /// a short reason code, answered as details.reason of 403 rule_refused
            public var refuse: Swift.String?
            /// The name that serves the call in place of the asked one. It is not checked for who may see it: a rule can lead callers to a name they may not ask for themselves. The answer shows the asked name.
            public var useName: Swift.String?
            public var usePolicy: UsePolicy?
            public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: UsePolicy? = nil) {
                self.refuse = v_refuse
                self.useName = v_useName
                self.usePolicy = v_usePolicy
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case refuse = "refuse"
                case useName = "use_name"
                case usePolicy = "use_policy"
            }
            public struct UsePolicy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let priority = Self(rawValue: "priority")
                public static let split = Self(rawValue: "split")
                public static let cheapest = Self(rawValue: "cheapest")
                public static let fastest = Self(rawValue: "fastest")
                public static let stable = Self(rawValue: "stable")
            }
        }
        public struct WhenItem: Odin.RawModel {
            /// name, door, stream, has_tools, has_images, input_tokens, caller, user.role, user.groups, user.attr.<name>, key.id, tag.<name>
            public var field: Swift.String
            public var op: Op
            public var value: Odin.JSONValue
            public init(field v_field: Swift.String, op v_op: Op, value v_value: Odin.JSONValue) {
                self.field = v_field
                self.op = v_op
                self.value = v_value
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case field = "field"
                case op = "op"
                case value = "value"
            }
            public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let eq = Self(rawValue: "eq")
                public static let ne = Self(rawValue: "ne")
                public static let `in` = Self(rawValue: "in")
                public static let notIn = Self(rawValue: "not_in")
                public static let gt = Self(rawValue: "gt")
                public static let lt = Self(rawValue: "lt")
                public static let exists = Self(rawValue: "exists")
            }
        }
    }

    /// An error in the form of the door, or the provider's own answer, which is passed as it is.
    public typealias DoorError = [Swift.String: Odin.JSONValue]

    public struct Driver: Odin.RawModel {
        public var baseUrl: HuginnRaw.DriverBaseURL
        public var doors: [Swift.String]
        public var models: [HuginnRaw.DriverModel]?
        public var name: Swift.String
        public var options: [HuginnRaw.DriverOption]?
        public init(baseUrl v_baseUrl: HuginnRaw.DriverBaseURL, doors v_doors: [Swift.String], models v_models: [HuginnRaw.DriverModel]?, name v_name: Swift.String, options v_options: [HuginnRaw.DriverOption]?) {
            self.baseUrl = v_baseUrl
            self.doors = v_doors
            self.models = v_models
            self.name = v_name
            self.options = v_options
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case baseUrl = "base_url"
            case doors = "doors"
            case models = "models"
            case name = "name"
            case options = "options"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(baseUrl, forKey: .baseUrl)
            try c.encode(doors, forKey: .doors)
            try c.encode(models, forKey: .models)
            try c.encode(name, forKey: .name)
            try c.encode(options, forKey: .options)
        }
    }

    public struct DriverBaseURL: Odin.RawModel {
        public var fixed: Swift.String?
        public var free: Swift.Bool?
        public init(fixed v_fixed: Swift.String? = nil, free v_free: Swift.Bool? = nil) {
            self.fixed = v_fixed
            self.free = v_free
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case fixed = "fixed"
            case free = "free"
        }
    }

    public struct DriverModel: Odin.RawModel {
        public var contextTokens: Swift.Int
        public var doors: [Swift.String]?
        public var outputTokens: Swift.Int
        public var prices: [Swift.String: [HuginnRaw.DriverPrice]]?
        public var upstreamModel: Swift.String
        public init(contextTokens v_contextTokens: Swift.Int, doors v_doors: [Swift.String]?, outputTokens v_outputTokens: Swift.Int, prices v_prices: [Swift.String: [HuginnRaw.DriverPrice]]?, upstreamModel v_upstreamModel: Swift.String) {
            self.contextTokens = v_contextTokens
            self.doors = v_doors
            self.outputTokens = v_outputTokens
            self.prices = v_prices
            self.upstreamModel = v_upstreamModel
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case contextTokens = "context_tokens"
            case doors = "doors"
            case outputTokens = "output_tokens"
            case prices = "prices"
            case upstreamModel = "upstream_model"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(contextTokens, forKey: .contextTokens)
            try c.encode(doors, forKey: .doors)
            try c.encode(outputTokens, forKey: .outputTokens)
            try c.encode(prices, forKey: .prices)
            try c.encode(upstreamModel, forKey: .upstreamModel)
        }
    }

    public struct DriverOption: Odin.RawModel {
        public var label: Swift.String
        public var name: Swift.String
        public var required: Swift.Bool
        public var type: Swift.String
        public init(label v_label: Swift.String, name v_name: Swift.String, required v_required: Swift.Bool, type v_type: Swift.String) {
            self.label = v_label
            self.name = v_name
            self.required = v_required
            self.type = v_type
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case label = "label"
            case name = "name"
            case required = "required"
            case type = "type"
        }
    }

    public struct DriverPrice: Odin.RawModel {
        public var credits: Swift.Int
        public var per: Swift.Int
        public var tierFrom: Swift.Int
        public init(credits v_credits: Swift.Int, per v_per: Swift.Int, tierFrom v_tierFrom: Swift.Int) {
            self.credits = v_credits
            self.per = v_per
            self.tierFrom = v_tierFrom
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case per = "per"
            case tierFrom = "tier_from"
        }
    }

    public struct Error: Odin.RawModel {
        public var error: HuginnRaw.ErrorBody
        public init(error v_error: HuginnRaw.ErrorBody) {
            self.error = v_error
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case error = "error"
        }
    }

    public struct ErrorBody: Odin.RawModel {
        public var code: Swift.String
        public var details: Odin.JSONValue?
        public var message: Swift.String
        public var param: Swift.String?
        public var requestId: Swift.String?
        public var type: Swift.String?
        public init(code v_code: Swift.String, details v_details: Odin.JSONValue? = nil, message v_message: Swift.String, param v_param: Swift.String? = nil, requestId v_requestId: Swift.String? = nil, type v_type: Swift.String? = nil) {
            self.code = v_code
            self.details = v_details
            self.message = v_message
            self.param = v_param
            self.requestId = v_requestId
            self.type = v_type
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case details = "details"
            case message = "message"
            case param = "param"
            case requestId = "request_id"
            case type = "type"
        }
    }

    public struct File: Odin.RawModel {
        public var bytes: Swift.Int
        public var createdAt: Swift.String
        public var expiresAt: Swift.String
        public var id: Swift.String
        /// the owner, when a key
        public var key: Swift.String?
        public var mediaType: Swift.String
        public var purpose: Swift.String
        public var state: State
        /// the owner, when a user
        public var user: Swift.String?
        public init(bytes v_bytes: Swift.Int, createdAt v_createdAt: Swift.String, expiresAt v_expiresAt: Swift.String, id v_id: Swift.String, key v_key: Swift.String? = nil, mediaType v_mediaType: Swift.String, purpose v_purpose: Swift.String, state v_state: State, user v_user: Swift.String? = nil) {
            self.bytes = v_bytes
            self.createdAt = v_createdAt
            self.expiresAt = v_expiresAt
            self.id = v_id
            self.key = v_key
            self.mediaType = v_mediaType
            self.purpose = v_purpose
            self.state = v_state
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case createdAt = "created_at"
            case expiresAt = "expires_at"
            case id = "id"
            case key = "key"
            case mediaType = "media_type"
            case purpose = "purpose"
            case state = "state"
            case user = "user"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let pending = Self(rawValue: "pending")
            public static let ready = Self(rawValue: "ready")
        }
    }

    public struct FileAddress: Odin.RawModel {
        public var expiresAt: Swift.String
        public var url: Swift.String
        public init(expiresAt v_expiresAt: Swift.String, url v_url: Swift.String) {
            self.expiresAt = v_expiresAt
            self.url = v_url
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case expiresAt = "expires_at"
            case url = "url"
        }
    }

    public struct GetCeilingSpendingAnswer: Odin.RawModel {
        public var ceiling: HuginnRaw.Ceiling
        public var resetsAt: Swift.String
        public var spending: Spending?
        public var startsAt: Swift.String
        public var unavailable: Unavailable?
        public init(ceiling v_ceiling: HuginnRaw.Ceiling, resetsAt v_resetsAt: Swift.String, spending v_spending: Spending?, startsAt v_startsAt: Swift.String, unavailable v_unavailable: Unavailable? = nil) {
            self.ceiling = v_ceiling
            self.resetsAt = v_resetsAt
            self.spending = v_spending
            self.startsAt = v_startsAt
            self.unavailable = v_unavailable
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ceiling = "ceiling"
            case resetsAt = "resets_at"
            case spending = "spending"
            case startsAt = "starts_at"
            case unavailable = "unavailable"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(ceiling, forKey: .ceiling)
            try c.encode(resetsAt, forKey: .resetsAt)
            try c.encode(spending, forKey: .spending)
            try c.encode(startsAt, forKey: .startsAt)
            try c.encodeIfPresent(unavailable, forKey: .unavailable)
        }
        public struct Spending: Odin.RawModel {
            public var byKey: HuginnRaw.Shares?
            public var byName: HuginnRaw.Shares
            public var byUser: HuginnRaw.Shares?
            public var credits: Swift.Int
            public var refused: Swift.Int
            public init(byKey v_byKey: HuginnRaw.Shares? = nil, byName v_byName: HuginnRaw.Shares, byUser v_byUser: HuginnRaw.Shares? = nil, credits v_credits: Swift.Int, refused v_refused: Swift.Int) {
                self.byKey = v_byKey
                self.byName = v_byName
                self.byUser = v_byUser
                self.credits = v_credits
                self.refused = v_refused
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case byKey = "by_key"
                case byName = "by_name"
                case byUser = "by_user"
                case credits = "credits"
                case refused = "refused"
            }
        }
        public struct Unavailable: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let permission = Self(rawValue: "permission")
            public static let traceStore = Self(rawValue: "trace_store")
        }
    }

    public struct GetCeilingsStateAnswer: Odin.RawModel {
        public var cells: [HuginnRaw.Cell]
        public init(cells v_cells: [HuginnRaw.Cell]) {
            self.cells = v_cells
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cells = "cells"
        }
    }

    public struct GetHealthAnswer: Odin.RawModel {
        public var routes: [RoutesItem]
        public init(routes v_routes: [RoutesItem]) {
            self.routes = v_routes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case routes = "routes"
        }
        public struct RoutesItem: Odin.RawModel {
            public var fail10m: Swift.Int?
            public var model: Swift.String
            /// null for a route never measured
            public var ok10m: Swift.Int?
            /// by the cache's clock
            public var openUntil: Swift.String?
            public var provider: Swift.String
            public var route: Swift.String
            public var state: State
            public var totalMs: Swift.Int?
            public var ttfbMs: Swift.Int?
            public init(fail10m v_fail10m: Swift.Int?, model v_model: Swift.String, ok10m v_ok10m: Swift.Int?, openUntil v_openUntil: Swift.String?, provider v_provider: Swift.String, route v_route: Swift.String, state v_state: State, totalMs v_totalMs: Swift.Int?, ttfbMs v_ttfbMs: Swift.Int?) {
                self.fail10m = v_fail10m
                self.model = v_model
                self.ok10m = v_ok10m
                self.openUntil = v_openUntil
                self.provider = v_provider
                self.route = v_route
                self.state = v_state
                self.totalMs = v_totalMs
                self.ttfbMs = v_ttfbMs
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case fail10m = "fail_10m"
                case model = "model"
                case ok10m = "ok_10m"
                case openUntil = "open_until"
                case provider = "provider"
                case route = "route"
                case state = "state"
                case totalMs = "total_ms"
                case ttfbMs = "ttfb_ms"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(fail10m, forKey: .fail10m)
                try c.encode(model, forKey: .model)
                try c.encode(ok10m, forKey: .ok10m)
                try c.encode(openUntil, forKey: .openUntil)
                try c.encode(provider, forKey: .provider)
                try c.encode(route, forKey: .route)
                try c.encode(state, forKey: .state)
                try c.encode(totalMs, forKey: .totalMs)
                try c.encode(ttfbMs, forKey: .ttfbMs)
            }
            public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let closed = Self(rawValue: "closed")
                public static let `open` = Self(rawValue: "open")
            }
        }
    }

    public struct GetMyUsageAnswer: Odin.RawModel {
        public var ceilings: [HuginnRaw.OwnCeiling]
        public var month: HuginnRaw.Spent
        public var rows: [HuginnRaw.UsageRow]?
        public var today: HuginnRaw.Spent
        public init(ceilings v_ceilings: [HuginnRaw.OwnCeiling], month v_month: HuginnRaw.Spent, rows v_rows: [HuginnRaw.UsageRow]? = nil, today v_today: HuginnRaw.Spent) {
            self.ceilings = v_ceilings
            self.month = v_month
            self.rows = v_rows
            self.today = v_today
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ceilings = "ceilings"
            case month = "month"
            case rows = "rows"
            case today = "today"
        }
    }

    public struct GetUsageAnswer: Odin.RawModel {
        public var behindSeconds: Swift.Int?
        public var rows: [HuginnRaw.UsageRow]
        public var totals: HuginnRaw.UsageTotals
        public init(behindSeconds v_behindSeconds: Swift.Int?, rows v_rows: [HuginnRaw.UsageRow], totals v_totals: HuginnRaw.UsageTotals) {
            self.behindSeconds = v_behindSeconds
            self.rows = v_rows
            self.totals = v_totals
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case behindSeconds = "behind_seconds"
            case rows = "rows"
            case totals = "totals"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(behindSeconds, forKey: .behindSeconds)
            try c.encode(rows, forKey: .rows)
            try c.encode(totals, forKey: .totals)
        }
    }

    public struct Guard: Odin.RawModel {
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public var action: Action
        /// kind pattern: {"detectors": [{"detector": email|phone|card|iban|ip_address}, {"detector": "words", "words": [...]}, {"detector": "regex", "patterns": [RE2, at most 20 of at most 500 characters]}, {"detector": "max_chars", "max": n}]}, each detector once. kind model: {"name", "instruction", "send": last_user_message|all_messages (stage input) or answer (stage output)}
        public var config: [Swift.String: Odin.JSONValue]
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var kind: Kind
        /// ids of the names it applies to; empty for all
        public var names: [Swift.String]
        public var onError: OnError
        public var position: Swift.Int
        public var stage: Stage
        public var streamMode: StreamMode
        public var title: Swift.String
        public var version: Swift.Int
        public init(action v_action: Action, config v_config: [Swift.String: Odin.JSONValue], enabled v_enabled: Swift.Bool, id v_id: Swift.String, kind v_kind: Kind, names v_names: [Swift.String], onError v_onError: OnError, position v_position: Swift.Int, stage v_stage: Stage, streamMode v_streamMode: StreamMode, title v_title: Swift.String, version v_version: Swift.Int) {
            self.action = v_action
            self.config = v_config
            self.enabled = v_enabled
            self.id = v_id
            self.kind = v_kind
            self.names = v_names
            self.onError = v_onError
            self.position = v_position
            self.stage = v_stage
            self.streamMode = v_streamMode
            self.title = v_title
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case action = "action"
            case config = "config"
            case enabled = "enabled"
            case id = "id"
            case kind = "kind"
            case names = "names"
            case onError = "on_error"
            case position = "position"
            case stage = "stage"
            case streamMode = "stream_mode"
            case title = "title"
            case version = "version"
        }
        /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
        public struct Action: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let mask = Self(rawValue: "mask")
            public static let refuse = Self(rawValue: "refuse")
            public static let flag = Self(rawValue: "flag")
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let pattern = Self(rawValue: "pattern")
            public static let model = Self(rawValue: "model")
        }
        public struct OnError: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let allow = Self(rawValue: "allow")
            public static let refuse = Self(rawValue: "refuse")
        }
        public struct Stage: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let input = Self(rawValue: "input")
            public static let output = Self(rawValue: "output")
        }
        public struct StreamMode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let hold = Self(rawValue: "hold")
            public static let chunk = Self(rawValue: "chunk")
        }
    }

    public struct Job: Odin.RawModel {
        public var createdAt: Swift.String
        /// what was counted; 0 until the job ends
        public var credits: Swift.Int
        public var errorCode: Swift.String?
        public var expiresAt: Swift.String
        public var finishedAt: Swift.String?
        public var id: Swift.String
        public var key: Swift.String?
        public var kind: Swift.String
        public var model: Swift.String
        public var name: Swift.String
        public var provider: Swift.String
        public var resultFile: Swift.String?
        public var state: State
        public var user: Swift.String?
        public init(createdAt v_createdAt: Swift.String, credits v_credits: Swift.Int, errorCode v_errorCode: Swift.String? = nil, expiresAt v_expiresAt: Swift.String, finishedAt v_finishedAt: Swift.String? = nil, id v_id: Swift.String, key v_key: Swift.String? = nil, kind v_kind: Swift.String, model v_model: Swift.String, name v_name: Swift.String, provider v_provider: Swift.String, resultFile v_resultFile: Swift.String? = nil, state v_state: State, user v_user: Swift.String? = nil) {
            self.createdAt = v_createdAt
            self.credits = v_credits
            self.errorCode = v_errorCode
            self.expiresAt = v_expiresAt
            self.finishedAt = v_finishedAt
            self.id = v_id
            self.key = v_key
            self.kind = v_kind
            self.model = v_model
            self.name = v_name
            self.provider = v_provider
            self.resultFile = v_resultFile
            self.state = v_state
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case credits = "credits"
            case errorCode = "error_code"
            case expiresAt = "expires_at"
            case finishedAt = "finished_at"
            case id = "id"
            case key = "key"
            case kind = "kind"
            case model = "model"
            case name = "name"
            case provider = "provider"
            case resultFile = "result_file"
            case state = "state"
            case user = "user"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let queued = Self(rawValue: "queued")
            public static let running = Self(rawValue: "running")
            public static let succeeded = Self(rawValue: "succeeded")
            public static let failed = Self(rawValue: "failed")
            public static let cancelled = Self(rawValue: "cancelled")
            public static let expired = Self(rawValue: "expired")
        }
    }

    public struct Jobs: Odin.RawModel {
        public var jobs: [HuginnRaw.Job]
        public init(jobs v_jobs: [HuginnRaw.Job]) {
            self.jobs = v_jobs
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case jobs = "jobs"
        }
    }

    public struct Limit: Odin.RawModel {
        public var concurrent: Swift.Int?
        public var id: Swift.String
        public var rpm: Swift.Int?
        public var subjectId: Swift.String
        public var subjectKind: Swift.String
        public var tpm: Swift.Int?
        public var version: Swift.Int
        public init(concurrent v_concurrent: Swift.Int?, id v_id: Swift.String, rpm v_rpm: Swift.Int?, subjectId v_subjectId: Swift.String, subjectKind v_subjectKind: Swift.String, tpm v_tpm: Swift.Int?, version v_version: Swift.Int) {
            self.concurrent = v_concurrent
            self.id = v_id
            self.rpm = v_rpm
            self.subjectId = v_subjectId
            self.subjectKind = v_subjectKind
            self.tpm = v_tpm
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case concurrent = "concurrent"
            case id = "id"
            case rpm = "rpm"
            case subjectId = "subject_id"
            case subjectKind = "subject_kind"
            case tpm = "tpm"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(concurrent, forKey: .concurrent)
            try c.encode(id, forKey: .id)
            try c.encode(rpm, forKey: .rpm)
            try c.encode(subjectId, forKey: .subjectId)
            try c.encode(subjectKind, forKey: .subjectKind)
            try c.encode(tpm, forKey: .tpm)
            try c.encode(version, forKey: .version)
        }
    }

    public struct ListCeilingsAnswer: Odin.RawModel {
        public var ceilings: [HuginnRaw.Ceiling]
        public init(ceilings v_ceilings: [HuginnRaw.Ceiling]) {
            self.ceilings = v_ceilings
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ceilings = "ceilings"
        }
    }

    public struct ListDriversAnswer: Odin.RawModel {
        public var drivers: [HuginnRaw.Driver]
        public init(drivers v_drivers: [HuginnRaw.Driver]) {
            self.drivers = v_drivers
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case drivers = "drivers"
        }
    }

    public struct ListGuardsAnswer: Odin.RawModel {
        public var guards: [HuginnRaw.Guard]
        public var nextCursor: Swift.String?
        public init(guards v_guards: [HuginnRaw.Guard], nextCursor v_nextCursor: Swift.String?) {
            self.guards = v_guards
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case guards = "guards"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(guards, forKey: .guards)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct ListLimitsAnswer: Odin.RawModel {
        public var limits: [HuginnRaw.Limit]
        public init(limits v_limits: [HuginnRaw.Limit]) {
            self.limits = v_limits
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case limits = "limits"
        }
    }

    public struct ListModelsAnswer: Odin.RawModel {
        public var models: [HuginnRaw.Model]
        public init(models v_models: [HuginnRaw.Model]) {
            self.models = v_models
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case models = "models"
        }
    }

    public struct ListNamesAnswer: Odin.RawModel {
        public var names: [HuginnRaw.Name]
        public init(names v_names: [HuginnRaw.Name]) {
            self.names = v_names
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case names = "names"
        }
    }

    public struct ListPricesAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var prices: [HuginnRaw.Price]
        public init(nextCursor v_nextCursor: Swift.String?, prices v_prices: [HuginnRaw.Price]) {
            self.nextCursor = v_nextCursor
            self.prices = v_prices
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case prices = "prices"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(prices, forKey: .prices)
        }
    }

    public struct ListProvidersAnswer: Odin.RawModel {
        public var providers: [HuginnRaw.Provider]
        public init(providers v_providers: [HuginnRaw.Provider]) {
            self.providers = v_providers
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case providers = "providers"
        }
    }

    public struct ListRoutesAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var routes: [HuginnRaw.Route]
        public init(nextCursor v_nextCursor: Swift.String?, routes v_routes: [HuginnRaw.Route]) {
            self.nextCursor = v_nextCursor
            self.routes = v_routes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case routes = "routes"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(routes, forKey: .routes)
        }
    }

    public struct ListRulesAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var rules: [HuginnRaw.Rule]
        public init(nextCursor v_nextCursor: Swift.String?, rules v_rules: [HuginnRaw.Rule]) {
            self.nextCursor = v_nextCursor
            self.rules = v_rules
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case rules = "rules"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(rules, forKey: .rules)
        }
    }

    public struct ListUsableModelsAnswer: Odin.RawModel {
        public var data: [HuginnRaw.ModelEntry]
        public var object: Swift.String
        public init(data v_data: [HuginnRaw.ModelEntry], object v_object: Swift.String) {
            self.data = v_data
            self.object = v_object
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case data = "data"
            case object = "object"
        }
    }

    public struct ListUsageCallsAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var rows: [HuginnRaw.UsageCall]
        public init(nextCursor v_nextCursor: Swift.String?, rows v_rows: [HuginnRaw.UsageCall]) {
            self.nextCursor = v_nextCursor
            self.rows = v_rows
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case rows = "rows"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(rows, forKey: .rows)
        }
    }

    public struct Model: Odin.RawModel {
        public var contextTokens: Swift.Int
        public var doors: [Swift.String]
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var outputTokens: Swift.Int
        public var policy: Swift.String
        public var retries: Swift.Int
        public var slug: Swift.String
        public var version: Swift.Int
        public var weightsVersion: Swift.Int
        public init(contextTokens v_contextTokens: Swift.Int, doors v_doors: [Swift.String], enabled v_enabled: Swift.Bool, id v_id: Swift.String, outputTokens v_outputTokens: Swift.Int, policy v_policy: Swift.String, retries v_retries: Swift.Int, slug v_slug: Swift.String, version v_version: Swift.Int, weightsVersion v_weightsVersion: Swift.Int) {
            self.contextTokens = v_contextTokens
            self.doors = v_doors
            self.enabled = v_enabled
            self.id = v_id
            self.outputTokens = v_outputTokens
            self.policy = v_policy
            self.retries = v_retries
            self.slug = v_slug
            self.version = v_version
            self.weightsVersion = v_weightsVersion
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case contextTokens = "context_tokens"
            case doors = "doors"
            case enabled = "enabled"
            case id = "id"
            case outputTokens = "output_tokens"
            case policy = "policy"
            case retries = "retries"
            case slug = "slug"
            case version = "version"
            case weightsVersion = "weights_version"
        }
    }

    public struct ModelEntry: Odin.RawModel {
        public var created: Swift.Int
        /// the doors that at least one enabled model of the name serves, those of its first model first, in their order
        public var doors: [Swift.String]
        public var id: Swift.String
        /// how many enabled models the name has
        public var models: Swift.Int
        public var object: Swift.String
        public var ownedBy: Swift.String
        public init(created v_created: Swift.Int, doors v_doors: [Swift.String], id v_id: Swift.String, models v_models: Swift.Int, object v_object: Swift.String, ownedBy v_ownedBy: Swift.String) {
            self.created = v_created
            self.doors = v_doors
            self.id = v_id
            self.models = v_models
            self.object = v_object
            self.ownedBy = v_ownedBy
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case created = "created"
            case doors = "doors"
            case id = "id"
            case models = "models"
            case object = "object"
            case ownedBy = "owned_by"
        }
    }

    public struct Name: Odin.RawModel {
        public var cacheEnabled: Swift.Bool
        public var cacheScope: Swift.String
        public var cacheTtlSeconds: Swift.Int
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var models: [HuginnRaw.NameModel]
        public var name: Swift.String
        public var policy: Swift.String
        public var version: Swift.Int
        public var visibleTo: Odin.JSONValue
        public var weightsVersion: Swift.Int
        public init(cacheEnabled v_cacheEnabled: Swift.Bool, cacheScope v_cacheScope: Swift.String, cacheTtlSeconds v_cacheTtlSeconds: Swift.Int, enabled v_enabled: Swift.Bool, id v_id: Swift.String, models v_models: [HuginnRaw.NameModel], name v_name: Swift.String, policy v_policy: Swift.String, version v_version: Swift.Int, visibleTo v_visibleTo: Odin.JSONValue, weightsVersion v_weightsVersion: Swift.Int) {
            self.cacheEnabled = v_cacheEnabled
            self.cacheScope = v_cacheScope
            self.cacheTtlSeconds = v_cacheTtlSeconds
            self.enabled = v_enabled
            self.id = v_id
            self.models = v_models
            self.name = v_name
            self.policy = v_policy
            self.version = v_version
            self.visibleTo = v_visibleTo
            self.weightsVersion = v_weightsVersion
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cacheEnabled = "cache_enabled"
            case cacheScope = "cache_scope"
            case cacheTtlSeconds = "cache_ttl_seconds"
            case enabled = "enabled"
            case id = "id"
            case models = "models"
            case name = "name"
            case policy = "policy"
            case version = "version"
            case visibleTo = "visible_to"
            case weightsVersion = "weights_version"
        }
    }

    public struct NameModel: Odin.RawModel {
        public var model: Swift.String
        public var priority: Swift.Int
        public var weight: Swift.Int
        public init(model v_model: Swift.String, priority v_priority: Swift.Int, weight v_weight: Swift.Int) {
            self.model = v_model
            self.priority = v_priority
            self.weight = v_weight
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case model = "model"
            case priority = "priority"
            case weight = "weight"
        }
    }

    public struct NewFile: Odin.RawModel {
        public var bytes: Swift.Int
        /// type/subtype without parameters
        public var mediaType: Swift.String
        public var purpose: Swift.String
        public init(bytes v_bytes: Swift.Int, mediaType v_mediaType: Swift.String, purpose v_purpose: Swift.String) {
            self.bytes = v_bytes
            self.mediaType = v_mediaType
            self.purpose = v_purpose
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case mediaType = "media_type"
            case purpose = "purpose"
        }
    }

    public struct NewJob: Odin.RawModel {
        /// in the form of the provider that runs the kind, without a model
        public var body: [Swift.String: Odin.JSONValue]
        public var kind: Kind
        public var name: Swift.String
        public init(body v_body: [Swift.String: Odin.JSONValue], kind v_kind: Kind, name v_name: Swift.String) {
            self.body = v_body
            self.kind = v_kind
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case kind = "kind"
            case name = "name"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let batch = Self(rawValue: "batch")
            public static let video = Self(rawValue: "video")
        }
    }

    public struct OpenedFile: Odin.RawModel {
        public var file: HuginnRaw.File
        public var upload: Upload
        public init(file v_file: HuginnRaw.File, upload v_upload: Upload) {
            self.file = v_file
            self.upload = v_upload
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case file = "file"
            case upload = "upload"
        }
        public struct Upload: Odin.RawModel {
            public var expiresAt: Swift.String
            public var headers: [Swift.String: Swift.String]
            public var method: Method
            public var url: Swift.String
            public init(expiresAt v_expiresAt: Swift.String, headers v_headers: [Swift.String: Swift.String], method v_method: Method, url v_url: Swift.String) {
                self.expiresAt = v_expiresAt
                self.headers = v_headers
                self.method = v_method
                self.url = v_url
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case expiresAt = "expires_at"
                case headers = "headers"
                case method = "method"
                case url = "url"
            }
            public struct Method: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let put = Self(rawValue: "PUT")
            }
        }
    }

    public struct OrderGuardsAnswer: Odin.RawModel {
        public var guards: [HuginnRaw.Guard]
        public var nextCursor: Swift.String?
        public init(guards v_guards: [HuginnRaw.Guard], nextCursor v_nextCursor: Swift.String?) {
            self.guards = v_guards
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case guards = "guards"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(guards, forKey: .guards)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct OrderGuardsBody: Odin.RawModel {
        /// every guard once
        public var ids: [Swift.String]
        public init(ids v_ids: [Swift.String]) {
            self.ids = v_ids
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ids = "ids"
        }
    }

    public struct OrderRulesAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var rules: [HuginnRaw.Rule]
        public init(nextCursor v_nextCursor: Swift.String?, rules v_rules: [HuginnRaw.Rule]) {
            self.nextCursor = v_nextCursor
            self.rules = v_rules
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case rules = "rules"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(rules, forKey: .rules)
        }
    }

    public struct OrderRulesBody: Odin.RawModel {
        /// every rule once
        public var ids: [Swift.String]
        public init(ids v_ids: [Swift.String]) {
            self.ids = v_ids
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ids = "ids"
        }
    }

    /// A ceiling that applies to the caller. limit_credits and used_credits are absent for the ceilings of the installation and of groups, unless the caller holds huginn.usage.read.
    public struct OwnCeiling: Odin.RawModel {
        public var limitCredits: Swift.Int?
        public var resetsAt: Swift.String
        /// installation, group, user or key
        public var subjectKind: Swift.String
        /// settled and held
        public var usedCredits: Swift.Int?
        /// used of the limit, rounded down; may be over 100. With a limit of 0 it is 0 when nothing is used and 100 otherwise.
        public var usedPercent: Swift.Int
        public var window: Swift.String
        public init(limitCredits v_limitCredits: Swift.Int? = nil, resetsAt v_resetsAt: Swift.String, subjectKind v_subjectKind: Swift.String, usedCredits v_usedCredits: Swift.Int? = nil, usedPercent v_usedPercent: Swift.Int, window v_window: Swift.String) {
            self.limitCredits = v_limitCredits
            self.resetsAt = v_resetsAt
            self.subjectKind = v_subjectKind
            self.usedCredits = v_usedCredits
            self.usedPercent = v_usedPercent
            self.window = v_window
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case limitCredits = "limit_credits"
            case resetsAt = "resets_at"
            case subjectKind = "subject_kind"
            case usedCredits = "used_credits"
            case usedPercent = "used_percent"
            case window = "window"
        }
    }

    public struct PastCalls: Odin.RawModel {
        /// tried calls whose kept text holds a placeholder such as [email]: what stood there cannot be found any more
        public var alreadyMasked: Swift.Int
        /// the calls counted in `would`, at most 500
        public var calls: [CallsItem]
        /// only of a model guard, in credits
        public var cost: Cost?
        public var from: Swift.String
        /// traces of the range, whatever they hold, as Saga counted them when the try began; of a guard for some names, those with a call of one of them, but all traces when the names and the slugs of their models are more than 100 together
        public var inRange: Swift.Int
        /// traces that were read and hold a call that Huginn sent
        public var looked: Swift.Int
        /// calls the guard is not for: of another name, or vectors for a guard of the answer
        public var notApplied: Swift.Int
        /// traces of `in_range` that the try did not come to, since it reached its limit or was stopped: all others were read, could not be read (`traces_not_read`), or hold no call of Huginn. 0 when the whole range was gone through. Whether these hold a call the draft is for is not known. A trace that was written or ended while the try ran can move the number by itself
        public var notReached: Swift.Int
        /// calls that could not be tried, by the reason
        public var notTried: NotTried
        /// why the try ended early: the 20 seconds, the requests a member may send to Saga, the ceiling of cost of a model guard, or the most requests it may send (as many as `limit`), or, once a request to a model was paid for, a failure after which the answer says what was done; the numbers are of what was looked at by then
        public var stopped: Stopped?
        public var to: Swift.String
        /// whose the calls counted in `would` are. Saga gives a member who may read traces the user of each, so no further right is needed
        public var touched: Touched
        /// traces, not calls, that could not be read or not to their end; how many calls of Huginn they hold is not known, so they are in no other number
        public var tracesNotRead: TracesNotRead
        /// calls that were tried
        public var tried: Swift.Int
        /// calls the draft would have treated in another way; `change` is a rule that gives another name or policy, or lets go what a saved rule refuses
        public var would: Would
        public init(alreadyMasked v_alreadyMasked: Swift.Int, calls v_calls: [CallsItem], cost v_cost: Cost? = nil, from v_from: Swift.String, inRange v_inRange: Swift.Int, looked v_looked: Swift.Int, notApplied v_notApplied: Swift.Int, notReached v_notReached: Swift.Int, notTried v_notTried: NotTried, stopped v_stopped: Stopped?, to v_to: Swift.String, touched v_touched: Touched, tracesNotRead v_tracesNotRead: TracesNotRead, tried v_tried: Swift.Int, would v_would: Would) {
            self.alreadyMasked = v_alreadyMasked
            self.calls = v_calls
            self.cost = v_cost
            self.from = v_from
            self.inRange = v_inRange
            self.looked = v_looked
            self.notApplied = v_notApplied
            self.notReached = v_notReached
            self.notTried = v_notTried
            self.stopped = v_stopped
            self.to = v_to
            self.touched = v_touched
            self.tracesNotRead = v_tracesNotRead
            self.tried = v_tried
            self.would = v_would
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case alreadyMasked = "already_masked"
            case calls = "calls"
            case cost = "cost"
            case from = "from"
            case inRange = "in_range"
            case looked = "looked"
            case notApplied = "not_applied"
            case notReached = "not_reached"
            case notTried = "not_tried"
            case stopped = "stopped"
            case to = "to"
            case touched = "touched"
            case tracesNotRead = "traces_not_read"
            case tried = "tried"
            case would = "would"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(alreadyMasked, forKey: .alreadyMasked)
            try c.encode(calls, forKey: .calls)
            try c.encodeIfPresent(cost, forKey: .cost)
            try c.encode(from, forKey: .from)
            try c.encode(inRange, forKey: .inRange)
            try c.encode(looked, forKey: .looked)
            try c.encode(notApplied, forKey: .notApplied)
            try c.encode(notReached, forKey: .notReached)
            try c.encode(notTried, forKey: .notTried)
            try c.encode(stopped, forKey: .stopped)
            try c.encode(to, forKey: .to)
            try c.encode(touched, forKey: .touched)
            try c.encode(tracesNotRead, forKey: .tracesNotRead)
            try c.encode(tried, forKey: .tried)
            try c.encode(would, forKey: .would)
        }
        public struct CallsItem: Odin.RawModel {
            public var at: Swift.String
            public var call: Swift.String
            public var detector: Swift.String?
            public var effect: Effect
            /// not_maskable or not_readable of a pattern guard; of a model guard the short code its model gave
            public var reason: Swift.String?
            public var trace: Swift.String
            public init(at v_at: Swift.String, call v_call: Swift.String, detector v_detector: Swift.String? = nil, effect v_effect: Effect, reason v_reason: Swift.String? = nil, trace v_trace: Swift.String) {
                self.at = v_at
                self.call = v_call
                self.detector = v_detector
                self.effect = v_effect
                self.reason = v_reason
                self.trace = v_trace
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case at = "at"
                case call = "call"
                case detector = "detector"
                case effect = "effect"
                case reason = "reason"
                case trace = "trace"
            }
            public struct Effect: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let refuse = Self(rawValue: "refuse")
                public static let mask = Self(rawValue: "mask")
                public static let flag = Self(rawValue: "flag")
                public static let change = Self(rawValue: "change")
            }
        }
        /// only of a model guard, in credits
        public struct Cost: Odin.RawModel {
            /// requests sent to the model
            public var asked: Swift.Int
            /// 0: the model was not asked
            public var ceilingCredits: Swift.Int
            /// the most such a try can cost: the dearest route, the longest text and as many requests as `limit`
            public var mostCredits: Swift.Int
            public var spentCredits: Swift.Int
            public init(asked v_asked: Swift.Int, ceilingCredits v_ceilingCredits: Swift.Int, mostCredits v_mostCredits: Swift.Int, spentCredits v_spentCredits: Swift.Int) {
                self.asked = v_asked
                self.ceilingCredits = v_ceilingCredits
                self.mostCredits = v_mostCredits
                self.spentCredits = v_spentCredits
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case asked = "asked"
                case ceilingCredits = "ceiling_credits"
                case mostCredits = "most_credits"
                case spentCredits = "spent_credits"
            }
        }
        /// calls that could not be tried, by the reason
        public struct NotTried: Odin.RawModel {
            public var ceiling: Swift.Int?
            public var cut: Swift.Int?
            public var modelFailed: Swift.Int?
            public var modelGuard: Swift.Int?
            public var noAnswer: Swift.Int?
            public var notKept: Swift.Int?
            /// a mask that stands before a model guard could not hide the text, so nothing of it was sent
            public var notMaskable: Swift.Int?
            public var notReadable: Swift.Int?
            public var programError: Swift.Int?
            public var requests: Swift.Int?
            public var time: Swift.Int?
            public var tooLarge: Swift.Int?
            public var userFacts: Swift.Int?
            public var withheld: Swift.Int?
            public init(ceiling v_ceiling: Swift.Int? = nil, cut v_cut: Swift.Int? = nil, modelFailed v_modelFailed: Swift.Int? = nil, modelGuard v_modelGuard: Swift.Int? = nil, noAnswer v_noAnswer: Swift.Int? = nil, notKept v_notKept: Swift.Int? = nil, notMaskable v_notMaskable: Swift.Int? = nil, notReadable v_notReadable: Swift.Int? = nil, programError v_programError: Swift.Int? = nil, requests v_requests: Swift.Int? = nil, time v_time: Swift.Int? = nil, tooLarge v_tooLarge: Swift.Int? = nil, userFacts v_userFacts: Swift.Int? = nil, withheld v_withheld: Swift.Int? = nil) {
                self.ceiling = v_ceiling
                self.cut = v_cut
                self.modelFailed = v_modelFailed
                self.modelGuard = v_modelGuard
                self.noAnswer = v_noAnswer
                self.notKept = v_notKept
                self.notMaskable = v_notMaskable
                self.notReadable = v_notReadable
                self.programError = v_programError
                self.requests = v_requests
                self.time = v_time
                self.tooLarge = v_tooLarge
                self.userFacts = v_userFacts
                self.withheld = v_withheld
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case ceiling = "ceiling"
                case cut = "cut"
                case modelFailed = "model_failed"
                case modelGuard = "model_guard"
                case noAnswer = "no_answer"
                case notKept = "not_kept"
                case notMaskable = "not_maskable"
                case notReadable = "not_readable"
                case programError = "program_error"
                case requests = "requests"
                case time = "time"
                case tooLarge = "too_large"
                case userFacts = "user_facts"
                case withheld = "withheld"
            }
        }
        /// why the try ended early: the 20 seconds, the requests a member may send to Saga, the ceiling of cost of a model guard, or the most requests it may send (as many as `limit`), or, once a request to a model was paid for, a failure after which the answer says what was done; the numbers are of what was looked at by then
        public struct Stopped: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let time = Self(rawValue: "time")
            public static let rate = Self(rawValue: "rate")
            public static let ceiling = Self(rawValue: "ceiling")
            public static let requests = Self(rawValue: "requests")
            public static let failed = Self(rawValue: "failed")
        }
        /// whose the calls counted in `would` are. Saga gives a member who may read traces the user of each, so no further right is needed
        public struct Touched: Odin.RawModel {
            /// ids of these users, those of the newest calls first, at most 100
            public var ids: [Swift.String]
            /// different users
            public var users: Swift.Int
            /// calls of a key that named no user
            public var withoutUser: Swift.Int
            public init(ids v_ids: [Swift.String], users v_users: Swift.Int, withoutUser v_withoutUser: Swift.Int) {
                self.ids = v_ids
                self.users = v_users
                self.withoutUser = v_withoutUser
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case ids = "ids"
                case users = "users"
                case withoutUser = "without_user"
            }
        }
        /// traces, not calls, that could not be read or not to their end; how many calls of Huginn they hold is not known, so they are in no other number
        public struct TracesNotRead: Odin.RawModel {
            public var notKept: Swift.Int?
            public var programError: Swift.Int?
            public var tooLarge: Swift.Int?
            public init(notKept v_notKept: Swift.Int? = nil, programError v_programError: Swift.Int? = nil, tooLarge v_tooLarge: Swift.Int? = nil) {
                self.notKept = v_notKept
                self.programError = v_programError
                self.tooLarge = v_tooLarge
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case notKept = "not_kept"
                case programError = "program_error"
                case tooLarge = "too_large"
            }
        }
        /// calls the draft would have treated in another way; `change` is a rule that gives another name or policy, or lets go what a saved rule refuses
        public struct Would: Odin.RawModel {
            public var change: Swift.Int
            public var flag: Swift.Int
            public var mask: Swift.Int
            public var refuse: Swift.Int
            public init(change v_change: Swift.Int, flag v_flag: Swift.Int, mask v_mask: Swift.Int, refuse v_refuse: Swift.Int) {
                self.change = v_change
                self.flag = v_flag
                self.mask = v_mask
                self.refuse = v_refuse
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case change = "change"
                case flag = "flag"
                case mask = "mask"
                case refuse = "refuse"
            }
        }
    }

    public struct Price: Odin.RawModel {
        public var credits: Swift.Int
        public var id: Swift.String
        public var per: Swift.Int
        public var providerId: Swift.String
        public var tierFrom: Swift.Int
        public var unit: Swift.String
        public var upstreamModel: Swift.String
        public var validFrom: Swift.String
        public init(credits v_credits: Swift.Int, id v_id: Swift.String, per v_per: Swift.Int, providerId v_providerId: Swift.String, tierFrom v_tierFrom: Swift.Int, unit v_unit: Swift.String, upstreamModel v_upstreamModel: Swift.String, validFrom v_validFrom: Swift.String) {
            self.credits = v_credits
            self.id = v_id
            self.per = v_per
            self.providerId = v_providerId
            self.tierFrom = v_tierFrom
            self.unit = v_unit
            self.upstreamModel = v_upstreamModel
            self.validFrom = v_validFrom
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case id = "id"
            case per = "per"
            case providerId = "provider_id"
            case tierFrom = "tier_from"
            case unit = "unit"
            case upstreamModel = "upstream_model"
            case validFrom = "valid_from"
        }
    }

    public struct Provider: Odin.RawModel {
        public var baseUrl: Swift.String
        public var budgetCredits: Swift.Int?
        public var budgetWindow: Swift.String?
        public var driver: Swift.String
        public var enabled: Swift.Bool
        public var hasSecret: Swift.Bool
        public var id: Swift.String
        public var name: Swift.String
        public var options: [Swift.String: Swift.String]
        public var rpm: Swift.Int?
        public var tpm: Swift.Int?
        public var version: Swift.Int
        public init(baseUrl v_baseUrl: Swift.String, budgetCredits v_budgetCredits: Swift.Int?, budgetWindow v_budgetWindow: Swift.String?, driver v_driver: Swift.String, enabled v_enabled: Swift.Bool, hasSecret v_hasSecret: Swift.Bool, id v_id: Swift.String, name v_name: Swift.String, options v_options: [Swift.String: Swift.String], rpm v_rpm: Swift.Int?, tpm v_tpm: Swift.Int?, version v_version: Swift.Int) {
            self.baseUrl = v_baseUrl
            self.budgetCredits = v_budgetCredits
            self.budgetWindow = v_budgetWindow
            self.driver = v_driver
            self.enabled = v_enabled
            self.hasSecret = v_hasSecret
            self.id = v_id
            self.name = v_name
            self.options = v_options
            self.rpm = v_rpm
            self.tpm = v_tpm
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case baseUrl = "base_url"
            case budgetCredits = "budget_credits"
            case budgetWindow = "budget_window"
            case driver = "driver"
            case enabled = "enabled"
            case hasSecret = "has_secret"
            case id = "id"
            case name = "name"
            case options = "options"
            case rpm = "rpm"
            case tpm = "tpm"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(baseUrl, forKey: .baseUrl)
            try c.encode(budgetCredits, forKey: .budgetCredits)
            try c.encode(budgetWindow, forKey: .budgetWindow)
            try c.encode(driver, forKey: .driver)
            try c.encode(enabled, forKey: .enabled)
            try c.encode(hasSecret, forKey: .hasSecret)
            try c.encode(id, forKey: .id)
            try c.encode(name, forKey: .name)
            try c.encode(options, forKey: .options)
            try c.encode(rpm, forKey: .rpm)
            try c.encode(tpm, forKey: .tpm)
            try c.encode(version, forKey: .version)
        }
    }

    public struct RaiseCeilingBody: Odin.RawModel {
        public var raisedCredits: Swift.Int
        public var raisedUntil: Swift.String
        public var version: Swift.Int
        public init(raisedCredits v_raisedCredits: Swift.Int, raisedUntil v_raisedUntil: Swift.String, version v_version: Swift.Int) {
            self.raisedCredits = v_raisedCredits
            self.raisedUntil = v_raisedUntil
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case raisedCredits = "raised_credits"
            case raisedUntil = "raised_until"
            case version = "version"
        }
    }

    public struct Route: Odin.RawModel {
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var modelId: Swift.String
        public var priority: Swift.Int
        public var providerId: Swift.String
        public var upstreamModel: Swift.String
        public var version: Swift.Int
        public var weight: Swift.Int
        public init(enabled v_enabled: Swift.Bool, id v_id: Swift.String, modelId v_modelId: Swift.String, priority v_priority: Swift.Int, providerId v_providerId: Swift.String, upstreamModel v_upstreamModel: Swift.String, version v_version: Swift.Int, weight v_weight: Swift.Int) {
            self.enabled = v_enabled
            self.id = v_id
            self.modelId = v_modelId
            self.priority = v_priority
            self.providerId = v_providerId
            self.upstreamModel = v_upstreamModel
            self.version = v_version
            self.weight = v_weight
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case id = "id"
            case modelId = "model_id"
            case priority = "priority"
            case providerId = "provider_id"
            case upstreamModel = "upstream_model"
            case version = "version"
            case weight = "weight"
        }
    }

    public struct Rule: Odin.RawModel {
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var position: Swift.Int
        public var then: Then
        public var title: Swift.String
        public var version: Swift.Int
        public var when: [WhenItem]
        public init(enabled v_enabled: Swift.Bool, id v_id: Swift.String, position v_position: Swift.Int, then v_then: Then, title v_title: Swift.String, version v_version: Swift.Int, when v_when: [WhenItem]) {
            self.enabled = v_enabled
            self.id = v_id
            self.position = v_position
            self.then = v_then
            self.title = v_title
            self.version = v_version
            self.when = v_when
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case id = "id"
            case position = "position"
            case then = "then"
            case title = "title"
            case version = "version"
            case when = "when"
        }
        public struct Then: Odin.RawModel {
            /// a short reason code, answered as details.reason of 403 rule_refused
            public var refuse: Swift.String?
            /// The name that serves the call in place of the asked one. It is not checked for who may see it: a rule can lead callers to a name they may not ask for themselves. The answer shows the asked name.
            public var useName: Swift.String?
            public var usePolicy: UsePolicy?
            public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: UsePolicy? = nil) {
                self.refuse = v_refuse
                self.useName = v_useName
                self.usePolicy = v_usePolicy
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case refuse = "refuse"
                case useName = "use_name"
                case usePolicy = "use_policy"
            }
            public struct UsePolicy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let priority = Self(rawValue: "priority")
                public static let split = Self(rawValue: "split")
                public static let cheapest = Self(rawValue: "cheapest")
                public static let fastest = Self(rawValue: "fastest")
                public static let stable = Self(rawValue: "stable")
            }
        }
        public struct WhenItem: Odin.RawModel {
            /// name, door, stream, has_tools, has_images, input_tokens, caller, user.role, user.groups, user.attr.<name>, key.id, tag.<name>
            public var field: Swift.String
            public var op: Op
            public var value: Odin.JSONValue
            public init(field v_field: Swift.String, op v_op: Op, value v_value: Odin.JSONValue) {
                self.field = v_field
                self.op = v_op
                self.value = v_value
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case field = "field"
                case op = "op"
                case value = "value"
            }
            public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let eq = Self(rawValue: "eq")
                public static let ne = Self(rawValue: "ne")
                public static let `in` = Self(rawValue: "in")
                public static let notIn = Self(rawValue: "not_in")
                public static let gt = Self(rawValue: "gt")
                public static let lt = Self(rawValue: "lt")
                public static let exists = Self(rawValue: "exists")
            }
        }
    }

    public struct Shares: Odin.RawModel {
        public var otherCredits: Swift.Int
        public var top: [TopItem]
        public init(otherCredits v_otherCredits: Swift.Int, top v_top: [TopItem]) {
            self.otherCredits = v_otherCredits
            self.top = v_top
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case otherCredits = "other_credits"
            case top = "top"
        }
        public struct TopItem: Odin.RawModel {
            public var credits: Swift.Int
            public var id: Swift.String
            public init(credits v_credits: Swift.Int, id v_id: Swift.String) {
                self.credits = v_credits
                self.id = v_id
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case credits = "credits"
                case id = "id"
            }
        }
    }

    public struct Spent: Odin.RawModel {
        public var calls: Swift.Int
        public var credits: Swift.Int
        public init(calls v_calls: Swift.Int, credits v_credits: Swift.Int) {
            self.calls = v_calls
            self.credits = v_credits
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case calls = "calls"
            case credits = "credits"
        }
    }

    public struct TestProviderAnswer: Odin.RawModel {
        public var code: Code
        public var durationMs: Swift.Int
        public var ok: Swift.Bool
        /// the provider's HTTP status; null when none came
        public var status: Swift.Int?
        public init(code v_code: Code, durationMs v_durationMs: Swift.Int, ok v_ok: Swift.Bool, status v_status: Swift.Int?) {
            self.code = v_code
            self.durationMs = v_durationMs
            self.ok = v_ok
            self.status = v_status
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case durationMs = "duration_ms"
            case ok = "ok"
            case status = "status"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(code, forKey: .code)
            try c.encode(durationMs, forKey: .durationMs)
            try c.encode(ok, forKey: .ok)
            try c.encode(status, forKey: .status)
        }
        public struct Code: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let ok = Self(rawValue: "ok")
            public static let unreachable = Self(rawValue: "unreachable")
            public static let addressRefused = Self(rawValue: "address_refused")
            public static let timeout = Self(rawValue: "timeout")
            public static let keyRefused = Self(rawValue: "key_refused")
            public static let rateLimited = Self(rawValue: "rate_limited")
            public static let refused = Self(rawValue: "refused")
            public static let providerError = Self(rawValue: "provider_error")
            public static let unexpectedAnswer = Self(rawValue: "unexpected_answer")
        }
    }

    public struct TestProviderBody: Odin.RawModel {
        /// left out: that of the provider's first route
        public var upstreamModel: Swift.String?
        public init(upstreamModel v_upstreamModel: Swift.String? = nil) {
            self.upstreamModel = v_upstreamModel
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case upstreamModel = "upstream_model"
        }
    }

    public struct TriedCall: Odin.RawModel {
        public var cache: Cache
        /// the chain in the order in which it would be tried
        public var candidates: [CandidatesItem]
        /// the ceilings and the budget that the first candidate, or the one that is refused, is held in, as ceilings/state shows them
        public var ceilings: [CeilingsItem]
        /// what was not run. key: Heimdall did not tell of the named key in time, so the outcome is unknown whatever a step says.model_guard: a guard that asks a model. cache: an answer kept earlier may serve the call; whether there is one is not looked at, since a find would tell that the named user asked exactly this. draw: the policy fastest orders a tenth of the calls by priority, so another candidate may be the first. provider: the provider's address or model is not usable, and what the gateway then does depends on the others. address: the address of the first candidate may not be reached (a private one while odin.net.allow_private is off, or one that is never reached) or its name was not found now; the call goes on to the next candidate, and without one ends in upstream_error.
        public var dependsOn: [DependsOnItem]
        /// what the caller would get; null when nothing that was run refuses. details names a field or a feature only in a word that this program knows: an unknown one is the caller's text, and is left out.
        public var error: Error?
        public var estimate: Estimate?
        public var guards: Guards
        /// the limits a minute and of calls at once that apply
        public var limits: [LimitsItem]
        /// what serves the call, after the rule; for a model asked by its slug that model
        public var name: Name?
        /// allowed: the call reaches a provider, or is answered from the cache. refused: it does not, whatever depends_on says; when model_guard is there, a guard may refuse it before with another code. unknown: what depends_on names decides.
        public var outcome: Outcome
        /// a guard masked something; what it was is not shown
        public var questionChanged: Swift.Bool
        public var rule: Rule?
        /// the rules up to the one that matches, as in rules/try
        public var rules: [RulesItem]
        /// those that were run, in their order; the call ends at the one that has refused
        public var steps: [StepsItem]
        /// of the catalogue that was used
        public var version: Swift.Int
        public init(cache v_cache: Cache, candidates v_candidates: [CandidatesItem], ceilings v_ceilings: [CeilingsItem], dependsOn v_dependsOn: [DependsOnItem], error v_error: Error?, estimate v_estimate: Estimate?, guards v_guards: Guards, limits v_limits: [LimitsItem], name v_name: Name?, outcome v_outcome: Outcome, questionChanged v_questionChanged: Swift.Bool, rule v_rule: Rule?, rules v_rules: [RulesItem], steps v_steps: [StepsItem], version v_version: Swift.Int) {
            self.cache = v_cache
            self.candidates = v_candidates
            self.ceilings = v_ceilings
            self.dependsOn = v_dependsOn
            self.error = v_error
            self.estimate = v_estimate
            self.guards = v_guards
            self.limits = v_limits
            self.name = v_name
            self.outcome = v_outcome
            self.questionChanged = v_questionChanged
            self.rule = v_rule
            self.rules = v_rules
            self.steps = v_steps
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cache = "cache"
            case candidates = "candidates"
            case ceilings = "ceilings"
            case dependsOn = "depends_on"
            case error = "error"
            case estimate = "estimate"
            case guards = "guards"
            case limits = "limits"
            case name = "name"
            case outcome = "outcome"
            case questionChanged = "question_changed"
            case rule = "rule"
            case rules = "rules"
            case steps = "steps"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(cache, forKey: .cache)
            try c.encode(candidates, forKey: .candidates)
            try c.encode(ceilings, forKey: .ceilings)
            try c.encode(dependsOn, forKey: .dependsOn)
            try c.encode(error, forKey: .error)
            try c.encode(estimate, forKey: .estimate)
            try c.encode(guards, forKey: .guards)
            try c.encode(limits, forKey: .limits)
            try c.encode(name, forKey: .name)
            try c.encode(outcome, forKey: .outcome)
            try c.encode(questionChanged, forKey: .questionChanged)
            try c.encode(rule, forKey: .rule)
            try c.encode(rules, forKey: .rules)
            try c.encode(steps, forKey: .steps)
            try c.encode(version, forKey: .version)
        }
        public struct Cache: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let off = Self(rawValue: "off")
            public static let possible = Self(rawValue: "possible")
        }
        public struct CandidatesItem: Odin.RawModel {
            /// left out, because the budget of its provider has no room
            public var budgetFull: Swift.Bool
            public var estimatedCredits: Swift.Int
            /// the one that is asked first
            public var first: Swift.Bool
            /// its slug
            public var model: Swift.String
            public var provider: Swift.String
            public var route: Swift.String
            public init(budgetFull v_budgetFull: Swift.Bool, estimatedCredits v_estimatedCredits: Swift.Int, first v_first: Swift.Bool, model v_model: Swift.String, provider v_provider: Swift.String, route v_route: Swift.String) {
                self.budgetFull = v_budgetFull
                self.estimatedCredits = v_estimatedCredits
                self.first = v_first
                self.model = v_model
                self.provider = v_provider
                self.route = v_route
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case budgetFull = "budget_full"
                case estimatedCredits = "estimated_credits"
                case first = "first"
                case model = "model"
                case provider = "provider"
                case route = "route"
            }
        }
        public struct CeilingsItem: Odin.RawModel {
            public var held: Swift.Int
            public var limitCredits: Swift.Int
            public var resetsAt: Swift.String
            public var settled: Swift.Int
            public var stops: Swift.Bool
            /// empty for the installation, for a group, for a run, and for a user or a key that the request does not name
            public var subjectId: Swift.String
            public var subjectKind: SubjectKind
            public var window: Window
            public init(held v_held: Swift.Int, limitCredits v_limitCredits: Swift.Int, resetsAt v_resetsAt: Swift.String, settled v_settled: Swift.Int, stops v_stops: Swift.Bool, subjectId v_subjectId: Swift.String, subjectKind v_subjectKind: SubjectKind, window v_window: Window) {
                self.held = v_held
                self.limitCredits = v_limitCredits
                self.resetsAt = v_resetsAt
                self.settled = v_settled
                self.stops = v_stops
                self.subjectId = v_subjectId
                self.subjectKind = v_subjectKind
                self.window = v_window
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case held = "held"
                case limitCredits = "limit_credits"
                case resetsAt = "resets_at"
                case settled = "settled"
                case stops = "stops"
                case subjectId = "subject_id"
                case subjectKind = "subject_kind"
                case window = "window"
            }
            public struct SubjectKind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let installation = Self(rawValue: "installation")
                public static let group = Self(rawValue: "group")
                public static let user = Self(rawValue: "user")
                public static let key = Self(rawValue: "key")
                public static let provider = Self(rawValue: "provider")
                public static let run = Self(rawValue: "run")
            }
            public struct Window: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let day = Self(rawValue: "day")
                public static let week = Self(rawValue: "week")
                public static let month = Self(rawValue: "month")
                public static let run = Self(rawValue: "run")
            }
        }
        public struct DependsOnItem: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let key = Self(rawValue: "key")
            public static let modelGuard = Self(rawValue: "model_guard")
            public static let cache = Self(rawValue: "cache")
            public static let draw = Self(rawValue: "draw")
            public static let provider = Self(rawValue: "provider")
            public static let address = Self(rawValue: "address")
        }
        /// what the caller would get; null when nothing that was run refuses. details names a field or a feature only in a word that this program knows: an unknown one is the caller's text, and is left out.
        public struct Error: Odin.RawModel {
            public var code: Swift.String
            public var details: [Swift.String: Odin.JSONValue]
            public var message: Swift.String
            public var status: Swift.Int
            public init(code v_code: Swift.String, details v_details: [Swift.String: Odin.JSONValue], message v_message: Swift.String, status v_status: Swift.Int) {
                self.code = v_code
                self.details = v_details
                self.message = v_message
                self.status = v_status
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case code = "code"
                case details = "details"
                case message = "message"
                case status = "status"
            }
        }
        public struct Estimate: Odin.RawModel {
            public var answers: Swift.Int
            public var inputTokens: Swift.Int
            /// of one answer
            public var outputTokens: Swift.Int
            public init(answers v_answers: Swift.Int, inputTokens v_inputTokens: Swift.Int, outputTokens v_outputTokens: Swift.Int) {
                self.answers = v_answers
                self.inputTokens = v_inputTokens
                self.outputTokens = v_outputTokens
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case answers = "answers"
                case inputTokens = "input_tokens"
                case outputTokens = "output_tokens"
            }
        }
        public struct Guards: Odin.RawModel {
            /// the guards of the question in their order
            public var input: [InputItem]
            /// the guards that would run on the answer
            public var output: [OutputItem]
            public init(input v_input: [InputItem], output v_output: [OutputItem]) {
                self.input = v_input
                self.output = v_output
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case input = "input"
                case output = "output"
            }
            public struct InputItem: Odin.RawModel {
                public var action: Swift.String
                public var found: [FoundItem]
                public var `guard`: Swift.String
                /// not_run: it asks a model, which a try does not. not_reached: a guard before it refused.
                public var result: Result
                public init(action v_action: Swift.String, found v_found: [FoundItem], `guard` v_guard: Swift.String, result v_result: Result) {
                    self.action = v_action
                    self.found = v_found
                    self.`guard` = v_guard
                    self.result = v_result
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case action = "action"
                    case found = "found"
                    case `guard` = "guard"
                    case result = "result"
                }
                public struct FoundItem: Odin.RawModel {
                    public var action: Swift.String
                    public var detector: Swift.String?
                    public var reason: Swift.String?
                    public init(action v_action: Swift.String, detector v_detector: Swift.String? = nil, reason v_reason: Swift.String? = nil) {
                        self.action = v_action
                        self.detector = v_detector
                        self.reason = v_reason
                    }
                    enum CodingKeys: Swift.String, Swift.CodingKey {
                        case action = "action"
                        case detector = "detector"
                        case reason = "reason"
                    }
                }
                /// not_run: it asks a model, which a try does not. not_reached: a guard before it refused.
                public struct Result: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let passed = Self(rawValue: "passed")
                    public static let flagged = Self(rawValue: "flagged")
                    public static let masked = Self(rawValue: "masked")
                    public static let refused = Self(rawValue: "refused")
                    public static let notRun = Self(rawValue: "not_run")
                    public static let notReached = Self(rawValue: "not_reached")
                }
            }
            public struct OutputItem: Odin.RawModel {
                public var action: Swift.String
                public var `guard`: Swift.String
                public init(action v_action: Swift.String, `guard` v_guard: Swift.String) {
                    self.action = v_action
                    self.`guard` = v_guard
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case action = "action"
                    case `guard` = "guard"
                }
            }
        }
        public struct LimitsItem: Odin.RawModel {
            public var concurrent: Swift.Int?
            public var rpm: Swift.Int?
            /// rpm, tpm or concurrent, when it refuses the call now
            public var stops: Swift.String?
            public var subjectKind: SubjectKind
            public var tpm: Swift.Int?
            public init(concurrent v_concurrent: Swift.Int?, rpm v_rpm: Swift.Int?, stops v_stops: Swift.String?, subjectKind v_subjectKind: SubjectKind, tpm v_tpm: Swift.Int?) {
                self.concurrent = v_concurrent
                self.rpm = v_rpm
                self.stops = v_stops
                self.subjectKind = v_subjectKind
                self.tpm = v_tpm
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case concurrent = "concurrent"
                case rpm = "rpm"
                case stops = "stops"
                case subjectKind = "subject_kind"
                case tpm = "tpm"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(concurrent, forKey: .concurrent)
                try c.encode(rpm, forKey: .rpm)
                try c.encode(stops, forKey: .stops)
                try c.encode(subjectKind, forKey: .subjectKind)
                try c.encode(tpm, forKey: .tpm)
            }
            public struct SubjectKind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let installation = Self(rawValue: "installation")
                public static let user = Self(rawValue: "user")
                public static let key = Self(rawValue: "key")
            }
        }
        /// what serves the call, after the rule; for a model asked by its slug that model
        public struct Name: Odin.RawModel {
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
        /// allowed: the call reaches a provider, or is answered from the cache. refused: it does not, whatever depends_on says; when model_guard is there, a guard may refuse it before with another code. unknown: what depends_on names decides.
        public struct Outcome: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let allowed = Self(rawValue: "allowed")
            public static let refused = Self(rawValue: "refused")
            public static let unknown = Self(rawValue: "unknown")
        }
        public struct Rule: Odin.RawModel {
            public var id: Swift.String
            public var then: Then
            public init(id v_id: Swift.String, then v_then: Then) {
                self.id = v_id
                self.then = v_then
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case then = "then"
            }
            public struct Then: Odin.RawModel {
                public var refuse: Swift.String?
                public var useName: Swift.String?
                public var usePolicy: Swift.String?
                public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: Swift.String? = nil) {
                    self.refuse = v_refuse
                    self.useName = v_useName
                    self.usePolicy = v_usePolicy
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case refuse = "refuse"
                    case useName = "use_name"
                    case usePolicy = "use_policy"
                }
            }
        }
        public struct RulesItem: Odin.RawModel {
            public var failedCondition: Swift.Int?
            public var matched: Swift.Bool
            public var rule: Swift.String
            public var unreadable: Swift.Bool?
            public init(failedCondition v_failedCondition: Swift.Int? = nil, matched v_matched: Swift.Bool, rule v_rule: Swift.String, unreadable v_unreadable: Swift.Bool? = nil) {
                self.failedCondition = v_failedCondition
                self.matched = v_matched
                self.rule = v_rule
                self.unreadable = v_unreadable
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case failedCondition = "failed_condition"
                case matched = "matched"
                case rule = "rule"
                case unreadable = "unreadable"
            }
        }
        public struct StepsItem: Odin.RawModel {
            public var result: Result
            public var step: Step
            public init(result v_result: Result, step v_step: Step) {
                self.result = v_result
                self.step = v_step
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case result = "result"
                case step = "step"
            }
            public struct Result: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let passed = Self(rawValue: "passed")
                public static let refused = Self(rawValue: "refused")
            }
            public struct Step: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let access = Self(rawValue: "access")
                public static let read = Self(rawValue: "read")
                public static let limits = Self(rawValue: "limits")
                public static let rules = Self(rawValue: "rules")
                public static let wishes = Self(rawValue: "wishes")
                public static let name = Self(rawValue: "name")
                public static let guards = Self(rawValue: "guards")
                public static let cache = Self(rawValue: "cache")
                public static let chain = Self(rawValue: "chain")
                public static let ceilings = Self(rawValue: "ceilings")
                public static let request = Self(rawValue: "request")
            }
        }
    }

    public struct TryCallsBody: Odin.RawModel {
        /// the body of the call as it would be sent; the whole request is at most 1 MiB. It is not kept, logged or shown.
        public var body: Odin.JSONValue
        /// user: a signed-in user. app: another application with a user's token. user_key: a user's own key. key: an installation key, which may name a user. A user without a published record is 404, whatever the reason, unless a key is named: then the answer is what the door says to that key.
        public var caller: Caller
        public var door: Door
        /// for the door native only: the driver in the address
        public var driver: Swift.String?
        /// only those that decide something: accept, content-type, anthropic-version, anthropic-beta, openai-beta, odin-policy, odin-model, odin-provider, odin-no-fallback, odin-cache, odin-run-ceiling. Any other is refused, so that no credential is written here.
        public var headers: [Swift.String: Swift.String]?
        /// for the door native only: what follows the driver in the address
        public var path: Swift.String?
        /// by name, without odin-tag-
        public var tags: [Swift.String: Swift.String]?
        public init(body v_body: Odin.JSONValue, caller v_caller: Caller, door v_door: Door, driver v_driver: Swift.String? = nil, headers v_headers: [Swift.String: Swift.String]? = nil, path v_path: Swift.String? = nil, tags v_tags: [Swift.String: Swift.String]? = nil) {
            self.body = v_body
            self.caller = v_caller
            self.door = v_door
            self.driver = v_driver
            self.headers = v_headers
            self.path = v_path
            self.tags = v_tags
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case caller = "caller"
            case door = "door"
            case driver = "driver"
            case headers = "headers"
            case path = "path"
            case tags = "tags"
        }
        /// user: a signed-in user. app: another application with a user's token. user_key: a user's own key. key: an installation key, which may name a user. A user without a published record is 404, whatever the reason, unless a key is named: then the answer is what the door says to that key.
        public struct Caller: Odin.RawModel {
            /// takes the place of what is published of the user
            public var `as`: As?
            /// a key's id, for user_key (which then needs user) and key. The key is judged as the door judges it, by what Heimdall tells the member of it: a key that is expired, revoked or not there, or that the member may not see, is refused with invalid_key at the step access, and these look alike. Without it the key has used nothing yet.
            public var key: Swift.String?
            public var kind: Kind
            /// what the key or the application holds; huginn.call unless said, and act_for_user for a key that names a user. A key that is named counts with its own scopes, and these only when Heimdall does not tell.
            public var scopes: [Swift.String]?
            /// a user's id. Without it, as describes somebody who has used nothing yet.
            public var user: Swift.String?
            public init(`as` v_as: As? = nil, key v_key: Swift.String? = nil, kind v_kind: Kind, scopes v_scopes: [Swift.String]? = nil, user v_user: Swift.String? = nil) {
                self.`as` = v_as
                self.key = v_key
                self.kind = v_kind
                self.scopes = v_scopes
                self.user = v_user
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case `as` = "as"
                case key = "key"
                case kind = "kind"
                case scopes = "scopes"
                case user = "user"
            }
            /// takes the place of what is published of the user
            public struct As: Odin.RawModel {
                public var attrs: [Swift.String: Swift.String]?
                public var groups: [Swift.String]?
                public var role: Swift.String?
                public init(attrs v_attrs: [Swift.String: Swift.String]? = nil, groups v_groups: [Swift.String]? = nil, role v_role: Swift.String? = nil) {
                    self.attrs = v_attrs
                    self.groups = v_groups
                    self.role = v_role
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case attrs = "attrs"
                    case groups = "groups"
                    case role = "role"
                }
            }
            public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let user = Self(rawValue: "user")
                public static let app = Self(rawValue: "app")
                public static let userKey = Self(rawValue: "user_key")
                public static let key = Self(rawValue: "key")
            }
        }
        public struct Door: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let openaiChat = Self(rawValue: "openai_chat")
            public static let openaiResponses = Self(rawValue: "openai_responses")
            public static let embeddings = Self(rawValue: "embeddings")
            public static let native = Self(rawValue: "native")
            public static let anthropicMessages = Self(rawValue: "anthropic_messages")
        }
    }

    public enum TryGuardAnswer: Odin.RawModel {
        case option1(TryGuardAnswer1)
        case option2(TryGuardAnswer2)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (TryGuardAnswer1).init(from: decoder) { self = .option1(v); return }
            if let v = try? (TryGuardAnswer2).init(from: decoder) { self = .option2(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .option1(let v): try v.encode(to: encoder)
            case .option2(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
        public struct TryGuardAnswer1: Odin.RawModel {
            public var finds: [FindsItem]
            public var fired: Swift.Bool
            /// the text as a mask would leave it, whatever the guard's action
            public var masked: Swift.String
            public init(finds v_finds: [FindsItem], fired v_fired: Swift.Bool, masked v_masked: Swift.String) {
                self.finds = v_finds
                self.fired = v_fired
                self.masked = v_masked
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case finds = "finds"
                case fired = "fired"
                case masked = "masked"
            }
            public struct FindsItem: Odin.RawModel {
                public var count: Swift.Int
                public var detector: Swift.String
                public init(count v_count: Swift.Int, detector v_detector: Swift.String) {
                    self.count = v_count
                    self.detector = v_detector
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case count = "count"
                    case detector = "detector"
                }
            }
        }
        public struct TryGuardAnswer2: Odin.RawModel {
            public var allow: Swift.Bool
            public var credits: Swift.Int
            public var reason: Swift.String
            public init(allow v_allow: Swift.Bool, credits v_credits: Swift.Int, reason v_reason: Swift.String) {
                self.allow = v_allow
                self.credits = v_credits
                self.reason = v_reason
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case allow = "allow"
                case credits = "credits"
                case reason = "reason"
            }
        }
    }

    public struct TryGuardBody: Odin.RawModel {
        public var text: Swift.String
        public init(text v_text: Swift.String) {
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case text = "text"
        }
    }

    public struct TryPastGuardsBody: Odin.RawModel {
        /// only for a model guard: the most the try may cost, as the member agreed to it; needs `confirmation`
        public var ceilingCredits: Swift.Int?
        /// only with `ceiling_credits`, and required with it: a mark the client makes new for each yes. A mark already used (kept 24 hours), and a second try with a ceiling of the same member while one runs, answer 409 idempotency_conflict with details.reason `used` or `in_progress`
        public var confirmation: Swift.String?
        /// two days before `to` when left out
        public var from: Swift.String?
        public var `guard`: Guard
        /// the saved one that the draft would replace; what the draft leaves out is as it is saved
        public var id: Swift.String?
        /// traces, the newest first; 100 when left out
        public var limit: Swift.Int?
        /// now when left out; at most 31 days after `from`
        public var to: Swift.String?
        public init(ceilingCredits v_ceilingCredits: Swift.Int? = nil, confirmation v_confirmation: Swift.String? = nil, from v_from: Swift.String? = nil, `guard` v_guard: Guard, id v_id: Swift.String? = nil, limit v_limit: Swift.Int? = nil, to v_to: Swift.String? = nil) {
            self.ceilingCredits = v_ceilingCredits
            self.confirmation = v_confirmation
            self.from = v_from
            self.`guard` = v_guard
            self.id = v_id
            self.limit = v_limit
            self.to = v_to
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ceilingCredits = "ceiling_credits"
            case confirmation = "confirmation"
            case from = "from"
            case `guard` = "guard"
            case id = "id"
            case limit = "limit"
            case to = "to"
        }
        public struct Guard: Odin.RawModel {
            /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
            public var action: Action?
            /// kind pattern: {"detectors": [{"detector": email|phone|card|iban|ip_address}, {"detector": "words", "words": [...]}, {"detector": "regex", "patterns": [RE2, at most 20 of at most 500 characters]}, {"detector": "max_chars", "max": n}]}, each detector once. kind model: {"name", "instruction", "send": last_user_message|all_messages (stage input) or answer (stage output)}
            public var config: [Swift.String: Odin.JSONValue]?
            public var enabled: Swift.Bool?
            public var kind: Kind?
            /// ids of the names it applies to; empty for all
            public var names: [Swift.String]?
            public var onError: OnError?
            public var stage: Stage?
            public var streamMode: StreamMode?
            public var title: Swift.String?
            public init(action v_action: Action? = nil, config v_config: [Swift.String: Odin.JSONValue]? = nil, enabled v_enabled: Swift.Bool? = nil, kind v_kind: Kind? = nil, names v_names: [Swift.String]? = nil, onError v_onError: OnError? = nil, stage v_stage: Stage? = nil, streamMode v_streamMode: StreamMode? = nil, title v_title: Swift.String? = nil) {
                self.action = v_action
                self.config = v_config
                self.enabled = v_enabled
                self.kind = v_kind
                self.names = v_names
                self.onError = v_onError
                self.stage = v_stage
                self.streamMode = v_streamMode
                self.title = v_title
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case action = "action"
                case config = "config"
                case enabled = "enabled"
                case kind = "kind"
                case names = "names"
                case onError = "on_error"
                case stage = "stage"
                case streamMode = "stream_mode"
                case title = "title"
            }
            /// a model guard never masks. Guards run in order of position: put a mask before a model guard, or the text reaches the guard model's provider unmasked
            public struct Action: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let mask = Self(rawValue: "mask")
                public static let refuse = Self(rawValue: "refuse")
                public static let flag = Self(rawValue: "flag")
            }
            public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let pattern = Self(rawValue: "pattern")
                public static let model = Self(rawValue: "model")
            }
            public struct OnError: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let allow = Self(rawValue: "allow")
                public static let refuse = Self(rawValue: "refuse")
            }
            public struct Stage: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let input = Self(rawValue: "input")
                public static let output = Self(rawValue: "output")
            }
            public struct StreamMode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let hold = Self(rawValue: "hold")
                public static let chunk = Self(rawValue: "chunk")
            }
        }
    }

    public struct TryPastRulesBody: Odin.RawModel {
        /// two days before `to` when left out
        public var from: Swift.String?
        /// the saved one that the draft would replace; what the draft leaves out is as it is saved
        public var id: Swift.String?
        /// traces, the newest first; 100 when left out
        public var limit: Swift.Int?
        /// where a new rule would stand: before the one that has this position now; last when left out
        public var position: Swift.Int?
        public var rule: Rule
        /// now when left out; at most 31 days after `from`
        public var to: Swift.String?
        public init(from v_from: Swift.String? = nil, id v_id: Swift.String? = nil, limit v_limit: Swift.Int? = nil, position v_position: Swift.Int? = nil, rule v_rule: Rule, to v_to: Swift.String? = nil) {
            self.from = v_from
            self.id = v_id
            self.limit = v_limit
            self.position = v_position
            self.rule = v_rule
            self.to = v_to
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case from = "from"
            case id = "id"
            case limit = "limit"
            case position = "position"
            case rule = "rule"
            case to = "to"
        }
        public struct Rule: Odin.RawModel {
            public var enabled: Swift.Bool?
            public var then: Then?
            public var title: Swift.String?
            public var when: [WhenItem]?
            public init(enabled v_enabled: Swift.Bool? = nil, then v_then: Then? = nil, title v_title: Swift.String? = nil, when v_when: [WhenItem]? = nil) {
                self.enabled = v_enabled
                self.then = v_then
                self.title = v_title
                self.when = v_when
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case enabled = "enabled"
                case then = "then"
                case title = "title"
                case when = "when"
            }
            public struct Then: Odin.RawModel {
                /// a short reason code, answered as details.reason of 403 rule_refused
                public var refuse: Swift.String?
                /// The name that serves the call in place of the asked one. It is not checked for who may see it: a rule can lead callers to a name they may not ask for themselves. The answer shows the asked name.
                public var useName: Swift.String?
                public var usePolicy: UsePolicy?
                public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: UsePolicy? = nil) {
                    self.refuse = v_refuse
                    self.useName = v_useName
                    self.usePolicy = v_usePolicy
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case refuse = "refuse"
                    case useName = "use_name"
                    case usePolicy = "use_policy"
                }
                public struct UsePolicy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let priority = Self(rawValue: "priority")
                    public static let split = Self(rawValue: "split")
                    public static let cheapest = Self(rawValue: "cheapest")
                    public static let fastest = Self(rawValue: "fastest")
                    public static let stable = Self(rawValue: "stable")
                }
            }
            public struct WhenItem: Odin.RawModel {
                /// name, door, stream, has_tools, has_images, input_tokens, caller, user.role, user.groups, user.attr.<name>, key.id, tag.<name>
                public var field: Swift.String
                public var op: Op
                public var value: Odin.JSONValue
                public init(field v_field: Swift.String, op v_op: Op, value v_value: Odin.JSONValue) {
                    self.field = v_field
                    self.op = v_op
                    self.value = v_value
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case field = "field"
                    case op = "op"
                    case value = "value"
                }
                public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let eq = Self(rawValue: "eq")
                    public static let ne = Self(rawValue: "ne")
                    public static let `in` = Self(rawValue: "in")
                    public static let notIn = Self(rawValue: "not_in")
                    public static let gt = Self(rawValue: "gt")
                    public static let lt = Self(rawValue: "lt")
                    public static let exists = Self(rawValue: "exists")
                }
            }
        }
    }

    public struct TryRulesAnswer: Odin.RawModel {
        public var checked: [CheckedItem]
        public var matched: Swift.String?
        public var then: Then?
        public init(checked v_checked: [CheckedItem], matched v_matched: Swift.String?, then v_then: Then?) {
            self.checked = v_checked
            self.matched = v_matched
            self.then = v_then
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case checked = "checked"
            case matched = "matched"
            case then = "then"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(checked, forKey: .checked)
            try c.encode(matched, forKey: .matched)
            try c.encode(then, forKey: .then)
        }
        public struct CheckedItem: Odin.RawModel {
            /// the number of the first condition that does not hold, from 0
            public var failedCondition: Swift.Int?
            public var matched: Swift.Bool
            public var rule: Swift.String
            /// a rule of a newer version, which matches nothing
            public var unreadable: Swift.Bool?
            public init(failedCondition v_failedCondition: Swift.Int? = nil, matched v_matched: Swift.Bool, rule v_rule: Swift.String, unreadable v_unreadable: Swift.Bool? = nil) {
                self.failedCondition = v_failedCondition
                self.matched = v_matched
                self.rule = v_rule
                self.unreadable = v_unreadable
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case failedCondition = "failed_condition"
                case matched = "matched"
                case rule = "rule"
                case unreadable = "unreadable"
            }
        }
        public struct Then: Odin.RawModel {
            /// a short reason code, answered as details.reason of 403 rule_refused
            public var refuse: Swift.String?
            /// The name that serves the call in place of the asked one. It is not checked for who may see it: a rule can lead callers to a name they may not ask for themselves. The answer shows the asked name.
            public var useName: Swift.String?
            public var usePolicy: UsePolicy?
            public init(refuse v_refuse: Swift.String? = nil, useName v_useName: Swift.String? = nil, usePolicy v_usePolicy: UsePolicy? = nil) {
                self.refuse = v_refuse
                self.useName = v_useName
                self.usePolicy = v_usePolicy
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case refuse = "refuse"
                case useName = "use_name"
                case usePolicy = "use_policy"
            }
            public struct UsePolicy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let priority = Self(rawValue: "priority")
                public static let split = Self(rawValue: "split")
                public static let cheapest = Self(rawValue: "cheapest")
                public static let fastest = Self(rawValue: "fastest")
                public static let stable = Self(rawValue: "stable")
            }
        }
    }

    public struct TryRulesBody: Odin.RawModel {
        public var caller: Caller
        public var door: Door
        public var hasImages: Swift.Bool?
        public var hasTools: Swift.Bool?
        public var inputTokens: Swift.Int?
        public var key: Swift.String?
        public var name: Swift.String
        public var stream: Swift.Bool?
        public var tags: [Swift.String: Swift.String]?
        public var user: User?
        public init(caller v_caller: Caller, door v_door: Door, hasImages v_hasImages: Swift.Bool? = nil, hasTools v_hasTools: Swift.Bool? = nil, inputTokens v_inputTokens: Swift.Int? = nil, key v_key: Swift.String? = nil, name v_name: Swift.String, stream v_stream: Swift.Bool? = nil, tags v_tags: [Swift.String: Swift.String]? = nil, user v_user: User? = nil) {
            self.caller = v_caller
            self.door = v_door
            self.hasImages = v_hasImages
            self.hasTools = v_hasTools
            self.inputTokens = v_inputTokens
            self.key = v_key
            self.name = v_name
            self.stream = v_stream
            self.tags = v_tags
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case caller = "caller"
            case door = "door"
            case hasImages = "has_images"
            case hasTools = "has_tools"
            case inputTokens = "input_tokens"
            case key = "key"
            case name = "name"
            case stream = "stream"
            case tags = "tags"
            case user = "user"
        }
        public struct Caller: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let userKey = Self(rawValue: "user_key")
            public static let key = Self(rawValue: "key")
        }
        public struct Door: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let openaiChat = Self(rawValue: "openai_chat")
            public static let openaiResponses = Self(rawValue: "openai_responses")
            public static let embeddings = Self(rawValue: "embeddings")
            public static let native = Self(rawValue: "native")
            public static let anthropicMessages = Self(rawValue: "anthropic_messages")
        }
        public struct User: Odin.RawModel {
            public var attrs: [Swift.String: Swift.String]?
            public var groups: [Swift.String]?
            public var role: Swift.String?
            public init(attrs v_attrs: [Swift.String: Swift.String]? = nil, groups v_groups: [Swift.String]? = nil, role v_role: Swift.String? = nil) {
                self.attrs = v_attrs
                self.groups = v_groups
                self.role = v_role
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case attrs = "attrs"
                case groups = "groups"
                case role = "role"
            }
        }
    }

    public struct UsageCall: Odin.RawModel {
        public var at: Swift.String
        public var audioSecond: Swift.Double
        public var cacheWriteToken: Swift.Int
        public var cached: Swift.Int
        public var cachedInputToken: Swift.Int
        public var call: Swift.String
        public var caller: Swift.String
        public var character: Swift.Int
        public var client: Swift.String
        public var credits: Swift.Int
        public var door: Swift.String
        public var durationMs: Swift.Int
        public var errorCode: Swift.String
        public var estimated: Swift.Int
        public var firstByteMs: Swift.Int
        public var groups: [Swift.String]
        public var guardCredits: Swift.Int
        public var image: Swift.Int
        public var inputToken: Swift.Int
        public var job: Swift.String
        public var key: Swift.String
        public var model: Swift.String
        public var name: Swift.String
        public var outputToken: Swift.Int
        public var policy: Swift.String
        public var provider: Swift.String
        public var reasoningToken: Swift.Int
        /// The cell that refused a call for a ceiling, as <subject kind>:<id>:<window>; empty on every other row.
        public var refusedBy: Swift.String?
        public var request: Swift.Int
        public var route: Swift.String
        public var rule: Swift.String
        public var savedCredits: Swift.Int
        /// How many refused calls with nothing held the row is for; 0 on every other row.
        public var standsFor: Swift.Int
        public var status: Swift.String
        public var tags: [Swift.String: Swift.String]?
        public var tries: Swift.Int
        public var user: Swift.String
        public var videoSecond: Swift.Double
        public init(at v_at: Swift.String, audioSecond v_audioSecond: Swift.Double, cacheWriteToken v_cacheWriteToken: Swift.Int, cached v_cached: Swift.Int, cachedInputToken v_cachedInputToken: Swift.Int, call v_call: Swift.String, caller v_caller: Swift.String, character v_character: Swift.Int, client v_client: Swift.String, credits v_credits: Swift.Int, door v_door: Swift.String, durationMs v_durationMs: Swift.Int, errorCode v_errorCode: Swift.String, estimated v_estimated: Swift.Int, firstByteMs v_firstByteMs: Swift.Int, groups v_groups: [Swift.String], guardCredits v_guardCredits: Swift.Int, image v_image: Swift.Int, inputToken v_inputToken: Swift.Int, job v_job: Swift.String, key v_key: Swift.String, model v_model: Swift.String, name v_name: Swift.String, outputToken v_outputToken: Swift.Int, policy v_policy: Swift.String, provider v_provider: Swift.String, reasoningToken v_reasoningToken: Swift.Int, refusedBy v_refusedBy: Swift.String? = nil, request v_request: Swift.Int, route v_route: Swift.String, rule v_rule: Swift.String, savedCredits v_savedCredits: Swift.Int, standsFor v_standsFor: Swift.Int, status v_status: Swift.String, tags v_tags: [Swift.String: Swift.String]?, tries v_tries: Swift.Int, user v_user: Swift.String, videoSecond v_videoSecond: Swift.Double) {
            self.at = v_at
            self.audioSecond = v_audioSecond
            self.cacheWriteToken = v_cacheWriteToken
            self.cached = v_cached
            self.cachedInputToken = v_cachedInputToken
            self.call = v_call
            self.caller = v_caller
            self.character = v_character
            self.client = v_client
            self.credits = v_credits
            self.door = v_door
            self.durationMs = v_durationMs
            self.errorCode = v_errorCode
            self.estimated = v_estimated
            self.firstByteMs = v_firstByteMs
            self.groups = v_groups
            self.guardCredits = v_guardCredits
            self.image = v_image
            self.inputToken = v_inputToken
            self.job = v_job
            self.key = v_key
            self.model = v_model
            self.name = v_name
            self.outputToken = v_outputToken
            self.policy = v_policy
            self.provider = v_provider
            self.reasoningToken = v_reasoningToken
            self.refusedBy = v_refusedBy
            self.request = v_request
            self.route = v_route
            self.rule = v_rule
            self.savedCredits = v_savedCredits
            self.standsFor = v_standsFor
            self.status = v_status
            self.tags = v_tags
            self.tries = v_tries
            self.user = v_user
            self.videoSecond = v_videoSecond
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case audioSecond = "audio_second"
            case cacheWriteToken = "cache_write_token"
            case cached = "cached"
            case cachedInputToken = "cached_input_token"
            case call = "call"
            case caller = "caller"
            case character = "character"
            case client = "client"
            case credits = "credits"
            case door = "door"
            case durationMs = "duration_ms"
            case errorCode = "error_code"
            case estimated = "estimated"
            case firstByteMs = "first_byte_ms"
            case groups = "groups"
            case guardCredits = "guard_credits"
            case image = "image"
            case inputToken = "input_token"
            case job = "job"
            case key = "key"
            case model = "model"
            case name = "name"
            case outputToken = "output_token"
            case policy = "policy"
            case provider = "provider"
            case reasoningToken = "reasoning_token"
            case refusedBy = "refused_by"
            case request = "request"
            case route = "route"
            case rule = "rule"
            case savedCredits = "saved_credits"
            case standsFor = "stands_for"
            case status = "status"
            case tags = "tags"
            case tries = "tries"
            case user = "user"
            case videoSecond = "video_second"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(at, forKey: .at)
            try c.encode(audioSecond, forKey: .audioSecond)
            try c.encode(cacheWriteToken, forKey: .cacheWriteToken)
            try c.encode(cached, forKey: .cached)
            try c.encode(cachedInputToken, forKey: .cachedInputToken)
            try c.encode(call, forKey: .call)
            try c.encode(caller, forKey: .caller)
            try c.encode(character, forKey: .character)
            try c.encode(client, forKey: .client)
            try c.encode(credits, forKey: .credits)
            try c.encode(door, forKey: .door)
            try c.encode(durationMs, forKey: .durationMs)
            try c.encode(errorCode, forKey: .errorCode)
            try c.encode(estimated, forKey: .estimated)
            try c.encode(firstByteMs, forKey: .firstByteMs)
            try c.encode(groups, forKey: .groups)
            try c.encode(guardCredits, forKey: .guardCredits)
            try c.encode(image, forKey: .image)
            try c.encode(inputToken, forKey: .inputToken)
            try c.encode(job, forKey: .job)
            try c.encode(key, forKey: .key)
            try c.encode(model, forKey: .model)
            try c.encode(name, forKey: .name)
            try c.encode(outputToken, forKey: .outputToken)
            try c.encode(policy, forKey: .policy)
            try c.encode(provider, forKey: .provider)
            try c.encode(reasoningToken, forKey: .reasoningToken)
            try c.encodeIfPresent(refusedBy, forKey: .refusedBy)
            try c.encode(request, forKey: .request)
            try c.encode(route, forKey: .route)
            try c.encode(rule, forKey: .rule)
            try c.encode(savedCredits, forKey: .savedCredits)
            try c.encode(standsFor, forKey: .standsFor)
            try c.encode(status, forKey: .status)
            try c.encode(tags, forKey: .tags)
            try c.encode(tries, forKey: .tries)
            try c.encode(user, forKey: .user)
            try c.encode(videoSecond, forKey: .videoSecond)
        }
    }

    public struct UsageRow: Odin.RawModel {
        public var audioSecond: Swift.Double
        public var cacheWriteToken: Swift.Int
        public var cachedInputToken: Swift.Int
        public var calls: Swift.Int
        public var character: Swift.Int
        public var credits: Swift.Int
        public var day: Swift.String?
        public var door: Swift.String?
        public var group: Swift.String?
        public var guardCredits: Swift.Int
        public var hour: Swift.String?
        public var image: Swift.Int
        public var inputToken: Swift.Int
        public var key: Swift.String?
        public var model: Swift.String?
        public var name: Swift.String?
        public var outputToken: Swift.Int
        public var provider: Swift.String?
        public var reasoningToken: Swift.Int
        public var refused: Swift.Int
        public var request: Swift.Int
        public var savedCredits: Swift.Int
        public var status: Swift.String?
        public var user: Swift.String?
        public var videoSecond: Swift.Double
        /// Further fields. One with the name of a field above is not sent.
        public var additional: [Swift.String: Swift.String]
        public init(audioSecond v_audioSecond: Swift.Double, cacheWriteToken v_cacheWriteToken: Swift.Int, cachedInputToken v_cachedInputToken: Swift.Int, calls v_calls: Swift.Int, character v_character: Swift.Int, credits v_credits: Swift.Int, day v_day: Swift.String? = nil, door v_door: Swift.String? = nil, group v_group: Swift.String? = nil, guardCredits v_guardCredits: Swift.Int, hour v_hour: Swift.String? = nil, image v_image: Swift.Int, inputToken v_inputToken: Swift.Int, key v_key: Swift.String? = nil, model v_model: Swift.String? = nil, name v_name: Swift.String? = nil, outputToken v_outputToken: Swift.Int, provider v_provider: Swift.String? = nil, reasoningToken v_reasoningToken: Swift.Int, refused v_refused: Swift.Int, request v_request: Swift.Int, savedCredits v_savedCredits: Swift.Int, status v_status: Swift.String? = nil, user v_user: Swift.String? = nil, videoSecond v_videoSecond: Swift.Double, additional v_additional: [Swift.String: Swift.String] = [:]) {
            self.audioSecond = v_audioSecond
            self.cacheWriteToken = v_cacheWriteToken
            self.cachedInputToken = v_cachedInputToken
            self.calls = v_calls
            self.character = v_character
            self.credits = v_credits
            self.day = v_day
            self.door = v_door
            self.group = v_group
            self.guardCredits = v_guardCredits
            self.hour = v_hour
            self.image = v_image
            self.inputToken = v_inputToken
            self.key = v_key
            self.model = v_model
            self.name = v_name
            self.outputToken = v_outputToken
            self.provider = v_provider
            self.reasoningToken = v_reasoningToken
            self.refused = v_refused
            self.request = v_request
            self.savedCredits = v_savedCredits
            self.status = v_status
            self.user = v_user
            self.videoSecond = v_videoSecond
            self.additional = v_additional
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case audioSecond = "audio_second"
            case cacheWriteToken = "cache_write_token"
            case cachedInputToken = "cached_input_token"
            case calls = "calls"
            case character = "character"
            case credits = "credits"
            case day = "day"
            case door = "door"
            case group = "group"
            case guardCredits = "guard_credits"
            case hour = "hour"
            case image = "image"
            case inputToken = "input_token"
            case key = "key"
            case model = "model"
            case name = "name"
            case outputToken = "output_token"
            case provider = "provider"
            case reasoningToken = "reasoning_token"
            case refused = "refused"
            case request = "request"
            case savedCredits = "saved_credits"
            case status = "status"
            case user = "user"
            case videoSecond = "video_second"
        }
        public init(from decoder: any Swift.Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.audioSecond = try c.decode((Swift.Double).self, forKey: .audioSecond)
            self.cacheWriteToken = try c.decode((Swift.Int).self, forKey: .cacheWriteToken)
            self.cachedInputToken = try c.decode((Swift.Int).self, forKey: .cachedInputToken)
            self.calls = try c.decode((Swift.Int).self, forKey: .calls)
            self.character = try c.decode((Swift.Int).self, forKey: .character)
            self.credits = try c.decode((Swift.Int).self, forKey: .credits)
            self.day = try c.decodeIfPresent((Swift.String).self, forKey: .day)
            self.door = try c.decodeIfPresent((Swift.String).self, forKey: .door)
            self.group = try c.decodeIfPresent((Swift.String).self, forKey: .group)
            self.guardCredits = try c.decode((Swift.Int).self, forKey: .guardCredits)
            self.hour = try c.decodeIfPresent((Swift.String).self, forKey: .hour)
            self.image = try c.decode((Swift.Int).self, forKey: .image)
            self.inputToken = try c.decode((Swift.Int).self, forKey: .inputToken)
            self.key = try c.decodeIfPresent((Swift.String).self, forKey: .key)
            self.model = try c.decodeIfPresent((Swift.String).self, forKey: .model)
            self.name = try c.decodeIfPresent((Swift.String).self, forKey: .name)
            self.outputToken = try c.decode((Swift.Int).self, forKey: .outputToken)
            self.provider = try c.decodeIfPresent((Swift.String).self, forKey: .provider)
            self.reasoningToken = try c.decode((Swift.Int).self, forKey: .reasoningToken)
            self.refused = try c.decode((Swift.Int).self, forKey: .refused)
            self.request = try c.decode((Swift.Int).self, forKey: .request)
            self.savedCredits = try c.decode((Swift.Int).self, forKey: .savedCredits)
            self.status = try c.decodeIfPresent((Swift.String).self, forKey: .status)
            self.user = try c.decodeIfPresent((Swift.String).self, forKey: .user)
            self.videoSecond = try c.decode((Swift.Double).self, forKey: .videoSecond)
            self.additional = try Odin.RawFields.read(decoder, besides: ["audio_second", "cache_write_token", "cached_input_token", "calls", "character", "credits", "day", "door", "group", "guard_credits", "hour", "image", "input_token", "key", "model", "name", "output_token", "provider", "reasoning_token", "refused", "request", "saved_credits", "status", "user", "video_second"])
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(audioSecond, forKey: .audioSecond)
            try c.encode(cacheWriteToken, forKey: .cacheWriteToken)
            try c.encode(cachedInputToken, forKey: .cachedInputToken)
            try c.encode(calls, forKey: .calls)
            try c.encode(character, forKey: .character)
            try c.encode(credits, forKey: .credits)
            try c.encodeIfPresent(day, forKey: .day)
            try c.encodeIfPresent(door, forKey: .door)
            try c.encodeIfPresent(group, forKey: .group)
            try c.encode(guardCredits, forKey: .guardCredits)
            try c.encodeIfPresent(hour, forKey: .hour)
            try c.encode(image, forKey: .image)
            try c.encode(inputToken, forKey: .inputToken)
            try c.encodeIfPresent(key, forKey: .key)
            try c.encodeIfPresent(model, forKey: .model)
            try c.encodeIfPresent(name, forKey: .name)
            try c.encode(outputToken, forKey: .outputToken)
            try c.encodeIfPresent(provider, forKey: .provider)
            try c.encode(reasoningToken, forKey: .reasoningToken)
            try c.encode(refused, forKey: .refused)
            try c.encode(request, forKey: .request)
            try c.encode(savedCredits, forKey: .savedCredits)
            try c.encodeIfPresent(status, forKey: .status)
            try c.encodeIfPresent(user, forKey: .user)
            try c.encode(videoSecond, forKey: .videoSecond)
            try Odin.RawFields.write(additional, to: encoder, besides: ["audio_second", "cache_write_token", "cached_input_token", "calls", "character", "credits", "day", "door", "group", "guard_credits", "hour", "image", "input_token", "key", "model", "name", "output_token", "provider", "reasoning_token", "refused", "request", "saved_credits", "status", "user", "video_second"])
        }
    }

    public struct UsageTotals: Odin.RawModel {
        public var audioSecond: Swift.Double
        public var cacheWriteToken: Swift.Int
        public var cachedInputToken: Swift.Int
        public var calls: Swift.Int
        public var character: Swift.Int
        public var credits: Swift.Int
        public var guardCredits: Swift.Int
        public var image: Swift.Int
        public var inputToken: Swift.Int
        public var outputToken: Swift.Int
        public var reasoningToken: Swift.Int
        /// Refused calls: those that held an amount and those that did not. calls counts only the first.
        public var refused: Swift.Int
        public var request: Swift.Int
        public var savedCredits: Swift.Int
        public var videoSecond: Swift.Double
        public init(audioSecond v_audioSecond: Swift.Double, cacheWriteToken v_cacheWriteToken: Swift.Int, cachedInputToken v_cachedInputToken: Swift.Int, calls v_calls: Swift.Int, character v_character: Swift.Int, credits v_credits: Swift.Int, guardCredits v_guardCredits: Swift.Int, image v_image: Swift.Int, inputToken v_inputToken: Swift.Int, outputToken v_outputToken: Swift.Int, reasoningToken v_reasoningToken: Swift.Int, refused v_refused: Swift.Int, request v_request: Swift.Int, savedCredits v_savedCredits: Swift.Int, videoSecond v_videoSecond: Swift.Double) {
            self.audioSecond = v_audioSecond
            self.cacheWriteToken = v_cacheWriteToken
            self.cachedInputToken = v_cachedInputToken
            self.calls = v_calls
            self.character = v_character
            self.credits = v_credits
            self.guardCredits = v_guardCredits
            self.image = v_image
            self.inputToken = v_inputToken
            self.outputToken = v_outputToken
            self.reasoningToken = v_reasoningToken
            self.refused = v_refused
            self.request = v_request
            self.savedCredits = v_savedCredits
            self.videoSecond = v_videoSecond
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case audioSecond = "audio_second"
            case cacheWriteToken = "cache_write_token"
            case cachedInputToken = "cached_input_token"
            case calls = "calls"
            case character = "character"
            case credits = "credits"
            case guardCredits = "guard_credits"
            case image = "image"
            case inputToken = "input_token"
            case outputToken = "output_token"
            case reasoningToken = "reasoning_token"
            case refused = "refused"
            case request = "request"
            case savedCredits = "saved_credits"
            case videoSecond = "video_second"
        }
    }

    /// A provider's own route
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func callProvider(over http: any Odin.RawHTTP, driver p_driver: Swift.String, path p_path: Swift.String, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CallProviderOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CallProviderBody) async throws -> [Swift.String: Odin.JSONValue] {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/p/\(try Odin.PathValue.encode(p_driver))/\(try Odin.PathValue.encode(p_path))", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// A provider's own route
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func callProvider_stream(over http: any Odin.RawHTTP, driver p_driver: Swift.String, path p_path: Swift.String, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CallProviderOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CallProviderBody) async throws -> Odin.EventStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/p/\(try Odin.PathValue.encode(p_driver))/\(try Odin.PathValue.encode(p_path))", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.events(request)
    }

    /// Change one of the ceilings
    public static func changeCeiling(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeCeilingBody) async throws -> HuginnRaw.Ceiling {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Ceiling).self)
    }

    /// Change a guard
    public static func changeGuard(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeGuardBody) async throws -> HuginnRaw.Guard {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/guards/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Guard).self)
    }

    /// Change one of the limits
    public static func changeLimit(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeLimitBody) async throws -> HuginnRaw.Limit {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/limits/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Limit).self)
    }

    /// Change one of the models
    public static func changeModel(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeModelBody) async throws -> HuginnRaw.Model {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/models/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Model).self)
    }

    /// Change one of the names
    public static func changeName(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeNameBody) async throws -> HuginnRaw.Name {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/names/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Name).self)
    }

    /// Change one of the providers
    public static func changeProvider(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeProviderBody) async throws -> HuginnRaw.Provider {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/providers/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Provider).self)
    }

    /// Change one of the routes
    public static func changeRoute(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeRouteBody) async throws -> HuginnRaw.Route {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/routes/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Route).self)
    }

    /// Change a rule
    public static func changeRule(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: ChangeRuleBody) async throws -> HuginnRaw.Rule {
        var request = Odin.RawRequest(method: "PATCH", path: "/huginn/v1/admin/rules/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Rule).self)
    }

    /// Take what was uploaded as the file
    /// The owner only; may be repeated. 400 invalid_request with details.field upload when nothing was uploaded, bytes when the size differs.
    public static func completeFile(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: [Swift.String: Odin.JSONValue]? = nil) async throws -> HuginnRaw.File {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/files/\(try Odin.PathValue.encode(p_id))/complete")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        return try await http.send(request).json((HuginnRaw.File).self)
    }

    /// Make one of the ceilings
    public static func createCeiling(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateCeilingBody) async throws -> HuginnRaw.Ceiling {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/ceilings", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Ceiling).self)
    }

    /// Chat completions (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createChatCompletion(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateChatCompletionOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateChatCompletionBody) async throws -> [Swift.String: Odin.JSONValue] {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/chat/completions", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Chat completions (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createChatCompletion_stream(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateChatCompletionOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateChatCompletionBody) async throws -> Odin.EventStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/chat/completions", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.events(request)
    }

    /// Embeddings (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createEmbedding(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateEmbeddingOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateEmbeddingBody) async throws -> [Swift.String: Odin.JSONValue] {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/embeddings", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Embeddings (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createEmbedding_stream(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateEmbeddingOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateEmbeddingBody) async throws -> Odin.EventStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/embeddings", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.events(request)
    }

    /// Open a file and get the address to upload it to
    /// Needs huginn.jobs.write, or a signed-in user. PUT the bytes to upload.url with upload.headers within 15 minutes; the address takes exactly that length and media type. Then call complete. 413 file_too_large; 429 rate_limited when the owner has as many open uploads as huginn.files.max_open_uploads; 413 space_full when the owner's files, open ones included, would pass huginn.files.max_total_mb.
    public static func createFile(over http: any Odin.RawHTTP, body p_body: HuginnRaw.NewFile) async throws -> HuginnRaw.OpenedFile {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/files")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.OpenedFile).self)
    }

    /// Make a guard; it takes the last position
    /// At most 50 guards. A config is checked when it is written.
    public static func createGuard(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateGuardBody) async throws -> HuginnRaw.Guard {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/guards", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Guard).self)
    }

    /// Start a job
    /// With the header Idempotency-Key the same request from the same caller gives the job of the first, in the state it has now, also when it failed: nothing is held and no provider is asked. Another request under the key is 409 idempotency_conflict. The key holds as long as the job is kept; a request that was refused before a provider took it leaves no job and frees its key, also for a repeat that was answered with that job while it ran. Needs huginn.jobs.write, or a signed-in user. A job passes what a call passes: rate limits, rules, input guards and ceilings; the estimate is held until the job ends. Kind batch (provider anthropic): body {"requests": [{"custom_id", "params"}]} of the Message Batches API. Kind video (provider minimax): body {"content", "resolution", "duration"} of the V2 video API. 400 invalid_request for a kind that no provider runs; 502 upstream_error when the provider refused (nothing is held) or did not say whether it took the job (the job is listed as failed and counted).
    public static func createJob(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: HuginnRaw.NewJob) async throws -> HuginnRaw.Job {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/jobs", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Job).self)
    }

    /// Make one of the limits
    public static func createLimit(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateLimitBody) async throws -> HuginnRaw.Limit {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/limits", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Limit).self)
    }

    /// Messages (Anthropic form); an error has the shape of that form
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createMessage(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateMessageOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateMessageBody) async throws -> [Swift.String: Odin.JSONValue] {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/messages", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Messages (Anthropic form); an error has the shape of that form
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createMessage_stream(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateMessageOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateMessageBody) async throws -> Odin.EventStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/messages", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.events(request)
    }

    /// Make one of the models
    public static func createModel(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateModelBody) async throws -> HuginnRaw.Model {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/models", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Model).self)
    }

    /// Make one of the names
    public static func createName(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateNameBody) async throws -> HuginnRaw.Name {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/names", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Name).self)
    }

    /// Make one of the prices
    public static func createPrice(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreatePriceBody) async throws -> HuginnRaw.Price {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/prices", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Price).self)
    }

    /// Make one of the providers
    public static func createProvider(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateProviderBody) async throws -> HuginnRaw.Provider {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/providers", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Provider).self)
    }

    /// Make a model, a route and the list prices for each upstream model
    public static func createProviderModel(over http: any Odin.RawHTTP, id p_id: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateProviderModelBody) async throws -> CreateProviderModelAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/providers/\(try Odin.PathValue.encode(p_id))/models", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateProviderModelAnswer).self)
    }

    /// Responses (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createResponse(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateResponseOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateResponseBody) async throws -> [Swift.String: Odin.JSONValue] {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/responses", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json(([Swift.String: Odin.JSONValue]).self)
    }

    /// Responses (OpenAI form)
    /// - odinPolicy:
    /// replaces the policy at both levels for this call. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinModel:
    /// only this model of the name's chain, by its slug; any enabled model with the right huginn.route.any_model, else 403 for a slug outside the chain. Needs the right huginn.route.override, or huginn.route.same_model, which gives this header alone and no model outside the chain; empty counts as not sent.
    /// - odinProvider:
    /// only this provider's routes; one that serves nothing of the call answers 503 model_unavailable. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinNoFallback:
    /// 1: one candidate, no failover; another value is 400. Needs the right huginn.route.override; empty counts as not sent.
    /// - odinCache:
    /// no-store: the answer cache is neither read nor written; another value is ignored. The answer's Odin-Cache header says hit, miss or off (the name keeps no answers, or this call is not cached).
    /// - odinTrace:
    /// lowers what is kept of this call's trace: facts or off; it never raises it; another value counts as facts
    /// - odinTraceId:
    /// the trace this call belongs to; without it, or with one that is not valid, the call's id is used
    /// - odinParentId:
    /// the span this call stands under; one that is not valid is ignored
    /// - odinSessionId:
    /// the session of the trace; one that is not valid is ignored
    /// - odinPrompt:
    /// the prompt used, as <name>@<version>; the name has the form of a trace id and the version is a number; else it is ignored
    /// - odinTag: from the end of the name to the value.
    /// a tag of the call, which rules, usage and the trace see: at most 8, a name of 1 to 32 of a-z, 0-9 and _, a value of at most 64 characters; more, another name or a longer value is refused with 400 naming the header. One that holds a credential or an email address is left out of usage and trace; a URL is left out of usage, and of a trace below the level content.
    /// - odinRunCeiling:
    /// credits that the run named by odin-tag-run may cost: the first amount holds, and every later call with that tag is held against it, for the user or for a key without one, until 24 hours after the last. Needs the right huginn.ceiling.run, else 403; without the tag or with another value than a whole number from 1 it is 400. A refusal is 429 ceiling_reached with subject_kind run.
    public static func createResponse_stream(over http: any Odin.RawHTTP, odinPolicy p_odinPolicy: Swift.String? = nil, odinModel p_odinModel: Swift.String? = nil, odinProvider p_odinProvider: Swift.String? = nil, odinNoFallback p_odinNoFallback: Swift.String? = nil, odinCache p_odinCache: Swift.String? = nil, odinTrace p_odinTrace: CreateResponseOdinTrace? = nil, odinTraceId p_odinTraceId: Swift.String? = nil, odinParentId p_odinParentId: Swift.String? = nil, odinSessionId p_odinSessionId: Swift.String? = nil, odinPrompt p_odinPrompt: Swift.String? = nil, odinTag p_odinTag: [Swift.String: Swift.String] = [:], odinRunCeiling p_odinRunCeiling: Swift.Int? = nil, body p_body: CreateResponseBody) async throws -> Odin.EventStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_odinPolicy { headers["Odin-Policy"] = p_odinPolicy }
        if let p_odinModel { headers["Odin-Model"] = p_odinModel }
        if let p_odinProvider { headers["Odin-Provider"] = p_odinProvider }
        if let p_odinNoFallback { headers["Odin-No-Fallback"] = p_odinNoFallback }
        if let p_odinCache { headers["Odin-Cache"] = p_odinCache }
        if let p_odinTrace { headers["Odin-Trace"] = p_odinTrace.rawValue }
        if let p_odinTraceId { headers["Odin-Trace-Id"] = p_odinTraceId }
        if let p_odinParentId { headers["Odin-Parent-Id"] = p_odinParentId }
        if let p_odinSessionId { headers["Odin-Session-Id"] = p_odinSessionId }
        if let p_odinPrompt { headers["Odin-Prompt"] = p_odinPrompt }
        for (k, v) in p_odinTag.sorted(by: { $0.key < $1.key }) { headers["Odin-Tag-" + k] = v }
        if let p_odinRunCeiling { headers["Odin-Run-Ceiling"] = Swift.String(p_odinRunCeiling) }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/responses", headers: headers)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.events(request)
    }

    /// Make one of the routes
    public static func createRoute(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateRouteBody) async throws -> HuginnRaw.Route {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/routes", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Route).self)
    }

    /// Make a rule; it takes the last position
    /// At most 200 rules. use_name must exist, and be on when the rule is.
    public static func createRule(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateRuleBody) async throws -> HuginnRaw.Rule {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/rules", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Rule).self)
    }

    /// Remove one of the ceilings
    public static func deleteCeiling(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// End the raise now; a ceiling with none stays as it is
    public static func deleteCeilingRaise(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Ceiling {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))/raise")
        return try await http.send(request).json((HuginnRaw.Ceiling).self)
    }

    /// Remove a file
    /// The owner only.
    public static func deleteFile(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/files/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Delete a guard; the positions of the others are written anew
    public static func deleteGuard(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/guards/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Cancel a job
    /// The owner only. The provider is asked to cancel where it takes that; a job it does not cancel goes on, ends as the provider says and is counted.
    public static func deleteJob(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/jobs/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the limits
    public static func deleteLimit(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/limits/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the models
    public static func deleteModel(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/models/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the names
    public static func deleteName(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/names/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the prices
    public static func deletePrice(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/prices/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the providers
    public static func deleteProvider(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/providers/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove one of the routes
    public static func deleteRoute(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/routes/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Delete a rule; the positions of the others are written anew
    public static func deleteRule(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/huginn/v1/admin/rules/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// One of the ceilings
    public static func getCeiling(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Ceiling {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Ceiling).self)
    }

    /// Who filled the ceiling in its present window
    /// subject_id names the subject of a default and is not allowed for any other ceiling. spending is there for a caller with huginn.usage.read while the trace store answers; else it is null and unavailable says why.
    public static func getCeilingSpending(over http: any Odin.RawHTTP, id p_id: Swift.String, subjectId p_subjectId: Swift.String? = nil) async throws -> GetCeilingSpendingAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_subjectId { query.append(Foundation.URLQueryItem(name: "subject_id", value: p_subjectId)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))/spending", query: query)
        return try await http.send(request).json((GetCeilingSpendingAnswer).self)
    }

    /// What each cell has counted
    public static func getCeilingsState(over http: any Odin.RawHTTP, subjectKind p_subjectKind: Swift.String? = nil, subjectId p_subjectId: Swift.String? = nil) async throws -> GetCeilingsStateAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_subjectKind { query.append(Foundation.URLQueryItem(name: "subject_kind", value: p_subjectKind)) }
        if let p_subjectId { query.append(Foundation.URLQueryItem(name: "subject_id", value: p_subjectId)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/ceilings/state", query: query)
        return try await http.send(request).json((GetCeilingsStateAnswer).self)
    }

    /// One file
    /// The facts of a file, for its owner or with huginn.jobs.read. Another's file is 404 file_not_found.
    public static func getFile(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.File {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/files/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.File).self)
    }

    /// An address to fetch the file
    /// The owner only: huginn.jobs.read shows facts, never content. Another's file is 404 file_not_found. The address lives 5 minutes and answers as an attachment of the recorded media type.
    public static func getFileContent(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.FileAddress {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/files/\(try Odin.PathValue.encode(p_id))/content")
        return try await http.send(request).json((HuginnRaw.FileAddress).self)
    }

    /// One guard
    public static func getGuard(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Guard {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/guards/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Guard).self)
    }

    /// Each route's state and numbers, as the gateway copies share them, in the order of the catalogue
    public static func getHealth(over http: any Odin.RawHTTP) async throws -> GetHealthAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/health")
        return try await http.send(request).json((GetHealthAnswer).self)
    }

    /// One job
    /// For its owner or with huginn.jobs.read. Another's job is 404 job_not_found. The result file is read at /huginn/v1/files by the owner only.
    public static func getJob(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Job {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/jobs/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Job).self)
    }

    /// One of the limits
    public static func getLimit(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Limit {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/limits/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Limit).self)
    }

    /// One of the models
    public static func getModel(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Model {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/models/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Model).self)
    }

    /// The caller's own usage and ceilings
    public static func getMyUsage(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, tz p_tz: Swift.String? = nil, groupBy p_groupBy: Swift.String? = nil) async throws -> GetMyUsageAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_tz { query.append(Foundation.URLQueryItem(name: "tz", value: p_tz)) }
        if let p_groupBy { query.append(Foundation.URLQueryItem(name: "group_by", value: p_groupBy)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/usage/me", query: query)
        return try await http.send(request).json((GetMyUsageAnswer).self)
    }

    /// One of the names
    public static func getName(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Name {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/names/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Name).self)
    }

    /// One of the prices
    public static func getPrice(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Price {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/prices/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Price).self)
    }

    /// One of the providers
    public static func getProvider(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Provider {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/providers/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Provider).self)
    }

    /// One of the routes
    public static func getRoute(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Route {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/routes/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Route).self)
    }

    /// One rule
    public static func getRule(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> HuginnRaw.Rule {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/rules/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((HuginnRaw.Rule).self)
    }

    /// Sums of usage
    /// - tag: from the end of the name to the value.
    /// filter by a tag
    public static func getUsage(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, tz p_tz: Swift.String? = nil, user p_user: Swift.String? = nil, group p_group: Swift.String? = nil, key p_key: Swift.String? = nil, name p_name: Swift.String? = nil, model p_model: Swift.String? = nil, provider p_provider: Swift.String? = nil, tag p_tag: [Swift.String: Swift.String] = [:], groupBy p_groupBy: Swift.String? = nil) async throws -> GetUsageAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_tz { query.append(Foundation.URLQueryItem(name: "tz", value: p_tz)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_group { query.append(Foundation.URLQueryItem(name: "group", value: p_group)) }
        if let p_key { query.append(Foundation.URLQueryItem(name: "key", value: p_key)) }
        if let p_name { query.append(Foundation.URLQueryItem(name: "name", value: p_name)) }
        if let p_model { query.append(Foundation.URLQueryItem(name: "model", value: p_model)) }
        if let p_provider { query.append(Foundation.URLQueryItem(name: "provider", value: p_provider)) }
        for (k, v) in p_tag.sorted(by: { $0.key < $1.key }) { query.append(Foundation.URLQueryItem(name: "tag." + k, value: v)) }
        if let p_groupBy { query.append(Foundation.URLQueryItem(name: "group_by", value: p_groupBy)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/usage", query: query)
        return try await http.send(request).json((GetUsageAnswer).self)
    }

    /// The ceilings
    public static func listCeilings(over http: any Odin.RawHTTP) async throws -> ListCeilingsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/ceilings")
        return try await http.send(request).json((ListCeilingsAnswer).self)
    }

    /// The drivers
    public static func listDrivers(over http: any Odin.RawHTTP) async throws -> ListDriversAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/drivers")
        return try await http.send(request).json((ListDriversAnswer).self)
    }

    /// The guards, in the order of their positions
    public static func listGuards(over http: any Odin.RawHTTP) async throws -> ListGuardsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/guards")
        return try await http.send(request).json((ListGuardsAnswer).self)
    }

    /// The caller's jobs
    /// The newest 100: the caller's own, or with huginn.jobs.read everybody's.
    public static func listJobs(over http: any Odin.RawHTTP) async throws -> HuginnRaw.Jobs {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/jobs")
        return try await http.send(request).json((HuginnRaw.Jobs).self)
    }

    /// The limits
    public static func listLimits(over http: any Odin.RawHTTP) async throws -> ListLimitsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/limits")
        return try await http.send(request).json((ListLimitsAnswer).self)
    }

    /// The models
    public static func listModels(over http: any Odin.RawHTTP) async throws -> ListModelsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/models")
        return try await http.send(request).json((ListModelsAnswer).self)
    }

    /// The names
    public static func listNames(over http: any Odin.RawHTTP) async throws -> ListNamesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/names")
        return try await http.send(request).json((ListNamesAnswer).self)
    }

    /// The prices
    public static func listPrices(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.String? = nil) async throws -> ListPricesAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: p_limit)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/prices", query: query)
        return try await http.send(request).json((ListPricesAnswer).self)
    }

    /// The providers
    public static func listProviders(over http: any Odin.RawHTTP) async throws -> ListProvidersAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/providers")
        return try await http.send(request).json((ListProvidersAnswer).self)
    }

    /// The routes
    public static func listRoutes(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.String? = nil) async throws -> ListRoutesAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: p_limit)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/routes", query: query)
        return try await http.send(request).json((ListRoutesAnswer).self)
    }

    /// The rules, in the order of their positions
    public static func listRules(over http: any Odin.RawHTTP) async throws -> ListRulesAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/admin/rules")
        return try await http.send(request).json((ListRulesAnswer).self)
    }

    /// The names this caller can use
    public static func listUsableModels(over http: any Odin.RawHTTP) async throws -> ListUsableModelsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/models")
        return try await http.send(request).json((ListUsableModelsAnswer).self)
    }

    /// The records of usage, newest first
    /// - tag: from the end of the name to the value.
    /// filter by a tag
    public static func listUsageCalls(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, tz p_tz: Swift.String? = nil, user p_user: Swift.String? = nil, group p_group: Swift.String? = nil, key p_key: Swift.String? = nil, name p_name: Swift.String? = nil, model p_model: Swift.String? = nil, provider p_provider: Swift.String? = nil, tag p_tag: [Swift.String: Swift.String] = [:], cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.String? = nil) async throws -> ListUsageCallsAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_tz { query.append(Foundation.URLQueryItem(name: "tz", value: p_tz)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_group { query.append(Foundation.URLQueryItem(name: "group", value: p_group)) }
        if let p_key { query.append(Foundation.URLQueryItem(name: "key", value: p_key)) }
        if let p_name { query.append(Foundation.URLQueryItem(name: "name", value: p_name)) }
        if let p_model { query.append(Foundation.URLQueryItem(name: "model", value: p_model)) }
        if let p_provider { query.append(Foundation.URLQueryItem(name: "provider", value: p_provider)) }
        for (k, v) in p_tag.sorted(by: { $0.key < $1.key }) { query.append(Foundation.URLQueryItem(name: "tag." + k, value: v)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: p_limit)) }
        let request = Odin.RawRequest(method: "GET", path: "/huginn/v1/usage/calls", query: query)
        return try await http.send(request).json((ListUsageCallsAnswer).self)
    }

    /// Put the guards in a new order, as positions 10, 20, 30
    public static func orderGuards(over http: any Odin.RawHTTP, body p_body: OrderGuardsBody) async throws -> OrderGuardsAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/guards/order")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OrderGuardsAnswer).self)
    }

    /// Put the rules in a new order, as positions 10, 20, 30
    public static func orderRules(over http: any Odin.RawHTTP, body p_body: OrderRulesBody) async throws -> OrderRulesAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/rules/order")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((OrderRulesAnswer).self)
    }

    /// Raise the limit until a time (higher than limit_credits, later than now, at most 31 days away); a second raise replaces the first
    public static func raiseCeiling(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: RaiseCeilingBody) async throws -> HuginnRaw.Ceiling {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/ceilings/\(try Odin.PathValue.encode(p_id))/raise")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.Ceiling).self)
    }

    /// One small call to a provider, also a switched off one; at most 8 output tokens and 15 seconds, at most 10 a minute per member; it is paid for and counts nothing in health
    public static func testProvider(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: TestProviderBody) async throws -> TestProviderAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/providers/\(try Odin.PathValue.encode(p_id))/test")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((TestProviderAnswer).self)
    }

    /// What the gateway would do with a whole call, step by step: the rule that matches, what the guards find, the limits and ceilings that apply, and which provider would be asked first. No provider is asked, nothing is counted, nothing is saved. It is of this moment: a counter may fill before the real call. For a signed-in member with huginn.guards.write, huginn.catalog.read, huginn.ceilings.read and huginn.usage.read, no key and no other application; the try is recorded without the body. At most 20 a minute for a member and 2 at once, and 4 at once for all; the body must arrive within 20 seconds.
    public static func tryCalls(over http: any Odin.RawHTTP, body p_body: TryCallsBody) async throws -> HuginnRaw.TriedCall {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/calls/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.TriedCall).self)
    }

    /// What a guard says of a text; the text is not stored or logged. A model guard asks its model: it needs huginn.guards.write, costs what it uses and is limited to 10 a minute per member
    public static func tryGuard(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: TryGuardBody) async throws -> TryGuardAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/guards/\(try Odin.PathValue.encode(p_id))/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((TryGuardAnswer).self)
    }

    /// What a guard would do with past calls. A model guard sends a text only as the enabled mask guards before it leave it. It asks its model only when `ceiling_credits` is given: without it the calls are counted as not tried (model_guard) and `cost.most_credits` says the most the try can cost, which the member agrees to by sending the try again with a ceiling. No request is begun when less time is left than the slowest one so far took; those calls are counted as `time`. Requests are never held or sent past the ceiling; calls left out for it are counted as `ceiling` and for a model that did not answer as `model_failed`. Each request is a call of the member (huginn.call), recorded with the door guard and the policy trial; no text is kept. A member stops the try by ending the request, and nothing runs again by itself. It is not saved and changes nothing. For a signed-in member with huginn.guards.write who also holds saga.content.read, no key and no other application; the look is recorded. At most 4 a minute for a member, both tries on past calls together.
    public static func tryPastGuards(over http: any Odin.RawHTTP, body p_body: TryPastGuardsBody) async throws -> HuginnRaw.PastCalls {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/guards/try-past")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.PastCalls).self)
    }

    /// What a rule would do with past calls. It is not saved and changes nothing. For a signed-in member with huginn.names.write who also holds saga.content.read, no key and no other application; the look is recorded. At most 4 a minute for a member, both tries on past calls together.
    public static func tryPastRules(over http: any Odin.RawHTTP, body p_body: TryPastRulesBody) async throws -> HuginnRaw.PastCalls {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/rules/try-past")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((HuginnRaw.PastCalls).self)
    }

    /// What the rules that are on would do with a call; nothing is written
    public static func tryRules(over http: any Odin.RawHTTP, body p_body: TryRulesBody) async throws -> TryRulesAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/huginn/v1/admin/rules/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((TryRulesAnswer).self)
    }
}
