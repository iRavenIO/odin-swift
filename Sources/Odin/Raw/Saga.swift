// Made by Scripts/gen.swift from api/saga.yaml. Do not edit.
import Foundation

public enum SagaRaw {
    public struct Actor: Odin.RawModel {
        public var id: Swift.String
        public var kind: Kind
        public init(id v_id: Swift.String, kind v_kind: Kind) {
            self.id = v_id
            self.kind = v_kind
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case id = "id"
            case kind = "kind"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let key = Self(rawValue: "key")
        }
    }

    /// Which calls the rule looks at. For score_average it has the config alone, which is needed; for the others it has no config. There is no person, no session and no word of the content to filter by.
    public struct AlertFilter: Odin.RawModel {
        public var config: Swift.String?
        public var model: SagaRaw.AlertValues?
        public var name: SagaRaw.AlertValues?
        public var provider: SagaRaw.AlertValues?
        public var tags: [Swift.String: Swift.String]?
        public init(config v_config: Swift.String? = nil, model v_model: SagaRaw.AlertValues? = nil, name v_name: SagaRaw.AlertValues? = nil, provider v_provider: SagaRaw.AlertValues? = nil, tags v_tags: [Swift.String: Swift.String]? = nil) {
            self.config = v_config
            self.model = v_model
            self.name = v_name
            self.provider = v_provider
            self.tags = v_tags
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case model = "model"
            case name = "name"
            case provider = "provider"
            case tags = "tags"
        }
    }

    public struct AlertMeasure: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let errorRate = Self(rawValue: "error_rate")
        public static let latencyP95 = Self(rawValue: "latency_p95")
        public static let firstByteP95 = Self(rawValue: "first_byte_p95")
        public static let costPerHour = Self(rawValue: "cost_per_hour")
        public static let callsPerMinute = Self(rawValue: "calls_per_minute")
        public static let scoreAverage = Self(rawValue: "score_average")
    }

    public struct AlertRule: Odin.RawModel {
        public var enabled: Swift.Bool
        /// how often in a row the rule could not be judged
        public var failures: Swift.Int
        /// Why the rule cannot be judged now, and null when it can. too_much_data: it reaches a bound on what it may read; a narrower filter or a shorter window helps. refused: the trace store does not take its statement.
        public var fault: Fault?
        public var filter: SagaRaw.AlertFilter
        /// whether its alert is open
        public var firing: Swift.Bool
        public var forMinutes: Swift.Int
        public var id: Swift.String
        /// the end of that window
        public var judgedUntil: Swift.String?
        public var measure: SagaRaw.AlertMeasure
        public var op: Op
        /// what the last judged window showed; none when no window was judged yet
        public var result: Result
        public var severity: Severity
        /// how many windows were not judged since the rule is as it is
        public var skipped: Swift.Int
        public var threshold: Swift.Double
        public var title: Swift.String
        /// the value of that window, and null when it had nothing to measure
        public var value: Swift.Double?
        public var version: Swift.Int
        public var windowMinutes: Swift.Int
        public init(enabled v_enabled: Swift.Bool, failures v_failures: Swift.Int, fault v_fault: Fault?, filter v_filter: SagaRaw.AlertFilter, firing v_firing: Swift.Bool, forMinutes v_forMinutes: Swift.Int, id v_id: Swift.String, judgedUntil v_judgedUntil: Swift.String?, measure v_measure: SagaRaw.AlertMeasure, op v_op: Op, result v_result: Result, severity v_severity: Severity, skipped v_skipped: Swift.Int, threshold v_threshold: Swift.Double, title v_title: Swift.String, value v_value: Swift.Double?, version v_version: Swift.Int, windowMinutes v_windowMinutes: Swift.Int) {
            self.enabled = v_enabled
            self.failures = v_failures
            self.fault = v_fault
            self.filter = v_filter
            self.firing = v_firing
            self.forMinutes = v_forMinutes
            self.id = v_id
            self.judgedUntil = v_judgedUntil
            self.measure = v_measure
            self.op = v_op
            self.result = v_result
            self.severity = v_severity
            self.skipped = v_skipped
            self.threshold = v_threshold
            self.title = v_title
            self.value = v_value
            self.version = v_version
            self.windowMinutes = v_windowMinutes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case failures = "failures"
            case fault = "fault"
            case filter = "filter"
            case firing = "firing"
            case forMinutes = "for_minutes"
            case id = "id"
            case judgedUntil = "judged_until"
            case measure = "measure"
            case op = "op"
            case result = "result"
            case severity = "severity"
            case skipped = "skipped"
            case threshold = "threshold"
            case title = "title"
            case value = "value"
            case version = "version"
            case windowMinutes = "window_minutes"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(enabled, forKey: .enabled)
            try c.encode(failures, forKey: .failures)
            try c.encode(fault, forKey: .fault)
            try c.encode(filter, forKey: .filter)
            try c.encode(firing, forKey: .firing)
            try c.encode(forMinutes, forKey: .forMinutes)
            try c.encode(id, forKey: .id)
            try c.encode(judgedUntil, forKey: .judgedUntil)
            try c.encode(measure, forKey: .measure)
            try c.encode(op, forKey: .op)
            try c.encode(result, forKey: .result)
            try c.encode(severity, forKey: .severity)
            try c.encode(skipped, forKey: .skipped)
            try c.encode(threshold, forKey: .threshold)
            try c.encode(title, forKey: .title)
            try c.encode(value, forKey: .value)
            try c.encode(version, forKey: .version)
            try c.encode(windowMinutes, forKey: .windowMinutes)
        }
        /// Why the rule cannot be judged now, and null when it can. too_much_data: it reaches a bound on what it may read; a narrower filter or a shorter window helps. refused: the trace store does not take its statement.
        public struct Fault: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let tooMuchData = Self(rawValue: "too_much_data")
            public static let refused = Self(rawValue: "refused")
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let above = Self(rawValue: "above")
            public static let below = Self(rawValue: "below")
        }
        /// what the last judged window showed; none when no window was judged yet
        public struct Result: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let none = Self(rawValue: "none")
            public static let holds = Self(rawValue: "holds")
            public static let holdsNot = Self(rawValue: "holds_not")
            public static let noData = Self(rawValue: "no_data")
        }
        public struct Severity: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let info = Self(rawValue: "info")
            public static let warning = Self(rawValue: "warning")
            public static let critical = Self(rawValue: "critical")
        }
    }

    public struct AlertRuleChange: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.AlertFilter?
        public var forMinutes: Swift.Int?
        public var measure: SagaRaw.AlertMeasure?
        public var op: Op?
        public var severity: Severity?
        public var threshold: Swift.Double?
        public var title: Swift.String?
        public var version: Swift.Int
        public var windowMinutes: Swift.Int?
        public init(enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.AlertFilter? = nil, forMinutes v_forMinutes: Swift.Int? = nil, measure v_measure: SagaRaw.AlertMeasure? = nil, op v_op: Op? = nil, severity v_severity: Severity? = nil, threshold v_threshold: Swift.Double? = nil, title v_title: Swift.String? = nil, version v_version: Swift.Int, windowMinutes v_windowMinutes: Swift.Int? = nil) {
            self.enabled = v_enabled
            self.filter = v_filter
            self.forMinutes = v_forMinutes
            self.measure = v_measure
            self.op = v_op
            self.severity = v_severity
            self.threshold = v_threshold
            self.title = v_title
            self.version = v_version
            self.windowMinutes = v_windowMinutes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case filter = "filter"
            case forMinutes = "for_minutes"
            case measure = "measure"
            case op = "op"
            case severity = "severity"
            case threshold = "threshold"
            case title = "title"
            case version = "version"
            case windowMinutes = "window_minutes"
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let above = Self(rawValue: "above")
            public static let below = Self(rawValue: "below")
        }
        public struct Severity: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let info = Self(rawValue: "info")
            public static let warning = Self(rawValue: "warning")
            public static let critical = Self(rawValue: "critical")
        }
    }

    public struct AlertRuleList: Odin.RawModel {
        public var nextCursor: Odin.JSONValue?
        public var rules: [SagaRaw.AlertRule]
        public init(nextCursor v_nextCursor: Odin.JSONValue?, rules v_rules: [SagaRaw.AlertRule]) {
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

    public typealias AlertValues = [Swift.String]

    public struct Average: Odin.RawModel {
        public var average: Swift.Double
        public var count: Swift.Int
        public var name: Swift.String
        public init(average v_average: Swift.Double, count v_count: Swift.Int, name v_name: Swift.String) {
            self.average = v_average
            self.count = v_count
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case average = "average"
            case count = "count"
            case name = "name"
        }
    }

    public struct CallSettings: Odin.RawModel {
        public var maxTokens: Swift.Int?
        public var temperature: Swift.Double?
        public init(maxTokens v_maxTokens: Swift.Int? = nil, temperature v_temperature: Swift.Double? = nil) {
            self.maxTokens = v_maxTokens
            self.temperature = v_temperature
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case maxTokens = "max_tokens"
            case temperature = "temperature"
        }
    }

    public struct CeilingCell: Odin.RawModel {
        public var kind: Swift.String
        public var window: Swift.String
        public init(kind v_kind: Swift.String, window v_window: Swift.String) {
            self.kind = v_kind
            self.window = v_window
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case kind = "kind"
            case window = "window"
        }
    }

    public struct ComparisonResult: Odin.RawModel {
        /// a result needs a share of 1 in this many or less
        public var bar: Swift.Int
        public var cases: Swift.Int
        /// cases on which the second version scored higher
        public var higher: Swift.Int
        public var leftOut: Swift.Int
        public var lower: Swift.Int
        /// if both versions were equally good a result this far to one side or the other would come up 1 time in this many
        public var oneIn: Swift.Int
        public var result: Result
        public var same: Swift.Int
        public var sentences: [Swift.String]
        /// what the counted score comes from
        public var source: Source
        public init(bar v_bar: Swift.Int, cases v_cases: Swift.Int, higher v_higher: Swift.Int, leftOut v_leftOut: Swift.Int, lower v_lower: Swift.Int, oneIn v_oneIn: Swift.Int, result v_result: Result, same v_same: Swift.Int, sentences v_sentences: [Swift.String], source v_source: Source) {
            self.bar = v_bar
            self.cases = v_cases
            self.higher = v_higher
            self.leftOut = v_leftOut
            self.lower = v_lower
            self.oneIn = v_oneIn
            self.result = v_result
            self.same = v_same
            self.sentences = v_sentences
            self.source = v_source
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bar = "bar"
            case cases = "cases"
            case higher = "higher"
            case leftOut = "left_out"
            case lower = "lower"
            case oneIn = "one_in"
            case result = "result"
            case same = "same"
            case sentences = "sentences"
            case source = "source"
        }
        public struct Result: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let better = Self(rawValue: "better")
            public static let worse = Self(rawValue: "worse")
            public static let notShown = Self(rawValue: "not_shown")
            public static let tooFew = Self(rawValue: "too_few")
        }
        /// what the counted score comes from
        public struct Source: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let judgeUnchecked = Self(rawValue: "judge_unchecked")
            public static let check = Self(rawValue: "check")
        }
    }

    public struct ComparisonSide: Odin.RawModel {
        /// the mean length of the answers in characters
        public var answerChars: Swift.Double
        public var credits: Swift.Int
        public var experiments: [Swift.String]
        public init(answerChars v_answerChars: Swift.Double, credits v_credits: Swift.Int, experiments v_experiments: [Swift.String]) {
            self.answerChars = v_answerChars
            self.credits = v_credits
            self.experiments = v_experiments
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case answerChars = "answer_chars"
            case credits = "credits"
            case experiments = "experiments"
        }
    }

    public struct CreateMediaTicketAnswer: Odin.RawModel {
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

    public struct CreateOtlpTraceAnswer: Odin.RawModel {
        public var partialSuccess: PartialSuccess?
        public init(partialSuccess v_partialSuccess: PartialSuccess? = nil) {
            self.partialSuccess = v_partialSuccess
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case partialSuccess = "partialSuccess"
        }
        public struct PartialSuccess: Odin.RawModel {
            public var errorMessage: Swift.String
            public var rejectedSpans: Swift.String
            public init(errorMessage v_errorMessage: Swift.String, rejectedSpans v_rejectedSpans: Swift.String) {
                self.errorMessage = v_errorMessage
                self.rejectedSpans = v_rejectedSpans
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case errorMessage = "errorMessage"
                case rejectedSpans = "rejectedSpans"
            }
        }
    }

    public struct CreateOtlpTraceBody: Odin.RawModel {
        public var resourceSpans: [[Swift.String: Odin.JSONValue]]?
        public init(resourceSpans v_resourceSpans: [[Swift.String: Odin.JSONValue]]? = nil) {
            self.resourceSpans = v_resourceSpans
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case resourceSpans = "resourceSpans"
        }
    }

    public struct CreateSpanAnswer: Odin.RawModel {
        public var accepted: Swift.Int
        public init(accepted v_accepted: Swift.Int) {
            self.accepted = v_accepted
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case accepted = "accepted"
        }
    }

    public struct Dataset: Odin.RawModel {
        public var description: Swift.String
        public var editVersion: Swift.Int
        public var heldOut: SagaRaw.Parts?
        public var id: Swift.String
        public var items: Swift.Int
        public var name: Swift.String
        public var sizes: SagaRaw.DatasetSizes?
        public var version: Swift.Int
        public init(description v_description: Swift.String, editVersion v_editVersion: Swift.Int, heldOut v_heldOut: SagaRaw.Parts? = nil, id v_id: Swift.String, items v_items: Swift.Int, name v_name: Swift.String, sizes v_sizes: SagaRaw.DatasetSizes? = nil, version v_version: Swift.Int) {
            self.description = v_description
            self.editVersion = v_editVersion
            self.heldOut = v_heldOut
            self.id = v_id
            self.items = v_items
            self.name = v_name
            self.sizes = v_sizes
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case description = "description"
            case editVersion = "edit_version"
            case heldOut = "held_out"
            case id = "id"
            case items = "items"
            case name = "name"
            case sizes = "sizes"
            case version = "version"
        }
    }

    public struct DatasetChange: Odin.RawModel {
        public var description: Swift.String?
        public var heldOut: SagaRaw.Parts?
        public var name: Swift.String?
        public var version: Swift.Int
        public init(description v_description: Swift.String? = nil, heldOut v_heldOut: SagaRaw.Parts? = nil, name v_name: Swift.String? = nil, version v_version: Swift.Int) {
            self.description = v_description
            self.heldOut = v_heldOut
            self.name = v_name
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case description = "description"
            case heldOut = "held_out"
            case name = "name"
            case version = "version"
        }
    }

    public struct DatasetItem: Odin.RawModel {
        public var addedAt: Swift.String
        public var expected: Odin.JSONValue
        public var fromSpan: Swift.String
        public var fromTrace: Swift.String
        /// a hash that items of one session or one question share
        public var group: Swift.String
        public var id: Swift.String
        public var input: Odin.JSONValue
        public var meta: [Swift.String: Odin.JSONValue]
        public var version: Swift.Int
        public init(addedAt v_addedAt: Swift.String, expected v_expected: Odin.JSONValue, fromSpan v_fromSpan: Swift.String, fromTrace v_fromTrace: Swift.String, group v_group: Swift.String, id v_id: Swift.String, input v_input: Odin.JSONValue, meta v_meta: [Swift.String: Odin.JSONValue], version v_version: Swift.Int) {
            self.addedAt = v_addedAt
            self.expected = v_expected
            self.fromSpan = v_fromSpan
            self.fromTrace = v_fromTrace
            self.group = v_group
            self.id = v_id
            self.input = v_input
            self.meta = v_meta
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case addedAt = "added_at"
            case expected = "expected"
            case fromSpan = "from_span"
            case fromTrace = "from_trace"
            case group = "group"
            case id = "id"
            case input = "input"
            case meta = "meta"
            case version = "version"
        }
    }

    public struct DatasetItemList: Odin.RawModel {
        public var items: [SagaRaw.DatasetItem]
        public var nextCursor: Swift.String?
        public var version: Swift.Int
        public init(items v_items: [SagaRaw.DatasetItem], nextCursor v_nextCursor: Swift.String?, version v_version: Swift.Int) {
            self.items = v_items
            self.nextCursor = v_nextCursor
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case items = "items"
            case nextCursor = "next_cursor"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(items, forKey: .items)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(version, forKey: .version)
        }
    }

    public struct DatasetList: Odin.RawModel {
        public var datasets: [SagaRaw.Dataset]
        public var nextCursor: Swift.String?
        public init(datasets v_datasets: [SagaRaw.Dataset], nextCursor v_nextCursor: Swift.String?) {
            self.datasets = v_datasets
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case datasets = "datasets"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(datasets, forKey: .datasets)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    /// Only in the answer about one dataset, and not while items have no group. all stands there without a held-out part, the others with one.
    public struct DatasetSizes: Odin.RawModel {
        public var all: SagaRaw.PartSize?
        public var heldOut: SagaRaw.PartSize?
        public var rest: SagaRaw.PartSize?
        public init(all v_all: SagaRaw.PartSize? = nil, heldOut v_heldOut: SagaRaw.PartSize? = nil, rest v_rest: SagaRaw.PartSize? = nil) {
            self.all = v_all
            self.heldOut = v_heldOut
            self.rest = v_rest
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case all = "all"
            case heldOut = "held_out"
            case rest = "rest"
        }
    }

    public struct Detector: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let email = Self(rawValue: "email")
        public static let phone = Self(rawValue: "phone")
        public static let card = Self(rawValue: "card")
        public static let iban = Self(rawValue: "iban")
        public static let ipAddress = Self(rawValue: "ip_address")
        public static let words = Self(rawValue: "words")
        public static let regex = Self(rawValue: "regex")
        public static let maxChars = Self(rawValue: "max_chars")
    }

    public struct Experiment: Odin.RawModel {
        public var createdAt: Swift.String
        public var dataset: Swift.String
        public var datasetVersion: Swift.Int
        public var done: Swift.Int
        public var failed: Swift.Int
        /// it takes exactly the held-out part of the dataset
        public var heldOut: Swift.Bool
        public var id: Swift.String
        public var judges: [Swift.String]
        /// the items of the held-out part that it left because it asked for no parts
        public var leftOut: Swift.Int
        public var madeBy: Swift.String
        public var name: Swift.String
        public var nextCursor: Swift.String?
        public var parts: SagaRaw.Parts?
        /// why it failed
        public var reason: Reason
        public var rows: [SagaRaw.ExperimentRow]?
        public var settings: SagaRaw.CallSettings
        public var skipped: SagaRaw.Skipped?
        public var state: State
        public var target: SagaRaw.Target
        /// the items to run; one that is left out stops counting when the run comes to it
        public var total: Swift.Int
        public init(createdAt v_createdAt: Swift.String, dataset v_dataset: Swift.String, datasetVersion v_datasetVersion: Swift.Int, done v_done: Swift.Int, failed v_failed: Swift.Int, heldOut v_heldOut: Swift.Bool, id v_id: Swift.String, judges v_judges: [Swift.String], leftOut v_leftOut: Swift.Int, madeBy v_madeBy: Swift.String, name v_name: Swift.String, nextCursor v_nextCursor: Swift.String? = nil, parts v_parts: SagaRaw.Parts? = nil, reason v_reason: Reason, rows v_rows: [SagaRaw.ExperimentRow]? = nil, settings v_settings: SagaRaw.CallSettings, skipped v_skipped: SagaRaw.Skipped? = nil, state v_state: State, target v_target: SagaRaw.Target, total v_total: Swift.Int) {
            self.createdAt = v_createdAt
            self.dataset = v_dataset
            self.datasetVersion = v_datasetVersion
            self.done = v_done
            self.failed = v_failed
            self.heldOut = v_heldOut
            self.id = v_id
            self.judges = v_judges
            self.leftOut = v_leftOut
            self.madeBy = v_madeBy
            self.name = v_name
            self.nextCursor = v_nextCursor
            self.parts = v_parts
            self.reason = v_reason
            self.rows = v_rows
            self.settings = v_settings
            self.skipped = v_skipped
            self.state = v_state
            self.target = v_target
            self.total = v_total
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case dataset = "dataset"
            case datasetVersion = "dataset_version"
            case done = "done"
            case failed = "failed"
            case heldOut = "held_out"
            case id = "id"
            case judges = "judges"
            case leftOut = "left_out"
            case madeBy = "made_by"
            case name = "name"
            case nextCursor = "next_cursor"
            case parts = "parts"
            case reason = "reason"
            case rows = "rows"
            case settings = "settings"
            case skipped = "skipped"
            case state = "state"
            case target = "target"
            case total = "total"
        }
        /// why it failed
        public struct Reason: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let empty = Self(rawValue: "")
            public static let evalsKeyMissing = Self(rawValue: "evals_key_missing")
            public static let partMissing = Self(rawValue: "part_missing")
            public static let rowNotWritten = Self(rawValue: "row_not_written")
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let queued = Self(rawValue: "queued")
            public static let running = Self(rawValue: "running")
            public static let stopped = Self(rawValue: "stopped")
            public static let finished = Self(rawValue: "finished")
            public static let failed = Self(rawValue: "failed")
        }
    }

    public struct ExperimentDiffers: Odin.RawModel {
        public var item: Swift.String
        public var scores: [Swift.String: [SagaRaw.Value]]
        public init(item v_item: Swift.String, scores v_scores: [Swift.String: [SagaRaw.Value]]) {
            self.item = v_item
            self.scores = v_scores
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case item = "item"
            case scores = "scores"
        }
    }

    public struct ExperimentList: Odin.RawModel {
        public var experiments: [SagaRaw.Experiment]
        public var nextCursor: Swift.String?
        public init(experiments v_experiments: [SagaRaw.Experiment], nextCursor v_nextCursor: Swift.String?) {
            self.experiments = v_experiments
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case experiments = "experiments"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(experiments, forKey: .experiments)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct ExperimentRow: Odin.RawModel {
        public var at: Swift.String
        public var credits: Swift.Int
        public var error: Swift.String
        public var item: Swift.String
        public var ms: Swift.Int
        public var output: Swift.String?
        public var scores: [SagaRaw.Value]
        public var trace: Swift.String
        public init(at v_at: Swift.String, credits v_credits: Swift.Int, error v_error: Swift.String, item v_item: Swift.String, ms v_ms: Swift.Int, output v_output: Swift.String? = nil, scores v_scores: [SagaRaw.Value], trace v_trace: Swift.String) {
            self.at = v_at
            self.credits = v_credits
            self.error = v_error
            self.item = v_item
            self.ms = v_ms
            self.output = v_output
            self.scores = v_scores
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case credits = "credits"
            case error = "error"
            case item = "item"
            case ms = "ms"
            case output = "output"
            case scores = "scores"
            case trace = "trace"
        }
    }

    public struct ExperimentSide: Odin.RawModel {
        public var credits: Swift.Int
        public var errors: Swift.Int
        public var id: Swift.String
        public var ms: Swift.Double
        public var name: Swift.String
        public var rows: Swift.Int
        public var scores: [SagaRaw.Average]
        public init(credits v_credits: Swift.Int, errors v_errors: Swift.Int, id v_id: Swift.String, ms v_ms: Swift.Double, name v_name: Swift.String, rows v_rows: Swift.Int, scores v_scores: [SagaRaw.Average]) {
            self.credits = v_credits
            self.errors = v_errors
            self.id = v_id
            self.ms = v_ms
            self.name = v_name
            self.rows = v_rows
            self.scores = v_scores
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case errors = "errors"
            case id = "id"
            case ms = "ms"
            case name = "name"
            case rows = "rows"
            case scores = "scores"
        }
    }

    public struct ExperimentsCompared: Odin.RawModel {
        public var after: SagaRaw.ComparisonSide?
        public var before: SagaRaw.ComparisonSide?
        public var differ: [SagaRaw.ExperimentDiffers]
        public var experiments: [SagaRaw.ExperimentSide]
        public var result: SagaRaw.ComparisonResult?
        public var truncated: Swift.Bool?
        public init(after v_after: SagaRaw.ComparisonSide? = nil, before v_before: SagaRaw.ComparisonSide? = nil, differ v_differ: [SagaRaw.ExperimentDiffers], experiments v_experiments: [SagaRaw.ExperimentSide], result v_result: SagaRaw.ComparisonResult? = nil, truncated v_truncated: Swift.Bool? = nil) {
            self.after = v_after
            self.before = v_before
            self.differ = v_differ
            self.experiments = v_experiments
            self.result = v_result
            self.truncated = v_truncated
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case after = "after"
            case before = "before"
            case differ = "differ"
            case experiments = "experiments"
            case result = "result"
            case truncated = "truncated"
        }
    }

    public struct Filter: Odin.RawModel {
        public var code: [Swift.String]?
        public var from: Swift.String?
        public var kind: Swift.String?
        public var maxCredits: Swift.Int?
        public var maxMs: Swift.Int?
        public var minCredits: Swift.Int?
        public var minMs: Swift.Int?
        public var model: [Swift.String]?
        public var name: [Swift.String]?
        public var provider: [Swift.String]?
        public var q: Swift.String?
        public var score: SagaRaw.ScoreFilter?
        public var session: Swift.String?
        public var status: Status?
        public var tags: [Swift.String: Swift.String]?
        public var to: Swift.String?
        public var user: Swift.String?
        public init(code v_code: [Swift.String]? = nil, from v_from: Swift.String? = nil, kind v_kind: Swift.String? = nil, maxCredits v_maxCredits: Swift.Int? = nil, maxMs v_maxMs: Swift.Int? = nil, minCredits v_minCredits: Swift.Int? = nil, minMs v_minMs: Swift.Int? = nil, model v_model: [Swift.String]? = nil, name v_name: [Swift.String]? = nil, provider v_provider: [Swift.String]? = nil, q v_q: Swift.String? = nil, score v_score: SagaRaw.ScoreFilter? = nil, session v_session: Swift.String? = nil, status v_status: Status? = nil, tags v_tags: [Swift.String: Swift.String]? = nil, to v_to: Swift.String? = nil, user v_user: Swift.String? = nil) {
            self.code = v_code
            self.from = v_from
            self.kind = v_kind
            self.maxCredits = v_maxCredits
            self.maxMs = v_maxMs
            self.minCredits = v_minCredits
            self.minMs = v_minMs
            self.model = v_model
            self.name = v_name
            self.provider = v_provider
            self.q = v_q
            self.score = v_score
            self.session = v_session
            self.status = v_status
            self.tags = v_tags
            self.to = v_to
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case from = "from"
            case kind = "kind"
            case maxCredits = "max_credits"
            case maxMs = "max_ms"
            case minCredits = "min_credits"
            case minMs = "min_ms"
            case model = "model"
            case name = "name"
            case provider = "provider"
            case q = "q"
            case score = "score"
            case session = "session"
            case status = "status"
            case tags = "tags"
            case to = "to"
            case user = "user"
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let ok = Self(rawValue: "ok")
            public static let error = Self(rawValue: "error")
            public static let refused = Self(rawValue: "refused")
            public static let failed = Self(rawValue: "failed")
        }
    }

    public struct FoundList: Odin.RawModel {
        public var nextCursor: Swift.String?
        /// a bound of the store was reached and a part of the range was not looked at: more may be there. next_cursor is then always given, and the search goes on with it. Traces may then have no hits
        public var partial: Swift.Bool
        public var traces: [TracesItem]
        public init(nextCursor v_nextCursor: Swift.String?, partial v_partial: Swift.Bool, traces v_traces: [TracesItem]) {
            self.nextCursor = v_nextCursor
            self.partial = v_partial
            self.traces = v_traces
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case partial = "partial"
            case traces = "traces"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(partial, forKey: .partial)
            try c.encode(traces, forKey: .traces)
        }
        public struct TracesItem: Odin.RawModel {
            public var hits: [HitsItem]
            public var trace: Swift.String
            public init(hits v_hits: [HitsItem], trace v_trace: Swift.String) {
                self.hits = v_hits
                self.trace = v_trace
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case hits = "hits"
                case trace = "trace"
            }
            public struct HitsItem: Odin.RawModel {
                public var side: Side
                public var snippet: Swift.String
                public var span: Swift.String
                public init(side v_side: Side, snippet v_snippet: Swift.String, span v_span: Swift.String) {
                    self.side = v_side
                    self.snippet = v_snippet
                    self.span = v_span
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case side = "side"
                    case snippet = "snippet"
                    case span = "span"
                }
                public struct Side: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let input = Self(rawValue: "input")
                    public static let output = Self(rawValue: "output")
                }
            }
        }
    }

    public struct FromTraces: Odin.RawModel {
        public var filter: SagaRaw.Filter
        public var limit: Swift.Int?
        public init(filter v_filter: SagaRaw.Filter, limit v_limit: Swift.Int? = nil) {
            self.filter = v_filter
            self.limit = v_limit
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case filter = "filter"
            case limit = "limit"
        }
    }

    public struct GetDatasetExportFormat: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let jsonl = Self(rawValue: "jsonl")
        public static let finetune = Self(rawValue: "finetune")
    }

    public struct GetExperimentRows: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let v1 = Self(rawValue: "1")
    }

    public struct GetExperimentsCompareBetter: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let higher = Self(rawValue: "higher")
        public static let lower = Self(rawValue: "lower")
    }

    public struct GetLiveStatus: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let ok = Self(rawValue: "ok")
        public static let error = Self(rawValue: "error")
        public static let refused = Self(rawValue: "refused")
        public static let failed = Self(rawValue: "failed")
    }

    public struct GetOverviewStep: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let minute = Self(rawValue: "minute")
        public static let hour = Self(rawValue: "hour")
        public static let day = Self(rawValue: "day")
    }

    public struct ItemsAdded: Odin.RawModel {
        public var ids: [Swift.String]
        public var version: Swift.Int
        public init(ids v_ids: [Swift.String], version v_version: Swift.Int) {
            self.ids = v_ids
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ids = "ids"
            case version = "version"
        }
    }

    public struct Judge: Odin.RawModel {
        public var config: Swift.String
        public var enabled: Swift.Bool
        public var filter: SagaRaw.Filter
        public var id: Swift.String
        public var instruction: Swift.String
        public var modelName: Swift.String
        public var name: Swift.String
        public var pausedUntil: Swift.String?
        /// Says that at least one answer of the last day was not one complete JSON object with a value and gave no score, and what can be done. It is null without such an answer and after a change of the judge.
        public var problem: Swift.String?
        public var samplePercent: Swift.Int
        public var version: Swift.Int
        public init(config v_config: Swift.String, enabled v_enabled: Swift.Bool, filter v_filter: SagaRaw.Filter, id v_id: Swift.String, instruction v_instruction: Swift.String, modelName v_modelName: Swift.String, name v_name: Swift.String, pausedUntil v_pausedUntil: Swift.String?, problem v_problem: Swift.String?, samplePercent v_samplePercent: Swift.Int, version v_version: Swift.Int) {
            self.config = v_config
            self.enabled = v_enabled
            self.filter = v_filter
            self.id = v_id
            self.instruction = v_instruction
            self.modelName = v_modelName
            self.name = v_name
            self.pausedUntil = v_pausedUntil
            self.problem = v_problem
            self.samplePercent = v_samplePercent
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case enabled = "enabled"
            case filter = "filter"
            case id = "id"
            case instruction = "instruction"
            case modelName = "model_name"
            case name = "name"
            case pausedUntil = "paused_until"
            case problem = "problem"
            case samplePercent = "sample_percent"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(config, forKey: .config)
            try c.encode(enabled, forKey: .enabled)
            try c.encode(filter, forKey: .filter)
            try c.encode(id, forKey: .id)
            try c.encode(instruction, forKey: .instruction)
            try c.encode(modelName, forKey: .modelName)
            try c.encode(name, forKey: .name)
            try c.encode(pausedUntil, forKey: .pausedUntil)
            try c.encode(problem, forKey: .problem)
            try c.encode(samplePercent, forKey: .samplePercent)
            try c.encode(version, forKey: .version)
        }
    }

    public struct JudgeChange: Odin.RawModel {
        public var config: Swift.String?
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.Filter?
        public var instruction: Swift.String?
        public var modelName: Swift.String?
        public var name: Swift.String?
        public var samplePercent: Swift.Int?
        public var version: Swift.Int
        public init(config v_config: Swift.String? = nil, enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.Filter? = nil, instruction v_instruction: Swift.String? = nil, modelName v_modelName: Swift.String? = nil, name v_name: Swift.String? = nil, samplePercent v_samplePercent: Swift.Int? = nil, version v_version: Swift.Int) {
            self.config = v_config
            self.enabled = v_enabled
            self.filter = v_filter
            self.instruction = v_instruction
            self.modelName = v_modelName
            self.name = v_name
            self.samplePercent = v_samplePercent
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case enabled = "enabled"
            case filter = "filter"
            case instruction = "instruction"
            case modelName = "model_name"
            case name = "name"
            case samplePercent = "sample_percent"
            case version = "version"
        }
    }

    public struct JudgeList: Odin.RawModel {
        public var judges: [SagaRaw.Judge]
        public var keySet: Swift.Bool
        public var nextCursor: Swift.String?
        public init(judges v_judges: [SagaRaw.Judge], keySet v_keySet: Swift.Bool, nextCursor v_nextCursor: Swift.String?) {
            self.judges = v_judges
            self.keySet = v_keySet
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case judges = "judges"
            case keySet = "key_set"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(judges, forKey: .judges)
            try c.encode(keySet, forKey: .keySet)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct LabelTo: Odin.RawModel {
        public var version: Swift.Int
        public init(version v_version: Swift.Int) {
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case version = "version"
        }
    }

    public struct ListSessionsStatus: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let ok = Self(rawValue: "ok")
        public static let error = Self(rawValue: "error")
        public static let refused = Self(rawValue: "refused")
        public static let failed = Self(rawValue: "failed")
    }

    public struct ListTraceCountsStatus: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let ok = Self(rawValue: "ok")
        public static let error = Self(rawValue: "error")
        public static let refused = Self(rawValue: "refused")
        public static let failed = Self(rawValue: "failed")
    }

    public struct ListTracesStatus: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let ok = Self(rawValue: "ok")
        public static let error = Self(rawValue: "error")
        public static let refused = Self(rawValue: "refused")
        public static let failed = Self(rawValue: "failed")
    }

    public struct ListUsersStatus: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let ok = Self(rawValue: "ok")
        public static let error = Self(rawValue: "error")
        public static let refused = Self(rawValue: "refused")
        public static let failed = Self(rawValue: "failed")
    }

    public struct MadeShare: Odin.RawModel {
        /// whether the link shows what was said
        public var content: Swift.Bool
        public var expiresAt: Swift.String
        public var id: Swift.String
        /// the page that shows the trace, given this once. The token after # is the one of GET /saga/shared/{token}
        public var url: Swift.String
        public init(content v_content: Swift.Bool, expiresAt v_expiresAt: Swift.String, id v_id: Swift.String, url v_url: Swift.String) {
            self.content = v_content
            self.expiresAt = v_expiresAt
            self.id = v_id
            self.url = v_url
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case content = "content"
            case expiresAt = "expires_at"
            case id = "id"
            case url = "url"
        }
    }

    public struct Mask: Odin.RawModel {
        /// given only to a caller who holds saga.config.write
        public var config: [Swift.String: Odin.JSONValue]?
        public var detector: SagaRaw.Detector
        public var enabled: Swift.Bool
        public var id: Swift.String
        public var position: Swift.Int
        public var version: Swift.Int
        public init(config v_config: [Swift.String: Odin.JSONValue]? = nil, detector v_detector: SagaRaw.Detector, enabled v_enabled: Swift.Bool, id v_id: Swift.String, position v_position: Swift.Int, version v_version: Swift.Int) {
            self.config = v_config
            self.detector = v_detector
            self.enabled = v_enabled
            self.id = v_id
            self.position = v_position
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case detector = "detector"
            case enabled = "enabled"
            case id = "id"
            case position = "position"
            case version = "version"
        }
    }

    public struct MaskChange: Odin.RawModel {
        public var config: [Swift.String: Odin.JSONValue]?
        public var detector: SagaRaw.Detector?
        public var enabled: Swift.Bool?
        public var position: Swift.Int?
        public var version: Swift.Int
        public init(config v_config: [Swift.String: Odin.JSONValue]? = nil, detector v_detector: SagaRaw.Detector? = nil, enabled v_enabled: Swift.Bool? = nil, position v_position: Swift.Int? = nil, version v_version: Swift.Int) {
            self.config = v_config
            self.detector = v_detector
            self.enabled = v_enabled
            self.position = v_position
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case detector = "detector"
            case enabled = "enabled"
            case position = "position"
            case version = "version"
        }
    }

    public struct MaskList: Odin.RawModel {
        public var masks: [SagaRaw.Mask]
        public var nextCursor: Odin.JSONValue?
        public init(masks v_masks: [SagaRaw.Mask], nextCursor v_nextCursor: Odin.JSONValue?) {
            self.masks = v_masks
            self.nextCursor = v_nextCursor
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case masks = "masks"
            case nextCursor = "next_cursor"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(masks, forKey: .masks)
            try c.encode(nextCursor, forKey: .nextCursor)
        }
    }

    public struct Measures: Odin.RawModel {
        public var calls: Swift.Int
        public var credits: Swift.Int
        public var errors: Swift.Int
        public var firstP95Ms: Swift.Int?
        public var p50Ms: Swift.Int?
        public var p95Ms: Swift.Int?
        public init(calls v_calls: Swift.Int, credits v_credits: Swift.Int, errors v_errors: Swift.Int, firstP95Ms v_firstP95Ms: Swift.Int?, p50Ms v_p50Ms: Swift.Int?, p95Ms v_p95Ms: Swift.Int?) {
            self.calls = v_calls
            self.credits = v_credits
            self.errors = v_errors
            self.firstP95Ms = v_firstP95Ms
            self.p50Ms = v_p50Ms
            self.p95Ms = v_p95Ms
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case calls = "calls"
            case credits = "credits"
            case errors = "errors"
            case firstP95Ms = "first_p95_ms"
            case p50Ms = "p50_ms"
            case p95Ms = "p95_ms"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(calls, forKey: .calls)
            try c.encode(credits, forKey: .credits)
            try c.encode(errors, forKey: .errors)
            try c.encode(firstP95Ms, forKey: .firstP95Ms)
            try c.encode(p50Ms, forKey: .p50Ms)
            try c.encode(p95Ms, forKey: .p95Ms)
        }
    }

    public struct Message: Odin.RawModel {
        public var content: Swift.String
        public var role: Role
        public init(content v_content: Swift.String, role v_role: Role) {
            self.content = v_content
            self.role = v_role
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case content = "content"
            case role = "role"
        }
        public struct Role: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let system = Self(rawValue: "system")
            public static let user = Self(rawValue: "user")
            public static let assistant = Self(rawValue: "assistant")
        }
    }

    public struct NewAlertRule: Odin.RawModel {
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.AlertFilter?
        public var forMinutes: Swift.Int?
        public var measure: SagaRaw.AlertMeasure
        public var op: Op
        public var severity: Severity
        public var threshold: Swift.Double
        public var title: Swift.String
        public var windowMinutes: Swift.Int
        public init(enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.AlertFilter? = nil, forMinutes v_forMinutes: Swift.Int? = nil, measure v_measure: SagaRaw.AlertMeasure, op v_op: Op, severity v_severity: Severity, threshold v_threshold: Swift.Double, title v_title: Swift.String, windowMinutes v_windowMinutes: Swift.Int) {
            self.enabled = v_enabled
            self.filter = v_filter
            self.forMinutes = v_forMinutes
            self.measure = v_measure
            self.op = v_op
            self.severity = v_severity
            self.threshold = v_threshold
            self.title = v_title
            self.windowMinutes = v_windowMinutes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case enabled = "enabled"
            case filter = "filter"
            case forMinutes = "for_minutes"
            case measure = "measure"
            case op = "op"
            case severity = "severity"
            case threshold = "threshold"
            case title = "title"
            case windowMinutes = "window_minutes"
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let above = Self(rawValue: "above")
            public static let below = Self(rawValue: "below")
        }
        public struct Severity: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let info = Self(rawValue: "info")
            public static let warning = Self(rawValue: "warning")
            public static let critical = Self(rawValue: "critical")
        }
    }

    public struct NewDataset: Odin.RawModel {
        public var description: Swift.String?
        public var heldOut: SagaRaw.Parts?
        public var name: Swift.String
        public init(description v_description: Swift.String? = nil, heldOut v_heldOut: SagaRaw.Parts? = nil, name v_name: Swift.String) {
            self.description = v_description
            self.heldOut = v_heldOut
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case description = "description"
            case heldOut = "held_out"
            case name = "name"
        }
    }

    public struct NewDatasetItem: Odin.RawModel {
        public var expected: Odin.JSONValue?
        /// items with the same text are one case; without it those with the same first question are
        public var group: Swift.String?
        public var input: Odin.JSONValue
        public var meta: [Swift.String: Odin.JSONValue]?
        public init(expected v_expected: Odin.JSONValue? = nil, group v_group: Swift.String? = nil, input v_input: Odin.JSONValue, meta v_meta: [Swift.String: Odin.JSONValue]? = nil) {
            self.expected = v_expected
            self.group = v_group
            self.input = v_input
            self.meta = v_meta
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case expected = "expected"
            case group = "group"
            case input = "input"
            case meta = "meta"
        }
    }

    public struct NewDatasetItems: Odin.RawModel {
        public var items: [SagaRaw.NewDatasetItem]
        public init(items v_items: [SagaRaw.NewDatasetItem]) {
            self.items = v_items
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case items = "items"
        }
    }

    public struct NewExperiment: Odin.RawModel {
        public var dataset: Swift.String
        public var judges: [Swift.String]?
        public var name: Swift.String
        public var parts: SagaRaw.Parts?
        public var settings: SagaRaw.CallSettings?
        public var target: SagaRaw.Target
        public init(dataset v_dataset: Swift.String, judges v_judges: [Swift.String]? = nil, name v_name: Swift.String, parts v_parts: SagaRaw.Parts? = nil, settings v_settings: SagaRaw.CallSettings? = nil, target v_target: SagaRaw.Target) {
            self.dataset = v_dataset
            self.judges = v_judges
            self.name = v_name
            self.parts = v_parts
            self.settings = v_settings
            self.target = v_target
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case dataset = "dataset"
            case judges = "judges"
            case name = "name"
            case parts = "parts"
            case settings = "settings"
            case target = "target"
        }
    }

    public struct NewJudge: Odin.RawModel {
        public var config: Swift.String
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.Filter?
        public var instruction: Swift.String
        public var modelName: Swift.String
        public var name: Swift.String
        public var samplePercent: Swift.Int?
        public init(config v_config: Swift.String, enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.Filter? = nil, instruction v_instruction: Swift.String, modelName v_modelName: Swift.String, name v_name: Swift.String, samplePercent v_samplePercent: Swift.Int? = nil) {
            self.config = v_config
            self.enabled = v_enabled
            self.filter = v_filter
            self.instruction = v_instruction
            self.modelName = v_modelName
            self.name = v_name
            self.samplePercent = v_samplePercent
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case enabled = "enabled"
            case filter = "filter"
            case instruction = "instruction"
            case modelName = "model_name"
            case name = "name"
            case samplePercent = "sample_percent"
        }
    }

    public struct NewMask: Odin.RawModel {
        public var config: [Swift.String: Odin.JSONValue]?
        public var detector: SagaRaw.Detector
        public var enabled: Swift.Bool?
        public var position: Swift.Int?
        public init(config v_config: [Swift.String: Odin.JSONValue]? = nil, detector v_detector: SagaRaw.Detector, enabled v_enabled: Swift.Bool? = nil, position v_position: Swift.Int? = nil) {
            self.config = v_config
            self.detector = v_detector
            self.enabled = v_enabled
            self.position = v_position
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case config = "config"
            case detector = "detector"
            case enabled = "enabled"
            case position = "position"
        }
    }

    public struct NewMedia: Odin.RawModel {
        public var bytes: Swift.Int
        public var sha256: Swift.String
        public var type: TypeValue
        public init(bytes v_bytes: Swift.Int, sha256 v_sha256: Swift.String, type v_type: TypeValue) {
            self.bytes = v_bytes
            self.sha256 = v_sha256
            self.type = v_type
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case sha256 = "sha256"
            case type = "type"
        }
        public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let imagePng = Self(rawValue: "image/png")
            public static let imageJpeg = Self(rawValue: "image/jpeg")
            public static let imageGif = Self(rawValue: "image/gif")
            public static let imageWebp = Self(rawValue: "image/webp")
            public static let audioMpeg = Self(rawValue: "audio/mpeg")
            public static let audioWav = Self(rawValue: "audio/wav")
            public static let audioOgg = Self(rawValue: "audio/ogg")
            public static let audioMp4 = Self(rawValue: "audio/mp4")
            public static let videoMp4 = Self(rawValue: "video/mp4")
            public static let videoWebm = Self(rawValue: "video/webm")
            public static let applicationPdf = Self(rawValue: "application/pdf")
        }
    }

    public struct NewPrompt: Odin.RawModel {
        public var kind: Kind
        public var name: Swift.String
        public init(kind v_kind: Kind, name v_name: Swift.String) {
            self.kind = v_kind
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case kind = "kind"
            case name = "name"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let text = Self(rawValue: "text")
            public static let chat = Self(rawValue: "chat")
        }
    }

    public struct NewPromptVersion: Odin.RawModel {
        public var body: SagaRaw.PromptBody
        public var config: [Swift.String: Odin.JSONValue]?
        public var note: Swift.String?
        public init(body v_body: SagaRaw.PromptBody, config v_config: [Swift.String: Odin.JSONValue]? = nil, note v_note: Swift.String? = nil) {
            self.body = v_body
            self.config = v_config
            self.note = v_note
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case config = "config"
            case note = "note"
        }
    }

    public struct NewReviewItem: Odin.RawModel {
        public var span: Swift.String?
        public var trace: Swift.String
        public init(span v_span: Swift.String? = nil, trace v_trace: Swift.String) {
            self.span = v_span
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case span = "span"
            case trace = "trace"
        }
    }

    public struct NewReviewQueue: Odin.RawModel {
        public var configs: [Swift.String]
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.Filter?
        public var name: Swift.String
        public var samplePercent: Swift.Int?
        public init(configs v_configs: [Swift.String], enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.Filter? = nil, name v_name: Swift.String, samplePercent v_samplePercent: Swift.Int? = nil) {
            self.configs = v_configs
            self.enabled = v_enabled
            self.filter = v_filter
            self.name = v_name
            self.samplePercent = v_samplePercent
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case configs = "configs"
            case enabled = "enabled"
            case filter = "filter"
            case name = "name"
            case samplePercent = "sample_percent"
        }
    }

    /// names a config, or is free with a name and a number
    public struct NewScore: Odin.RawModel {
        /// kept only at the level content, masked
        public var comment: Swift.String?
        public var config: Swift.String?
        public var name: Swift.String?
        public var span: Swift.String?
        public var trace: Swift.String
        public var value: Value
        public init(comment v_comment: Swift.String? = nil, config v_config: Swift.String? = nil, name v_name: Swift.String? = nil, span v_span: Swift.String? = nil, trace v_trace: Swift.String, value v_value: Value) {
            self.comment = v_comment
            self.config = v_config
            self.name = v_name
            self.span = v_span
            self.trace = v_trace
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case comment = "comment"
            case config = "config"
            case name = "name"
            case span = "span"
            case trace = "trace"
            case value = "value"
        }
        public enum Value: Odin.RawModel {
            case number(Swift.Double)
            case string(Swift.String)
            case boolean(Swift.Bool)
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Swift.Double).init(from: decoder) { self = .number(v); return }
                if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
                if let v = try? (Swift.Bool).init(from: decoder) { self = .boolean(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .number(let v): try v.encode(to: encoder)
                case .string(let v): try v.encode(to: encoder)
                case .boolean(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
        }
    }

    public struct NewScoreConfig: Odin.RawModel {
        public var categories: [Swift.String]?
        public var description: Swift.String?
        public var max: Swift.Double?
        public var min: Swift.Double?
        public var name: Swift.String
        public var type: TypeValue
        public init(categories v_categories: [Swift.String]? = nil, description v_description: Swift.String? = nil, max v_max: Swift.Double? = nil, min v_min: Swift.Double? = nil, name v_name: Swift.String, type v_type: TypeValue) {
            self.categories = v_categories
            self.description = v_description
            self.max = v_max
            self.min = v_min
            self.name = v_name
            self.type = v_type
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case categories = "categories"
            case description = "description"
            case max = "max"
            case min = "min"
            case name = "name"
            case type = "type"
        }
        public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let number = Self(rawValue: "number")
            public static let category = Self(rawValue: "category")
            public static let boolean = Self(rawValue: "boolean")
        }
    }

    public struct NewScores: Odin.RawModel {
        public var scores: [SagaRaw.NewScore]
        public init(scores v_scores: [SagaRaw.NewScore]) {
            self.scores = v_scores
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case scores = "scores"
        }
    }

    public struct NewShare: Odin.RawModel {
        /// how long the link works; the setting saga.share.hours is what it is when it is left out, and the most it can be
        public var hours: Swift.Int?
        public init(hours v_hours: Swift.Int? = nil) {
            self.hours = v_hours
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case hours = "hours"
        }
    }

    public struct NewSpan: Odin.RawModel {
        public var at: Swift.String
        public var input: Swift.String?
        public var kind: Kind
        public var media: [Swift.String]?
        public var meta: SagaRaw.Pairs?
        public var ms: Swift.Int?
        public var name: Swift.String
        public var output: Swift.String?
        public var parent: Swift.String?
        public var session: Swift.String?
        public var span: Swift.String
        public var status: Status
        public var tags: SagaRaw.Pairs?
        public var trace: Swift.String
        public init(at v_at: Swift.String, input v_input: Swift.String? = nil, kind v_kind: Kind, media v_media: [Swift.String]? = nil, meta v_meta: SagaRaw.Pairs? = nil, ms v_ms: Swift.Int? = nil, name v_name: Swift.String, output v_output: Swift.String? = nil, parent v_parent: Swift.String? = nil, session v_session: Swift.String? = nil, span v_span: Swift.String, status v_status: Status, tags v_tags: SagaRaw.Pairs? = nil, trace v_trace: Swift.String) {
            self.at = v_at
            self.input = v_input
            self.kind = v_kind
            self.media = v_media
            self.meta = v_meta
            self.ms = v_ms
            self.name = v_name
            self.output = v_output
            self.parent = v_parent
            self.session = v_session
            self.span = v_span
            self.status = v_status
            self.tags = v_tags
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case input = "input"
            case kind = "kind"
            case media = "media"
            case meta = "meta"
            case ms = "ms"
            case name = "name"
            case output = "output"
            case parent = "parent"
            case session = "session"
            case span = "span"
            case status = "status"
            case tags = "tags"
            case trace = "trace"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let agent = Self(rawValue: "agent")
            public static let tool = Self(rawValue: "tool")
            public static let retrieval = Self(rawValue: "retrieval")
            public static let step = Self(rawValue: "step")
            public static let event = Self(rawValue: "event")
            public static let custom = Self(rawValue: "custom")
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let ok = Self(rawValue: "ok")
            public static let error = Self(rawValue: "error")
        }
    }

    public struct NewSpans: Odin.RawModel {
        public var spans: [SagaRaw.NewSpan]
        public init(spans v_spans: [SagaRaw.NewSpan]) {
            self.spans = v_spans
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case spans = "spans"
        }
    }

    public struct NewView: Odin.RawModel {
        public var filter: SagaRaw.Filter
        public var name: Swift.String
        public var page: Swift.String
        public var shared: Swift.Bool?
        public init(filter v_filter: SagaRaw.Filter, name v_name: Swift.String, page v_page: Swift.String, shared v_shared: Swift.Bool? = nil) {
            self.filter = v_filter
            self.name = v_name
            self.page = v_page
            self.shared = v_shared
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case filter = "filter"
            case name = "name"
            case page = "page"
            case shared = "shared"
        }
    }

    public struct OneSpan: Odin.RawModel {
        public var span: Swift.String
        public var trace: Swift.String
        public init(span v_span: Swift.String, trace v_trace: Swift.String) {
            self.span = v_span
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case span = "span"
            case trace = "trace"
        }
    }

    public struct Overview: Odin.RawModel {
        public var series: [SagaRaw.Point]
        public var top: Top
        public var totals: SagaRaw.Measures
        public init(series v_series: [SagaRaw.Point], top v_top: Top, totals v_totals: SagaRaw.Measures) {
            self.series = v_series
            self.top = v_top
            self.totals = v_totals
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case series = "series"
            case top = "top"
            case totals = "totals"
        }
        public struct Top: Odin.RawModel {
            public var models: [SagaRaw.Ranked]
            public var names: [SagaRaw.Ranked]
            public var users: [SagaRaw.Ranked]
            public init(models v_models: [SagaRaw.Ranked], names v_names: [SagaRaw.Ranked], users v_users: [SagaRaw.Ranked]) {
                self.models = v_models
                self.names = v_names
                self.users = v_users
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case models = "models"
                case names = "names"
                case users = "users"
            }
        }
    }

    /// a name is 1 to 32 of a-z0-9_
    public typealias Pairs = [Swift.String: Swift.String]

    public struct PartSize: Odin.RawModel {
        public var groups: Swift.Int
        public var items: Swift.Int
        public var shows: SagaRaw.Shows
        public init(groups v_groups: Swift.Int, items v_items: Swift.Int, shows v_shows: SagaRaw.Shows) {
            self.groups = v_groups
            self.items = v_items
            self.shows = v_shows
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case groups = "groups"
            case items = "items"
            case shows = "shows"
        }
    }

    /// Some of the parts of a dataset, cut by group. The part of a group is the first 8 bytes of SHA-256 over the id of the dataset, a line feed and the group, read as a big-endian number, modulo of. testdata/parts.json has examples.
    public struct Parts: Odin.RawModel {
        public var of: Swift.Int
        public var take: [Swift.Int]
        public init(of v_of: Swift.Int, take v_take: [Swift.Int]) {
            self.of = v_of
            self.take = v_take
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case of = "of"
            case take = "take"
        }
    }

    public struct Point: Odin.RawModel {
        public var calls: Swift.Int
        public var credits: Swift.Int
        public var errors: Swift.Int
        public var firstP95Ms: Swift.Int?
        public var p50Ms: Swift.Int?
        public var p95Ms: Swift.Int?
        public var t: Swift.String
        public init(calls v_calls: Swift.Int, credits v_credits: Swift.Int, errors v_errors: Swift.Int, firstP95Ms v_firstP95Ms: Swift.Int?, p50Ms v_p50Ms: Swift.Int?, p95Ms v_p95Ms: Swift.Int?, t v_t: Swift.String) {
            self.calls = v_calls
            self.credits = v_credits
            self.errors = v_errors
            self.firstP95Ms = v_firstP95Ms
            self.p50Ms = v_p50Ms
            self.p95Ms = v_p95Ms
            self.t = v_t
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case calls = "calls"
            case credits = "credits"
            case errors = "errors"
            case firstP95Ms = "first_p95_ms"
            case p50Ms = "p50_ms"
            case p95Ms = "p95_ms"
            case t = "t"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(calls, forKey: .calls)
            try c.encode(credits, forKey: .credits)
            try c.encode(errors, forKey: .errors)
            try c.encode(firstP95Ms, forKey: .firstP95Ms)
            try c.encode(p50Ms, forKey: .p50Ms)
            try c.encode(p95Ms, forKey: .p95Ms)
            try c.encode(t, forKey: .t)
        }
    }

    public struct Prompt: Odin.RawModel {
        public var createdAt: Swift.String
        public var kind: Kind
        public var labels: [Swift.String: Swift.Int]
        public var name: Swift.String
        public var versions: Swift.Int
        public init(createdAt v_createdAt: Swift.String, kind v_kind: Kind, labels v_labels: [Swift.String: Swift.Int], name v_name: Swift.String, versions v_versions: Swift.Int) {
            self.createdAt = v_createdAt
            self.kind = v_kind
            self.labels = v_labels
            self.name = v_name
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case kind = "kind"
            case labels = "labels"
            case name = "name"
            case versions = "versions"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let text = Self(rawValue: "text")
            public static let chat = Self(rawValue: "chat")
        }
    }

    public enum PromptBody: Odin.RawModel {
        case string(Swift.String)
        case option2([SagaRaw.Message])
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
            if let v = try? ([SagaRaw.Message]).init(from: decoder) { self = .option2(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .string(let v): try v.encode(to: encoder)
            case .option2(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
    }

    public struct PromptCompared: Odin.RawModel {
        public var a: SagaRaw.PromptSide
        public var b: SagaRaw.PromptSide
        public init(a v_a: SagaRaw.PromptSide, b v_b: SagaRaw.PromptSide) {
            self.a = v_a
            self.b = v_b
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case a = "a"
            case b = "b"
        }
    }

    public struct PromptList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var prompts: [SagaRaw.Prompt]
        public init(nextCursor v_nextCursor: Swift.String?, prompts v_prompts: [SagaRaw.Prompt]) {
            self.nextCursor = v_nextCursor
            self.prompts = v_prompts
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case prompts = "prompts"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(prompts, forKey: .prompts)
        }
    }

    public struct PromptPage: Odin.RawModel {
        public var prompt: SagaRaw.Prompt
        public var truncated: Swift.Bool?
        public var versions: [SagaRaw.PromptVersion]
        public init(prompt v_prompt: SagaRaw.Prompt, truncated v_truncated: Swift.Bool? = nil, versions v_versions: [SagaRaw.PromptVersion]) {
            self.prompt = v_prompt
            self.truncated = v_truncated
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case prompt = "prompt"
            case truncated = "truncated"
            case versions = "versions"
        }
    }

    public struct PromptSide: Odin.RawModel {
        public var scores: [SagaRaw.Average]
        public var version: SagaRaw.PromptVersion
        public init(scores v_scores: [SagaRaw.Average], version v_version: SagaRaw.PromptVersion) {
            self.scores = v_scores
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case scores = "scores"
            case version = "version"
        }
    }

    public struct PromptVersion: Odin.RawModel {
        public var body: SagaRaw.PromptBody
        public var config: [Swift.String: Odin.JSONValue]
        public var madeAt: Swift.String
        public var madeBy: Swift.String
        public var note: Swift.String
        public var variables: [Swift.String]
        public var version: Swift.Int
        public init(body v_body: SagaRaw.PromptBody, config v_config: [Swift.String: Odin.JSONValue], madeAt v_madeAt: Swift.String, madeBy v_madeBy: Swift.String, note v_note: Swift.String, variables v_variables: [Swift.String], version v_version: Swift.Int) {
            self.body = v_body
            self.config = v_config
            self.madeAt = v_madeAt
            self.madeBy = v_madeBy
            self.note = v_note
            self.variables = v_variables
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case config = "config"
            case madeAt = "made_at"
            case madeBy = "made_by"
            case note = "note"
            case variables = "variables"
            case version = "version"
        }
    }

    public struct Ranked: Odin.RawModel {
        public var calls: Swift.Int
        public var credits: Swift.Int
        public var errors: Swift.Int
        public var value: Swift.String
        public init(calls v_calls: Swift.Int, credits v_credits: Swift.Int, errors v_errors: Swift.Int, value v_value: Swift.String) {
            self.calls = v_calls
            self.credits = v_credits
            self.errors = v_errors
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case calls = "calls"
            case credits = "credits"
            case errors = "errors"
            case value = "value"
        }
    }

    public struct Review: Odin.RawModel {
        public var scores: [SagaRaw.ReviewScore]
        public init(scores v_scores: [SagaRaw.ReviewScore]) {
            self.scores = v_scores
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case scores = "scores"
        }
    }

    public struct ReviewCounts: Odin.RawModel {
        public var done: Swift.Int
        public var `open`: Swift.Int
        public var skipped: Swift.Int
        public init(done v_done: Swift.Int, `open` v_open: Swift.Int, skipped v_skipped: Swift.Int) {
            self.done = v_done
            self.`open` = v_open
            self.skipped = v_skipped
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case done = "done"
            case `open` = "open"
            case skipped = "skipped"
        }
    }

    public struct ReviewItem: Odin.RawModel {
        public var assignee: Swift.String?
        public var claimedUntil: Swift.String?
        public var doneAt: Swift.String?
        public var doneBy: Swift.String?
        public var id: Swift.String
        public var queue: Swift.String
        public var span: Swift.String
        public var state: State
        public var trace: Swift.String
        public init(assignee v_assignee: Swift.String?, claimedUntil v_claimedUntil: Swift.String?, doneAt v_doneAt: Swift.String?, doneBy v_doneBy: Swift.String?, id v_id: Swift.String, queue v_queue: Swift.String, span v_span: Swift.String, state v_state: State, trace v_trace: Swift.String) {
            self.assignee = v_assignee
            self.claimedUntil = v_claimedUntil
            self.doneAt = v_doneAt
            self.doneBy = v_doneBy
            self.id = v_id
            self.queue = v_queue
            self.span = v_span
            self.state = v_state
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case assignee = "assignee"
            case claimedUntil = "claimed_until"
            case doneAt = "done_at"
            case doneBy = "done_by"
            case id = "id"
            case queue = "queue"
            case span = "span"
            case state = "state"
            case trace = "trace"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(assignee, forKey: .assignee)
            try c.encode(claimedUntil, forKey: .claimedUntil)
            try c.encode(doneAt, forKey: .doneAt)
            try c.encode(doneBy, forKey: .doneBy)
            try c.encode(id, forKey: .id)
            try c.encode(queue, forKey: .queue)
            try c.encode(span, forKey: .span)
            try c.encode(state, forKey: .state)
            try c.encode(trace, forKey: .trace)
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let `open` = Self(rawValue: "open")
            public static let done = Self(rawValue: "done")
            public static let skipped = Self(rawValue: "skipped")
        }
    }

    public struct ReviewNext: Odin.RawModel {
        public var body: SagaRaw.Tree
        public var item: SagaRaw.ReviewItem
        public init(body v_body: SagaRaw.Tree, item v_item: SagaRaw.ReviewItem) {
            self.body = v_body
            self.item = v_item
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case item = "item"
        }
    }

    public struct ReviewQueue: Odin.RawModel {
        public var configs: [Swift.String]
        public var enabled: Swift.Bool
        public var filter: SagaRaw.Filter
        public var id: Swift.String
        public var items: SagaRaw.ReviewCounts
        public var name: Swift.String
        public var samplePercent: Swift.Int
        public var version: Swift.Int
        public init(configs v_configs: [Swift.String], enabled v_enabled: Swift.Bool, filter v_filter: SagaRaw.Filter, id v_id: Swift.String, items v_items: SagaRaw.ReviewCounts, name v_name: Swift.String, samplePercent v_samplePercent: Swift.Int, version v_version: Swift.Int) {
            self.configs = v_configs
            self.enabled = v_enabled
            self.filter = v_filter
            self.id = v_id
            self.items = v_items
            self.name = v_name
            self.samplePercent = v_samplePercent
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case configs = "configs"
            case enabled = "enabled"
            case filter = "filter"
            case id = "id"
            case items = "items"
            case name = "name"
            case samplePercent = "sample_percent"
            case version = "version"
        }
    }

    public struct ReviewQueueChange: Odin.RawModel {
        public var configs: [Swift.String]?
        public var enabled: Swift.Bool?
        public var filter: SagaRaw.Filter?
        public var name: Swift.String?
        public var samplePercent: Swift.Int?
        public var version: Swift.Int
        public init(configs v_configs: [Swift.String]? = nil, enabled v_enabled: Swift.Bool? = nil, filter v_filter: SagaRaw.Filter? = nil, name v_name: Swift.String? = nil, samplePercent v_samplePercent: Swift.Int? = nil, version v_version: Swift.Int) {
            self.configs = v_configs
            self.enabled = v_enabled
            self.filter = v_filter
            self.name = v_name
            self.samplePercent = v_samplePercent
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case configs = "configs"
            case enabled = "enabled"
            case filter = "filter"
            case name = "name"
            case samplePercent = "sample_percent"
            case version = "version"
        }
    }

    public struct ReviewQueueList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var reviewQueues: [SagaRaw.ReviewQueue]
        public init(nextCursor v_nextCursor: Swift.String?, reviewQueues v_reviewQueues: [SagaRaw.ReviewQueue]) {
            self.nextCursor = v_nextCursor
            self.reviewQueues = v_reviewQueues
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case reviewQueues = "review_queues"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(reviewQueues, forKey: .reviewQueues)
        }
    }

    public struct ReviewScore: Odin.RawModel {
        public var comment: Swift.String?
        public var config: Swift.String
        public var value: SagaRaw.ScoreValue
        public init(comment v_comment: Swift.String? = nil, config v_config: Swift.String, value v_value: SagaRaw.ScoreValue) {
            self.comment = v_comment
            self.config = v_config
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case comment = "comment"
            case config = "config"
            case value = "value"
        }
    }

    public struct Score: Odin.RawModel {
        /// the application that wrote it for its user; empty for everybody else
        public var app: Swift.String
        public var at: Swift.String
        public var author: Swift.String
        public var comment: Swift.String?
        public var config: Swift.String
        public var id: Swift.String
        public var judge: Swift.String
        public var name: Swift.String
        public var source: Swift.String
        public var span: Swift.String
        public var trace: Swift.String
        public var valueNumber: Swift.Double
        public var valueText: Swift.String
        public init(app v_app: Swift.String, at v_at: Swift.String, author v_author: Swift.String, comment v_comment: Swift.String? = nil, config v_config: Swift.String, id v_id: Swift.String, judge v_judge: Swift.String, name v_name: Swift.String, source v_source: Swift.String, span v_span: Swift.String, trace v_trace: Swift.String, valueNumber v_valueNumber: Swift.Double, valueText v_valueText: Swift.String) {
            self.app = v_app
            self.at = v_at
            self.author = v_author
            self.comment = v_comment
            self.config = v_config
            self.id = v_id
            self.judge = v_judge
            self.name = v_name
            self.source = v_source
            self.span = v_span
            self.trace = v_trace
            self.valueNumber = v_valueNumber
            self.valueText = v_valueText
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case app = "app"
            case at = "at"
            case author = "author"
            case comment = "comment"
            case config = "config"
            case id = "id"
            case judge = "judge"
            case name = "name"
            case source = "source"
            case span = "span"
            case trace = "trace"
            case valueNumber = "value_number"
            case valueText = "value_text"
        }
    }

    public struct ScoreConfig: Odin.RawModel {
        public var categories: [Swift.String]
        public var description: Swift.String
        public var id: Swift.String
        public var max: Swift.Double?
        public var min: Swift.Double?
        public var name: Swift.String
        public var scored: Swift.Bool
        public var type: TypeValue
        public var version: Swift.Int
        public init(categories v_categories: [Swift.String], description v_description: Swift.String, id v_id: Swift.String, max v_max: Swift.Double?, min v_min: Swift.Double?, name v_name: Swift.String, scored v_scored: Swift.Bool, type v_type: TypeValue, version v_version: Swift.Int) {
            self.categories = v_categories
            self.description = v_description
            self.id = v_id
            self.max = v_max
            self.min = v_min
            self.name = v_name
            self.scored = v_scored
            self.type = v_type
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case categories = "categories"
            case description = "description"
            case id = "id"
            case max = "max"
            case min = "min"
            case name = "name"
            case scored = "scored"
            case type = "type"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(categories, forKey: .categories)
            try c.encode(description, forKey: .description)
            try c.encode(id, forKey: .id)
            try c.encode(max, forKey: .max)
            try c.encode(min, forKey: .min)
            try c.encode(name, forKey: .name)
            try c.encode(scored, forKey: .scored)
            try c.encode(type, forKey: .type)
            try c.encode(version, forKey: .version)
        }
        public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let number = Self(rawValue: "number")
            public static let category = Self(rawValue: "category")
            public static let boolean = Self(rawValue: "boolean")
        }
    }

    public struct ScoreConfigChange: Odin.RawModel {
        public var categories: [Swift.String]?
        public var description: Swift.String?
        public var max: Swift.Double?
        public var min: Swift.Double?
        public var name: Swift.String?
        public var type: TypeValue?
        public var unbounded: [UnboundedItem]?
        public var version: Swift.Int
        public init(categories v_categories: [Swift.String]? = nil, description v_description: Swift.String? = nil, max v_max: Swift.Double? = nil, min v_min: Swift.Double? = nil, name v_name: Swift.String? = nil, type v_type: TypeValue? = nil, unbounded v_unbounded: [UnboundedItem]? = nil, version v_version: Swift.Int) {
            self.categories = v_categories
            self.description = v_description
            self.max = v_max
            self.min = v_min
            self.name = v_name
            self.type = v_type
            self.unbounded = v_unbounded
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case categories = "categories"
            case description = "description"
            case max = "max"
            case min = "min"
            case name = "name"
            case type = "type"
            case unbounded = "unbounded"
            case version = "version"
        }
        public struct TypeValue: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let number = Self(rawValue: "number")
            public static let category = Self(rawValue: "category")
            public static let boolean = Self(rawValue: "boolean")
        }
        public struct UnboundedItem: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let min = Self(rawValue: "min")
            public static let max = Self(rawValue: "max")
        }
    }

    public struct ScoreConfigList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var scoreConfigs: [SagaRaw.ScoreConfig]
        public init(nextCursor v_nextCursor: Swift.String?, scoreConfigs v_scoreConfigs: [SagaRaw.ScoreConfig]) {
            self.nextCursor = v_nextCursor
            self.scoreConfigs = v_scoreConfigs
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case scoreConfigs = "score_configs"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(scoreConfigs, forKey: .scoreConfigs)
        }
    }

    public struct ScoreFilter: Odin.RawModel {
        public var name: Swift.String
        public var op: Op
        public var value: Swift.Double
        public init(name v_name: Swift.String, op v_op: Op, value v_value: Swift.Double) {
            self.name = v_name
            self.op = v_op
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
            case op = "op"
            case value = "value"
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let above = Self(rawValue: "above")
            public static let below = Self(rawValue: "below")
        }
    }

    public struct ScoreIds: Odin.RawModel {
        public var ids: [Swift.String]
        public init(ids v_ids: [Swift.String]) {
            self.ids = v_ids
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ids = "ids"
        }
    }

    public enum ScoreValue: Odin.RawModel {
        case number(Swift.Double)
        case string(Swift.String)
        case boolean(Swift.Bool)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (Swift.Double).init(from: decoder) { self = .number(v); return }
            if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
            if let v = try? (Swift.Bool).init(from: decoder) { self = .boolean(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .number(let v): try v.encode(to: encoder)
            case .string(let v): try v.encode(to: encoder)
            case .boolean(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
    }

    public struct SearchBody: Odin.RawModel {
        public var code: [Swift.String]?
        /// next_cursor of the page before; good for an hour, for the same caller and the same search
        public var cursor: Swift.String?
        public var from: Swift.String?
        public var kind: Swift.String?
        public var limit: Swift.Int?
        public var maxCredits: Swift.Int?
        public var maxMs: Swift.Int?
        public var minCredits: Swift.Int?
        public var minMs: Swift.Int?
        public var model: [Swift.String]?
        public var name: [Swift.String]?
        public var provider: [Swift.String]?
        /// at most 10 words
        public var q: Swift.String
        public var score: SagaRaw.ScoreFilter?
        public var session: Swift.String?
        public var status: Status?
        public var tags: [Swift.String: Swift.String]?
        public var to: Swift.String?
        public var user: Swift.String?
        public init(code v_code: [Swift.String]? = nil, cursor v_cursor: Swift.String? = nil, from v_from: Swift.String? = nil, kind v_kind: Swift.String? = nil, limit v_limit: Swift.Int? = nil, maxCredits v_maxCredits: Swift.Int? = nil, maxMs v_maxMs: Swift.Int? = nil, minCredits v_minCredits: Swift.Int? = nil, minMs v_minMs: Swift.Int? = nil, model v_model: [Swift.String]? = nil, name v_name: [Swift.String]? = nil, provider v_provider: [Swift.String]? = nil, q v_q: Swift.String, score v_score: SagaRaw.ScoreFilter? = nil, session v_session: Swift.String? = nil, status v_status: Status? = nil, tags v_tags: [Swift.String: Swift.String]? = nil, to v_to: Swift.String? = nil, user v_user: Swift.String? = nil) {
            self.code = v_code
            self.cursor = v_cursor
            self.from = v_from
            self.kind = v_kind
            self.limit = v_limit
            self.maxCredits = v_maxCredits
            self.maxMs = v_maxMs
            self.minCredits = v_minCredits
            self.minMs = v_minMs
            self.model = v_model
            self.name = v_name
            self.provider = v_provider
            self.q = v_q
            self.score = v_score
            self.session = v_session
            self.status = v_status
            self.tags = v_tags
            self.to = v_to
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case code = "code"
            case cursor = "cursor"
            case from = "from"
            case kind = "kind"
            case limit = "limit"
            case maxCredits = "max_credits"
            case maxMs = "max_ms"
            case minCredits = "min_credits"
            case minMs = "min_ms"
            case model = "model"
            case name = "name"
            case provider = "provider"
            case q = "q"
            case score = "score"
            case session = "session"
            case status = "status"
            case tags = "tags"
            case to = "to"
            case user = "user"
        }
        public struct Status: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let ok = Self(rawValue: "ok")
            public static let error = Self(rawValue: "error")
            public static let refused = Self(rawValue: "refused")
            public static let failed = Self(rawValue: "failed")
        }
    }

    public struct ServedPrompt: Odin.RawModel {
        public var body: SagaRaw.PromptBody
        public var config: [Swift.String: Odin.JSONValue]
        public var kind: Kind
        public var label: Swift.String
        public var name: Swift.String
        public var variables: [Swift.String]
        public var version: Swift.Int
        public init(body v_body: SagaRaw.PromptBody, config v_config: [Swift.String: Odin.JSONValue], kind v_kind: Kind, label v_label: Swift.String, name v_name: Swift.String, variables v_variables: [Swift.String], version v_version: Swift.Int) {
            self.body = v_body
            self.config = v_config
            self.kind = v_kind
            self.label = v_label
            self.name = v_name
            self.variables = v_variables
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case body = "body"
            case config = "config"
            case kind = "kind"
            case label = "label"
            case name = "name"
            case variables = "variables"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let text = Self(rawValue: "text")
            public static let chat = Self(rawValue: "chat")
        }
    }

    public struct Session: Odin.RawModel {
        public var credits: Swift.Int
        public var firstAt: Swift.String
        public var lastAt: Swift.String
        public var session: Swift.String
        public var traces: Swift.Int
        public var user: Swift.String
        public init(credits v_credits: Swift.Int, firstAt v_firstAt: Swift.String, lastAt v_lastAt: Swift.String, session v_session: Swift.String, traces v_traces: Swift.Int, user v_user: Swift.String) {
            self.credits = v_credits
            self.firstAt = v_firstAt
            self.lastAt = v_lastAt
            self.session = v_session
            self.traces = v_traces
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case firstAt = "first_at"
            case lastAt = "last_at"
            case session = "session"
            case traces = "traces"
            case user = "user"
        }
    }

    public struct SessionList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var sessions: [SagaRaw.Session]
        public init(nextCursor v_nextCursor: Swift.String?, sessions v_sessions: [SagaRaw.Session]) {
            self.nextCursor = v_nextCursor
            self.sessions = v_sessions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case sessions = "sessions"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(sessions, forKey: .sessions)
        }
    }

    public struct SessionPage: Odin.RawModel {
        public var session: SagaRaw.Session
        public var traces: [SagaRaw.Trace]
        public var truncated: Swift.Bool?
        public init(session v_session: SagaRaw.Session, traces v_traces: [SagaRaw.Trace], truncated v_truncated: Swift.Bool? = nil) {
            self.session = v_session
            self.traces = v_traces
            self.truncated = v_truncated
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case session = "session"
            case traces = "traces"
            case truncated = "truncated"
        }
    }

    public struct Share: Odin.RawModel {
        public var content: Swift.Bool
        public var createdAt: Swift.String
        /// when somebody ended it before its time
        public var endedAt: Swift.String?
        public var endedBy: SagaRaw.Actor?
        public var expiresAt: Swift.String
        public var id: Swift.String
        public var madeBy: SagaRaw.Actor
        public var trace: Swift.String
        public init(content v_content: Swift.Bool, createdAt v_createdAt: Swift.String, endedAt v_endedAt: Swift.String?, endedBy v_endedBy: SagaRaw.Actor?, expiresAt v_expiresAt: Swift.String, id v_id: Swift.String, madeBy v_madeBy: SagaRaw.Actor, trace v_trace: Swift.String) {
            self.content = v_content
            self.createdAt = v_createdAt
            self.endedAt = v_endedAt
            self.endedBy = v_endedBy
            self.expiresAt = v_expiresAt
            self.id = v_id
            self.madeBy = v_madeBy
            self.trace = v_trace
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case content = "content"
            case createdAt = "created_at"
            case endedAt = "ended_at"
            case endedBy = "ended_by"
            case expiresAt = "expires_at"
            case id = "id"
            case madeBy = "made_by"
            case trace = "trace"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(content, forKey: .content)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(endedAt, forKey: .endedAt)
            try c.encode(endedBy, forKey: .endedBy)
            try c.encode(expiresAt, forKey: .expiresAt)
            try c.encode(id, forKey: .id)
            try c.encode(madeBy, forKey: .madeBy)
            try c.encode(trace, forKey: .trace)
        }
    }

    public struct ShareList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var shares: [SagaRaw.Share]
        public init(nextCursor v_nextCursor: Swift.String?, shares v_shares: [SagaRaw.Share]) {
            self.nextCursor = v_nextCursor
            self.shares = v_shares
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case shares = "shares"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(shares, forKey: .shares)
        }
    }

    public struct SharedScore: Odin.RawModel {
        public var at: Swift.String
        public var comment: Swift.String?
        public var name: Swift.String
        public var source: Swift.String
        public var span: Swift.String
        public var valueNumber: Swift.Double
        public var valueText: Swift.String
        public init(at v_at: Swift.String, comment v_comment: Swift.String? = nil, name v_name: Swift.String, source v_source: Swift.String, span v_span: Swift.String, valueNumber v_valueNumber: Swift.Double, valueText v_valueText: Swift.String) {
            self.at = v_at
            self.comment = v_comment
            self.name = v_name
            self.source = v_source
            self.span = v_span
            self.valueNumber = v_valueNumber
            self.valueText = v_valueText
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case comment = "comment"
            case name = "name"
            case source = "source"
            case span = "span"
            case valueNumber = "value_number"
            case valueText = "value_text"
        }
    }

    public struct SharedSpan: Odin.RawModel {
        public var at: Swift.String
        public var cached: Swift.Bool
        public var ceiling: SagaRaw.CeilingCell?
        public var code: Swift.String
        public var contentLeftOut: Swift.Bool?
        public var credits: Swift.Int
        public var cut: [Swift.String]?
        public var door: Swift.String
        public var firstMs: Swift.Int
        public var guardCredits: Swift.Int
        public var guards: [Odin.JSONValue]?
        public var heldCredits: Swift.Int
        public var input: Swift.String?
        public var kind: Swift.String
        public var level: Swift.String
        public var media: [Swift.String]?
        public var meta: [Swift.String: Swift.String]
        public var model: Swift.String
        public var modelName: Swift.String
        public var ms: Swift.Int
        public var name: Swift.String
        public var output: Swift.String?
        public var parent: Swift.String
        public var policy: Swift.String
        public var promptName: Swift.String
        public var promptVersion: Swift.Int
        public var provider: Swift.String
        public var route: Swift.String
        public var rule: Swift.String
        public var source: Swift.String
        public var span: Swift.String
        public var standsFor: Swift.Int
        public var status: Swift.String
        public var stream: Swift.Bool
        public var tags: [Swift.String: Swift.String]
        public var tries: [Odin.JSONValue]?
        public var usage: SagaRaw.Usage
        public var withheld: Swift.Bool
        public init(at v_at: Swift.String, cached v_cached: Swift.Bool, ceiling v_ceiling: SagaRaw.CeilingCell? = nil, code v_code: Swift.String, contentLeftOut v_contentLeftOut: Swift.Bool? = nil, credits v_credits: Swift.Int, cut v_cut: [Swift.String]? = nil, door v_door: Swift.String, firstMs v_firstMs: Swift.Int, guardCredits v_guardCredits: Swift.Int, guards v_guards: [Odin.JSONValue]? = nil, heldCredits v_heldCredits: Swift.Int, input v_input: Swift.String? = nil, kind v_kind: Swift.String, level v_level: Swift.String, media v_media: [Swift.String]? = nil, meta v_meta: [Swift.String: Swift.String], model v_model: Swift.String, modelName v_modelName: Swift.String, ms v_ms: Swift.Int, name v_name: Swift.String, output v_output: Swift.String? = nil, parent v_parent: Swift.String, policy v_policy: Swift.String, promptName v_promptName: Swift.String, promptVersion v_promptVersion: Swift.Int, provider v_provider: Swift.String, route v_route: Swift.String, rule v_rule: Swift.String, source v_source: Swift.String, span v_span: Swift.String, standsFor v_standsFor: Swift.Int, status v_status: Swift.String, stream v_stream: Swift.Bool, tags v_tags: [Swift.String: Swift.String], tries v_tries: [Odin.JSONValue]? = nil, usage v_usage: SagaRaw.Usage, withheld v_withheld: Swift.Bool) {
            self.at = v_at
            self.cached = v_cached
            self.ceiling = v_ceiling
            self.code = v_code
            self.contentLeftOut = v_contentLeftOut
            self.credits = v_credits
            self.cut = v_cut
            self.door = v_door
            self.firstMs = v_firstMs
            self.guardCredits = v_guardCredits
            self.guards = v_guards
            self.heldCredits = v_heldCredits
            self.input = v_input
            self.kind = v_kind
            self.level = v_level
            self.media = v_media
            self.meta = v_meta
            self.model = v_model
            self.modelName = v_modelName
            self.ms = v_ms
            self.name = v_name
            self.output = v_output
            self.parent = v_parent
            self.policy = v_policy
            self.promptName = v_promptName
            self.promptVersion = v_promptVersion
            self.provider = v_provider
            self.route = v_route
            self.rule = v_rule
            self.source = v_source
            self.span = v_span
            self.standsFor = v_standsFor
            self.status = v_status
            self.stream = v_stream
            self.tags = v_tags
            self.tries = v_tries
            self.usage = v_usage
            self.withheld = v_withheld
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case cached = "cached"
            case ceiling = "ceiling"
            case code = "code"
            case contentLeftOut = "content_left_out"
            case credits = "credits"
            case cut = "cut"
            case door = "door"
            case firstMs = "first_ms"
            case guardCredits = "guard_credits"
            case guards = "guards"
            case heldCredits = "held_credits"
            case input = "input"
            case kind = "kind"
            case level = "level"
            case media = "media"
            case meta = "meta"
            case model = "model"
            case modelName = "model_name"
            case ms = "ms"
            case name = "name"
            case output = "output"
            case parent = "parent"
            case policy = "policy"
            case promptName = "prompt_name"
            case promptVersion = "prompt_version"
            case provider = "provider"
            case route = "route"
            case rule = "rule"
            case source = "source"
            case span = "span"
            case standsFor = "stands_for"
            case status = "status"
            case stream = "stream"
            case tags = "tags"
            case tries = "tries"
            case usage = "usage"
            case withheld = "withheld"
        }
    }

    /// An id of a person, a group, a key, a client, a session or the installation that stands in a text is replaced by [id]. The sums are of the spans of this answer.
    public struct SharedTrace: Odin.RawModel {
        public var content: Swift.Bool
        public var expiresAt: Swift.String
        public var scores: [SagaRaw.SharedScore]
        public var spans: [SagaRaw.SharedSpan]
        public var trace: Trace
        public var truncated: Swift.Bool?
        public init(content v_content: Swift.Bool, expiresAt v_expiresAt: Swift.String, scores v_scores: [SagaRaw.SharedScore], spans v_spans: [SagaRaw.SharedSpan], trace v_trace: Trace, truncated v_truncated: Swift.Bool? = nil) {
            self.content = v_content
            self.expiresAt = v_expiresAt
            self.scores = v_scores
            self.spans = v_spans
            self.trace = v_trace
            self.truncated = v_truncated
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case content = "content"
            case expiresAt = "expires_at"
            case scores = "scores"
            case spans = "spans"
            case trace = "trace"
            case truncated = "truncated"
        }
        public struct Trace: Odin.RawModel {
            public var calls: Swift.Int
            public var credits: Swift.Int
            public var errors: Swift.Int
            public var firstAt: Swift.String
            public var inputToken: Swift.Int
            public var lastAt: Swift.String
            public var ms: Swift.Int
            public var outputToken: Swift.Int
            public var rootKind: Swift.String
            public var rootName: Swift.String
            public var spans: Swift.Int
            public var trace: Swift.String
            public init(calls v_calls: Swift.Int, credits v_credits: Swift.Int, errors v_errors: Swift.Int, firstAt v_firstAt: Swift.String, inputToken v_inputToken: Swift.Int, lastAt v_lastAt: Swift.String, ms v_ms: Swift.Int, outputToken v_outputToken: Swift.Int, rootKind v_rootKind: Swift.String, rootName v_rootName: Swift.String, spans v_spans: Swift.Int, trace v_trace: Swift.String) {
                self.calls = v_calls
                self.credits = v_credits
                self.errors = v_errors
                self.firstAt = v_firstAt
                self.inputToken = v_inputToken
                self.lastAt = v_lastAt
                self.ms = v_ms
                self.outputToken = v_outputToken
                self.rootKind = v_rootKind
                self.rootName = v_rootName
                self.spans = v_spans
                self.trace = v_trace
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case calls = "calls"
                case credits = "credits"
                case errors = "errors"
                case firstAt = "first_at"
                case inputToken = "input_token"
                case lastAt = "last_at"
                case ms = "ms"
                case outputToken = "output_token"
                case rootKind = "root_kind"
                case rootName = "root_name"
                case spans = "spans"
                case trace = "trace"
            }
        }
    }

    /// How often a comparison on so many cases ends as better when the second version is much better, worked out by tools/enough. The rows are those of the largest number of cases that the part has, for one try a case and for two.
    public struct Shows: Odin.RawModel {
        public var rows: [RowsItem]
        public var sentences: [Swift.String]
        public init(rows v_rows: [RowsItem], sentences v_sentences: [Swift.String]) {
            self.rows = v_rows
            self.sentences = v_sentences
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case rows = "rows"
            case sentences = "sentences"
        }
        public struct RowsItem: Odin.RawModel {
            public var cases: Swift.Int
            public var from6To8: Swift.Double
            /// the share when good answers rise from 7 to 9 in 10
            public var from7To9: Swift.Double
            public var tries: Swift.Int
            public init(cases v_cases: Swift.Int, from6To8 v_from6To8: Swift.Double, from7To9 v_from7To9: Swift.Double, tries v_tries: Swift.Int) {
                self.cases = v_cases
                self.from6To8 = v_from6To8
                self.from7To9 = v_from7To9
                self.tries = v_tries
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case cases = "cases"
                case from6To8 = "from_6_to_8"
                case from7To9 = "from_7_to_9"
                case tries = "tries"
            }
        }
    }

    public struct Skipped: Odin.RawModel {
        public var items: Swift.Int
        public var reason: Reason
        public init(items v_items: Swift.Int, reason v_reason: Reason) {
            self.items = v_items
            self.reason = v_reason
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case items = "items"
            case reason = "reason"
        }
        public struct Reason: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let longerChat = Self(rawValue: "longer_chat")
        }
    }

    public struct Span: Odin.RawModel {
        public var at: Swift.String
        public var cached: Swift.Bool
        public var caller: Swift.String
        public var ceiling: SagaRaw.CeilingCell?
        public var client: Swift.String
        public var code: Swift.String
        public var contentLeftOut: Swift.Bool?
        public var contentUntil: Swift.String
        public var credits: Swift.Int
        /// what is not whole or not here; trace:not_yours and trace:full say that a call got a trace of its own, because the one its caller named was another's or full
        public var cut: [Swift.String]?
        public var door: Swift.String
        public var firstMs: Swift.Int
        public var groups: [Swift.String]
        public var guardCredits: Swift.Int
        public var guards: [Odin.JSONValue]?
        public var heldCredits: Swift.Int
        public var input: Swift.String?
        public var key: Swift.String
        public var kind: Swift.String
        public var level: Swift.String
        public var media: [Swift.String]?
        public var meta: [Swift.String: Swift.String]
        public var model: Swift.String
        public var modelName: Swift.String
        public var ms: Swift.Int
        public var name: Swift.String
        public var output: Swift.String?
        public var parent: Swift.String
        public var policy: Swift.String
        public var promptName: Swift.String
        public var promptVersion: Swift.Int
        public var provider: Swift.String
        public var route: Swift.String
        public var rowUntil: Swift.String
        public var rule: Swift.String
        public var session: Swift.String
        public var source: Swift.String
        public var span: Swift.String
        public var standsFor: Swift.Int
        public var status: Swift.String
        public var stream: Swift.Bool
        public var tags: [Swift.String: Swift.String]
        public var tenant: Swift.String
        public var trace: Swift.String
        public var tries: [Odin.JSONValue]?
        public var usage: SagaRaw.Usage
        public var user: Swift.String
        public var withheld: Swift.Bool
        public var writtenAt: Swift.String
        public init(at v_at: Swift.String, cached v_cached: Swift.Bool, caller v_caller: Swift.String, ceiling v_ceiling: SagaRaw.CeilingCell? = nil, client v_client: Swift.String, code v_code: Swift.String, contentLeftOut v_contentLeftOut: Swift.Bool? = nil, contentUntil v_contentUntil: Swift.String, credits v_credits: Swift.Int, cut v_cut: [Swift.String]? = nil, door v_door: Swift.String, firstMs v_firstMs: Swift.Int, groups v_groups: [Swift.String], guardCredits v_guardCredits: Swift.Int, guards v_guards: [Odin.JSONValue]? = nil, heldCredits v_heldCredits: Swift.Int, input v_input: Swift.String? = nil, key v_key: Swift.String, kind v_kind: Swift.String, level v_level: Swift.String, media v_media: [Swift.String]? = nil, meta v_meta: [Swift.String: Swift.String], model v_model: Swift.String, modelName v_modelName: Swift.String, ms v_ms: Swift.Int, name v_name: Swift.String, output v_output: Swift.String? = nil, parent v_parent: Swift.String, policy v_policy: Swift.String, promptName v_promptName: Swift.String, promptVersion v_promptVersion: Swift.Int, provider v_provider: Swift.String, route v_route: Swift.String, rowUntil v_rowUntil: Swift.String, rule v_rule: Swift.String, session v_session: Swift.String, source v_source: Swift.String, span v_span: Swift.String, standsFor v_standsFor: Swift.Int, status v_status: Swift.String, stream v_stream: Swift.Bool, tags v_tags: [Swift.String: Swift.String], tenant v_tenant: Swift.String, trace v_trace: Swift.String, tries v_tries: [Odin.JSONValue]? = nil, usage v_usage: SagaRaw.Usage, user v_user: Swift.String, withheld v_withheld: Swift.Bool, writtenAt v_writtenAt: Swift.String) {
            self.at = v_at
            self.cached = v_cached
            self.caller = v_caller
            self.ceiling = v_ceiling
            self.client = v_client
            self.code = v_code
            self.contentLeftOut = v_contentLeftOut
            self.contentUntil = v_contentUntil
            self.credits = v_credits
            self.cut = v_cut
            self.door = v_door
            self.firstMs = v_firstMs
            self.groups = v_groups
            self.guardCredits = v_guardCredits
            self.guards = v_guards
            self.heldCredits = v_heldCredits
            self.input = v_input
            self.key = v_key
            self.kind = v_kind
            self.level = v_level
            self.media = v_media
            self.meta = v_meta
            self.model = v_model
            self.modelName = v_modelName
            self.ms = v_ms
            self.name = v_name
            self.output = v_output
            self.parent = v_parent
            self.policy = v_policy
            self.promptName = v_promptName
            self.promptVersion = v_promptVersion
            self.provider = v_provider
            self.route = v_route
            self.rowUntil = v_rowUntil
            self.rule = v_rule
            self.session = v_session
            self.source = v_source
            self.span = v_span
            self.standsFor = v_standsFor
            self.status = v_status
            self.stream = v_stream
            self.tags = v_tags
            self.tenant = v_tenant
            self.trace = v_trace
            self.tries = v_tries
            self.usage = v_usage
            self.user = v_user
            self.withheld = v_withheld
            self.writtenAt = v_writtenAt
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case cached = "cached"
            case caller = "caller"
            case ceiling = "ceiling"
            case client = "client"
            case code = "code"
            case contentLeftOut = "content_left_out"
            case contentUntil = "content_until"
            case credits = "credits"
            case cut = "cut"
            case door = "door"
            case firstMs = "first_ms"
            case groups = "groups"
            case guardCredits = "guard_credits"
            case guards = "guards"
            case heldCredits = "held_credits"
            case input = "input"
            case key = "key"
            case kind = "kind"
            case level = "level"
            case media = "media"
            case meta = "meta"
            case model = "model"
            case modelName = "model_name"
            case ms = "ms"
            case name = "name"
            case output = "output"
            case parent = "parent"
            case policy = "policy"
            case promptName = "prompt_name"
            case promptVersion = "prompt_version"
            case provider = "provider"
            case route = "route"
            case rowUntil = "row_until"
            case rule = "rule"
            case session = "session"
            case source = "source"
            case span = "span"
            case standsFor = "stands_for"
            case status = "status"
            case stream = "stream"
            case tags = "tags"
            case tenant = "tenant"
            case trace = "trace"
            case tries = "tries"
            case usage = "usage"
            case user = "user"
            case withheld = "withheld"
            case writtenAt = "written_at"
        }
    }

    public struct SpansAdded: Odin.RawModel {
        public var added: Swift.Int
        public var version: Swift.Int
        public init(added v_added: Swift.Int, version v_version: Swift.Int) {
            self.added = v_added
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case added = "added"
            case version = "version"
        }
    }

    public struct Target: Odin.RawModel {
        /// With a system text also runs the items whose chat is longer than one question
        public var allItems: Swift.Bool?
        /// With a system text the tools of an item and its form of the answer are removed from the call. true keeps them. An answer that calls a tool counts as no_answer.
        public var keepTools: Swift.Bool?
        public var model: Swift.String?
        public var name: Swift.String?
        public var prompt: SagaRaw.TargetPrompt?
        public var provider: Swift.String?
        public var system: SagaRaw.TargetSystem?
        /// SHA-256 of the system text in hex
        public var systemSha256: Swift.String?
        public init(allItems v_allItems: Swift.Bool? = nil, keepTools v_keepTools: Swift.Bool? = nil, model v_model: Swift.String? = nil, name v_name: Swift.String? = nil, prompt v_prompt: SagaRaw.TargetPrompt? = nil, provider v_provider: Swift.String? = nil, system v_system: SagaRaw.TargetSystem? = nil, systemSha256 v_systemSha256: Swift.String? = nil) {
            self.allItems = v_allItems
            self.keepTools = v_keepTools
            self.model = v_model
            self.name = v_name
            self.prompt = v_prompt
            self.provider = v_provider
            self.system = v_system
            self.systemSha256 = v_systemSha256
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case allItems = "all_items"
            case keepTools = "keep_tools"
            case model = "model"
            case name = "name"
            case prompt = "prompt"
            case provider = "provider"
            case system = "system"
            case systemSha256 = "system_sha256"
        }
    }

    public struct TargetPrompt: Odin.RawModel {
        public var name: Swift.String
        public var version: Swift.Int
        public init(name v_name: Swift.String, version v_version: Swift.Int) {
            self.name = v_name
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
            case version = "version"
        }
    }

    /// The system text of every call, in place of the item's own. Not together with a prompt.
    public struct TargetSystem: Odin.RawModel {
        /// at most 64 KiB of UTF-8
        public var text: Swift.String
        public init(text v_text: Swift.String) {
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case text = "text"
        }
    }

    public struct Text: Odin.RawModel {
        public var text: Swift.String
        public init(text v_text: Swift.String) {
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case text = "text"
        }
    }

    /// input_token, output_token and credits are the sums of the spans of kind call, which Huginn measured. What a program reports is on its own span only.
    public struct Trace: Odin.RawModel {
        /// the path of the first call that failed, else of the first call; null when there is none or it was not kept
        public var call: Call?
        public var calls: Swift.Int
        public var credits: Swift.Int
        public var errors: Swift.Int
        public var firstAt: Swift.String
        public var inputToken: Swift.Int
        public var lastAt: Swift.String
        public var models: [Swift.String]
        public var ms: Swift.Int
        public var names: [Swift.String]
        public var outputToken: Swift.Int
        public var rootKind: Swift.String
        public var rootName: Swift.String
        public var scores: [SagaRaw.Value]
        public var session: Swift.String
        public var spans: Swift.Int
        public var tags: [Swift.String: Swift.String]
        public var trace: Swift.String
        public var user: Swift.String
        public init(call v_call: Call?, calls v_calls: Swift.Int, credits v_credits: Swift.Int, errors v_errors: Swift.Int, firstAt v_firstAt: Swift.String, inputToken v_inputToken: Swift.Int, lastAt v_lastAt: Swift.String, models v_models: [Swift.String], ms v_ms: Swift.Int, names v_names: [Swift.String], outputToken v_outputToken: Swift.Int, rootKind v_rootKind: Swift.String, rootName v_rootName: Swift.String, scores v_scores: [SagaRaw.Value], session v_session: Swift.String, spans v_spans: Swift.Int, tags v_tags: [Swift.String: Swift.String], trace v_trace: Swift.String, user v_user: Swift.String) {
            self.call = v_call
            self.calls = v_calls
            self.credits = v_credits
            self.errors = v_errors
            self.firstAt = v_firstAt
            self.inputToken = v_inputToken
            self.lastAt = v_lastAt
            self.models = v_models
            self.ms = v_ms
            self.names = v_names
            self.outputToken = v_outputToken
            self.rootKind = v_rootKind
            self.rootName = v_rootName
            self.scores = v_scores
            self.session = v_session
            self.spans = v_spans
            self.tags = v_tags
            self.trace = v_trace
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case call = "call"
            case calls = "calls"
            case credits = "credits"
            case errors = "errors"
            case firstAt = "first_at"
            case inputToken = "input_token"
            case lastAt = "last_at"
            case models = "models"
            case ms = "ms"
            case names = "names"
            case outputToken = "output_token"
            case rootKind = "root_kind"
            case rootName = "root_name"
            case scores = "scores"
            case session = "session"
            case spans = "spans"
            case tags = "tags"
            case trace = "trace"
            case user = "user"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(call, forKey: .call)
            try c.encode(calls, forKey: .calls)
            try c.encode(credits, forKey: .credits)
            try c.encode(errors, forKey: .errors)
            try c.encode(firstAt, forKey: .firstAt)
            try c.encode(inputToken, forKey: .inputToken)
            try c.encode(lastAt, forKey: .lastAt)
            try c.encode(models, forKey: .models)
            try c.encode(ms, forKey: .ms)
            try c.encode(names, forKey: .names)
            try c.encode(outputToken, forKey: .outputToken)
            try c.encode(rootKind, forKey: .rootKind)
            try c.encode(rootName, forKey: .rootName)
            try c.encode(scores, forKey: .scores)
            try c.encode(session, forKey: .session)
            try c.encode(spans, forKey: .spans)
            try c.encode(tags, forKey: .tags)
            try c.encode(trace, forKey: .trace)
            try c.encode(user, forKey: .user)
        }
        /// the path of the first call that failed, else of the first call; null when there is none or it was not kept
        public struct Call: Odin.RawModel {
            public var cached: Swift.Bool
            public var ceiling: SagaRaw.CeilingCell?
            public var code: Swift.String
            public var guards: [GuardsItem]
            public var heldCredits: Swift.Int
            public var rule: Swift.String
            public var source: Swift.String
            public var standsFor: Swift.Int
            public var tries: Swift.Int
            public init(cached v_cached: Swift.Bool, ceiling v_ceiling: SagaRaw.CeilingCell? = nil, code v_code: Swift.String, guards v_guards: [GuardsItem], heldCredits v_heldCredits: Swift.Int, rule v_rule: Swift.String, source v_source: Swift.String, standsFor v_standsFor: Swift.Int, tries v_tries: Swift.Int) {
                self.cached = v_cached
                self.ceiling = v_ceiling
                self.code = v_code
                self.guards = v_guards
                self.heldCredits = v_heldCredits
                self.rule = v_rule
                self.source = v_source
                self.standsFor = v_standsFor
                self.tries = v_tries
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case cached = "cached"
                case ceiling = "ceiling"
                case code = "code"
                case guards = "guards"
                case heldCredits = "held_credits"
                case rule = "rule"
                case source = "source"
                case standsFor = "stands_for"
                case tries = "tries"
            }
            public struct GuardsItem: Odin.RawModel {
                public var action: Swift.String
                public var stage: Swift.String
                public var verdict: Swift.String
                public init(action v_action: Swift.String, stage v_stage: Swift.String, verdict v_verdict: Swift.String) {
                    self.action = v_action
                    self.stage = v_stage
                    self.verdict = v_verdict
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case action = "action"
                    case stage = "stage"
                    case verdict = "verdict"
                }
            }
        }
    }

    public struct TraceCounts: Odin.RawModel {
        public var all: Swift.Int
        public var failed: Swift.Int
        public var refused: Swift.Int
        /// 10 seconds or more
        public var slow: Swift.Int
        public init(all v_all: Swift.Int, failed v_failed: Swift.Int, refused v_refused: Swift.Int, slow v_slow: Swift.Int) {
            self.all = v_all
            self.failed = v_failed
            self.refused = v_refused
            self.slow = v_slow
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case all = "all"
            case failed = "failed"
            case refused = "refused"
            case slow = "slow"
        }
    }

    public struct TraceList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var traces: [SagaRaw.Trace]
        public init(nextCursor v_nextCursor: Swift.String?, traces v_traces: [SagaRaw.Trace]) {
            self.nextCursor = v_nextCursor
            self.traces = v_traces
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case traces = "traces"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(traces, forKey: .traces)
        }
    }

    public struct Tree: Odin.RawModel {
        public var content: Swift.Bool
        public var scores: [SagaRaw.Score]
        public var spans: [SagaRaw.Span]
        public var trace: SagaRaw.Trace
        public var truncated: Swift.Bool?
        public init(content v_content: Swift.Bool, scores v_scores: [SagaRaw.Score], spans v_spans: [SagaRaw.Span], trace v_trace: SagaRaw.Trace, truncated v_truncated: Swift.Bool? = nil) {
            self.content = v_content
            self.scores = v_scores
            self.spans = v_spans
            self.trace = v_trace
            self.truncated = v_truncated
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case content = "content"
            case scores = "scores"
            case spans = "spans"
            case trace = "trace"
            case truncated = "truncated"
        }
    }

    public struct Upload: Odin.RawModel {
        public var reference: Swift.String
        /// null when the file is there already, which only a key without a user is told
        public var upload: Upload?
        public init(reference v_reference: Swift.String, upload v_upload: Upload?) {
            self.reference = v_reference
            self.upload = v_upload
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case reference = "reference"
            case upload = "upload"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(reference, forKey: .reference)
            try c.encode(upload, forKey: .upload)
        }
        /// null when the file is there already, which only a key without a user is told
        public struct Upload: Odin.RawModel {
            public var expiresAt: Swift.String
            /// send both exactly as they are, and a body of exactly the named length; anything else is refused by the store
            public var headers: Headers
            public var method: Method
            public var url: Swift.String
            public init(expiresAt v_expiresAt: Swift.String, headers v_headers: Headers, method v_method: Method, url v_url: Swift.String) {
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
            /// send both exactly as they are, and a body of exactly the named length; anything else is refused by the store
            public struct Headers: Odin.RawModel {
                public var contentType: Swift.String
                public var xAmzChecksumSha256: Swift.String
                public init(contentType v_contentType: Swift.String, xAmzChecksumSha256 v_xAmzChecksumSha256: Swift.String) {
                    self.contentType = v_contentType
                    self.xAmzChecksumSha256 = v_xAmzChecksumSha256
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case contentType = "content-type"
                    case xAmzChecksumSha256 = "x-amz-checksum-sha256"
                }
            }
            public struct Method: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let put = Self(rawValue: "PUT")
            }
        }
    }

    public struct Usage: Odin.RawModel {
        public var audioSecond: Swift.Double
        public var cacheWriteToken: Swift.Int
        public var cachedInputToken: Swift.Int
        public var character: Swift.Int
        public var image: Swift.Int
        public var inputToken: Swift.Int
        public var outputToken: Swift.Int
        public var reasoningToken: Swift.Int
        public var request: Swift.Int
        public var videoSecond: Swift.Double
        public init(audioSecond v_audioSecond: Swift.Double, cacheWriteToken v_cacheWriteToken: Swift.Int, cachedInputToken v_cachedInputToken: Swift.Int, character v_character: Swift.Int, image v_image: Swift.Int, inputToken v_inputToken: Swift.Int, outputToken v_outputToken: Swift.Int, reasoningToken v_reasoningToken: Swift.Int, request v_request: Swift.Int, videoSecond v_videoSecond: Swift.Double) {
            self.audioSecond = v_audioSecond
            self.cacheWriteToken = v_cacheWriteToken
            self.cachedInputToken = v_cachedInputToken
            self.character = v_character
            self.image = v_image
            self.inputToken = v_inputToken
            self.outputToken = v_outputToken
            self.reasoningToken = v_reasoningToken
            self.request = v_request
            self.videoSecond = v_videoSecond
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case audioSecond = "audio_second"
            case cacheWriteToken = "cache_write_token"
            case cachedInputToken = "cached_input_token"
            case character = "character"
            case image = "image"
            case inputToken = "input_token"
            case outputToken = "output_token"
            case reasoningToken = "reasoning_token"
            case request = "request"
            case videoSecond = "video_second"
        }
    }

    public struct User: Odin.RawModel {
        public var credits: Swift.Int
        public var lastAt: Swift.String
        public var scores: [SagaRaw.Average]
        public var traces: Swift.Int
        public var user: Swift.String
        public init(credits v_credits: Swift.Int, lastAt v_lastAt: Swift.String, scores v_scores: [SagaRaw.Average], traces v_traces: Swift.Int, user v_user: Swift.String) {
            self.credits = v_credits
            self.lastAt = v_lastAt
            self.scores = v_scores
            self.traces = v_traces
            self.user = v_user
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case credits = "credits"
            case lastAt = "last_at"
            case scores = "scores"
            case traces = "traces"
            case user = "user"
        }
    }

    public struct UserList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var users: [SagaRaw.User]
        public init(nextCursor v_nextCursor: Swift.String?, users v_users: [SagaRaw.User]) {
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

    public struct Value: Odin.RawModel {
        public var name: Swift.String
        public var value: Value
        public init(name v_name: Swift.String, value v_value: Value) {
            self.name = v_name
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
            case value = "value"
        }
        public enum Value: Odin.RawModel {
            case number(Swift.Double)
            case string(Swift.String)
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Swift.Double).init(from: decoder) { self = .number(v); return }
                if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .number(let v): try v.encode(to: encoder)
                case .string(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
        }
    }

    public struct Verdict: Odin.RawModel {
        public var name: Swift.String
        public var reason: Swift.String
        public var value: SagaRaw.ScoreValue
        public init(name v_name: Swift.String, reason v_reason: Swift.String, value v_value: SagaRaw.ScoreValue) {
            self.name = v_name
            self.reason = v_reason
            self.value = v_value
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case name = "name"
            case reason = "reason"
            case value = "value"
        }
    }

    public struct View: Odin.RawModel {
        public var filter: SagaRaw.Filter
        public var id: Swift.String
        public var name: Swift.String
        public var owner: Swift.String
        public var page: Swift.String
        public var qLeftOut: Swift.Bool?
        public var shared: Swift.Bool
        public init(filter v_filter: SagaRaw.Filter, id v_id: Swift.String, name v_name: Swift.String, owner v_owner: Swift.String, page v_page: Swift.String, qLeftOut v_qLeftOut: Swift.Bool? = nil, shared v_shared: Swift.Bool) {
            self.filter = v_filter
            self.id = v_id
            self.name = v_name
            self.owner = v_owner
            self.page = v_page
            self.qLeftOut = v_qLeftOut
            self.shared = v_shared
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case filter = "filter"
            case id = "id"
            case name = "name"
            case owner = "owner"
            case page = "page"
            case qLeftOut = "q_left_out"
            case shared = "shared"
        }
    }

    public struct ViewList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var views: [SagaRaw.View]
        public init(nextCursor v_nextCursor: Swift.String?, views v_views: [SagaRaw.View]) {
            self.nextCursor = v_nextCursor
            self.views = v_views
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case views = "views"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(views, forKey: .views)
        }
    }

    /// A change of an alert rule (saga.config.write)
    /// A change of anything but the title and the severity ends an open alert, and the rule is judged as a new one. A field that is left out or null stays as it is; the filter {} lets every call through.
    public static func changeAlertRule(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.AlertRuleChange) async throws -> SagaRaw.AlertRule {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/alert-rules/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.AlertRule).self)
    }

    /// A change of a dataset (saga.evals.write)
    /// A field that is left out or null stays as it is. The held-out part is named once: after that 409 held_out_fixed. While any experiment, also one removed since 0.7, took items that can be in the part, 409 held_out_seen; make a new dataset then.
    public static func changeDataset(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.DatasetChange) async throws -> SagaRaw.Dataset {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Dataset).self)
    }

    /// A change of a judge (saga.evals.write)
    /// A field that is left out or null stays as it is.
    public static func changeJudge(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.JudgeChange) async throws -> SagaRaw.Judge {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/judges/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Judge).self)
    }

    /// A change of a mask or of its place (saga.config.write)
    public static func changeMask(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.MaskChange) async throws -> SagaRaw.Mask {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/masks/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Mask).self)
    }

    /// A change of a review queue (saga.evals.write)
    /// A field that is left out or null stays as it is.
    public static func changeReviewQueue(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.ReviewQueueChange) async throws -> SagaRaw.ReviewQueue {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ReviewQueue).self)
    }

    /// A change of a score config (saga.evals.write)
    /// A field that is left out or null stays as it is.
    public static func changeScoreConfig(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.ScoreConfigChange) async throws -> SagaRaw.ScoreConfig {
        var request = Odin.RawRequest(method: "PATCH", path: "/saga/v1/score-configs/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ScoreConfig).self)
    }

    /// Lets an experiment go on; good rows stay (saga.evals.write)
    /// Failed calls are made again. An item to which the model gave no answer is finished and is not asked again.
    public static func continueExperiment(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.Experiment {
        let request = Odin.RawRequest(method: "POST", path: "/saga/v1/experiments/\(try Odin.PathValue.encode(p_id))/continue")
        return try await http.send(request).json((SagaRaw.Experiment).self)
    }

    /// A new alert rule (saga.config.write)
    /// There are at most 100. One more is refused with invalid_request and the field alert_rules.
    public static func createAlertRule(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewAlertRule) async throws -> SagaRaw.AlertRule {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/alert-rules")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.AlertRule).self)
    }

    /// A new dataset (saga.evals.write)
    public static func createDataset(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewDataset) async throws -> SagaRaw.Dataset {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/datasets")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Dataset).self)
    }

    /// Adds 1 to 1,000 items (saga.evals.write)
    /// At most 8 MiB.
    public static func createDatasetItem(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.NewDatasetItems) async throws -> SagaRaw.ItemsAdded {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/items")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ItemsAdded).self)
    }

    /// Adds the calls that a filter selects (saga.evals.write, saga.traces.read and saga.content.read)
    /// The last 24 hours when the filter names no range. A call that is an item already is not added again, and a call of an experiment or a judge is never added.
    public static func createDatasetItemsFromTrace(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.FromTraces) async throws -> SagaRaw.SpansAdded {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/items/from-traces")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.SpansAdded).self)
    }

    /// A new experiment on the present version of a dataset (saga.evals.write)
    /// Calls the target once for each item. No answer comes from a cache. With target.system each call has this text as its only system message, and an item whose chat is longer than one question is left out and counted in skipped. The answer has the digest of the text and not the text. In a dataset with a held-out part an experiment takes exactly that part or nothing of it, else 409 held_out_mixed; without parts it takes the rest and says in left_out how many items it left. 503 groups_not_ready while items from before the groups have none.
    public static func createExperiment(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewExperiment) async throws -> SagaRaw.Experiment {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/experiments")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Experiment).self)
    }

    /// A new judge (saga.evals.write)
    public static func createJudge(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewJudge) async throws -> SagaRaw.Judge {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/judges")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Judge).self)
    }

    /// A new mask (saga.config.write)
    public static func createMask(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewMask) async throws -> SagaRaw.Mask {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/masks")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Mask).self)
    }

    /// An address that serves one file for 5 minutes without a credential (saga.content.read)
    public static func createMediaTicket(over http: any Odin.RawHTTP, sha256 p_sha256: Swift.String) async throws -> CreateMediaTicketAnswer {
        let request = Odin.RawRequest(method: "POST", path: "/saga/v1/media/\(try Odin.PathValue.encode(p_sha256))/ticket")
        return try await http.send(request).json((CreateMediaTicketAnswer).self)
    }

    /// Takes the spans of an OpenTelemetry library, OTLP over HTTP as protobuf or JSON (key scope saga.ingest, or a signed-in user for their own traces)
    /// The body is an ExportTraceServiceRequest of at most 4 MB, also after unpacking, with at most 512 spans, 512 resources, 512 scopes and 65536 attributes, list elements and events. It may be packed with gzip. A field that is not known is skipped. Whose the spans are comes from the caller, never from an attribute. The rules of /saga/v1/spans hold, and both routes share its bounds: 120 requests, 12000 spans and 32 MiB of records a minute (429 rate_limited), and 503 queue_unavailable while the writer is behind. A span with a wrong id, time or length is refused and counted in partialSuccess, whose errorMessage says how many broke which rule of which field; the others are taken. An optional fact that does not fit is left out, and its span is taken. Tokens stay on the span as reported and are in no total. The answer 202 does not mean stored: a span in the trace of another user is dropped, and the answer does not say so. Only the attributes that are listed as facts are kept in meta. Messages, arguments, queries and errors go to input and output, and at the level facts nothing of them is kept. An error is answered in Odin's JSON form, also to a protobuf request.
    public static func createOtlpTrace(over http: any Odin.RawHTTP, body p_body: CreateOtlpTraceBody) async throws -> CreateOtlpTraceAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/otlp/v1/traces")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateOtlpTraceAnswer).self)
    }

    /// A new prompt, which has no version yet (saga.evals.write)
    public static func createPrompt(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewPrompt) async throws -> SagaRaw.Prompt {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/admin/prompts")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Prompt).self)
    }

    /// A new version; the label latest moves to it (saga.evals.write)
    public static func createPromptVersion(over http: any Odin.RawHTTP, name p_name: Swift.String, body p_body: SagaRaw.NewPromptVersion) async throws -> SagaRaw.PromptVersion {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/admin/prompts/\(try Odin.PathValue.encode(p_name))/versions")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.PromptVersion).self)
    }

    /// A new review queue (saga.evals.write)
    public static func createReviewQueue(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewReviewQueue) async throws -> SagaRaw.ReviewQueue {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/review-queues")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ReviewQueue).self)
    }

    /// Puts a trace, or one span of it, into a queue
    /// Needs saga.scores.write and saga.content.read, and a person: no key reviews. The answer is the item that is there already when there is one.
    public static func createReviewQueueItem(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.NewReviewItem) async throws -> SagaRaw.ReviewItem {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))/items")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ReviewItem).self)
    }

    /// Takes 1 to 50 scores (key scope saga.ingest, or a signed-in user for their own traces)
    /// A key without a user, and a member who holds saga.scores.write, score any trace: all are written or none, and the answer is 201. Every other user gets 202, which does not mean stored. A user's score on a trace that is not theirs is dropped, and the answer does not say so. So is one that is sent before its trace is stored, which takes a second or two after the call and longer while the writer is behind: it is lost and must be sent again. The same caller scoring the same trace, span and config or name again replaces the earlier score, so sending again does no harm. A score belongs to the application that sent it: another one of the same user has scores of its own. The name of a free score holds no email address. A comment ends with the content of its trace, or earlier. 429 rate_limited over 120 requests a minute.
    public static func createScore(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewScores) async throws -> SagaRaw.ScoreIds {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/scores")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ScoreIds).self)
    }

    /// A new score config (saga.evals.write)
    public static func createScoreConfig(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewScoreConfig) async throws -> SagaRaw.ScoreConfig {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/score-configs")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ScoreConfig).self)
    }

    /// Takes 1 to 100 spans of a program, at most 4 MB (key scope saga.ingest, or a signed-in user for their own traces)
    /// The batch is checked whole before any of it is taken. Whose the spans are comes from the caller. A trace belongs to the user of its first span. A user's span in the trace of another, or with the id of a span that another wrote, is dropped, and the answer does not say so. A request names at most 100 files. 429 rate_limited over 120 requests or 32 MiB of records a minute, or when all keys together sent 240 MiB or all callers 320 MiB; 503 queue_unavailable while the writer is behind. At the level facts, input, output and media are dropped. A span sent again, with the same at, replaces the one before.
    public static func createSpan(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewSpans) async throws -> CreateSpanAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/spans")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateSpanAnswer).self)
    }

    /// A new view of the caller, of at most 100 (saga.traces.read)
    public static func createView(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: SagaRaw.NewView) async throws -> SagaRaw.View {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/views", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.View).self)
    }

    /// Removes an alert rule and ends its alert (saga.config.write)
    public static func deleteAlertRule(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/alert-rules/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes a dataset (saga.evals.write)
    /// 409 in_use while an experiment names it. Its items go.
    public static func deleteDataset(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes an item from the versions to come (saga.evals.write)
    public static func deleteDatasetItem(over http: any Odin.RawHTTP, id p_id: Swift.String, item p_item: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/items/\(try Odin.PathValue.encode(p_item))")
        _ = try await http.send(request)
    }

    /// Ends and removes an experiment (saga.evals.write)
    public static func deleteExperiment(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/experiments/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes a judge (saga.evals.write)
    /// Its scores stay.
    public static func deleteJudge(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/judges/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes a mask (saga.config.write)
    public static func deleteMask(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/masks/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes a label (saga.evals.write)
    public static func deletePromptLabel(over http: any Odin.RawHTTP, name p_name: Swift.String, label p_label: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/admin/prompts/\(try Odin.PathValue.encode(p_name))/labels/\(try Odin.PathValue.encode(p_label))")
        _ = try await http.send(request)
    }

    /// Removes a review queue (saga.evals.write)
    /// Its items go, and the scores stay.
    public static func deleteReviewQueue(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Takes a score away (saga.scores.write)
    /// 404 for no such score on that trace, or one that is removed already.
    public static func deleteScore(over http: any Odin.RawHTTP, id p_id: Swift.String, trace p_trace: Swift.String) async throws {
        var query: [Foundation.URLQueryItem] = []
        query.append(Foundation.URLQueryItem(name: "trace", value: p_trace))
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/scores/\(try Odin.PathValue.encode(p_id))", query: query)
        _ = try await http.send(request)
    }

    /// Removes a score config (saga.evals.write)
    /// 409 in_use while a review queue or a judge names it. Its scores stay.
    public static func deleteScoreConfig(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/score-configs/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Ends every link to this trace at once, whoever made it (saga.share)
    public static func deleteTraceShare(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/traces/\(try Odin.PathValue.encode(p_id))/share")
        _ = try await http.send(request)
    }

    /// Removes the caller's own view (saga.traces.read)
    public static func deleteView(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/saga/v1/views/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Writes the scores of a reviewer and closes the item
    /// Needs saga.scores.write and saga.content.read, and a person: no key reviews. 409 version_conflict when the item is closed or no longer the callers.
    public static func doneReviewQueueItem(over http: any Odin.RawHTTP, id p_id: Swift.String, item p_item: Swift.String, body p_body: SagaRaw.Review) async throws -> SagaRaw.ScoreIds {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))/items/\(try Odin.PathValue.encode(p_item))/done")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.ScoreIds).self)
    }

    /// One alert rule (saga.config.read)
    public static func getAlertRule(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.AlertRule {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/alert-rules/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.AlertRule).self)
    }

    /// One dataset (saga.config.read)
    public static func getDataset(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.Dataset {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.Dataset).self)
    }

    /// The items of a version as lines of JSON (saga.export and saga.content.read). Each file is recorded
    public static func getDatasetExport(over http: any Odin.RawHTTP, id p_id: Swift.String, format p_format: GetDatasetExportFormat? = nil, version p_version: Swift.Int? = nil) async throws -> Foundation.Data {
        var query: [Foundation.URLQueryItem] = []
        if let p_format { query.append(Foundation.URLQueryItem(name: "format", value: p_format.rawValue)) }
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/export", query: query)
        return try await http.send(request).body
    }

    /// The items of a version as lines of JSON (saga.export and saga.content.read). Each file is recorded
    public static func getDatasetExport_stream(over http: any Odin.RawHTTP, id p_id: Swift.String, format p_format: GetDatasetExportFormat? = nil, version p_version: Swift.Int? = nil) async throws -> Odin.ByteStream {
        var query: [Foundation.URLQueryItem] = []
        if let p_format { query.append(Foundation.URLQueryItem(name: "format", value: p_format.rawValue)) }
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/export", query: query)
        return try await http.stream(request)
    }

    /// One experiment (saga.config.read); its rows need saga.traces.read, and their output saga.content.read
    /// The text of target.system is in the answer only for a caller who holds saga.content.read. Everybody else gets target.system_sha256.
    public static func getExperiment(over http: any Odin.RawHTTP, id p_id: Swift.String, rows p_rows: GetExperimentRows? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.Experiment {
        var query: [Foundation.URLQueryItem] = []
        if let p_rows { query.append(Foundation.URLQueryItem(name: "rows", value: p_rows.rawValue)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/experiments/\(try Odin.PathValue.encode(p_id))", query: query)
        return try await http.send(request).json((SagaRaw.Experiment).self)
    }

    /// Experiments side by side (saga.config.read and saga.traces.read)
    /// Either ids, 2 to 5 with a comma between them, or before and after, 1 to 5 each: the tries of the first version and those of the second. At most 500 items that differ. With before, after, score and better the answer also has a result: whether the difference can be chance, by an exact test on the cases, in a word and in sentences. A case is a group of items. All experiments must be finished and differ in their target alone, else 400 not_comparable with the field. Only scores that a judge of the experiments gave count. A case where one side gave no answer counts as the worst score for that side.
    /// - score:
    /// the id of the score config that counts
    /// - better:
    /// which side of the score is good; required with score
    /// - by:
    /// the judge whose scores count; required when more than one gives the config
    public static func getExperimentsCompare(over http: any Odin.RawHTTP, ids p_ids: Swift.String? = nil, before p_before: Swift.String? = nil, after p_after: Swift.String? = nil, score p_score: Swift.String? = nil, better p_better: GetExperimentsCompareBetter? = nil, by p_by: Swift.String? = nil) async throws -> SagaRaw.ExperimentsCompared {
        var query: [Foundation.URLQueryItem] = []
        if let p_ids { query.append(Foundation.URLQueryItem(name: "ids", value: p_ids)) }
        if let p_before { query.append(Foundation.URLQueryItem(name: "before", value: p_before)) }
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: p_after)) }
        if let p_score { query.append(Foundation.URLQueryItem(name: "score", value: p_score)) }
        if let p_better { query.append(Foundation.URLQueryItem(name: "better", value: p_better.rawValue)) }
        if let p_by { query.append(Foundation.URLQueryItem(name: "by", value: p_by)) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/experiments/compare", query: query)
        return try await http.send(request).json((SagaRaw.ExperimentsCompared).self)
    }

    /// One judge (saga.config.read)
    public static func getJudge(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.Judge {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/judges/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.Judge).self)
    }

    /// The facts of spans as they are written, as server-sent events (saga.traces.read).
    /// Event span holds the facts of one span, never content. At most 50 a second; event skipped holds {"count"}, the number left out. A comment line every 15 seconds. The stream ends when the credential may no longer read. q and score are refused. Also tag.<name>=<value>. 429 rate_limited over 5 streams of a caller or 200 of one copy.
    public static func getLive(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, user p_user: Swift.String? = nil, session p_session: Swift.String? = nil, name p_name: [Swift.String]? = nil, model p_model: [Swift.String]? = nil, provider p_provider: [Swift.String]? = nil, status p_status: GetLiveStatus? = nil, code p_code: [Swift.String]? = nil, kind p_kind: Swift.String? = nil, minCredits p_minCredits: Swift.Int? = nil, maxCredits p_maxCredits: Swift.Int? = nil, minMs p_minMs: Swift.Int? = nil, maxMs p_maxMs: Swift.Int? = nil) async throws -> Odin.EventStream {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_session { query.append(Foundation.URLQueryItem(name: "session", value: p_session)) }
        for v in p_name ?? [] { query.append(Foundation.URLQueryItem(name: "name", value: v)) }
        for v in p_model ?? [] { query.append(Foundation.URLQueryItem(name: "model", value: v)) }
        for v in p_provider ?? [] { query.append(Foundation.URLQueryItem(name: "provider", value: v)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status.rawValue)) }
        for v in p_code ?? [] { query.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_minCredits { query.append(Foundation.URLQueryItem(name: "min_credits", value: Swift.String(p_minCredits))) }
        if let p_maxCredits { query.append(Foundation.URLQueryItem(name: "max_credits", value: Swift.String(p_maxCredits))) }
        if let p_minMs { query.append(Foundation.URLQueryItem(name: "min_ms", value: Swift.String(p_minMs))) }
        if let p_maxMs { query.append(Foundation.URLQueryItem(name: "max_ms", value: Swift.String(p_maxMs))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/live", query: query)
        return try await http.events(request)
    }

    /// One mask (saga.config.read)
    public static func getMask(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.Mask {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/masks/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.Mask).self)
    }

    /// The bytes of a media file (saga.content.read, or a ticket of this file)
    /// Honours one Range: a span, an open span or the last bytes. A header that names several ranges, or cannot be read, gets the whole file. 404 for an unknown hash, a file whose time has passed and a type that is not kept. A request with a credential is judged by it alone.
    /// - t:
    /// a ticket, in place of a credential
    public static func getMedia(over http: any Odin.RawHTTP, sha256 p_sha256: Swift.String, t p_t: Swift.String? = nil, range p_range: Swift.String? = nil) async throws -> Foundation.Data {
        var query: [Foundation.URLQueryItem] = []
        if let p_t { query.append(Foundation.URLQueryItem(name: "t", value: p_t)) }
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/media/\(try Odin.PathValue.encode(p_sha256))", query: query, headers: headers)
        return try await http.send(request).body
    }

    /// The bytes of a media file (saga.content.read, or a ticket of this file)
    /// Honours one Range: a span, an open span or the last bytes. A header that names several ranges, or cannot be read, gets the whole file. 404 for an unknown hash, a file whose time has passed and a type that is not kept. A request with a credential is judged by it alone.
    /// - t:
    /// a ticket, in place of a credential
    public static func getMedia_stream(over http: any Odin.RawHTTP, sha256 p_sha256: Swift.String, t p_t: Swift.String? = nil, range p_range: Swift.String? = nil) async throws -> Odin.ByteStream {
        var query: [Foundation.URLQueryItem] = []
        if let p_t { query.append(Foundation.URLQueryItem(name: "t", value: p_t)) }
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/media/\(try Odin.PathValue.encode(p_sha256))", query: query, headers: headers)
        return try await http.stream(request)
    }

    /// The calls of a time range by minute, hour or day, in total and by name, model and user (saga.traces.read).
    /// The last 24 hours when no range is named. Steps are of UTC, at most 200 of them: without step the finest that fits.
    public static func getOverview(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, step p_step: GetOverviewStep? = nil) async throws -> SagaRaw.Overview {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_step { query.append(Foundation.URLQueryItem(name: "step", value: p_step.rawValue)) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/overview", query: query)
        return try await http.send(request).json((SagaRaw.Overview).self)
    }

    /// One version of a prompt, for a program (key scope saga.prompts.read, or any signed-in user)
    /// The label production when neither is named. It may be kept for 60 seconds.
    public static func getPrompt(over http: any Odin.RawHTTP, name p_name: Swift.String, label p_label: Swift.String? = nil, version p_version: Swift.Int? = nil) async throws -> SagaRaw.ServedPrompt {
        var query: [Foundation.URLQueryItem] = []
        if let p_label { query.append(Foundation.URLQueryItem(name: "label", value: p_label)) }
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/prompts/\(try Odin.PathValue.encode(p_name))", query: query)
        return try await http.send(request).json((SagaRaw.ServedPrompt).self)
    }

    /// Two versions and the scores on the calls made with each (saga.config.read and saga.traces.read)
    public static func getPromptCompare(over http: any Odin.RawHTTP, name p_name: Swift.String, a p_a: Swift.Int, b p_b: Swift.Int) async throws -> SagaRaw.PromptCompared {
        var query: [Foundation.URLQueryItem] = []
        query.append(Foundation.URLQueryItem(name: "a", value: Swift.String(p_a)))
        query.append(Foundation.URLQueryItem(name: "b", value: Swift.String(p_b)))
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/admin/prompts/\(try Odin.PathValue.encode(p_name))/compare", query: query)
        return try await http.send(request).json((SagaRaw.PromptCompared).self)
    }

    /// A prompt and its versions, the newest first (saga.config.read)
    public static func getPromptVersions(over http: any Odin.RawHTTP, name p_name: Swift.String) async throws -> SagaRaw.PromptPage {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/admin/prompts/\(try Odin.PathValue.encode(p_name))")
        return try await http.send(request).json((SagaRaw.PromptPage).self)
    }

    /// One review queue (saga.config.read)
    public static func getReviewQueue(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.ReviewQueue {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.ReviewQueue).self)
    }

    /// One score config (saga.config.read)
    public static func getScoreConfig(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.ScoreConfig {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/score-configs/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.ScoreConfig).self)
    }

    /// One session and its traces in order of time (saga.traces.read)
    public static func getSession(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.SessionPage {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/sessions/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.SessionPage).self)
    }

    /// The trace of a link, for anybody who has the link
    /// No credential is needed, and no parameter is read. An unknown link, one that ended and one whose trace is gone are the same 404 trace_not_found. 60 requests a minute for one address, together with the files of the link.
    public static func getShared(over http: any Odin.RawHTTP, token p_token: Swift.String) async throws -> SagaRaw.SharedTrace {
        let request = Odin.RawRequest(method: "GET", path: "/saga/shared/\(try Odin.PathValue.encode(p_token))")
        return try await http.send(request).json((SagaRaw.SharedTrace).self)
    }

    /// The bytes of a file that the trace of a link names
    /// Honours one Range. Every file that the link does not show is the same 404 trace_not_found.
    public static func getSharedMedia(over http: any Odin.RawHTTP, token p_token: Swift.String, sha256 p_sha256: Swift.String, range p_range: Swift.String? = nil) async throws -> Foundation.Data {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/saga/shared/\(try Odin.PathValue.encode(p_token))/media/\(try Odin.PathValue.encode(p_sha256))", headers: headers)
        return try await http.send(request).body
    }

    /// The bytes of a file that the trace of a link names
    /// Honours one Range. Every file that the link does not show is the same 404 trace_not_found.
    public static func getSharedMedia_stream(over http: any Odin.RawHTTP, token p_token: Swift.String, sha256 p_sha256: Swift.String, range p_range: Swift.String? = nil) async throws -> Odin.ByteStream {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/saga/shared/\(try Odin.PathValue.encode(p_token))/media/\(try Odin.PathValue.encode(p_sha256))", headers: headers)
        return try await http.stream(request)
    }

    /// One trace with its spans; content and score comments need saga.content.read (saga.traces.read)
    /// Input and output together hold at most 32 MiB; a span that did not fit has content_left_out. With span, the trace has that one span.
    public static func getTrace(over http: any Odin.RawHTTP, id p_id: Swift.String, span p_span: Swift.String? = nil) async throws -> SagaRaw.Tree {
        var query: [Foundation.URLQueryItem] = []
        if let p_span { query.append(Foundation.URLQueryItem(name: "span", value: p_span)) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/traces/\(try Odin.PathValue.encode(p_id))", query: query)
        return try await http.send(request).json((SagaRaw.Tree).self)
    }

    /// One user (saga.traces.read)
    public static func getUser(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.User {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/users/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.User).self)
    }

    /// One view the caller may see (saga.traces.read)
    public static func getView(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.View {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/views/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((SagaRaw.View).self)
    }

    /// The alert rules, the oldest first, and what the last judgement of each found (saga.config.read)
    public static func listAlertRules(over http: any Odin.RawHTTP) async throws -> SagaRaw.AlertRuleList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/alert-rules")
        return try await http.send(request).json((SagaRaw.AlertRuleList).self)
    }

    /// The items of a version (saga.content.read)
    /// A page can hold fewer items than its limit when they are large.
    /// - of:
    /// into how many parts the groups are cut
    /// - take:
    /// the numbers of the parts to list with commas between them
    public static func listDatasetItems(over http: any Odin.RawHTTP, id p_id: Swift.String, version p_version: Swift.Int? = nil, of p_of: Swift.Int? = nil, take p_take: Swift.String? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.DatasetItemList {
        var query: [Foundation.URLQueryItem] = []
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        if let p_of { query.append(Foundation.URLQueryItem(name: "of", value: Swift.String(p_of))) }
        if let p_take { query.append(Foundation.URLQueryItem(name: "take", value: p_take)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/datasets/\(try Odin.PathValue.encode(p_id))/items", query: query)
        return try await http.send(request).json((SagaRaw.DatasetItemList).self)
    }

    /// The datasets by name (saga.config.read)
    public static func listDatasets(over http: any Odin.RawHTTP) async throws -> SagaRaw.DatasetList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/datasets")
        return try await http.send(request).json((SagaRaw.DatasetList).self)
    }

    /// The experiments, the newest first (saga.config.read)
    /// - name:
    /// only the experiments of exactly this name
    public static func listExperiments(over http: any Odin.RawHTTP, name p_name: Swift.String? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.ExperimentList {
        var query: [Foundation.URLQueryItem] = []
        if let p_name { query.append(Foundation.URLQueryItem(name: "name", value: p_name)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/experiments", query: query)
        return try await http.send(request).json((SagaRaw.ExperimentList).self)
    }

    /// The judges by name (saga.config.read)
    public static func listJudges(over http: any Odin.RawHTTP) async throws -> SagaRaw.JudgeList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/judges")
        return try await http.send(request).json((SagaRaw.JudgeList).self)
    }

    /// The masks in order of position (saga.config.read)
    public static func listMasks(over http: any Odin.RawHTTP) async throws -> SagaRaw.MaskList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/masks")
        return try await http.send(request).json((SagaRaw.MaskList).self)
    }

    /// The prompts by name, with the version of each label (saga.config.read)
    public static func listPrompts(over http: any Odin.RawHTTP) async throws -> SagaRaw.PromptList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/admin/prompts")
        return try await http.send(request).json((SagaRaw.PromptList).self)
    }

    /// The review queues by name (saga.config.read)
    public static func listReviewQueues(over http: any Odin.RawHTTP) async throws -> SagaRaw.ReviewQueueList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/review-queues")
        return try await http.send(request).json((SagaRaw.ReviewQueueList).self)
    }

    /// The score configs by name (saga.config.read)
    public static func listScoreConfigs(over http: any Odin.RawHTTP) async throws -> SagaRaw.ScoreConfigList {
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/score-configs")
        return try await http.send(request).json((SagaRaw.ScoreConfigList).self)
    }

    /// Sessions, the last used first (saga.traces.read).
    /// The last 24 hours when no range is named. Also tag.<name>=<value> and score.<name>.above= or .below=.
    public static func listSessions(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, user p_user: Swift.String? = nil, session p_session: Swift.String? = nil, name p_name: [Swift.String]? = nil, model p_model: [Swift.String]? = nil, provider p_provider: [Swift.String]? = nil, status p_status: ListSessionsStatus? = nil, code p_code: [Swift.String]? = nil, kind p_kind: Swift.String? = nil, minCredits p_minCredits: Swift.Int? = nil, maxCredits p_maxCredits: Swift.Int? = nil, minMs p_minMs: Swift.Int? = nil, maxMs p_maxMs: Swift.Int? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.SessionList {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_session { query.append(Foundation.URLQueryItem(name: "session", value: p_session)) }
        for v in p_name ?? [] { query.append(Foundation.URLQueryItem(name: "name", value: v)) }
        for v in p_model ?? [] { query.append(Foundation.URLQueryItem(name: "model", value: v)) }
        for v in p_provider ?? [] { query.append(Foundation.URLQueryItem(name: "provider", value: v)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status.rawValue)) }
        for v in p_code ?? [] { query.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_minCredits { query.append(Foundation.URLQueryItem(name: "min_credits", value: Swift.String(p_minCredits))) }
        if let p_maxCredits { query.append(Foundation.URLQueryItem(name: "max_credits", value: Swift.String(p_maxCredits))) }
        if let p_minMs { query.append(Foundation.URLQueryItem(name: "min_ms", value: Swift.String(p_minMs))) }
        if let p_maxMs { query.append(Foundation.URLQueryItem(name: "max_ms", value: Swift.String(p_maxMs))) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/sessions", query: query)
        return try await http.send(request).json((SagaRaw.SessionList).self)
    }

    /// Who shared which trace, the newest first, without the addresses (saga.share)
    /// Links that ended are listed until 30 days after their time.
    public static func listShares(over http: any Odin.RawHTTP, trace p_trace: Swift.String? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.ShareList {
        var query: [Foundation.URLQueryItem] = []
        if let p_trace { query.append(Foundation.URLQueryItem(name: "trace", value: p_trace)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/shares", query: query)
        return try await http.send(request).json((SagaRaw.ShareList).self)
    }

    /// The traces of a filter counted for the ready views (saga.traces.read)
    /// In one statement: all, failed (status=failed), refused (status=refused) and slow (ms of 10000 or more). The status of the filter is not looked at.
    public static func listTraceCounts(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, user p_user: Swift.String? = nil, session p_session: Swift.String? = nil, name p_name: [Swift.String]? = nil, model p_model: [Swift.String]? = nil, provider p_provider: [Swift.String]? = nil, status p_status: ListTraceCountsStatus? = nil, code p_code: [Swift.String]? = nil, kind p_kind: Swift.String? = nil, minCredits p_minCredits: Swift.Int? = nil, maxCredits p_maxCredits: Swift.Int? = nil, minMs p_minMs: Swift.Int? = nil, maxMs p_maxMs: Swift.Int? = nil) async throws -> SagaRaw.TraceCounts {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_session { query.append(Foundation.URLQueryItem(name: "session", value: p_session)) }
        for v in p_name ?? [] { query.append(Foundation.URLQueryItem(name: "name", value: v)) }
        for v in p_model ?? [] { query.append(Foundation.URLQueryItem(name: "model", value: v)) }
        for v in p_provider ?? [] { query.append(Foundation.URLQueryItem(name: "provider", value: v)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status.rawValue)) }
        for v in p_code ?? [] { query.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_minCredits { query.append(Foundation.URLQueryItem(name: "min_credits", value: Swift.String(p_minCredits))) }
        if let p_maxCredits { query.append(Foundation.URLQueryItem(name: "max_credits", value: Swift.String(p_maxCredits))) }
        if let p_minMs { query.append(Foundation.URLQueryItem(name: "min_ms", value: Swift.String(p_minMs))) }
        if let p_maxMs { query.append(Foundation.URLQueryItem(name: "max_ms", value: Swift.String(p_maxMs))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/trace-counts", query: query)
        return try await http.send(request).json((SagaRaw.TraceCounts).self)
    }

    /// Traces, newest first (saga.traces.read).
    /// The last 24 hours when no range is named. Also tag.<name>=<value> and score.<name>.above= or .below=.
    public static func listTraces(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, user p_user: Swift.String? = nil, session p_session: Swift.String? = nil, name p_name: [Swift.String]? = nil, model p_model: [Swift.String]? = nil, provider p_provider: [Swift.String]? = nil, status p_status: ListTracesStatus? = nil, code p_code: [Swift.String]? = nil, kind p_kind: Swift.String? = nil, minCredits p_minCredits: Swift.Int? = nil, maxCredits p_maxCredits: Swift.Int? = nil, minMs p_minMs: Swift.Int? = nil, maxMs p_maxMs: Swift.Int? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.TraceList {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_session { query.append(Foundation.URLQueryItem(name: "session", value: p_session)) }
        for v in p_name ?? [] { query.append(Foundation.URLQueryItem(name: "name", value: v)) }
        for v in p_model ?? [] { query.append(Foundation.URLQueryItem(name: "model", value: v)) }
        for v in p_provider ?? [] { query.append(Foundation.URLQueryItem(name: "provider", value: v)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status.rawValue)) }
        for v in p_code ?? [] { query.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_minCredits { query.append(Foundation.URLQueryItem(name: "min_credits", value: Swift.String(p_minCredits))) }
        if let p_maxCredits { query.append(Foundation.URLQueryItem(name: "max_credits", value: Swift.String(p_maxCredits))) }
        if let p_minMs { query.append(Foundation.URLQueryItem(name: "min_ms", value: Swift.String(p_minMs))) }
        if let p_maxMs { query.append(Foundation.URLQueryItem(name: "max_ms", value: Swift.String(p_maxMs))) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/traces", query: query)
        return try await http.send(request).json((SagaRaw.TraceList).self)
    }

    /// Users, the last seen first (saga.traces.read).
    /// The last 24 hours when no range is named. Also tag.<name>=<value> and score.<name>.above= or .below=.
    public static func listUsers(over http: any Odin.RawHTTP, from p_from: Swift.String? = nil, to p_to: Swift.String? = nil, user p_user: Swift.String? = nil, session p_session: Swift.String? = nil, name p_name: [Swift.String]? = nil, model p_model: [Swift.String]? = nil, provider p_provider: [Swift.String]? = nil, status p_status: ListUsersStatus? = nil, code p_code: [Swift.String]? = nil, kind p_kind: Swift.String? = nil, minCredits p_minCredits: Swift.Int? = nil, maxCredits p_maxCredits: Swift.Int? = nil, minMs p_minMs: Swift.Int? = nil, maxMs p_maxMs: Swift.Int? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.UserList {
        var query: [Foundation.URLQueryItem] = []
        if let p_from { query.append(Foundation.URLQueryItem(name: "from", value: p_from)) }
        if let p_to { query.append(Foundation.URLQueryItem(name: "to", value: p_to)) }
        if let p_user { query.append(Foundation.URLQueryItem(name: "user", value: p_user)) }
        if let p_session { query.append(Foundation.URLQueryItem(name: "session", value: p_session)) }
        for v in p_name ?? [] { query.append(Foundation.URLQueryItem(name: "name", value: v)) }
        for v in p_model ?? [] { query.append(Foundation.URLQueryItem(name: "model", value: v)) }
        for v in p_provider ?? [] { query.append(Foundation.URLQueryItem(name: "provider", value: v)) }
        if let p_status { query.append(Foundation.URLQueryItem(name: "status", value: p_status.rawValue)) }
        for v in p_code ?? [] { query.append(Foundation.URLQueryItem(name: "code", value: v)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_minCredits { query.append(Foundation.URLQueryItem(name: "min_credits", value: Swift.String(p_minCredits))) }
        if let p_maxCredits { query.append(Foundation.URLQueryItem(name: "max_credits", value: Swift.String(p_maxCredits))) }
        if let p_minMs { query.append(Foundation.URLQueryItem(name: "min_ms", value: Swift.String(p_minMs))) }
        if let p_maxMs { query.append(Foundation.URLQueryItem(name: "max_ms", value: Swift.String(p_maxMs))) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/users", query: query)
        return try await http.send(request).json((SagaRaw.UserList).self)
    }

    /// The caller's own views and the shared ones (saga.traces.read)
    public static func listViews(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> SagaRaw.ViewList {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/saga/v1/views", query: query)
        return try await http.send(request).json((SagaRaw.ViewList).self)
    }

    /// An address to upload one file to, good for 10 minutes (key scope saga.ingest, or a signed-in user)
    /// 429 rate_limited over 60 requests or 256 MiB of uploads a minute. One larger file has a minute alone.
    public static func media(over http: any Odin.RawHTTP, body p_body: SagaRaw.NewMedia) async throws -> SagaRaw.Upload {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/media")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Upload).self)
    }

    /// Gives the caller an open item for 15 minutes, with the trace
    /// Needs saga.scores.write and saga.content.read, and a person: no key reviews. The same person gets the same item again until it is closed.
    public static func nextReviewQueue(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.ReviewNext? {
        let request = Odin.RawRequest(method: "POST", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))/next")
        return try await http.send(request).jsonOrNothing((SagaRaw.ReviewNext).self)
    }

    /// Points a label at a version (saga.evals.write)
    /// Not latest, which moves by itself, and no label of the form v and a number.
    public static func putPromptLabel(over http: any Odin.RawHTTP, name p_name: Swift.String, label p_label: Swift.String, body p_body: SagaRaw.LabelTo) async throws -> SagaRaw.Prompt {
        var request = Odin.RawRequest(method: "PUT", path: "/saga/v1/admin/prompts/\(try Odin.PathValue.encode(p_name))/labels/\(try Odin.PathValue.encode(p_label))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Prompt).self)
    }

    /// The traces that have a span holding every word (saga.content.read)
    /// Needs saga.traces.read too, since the answer lists traces. The words of q are content, so they come in the body and are written down nowhere. Every search is recorded with who searched and the names of the filters. The range is the last 24 hours when from is missing. 409 content_not_kept when no content is kept; A word is letters, marks and digits of any script; every sign ends it, and upper and lower case are the same. Not found, without a note in the answer: a part of a run without spaces (Chinese, Japanese, Thai), a word that a streamed answer splits over its pieces, and one that stands behind an escape in JSON. 429 rate_limited for more than 60 searches a minute, or 2 at once, of one caller, or when too many callers search at once; 503 queue_unavailable when the search cannot be recorded, and then nothing is read.
    public static func search(over http: any Odin.RawHTTP, body p_body: SearchBody) async throws -> SagaRaw.FoundList {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/search")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.FoundList).self)
    }

    /// A link that shows this trace to anybody who has it (saga.share, and saga.traces.read)
    /// The address is given once and cannot be read again. It ends after hours, and it shows the content only when its maker holds saga.content.read. It shows the trace as it is now: what arrives later is not in it. A caller has at most 100 links that work; one more is refused with invalid_request and the field shares.
    public static func shareTrace(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.NewShare) async throws -> SagaRaw.MadeShare {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/traces/\(try Odin.PathValue.encode(p_id))/share")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.MadeShare).self)
    }

    /// Closes an item without a score
    /// Needs saga.scores.write and saga.content.read, and a person: no key reviews.
    public static func skipReviewQueueItem(over http: any Odin.RawHTTP, id p_id: Swift.String, item p_item: Swift.String) async throws {
        let request = Odin.RawRequest(method: "POST", path: "/saga/v1/review-queues/\(try Odin.PathValue.encode(p_id))/items/\(try Odin.PathValue.encode(p_item))/skip")
        _ = try await http.send(request)
    }

    /// Stops an experiment (saga.evals.write)
    public static func stopExperiment(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> SagaRaw.Experiment {
        let request = Odin.RawRequest(method: "POST", path: "/saga/v1/experiments/\(try Odin.PathValue.encode(p_id))/stop")
        return try await http.send(request).json((SagaRaw.Experiment).self)
    }

    /// The score that a judge would give a span; it is not stored (saga.evals.write and saga.content.read)
    /// 429 rate_limited over 30 requests a minute. 502 upstream_error with the reason unreadable when the answer of the model was not one complete JSON object with a value; help then says what can be done.
    public static func tryJudge(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: SagaRaw.OneSpan) async throws -> SagaRaw.Verdict {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/judges/\(try Odin.PathValue.encode(p_id))/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Verdict).self)
    }

    /// What the masks make of a text, which is not stored (saga.config.write)
    public static func tryMasks(over http: any Odin.RawHTTP, body p_body: SagaRaw.Text) async throws -> SagaRaw.Text {
        var request = Odin.RawRequest(method: "POST", path: "/saga/v1/masks/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((SagaRaw.Text).self)
    }
}
