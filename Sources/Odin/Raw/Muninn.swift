// Made by Scripts/gen.swift from api/muninn.yaml. Do not edit.
import Foundation

public enum MuninnRaw {
    public struct AccessRecord: Odin.RawModel {
        public var at: Swift.String
        public var basis: Basis
        public var file: Swift.String?
        public var grant: Swift.String?
        public var member: MuninnRaw.Ref
        public var query: Query?
        public var route: Swift.String
        public init(at v_at: Swift.String, basis v_basis: Basis, file v_file: Swift.String?, grant v_grant: Swift.String?, member v_member: MuninnRaw.Ref, query v_query: Query?, route v_route: Swift.String) {
            self.at = v_at
            self.basis = v_basis
            self.file = v_file
            self.grant = v_grant
            self.member = v_member
            self.query = v_query
            self.route = v_route
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case basis = "basis"
            case file = "file"
            case grant = "grant"
            case member = "member"
            case query = "query"
            case route = "route"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(at, forKey: .at)
            try c.encode(basis, forKey: .basis)
            try c.encode(file, forKey: .file)
            try c.encode(grant, forKey: .grant)
            try c.encode(member, forKey: .member)
            try c.encode(query, forKey: .query)
            try c.encode(route, forKey: .route)
        }
        public struct Basis: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let logged = Self(rawValue: "logged")
            public static let consent = Self(rawValue: "consent")
        }
        public struct Query: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let sql = Self(rawValue: "sql")
            public static let search = Self(rawValue: "search")
            public static let collection = Self(rawValue: "collection")
        }
    }

    public struct AccessRecordList: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var records: [MuninnRaw.AccessRecord]
        public init(nextCursor v_nextCursor: Swift.String?, records v_records: [MuninnRaw.AccessRecord]) {
            self.nextCursor = v_nextCursor
            self.records = v_records
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case records = "records"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(records, forKey: .records)
        }
    }

    public struct AccessRequest: Odin.RawModel {
        public var askedAt: Swift.String
        /// in the list, while the state is asked: what a yes would hold for now
        public var hours: Swift.Int?
        public var id: Swift.String
        public var member: MuninnRaw.Ref
        public var reason: Swift.String
        public var state: State
        public var until: Swift.String?
        public init(askedAt v_askedAt: Swift.String, hours v_hours: Swift.Int? = nil, id v_id: Swift.String, member v_member: MuninnRaw.Ref, reason v_reason: Swift.String, state v_state: State, until v_until: Swift.String?) {
            self.askedAt = v_askedAt
            self.hours = v_hours
            self.id = v_id
            self.member = v_member
            self.reason = v_reason
            self.state = v_state
            self.until = v_until
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case askedAt = "asked_at"
            case hours = "hours"
            case id = "id"
            case member = "member"
            case reason = "reason"
            case state = "state"
            case until = "until"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(askedAt, forKey: .askedAt)
            try c.encodeIfPresent(hours, forKey: .hours)
            try c.encode(id, forKey: .id)
            try c.encode(member, forKey: .member)
            try c.encode(reason, forKey: .reason)
            try c.encode(state, forKey: .state)
            try c.encode(until, forKey: .until)
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let asked = Self(rawValue: "asked")
            public static let granted = Self(rawValue: "granted")
            public static let refused = Self(rawValue: "refused")
            public static let ended = Self(rawValue: "ended")
        }
    }

    public struct AccessRequestList: Odin.RawModel {
        public var requests: [MuninnRaw.AccessRequest]
        public init(requests v_requests: [MuninnRaw.AccessRequest]) {
            self.requests = v_requests
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case requests = "requests"
        }
    }

    public struct AdminView: Odin.RawModel {
        public var canEdit: Swift.Bool
        public var config: MuninnRaw.ViewConfig
        public var createdAt: Swift.String
        public var description: MuninnRaw.LanguageTexts
        public var enabled: Swift.Bool
        public var icon: Swift.String
        public var id: Swift.String
        public var kind: Kind
        public var minTemplateVersion: Swift.Int
        public var position: Swift.Int
        public var source: MuninnRaw.ViewSource
        public var title: MuninnRaw.LanguageTexts
        public var updatedAt: Swift.String
        public var version: Swift.Int
        /// all, or ids of groups; an empty list is nobody
        public var visibleTo: VisibleTo
        public init(canEdit v_canEdit: Swift.Bool, config v_config: MuninnRaw.ViewConfig, createdAt v_createdAt: Swift.String, description v_description: MuninnRaw.LanguageTexts, enabled v_enabled: Swift.Bool, icon v_icon: Swift.String, id v_id: Swift.String, kind v_kind: Kind, minTemplateVersion v_minTemplateVersion: Swift.Int, position v_position: Swift.Int, source v_source: MuninnRaw.ViewSource, title v_title: MuninnRaw.LanguageTexts, updatedAt v_updatedAt: Swift.String, version v_version: Swift.Int, visibleTo v_visibleTo: VisibleTo) {
            self.canEdit = v_canEdit
            self.config = v_config
            self.createdAt = v_createdAt
            self.description = v_description
            self.enabled = v_enabled
            self.icon = v_icon
            self.id = v_id
            self.kind = v_kind
            self.minTemplateVersion = v_minTemplateVersion
            self.position = v_position
            self.source = v_source
            self.title = v_title
            self.updatedAt = v_updatedAt
            self.version = v_version
            self.visibleTo = v_visibleTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case canEdit = "can_edit"
            case config = "config"
            case createdAt = "created_at"
            case description = "description"
            case enabled = "enabled"
            case icon = "icon"
            case id = "id"
            case kind = "kind"
            case minTemplateVersion = "min_template_version"
            case position = "position"
            case source = "source"
            case title = "title"
            case updatedAt = "updated_at"
            case version = "version"
            case visibleTo = "visible_to"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let notes = Self(rawValue: "notes")
            public static let table = Self(rawValue: "table")
            public static let form = Self(rawValue: "form")
            public static let memory = Self(rawValue: "memory")
            public static let files = Self(rawValue: "files")
        }
        /// all, or ids of groups; an empty list is nobody
        public enum VisibleTo: Odin.RawModel {
            case option1(VisibleTo1)
            case option2([Swift.String])
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (VisibleTo1).init(from: decoder) { self = .option1(v); return }
                if let v = try? ([Swift.String]).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct VisibleTo1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let all = Self(rawValue: "all")
            }
        }
    }

    public struct AdminViewList: Odin.RawModel {
        public var views: [MuninnRaw.AdminView]
        public init(views v_views: [MuninnRaw.AdminView]) {
            self.views = v_views
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case views = "views"
        }
    }

    public struct AnswerMySpaceAccessRequestBody: Odin.RawModel {
        public var answer: Answer
        /// needed with yes
        public var hours: Swift.Int?
        public init(answer v_answer: Answer, hours v_hours: Swift.Int? = nil) {
            self.answer = v_answer
            self.hours = v_hours
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case answer = "answer"
            case hours = "hours"
        }
        public struct Answer: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let yes = Self(rawValue: "yes")
            public static let no = Self(rawValue: "no")
        }
    }

    /// put names file or path; move names file and gives the new path; delete, restore and purge name file or path.
    public struct Change: Odin.RawModel {
        public var base: Swift.Int
        public var file: Swift.String?
        public var kind: Kind?
        public var mediaType: Swift.String?
        public var op: Op
        /// put: the name of its part
        public var part: Swift.String?
        public var path: Swift.String?
        /// put: stated references, each as in the header odin-refs
        public var refs: [Swift.String]?
        /// put: the length of its part
        public var size: Swift.Int?
        /// restore: the version to make the newest
        public var version: Swift.Int?
        public init(base v_base: Swift.Int, file v_file: Swift.String? = nil, kind v_kind: Kind? = nil, mediaType v_mediaType: Swift.String? = nil, op v_op: Op, part v_part: Swift.String? = nil, path v_path: Swift.String? = nil, refs v_refs: [Swift.String]? = nil, size v_size: Swift.Int? = nil, version v_version: Swift.Int? = nil) {
            self.base = v_base
            self.file = v_file
            self.kind = v_kind
            self.mediaType = v_mediaType
            self.op = v_op
            self.part = v_part
            self.path = v_path
            self.refs = v_refs
            self.size = v_size
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case base = "base"
            case file = "file"
            case kind = "kind"
            case mediaType = "media_type"
            case op = "op"
            case part = "part"
            case path = "path"
            case refs = "refs"
            case size = "size"
            case version = "version"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let note = Self(rawValue: "note")
            public static let table = Self(rawValue: "table")
            public static let vectors = Self(rawValue: "vectors")
            public static let text = Self(rawValue: "text")
            public static let blob = Self(rawValue: "blob")
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let put = Self(rawValue: "put")
            public static let move = Self(rawValue: "move")
            public static let delete = Self(rawValue: "delete")
            public static let restore = Self(rawValue: "restore")
            public static let purge = Self(rawValue: "purge")
        }
    }

    public struct ChangeTemplateVersionAnswer: Odin.RawModel {
        public var activatedAt: Swift.String?
        public var corrects: Swift.Int?
        public var madeAt: Swift.String?
        public var madeBy: Swift.String?
        /// names the steps and corrects that are stored
        public var revision: Swift.String?
        public var spacesDone: Swift.Int?
        public var spacesFailed: Swift.Int?
        public var state: State?
        public var steps: [[Swift.String: Odin.JSONValue]]?
        public var version: Swift.Int?
        public init(activatedAt v_activatedAt: Swift.String? = nil, corrects v_corrects: Swift.Int? = nil, madeAt v_madeAt: Swift.String? = nil, madeBy v_madeBy: Swift.String? = nil, revision v_revision: Swift.String? = nil, spacesDone v_spacesDone: Swift.Int? = nil, spacesFailed v_spacesFailed: Swift.Int? = nil, state v_state: State? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]? = nil, version v_version: Swift.Int? = nil) {
            self.activatedAt = v_activatedAt
            self.corrects = v_corrects
            self.madeAt = v_madeAt
            self.madeBy = v_madeBy
            self.revision = v_revision
            self.spacesDone = v_spacesDone
            self.spacesFailed = v_spacesFailed
            self.state = v_state
            self.steps = v_steps
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case activatedAt = "activated_at"
            case corrects = "corrects"
            case madeAt = "made_at"
            case madeBy = "made_by"
            case revision = "revision"
            case spacesDone = "spaces_done"
            case spacesFailed = "spaces_failed"
            case state = "state"
            case steps = "steps"
            case version = "version"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let draft = Self(rawValue: "draft")
            public static let waiting = Self(rawValue: "waiting")
            public static let active = Self(rawValue: "active")
            public static let past = Self(rawValue: "past")
        }
    }

    public struct ChangeTemplateVersionBody: Odin.RawModel {
        /// the version before, when this one takes its place for the spaces that have not had it; it is active or waiting
        public var corrects: Swift.Int?
        /// the one of the draft that was read: 409 version_conflict and nothing changed when another is stored
        public var revision: Swift.String?
        public var steps: [[Swift.String: Odin.JSONValue]]
        public init(corrects v_corrects: Swift.Int? = nil, revision v_revision: Swift.String? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]) {
            self.corrects = v_corrects
            self.revision = v_revision
            self.steps = v_steps
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case corrects = "corrects"
            case revision = "revision"
            case steps = "steps"
        }
    }

    public struct Changed: Odin.RawModel {
        public var changedAt: Swift.String?
        public var changedBy: Swift.String?
        public var file: Swift.String?
        public var kind: Kind?
        public var mediaType: Swift.String?
        public var op: Op
        public var path: Swift.String?
        public var sha256: Swift.String?
        public var size: Swift.Int?
        public var tags: [Swift.String]?
        /// template: the version the space has reached; left out for a space that was made from none
        public var template: Template?
        public var version: Swift.Int?
        /// drop: the versions removed
        public var versions: [Swift.Int]?
        public init(changedAt v_changedAt: Swift.String? = nil, changedBy v_changedBy: Swift.String? = nil, file v_file: Swift.String? = nil, kind v_kind: Kind? = nil, mediaType v_mediaType: Swift.String? = nil, op v_op: Op, path v_path: Swift.String? = nil, sha256 v_sha256: Swift.String? = nil, size v_size: Swift.Int? = nil, tags v_tags: [Swift.String]? = nil, template v_template: Template? = nil, version v_version: Swift.Int? = nil, versions v_versions: [Swift.Int]? = nil) {
            self.changedAt = v_changedAt
            self.changedBy = v_changedBy
            self.file = v_file
            self.kind = v_kind
            self.mediaType = v_mediaType
            self.op = v_op
            self.path = v_path
            self.sha256 = v_sha256
            self.size = v_size
            self.tags = v_tags
            self.template = v_template
            self.version = v_version
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case changedAt = "changed_at"
            case changedBy = "changed_by"
            case file = "file"
            case kind = "kind"
            case mediaType = "media_type"
            case op = "op"
            case path = "path"
            case sha256 = "sha256"
            case size = "size"
            case tags = "tags"
            case template = "template"
            case version = "version"
            case versions = "versions"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let note = Self(rawValue: "note")
            public static let table = Self(rawValue: "table")
            public static let vectors = Self(rawValue: "vectors")
            public static let text = Self(rawValue: "text")
            public static let blob = Self(rawValue: "blob")
        }
        public struct Op: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let put = Self(rawValue: "put")
            public static let move = Self(rawValue: "move")
            public static let delete = Self(rawValue: "delete")
            public static let restore = Self(rawValue: "restore")
            public static let purge = Self(rawValue: "purge")
            public static let drop = Self(rawValue: "drop")
            public static let template = Self(rawValue: "template")
        }
        /// template: the version the space has reached; left out for a space that was made from none
        public struct Template: Odin.RawModel {
            public var id: Swift.String?
            public var version: Swift.Int?
            public init(id v_id: Swift.String? = nil, version v_version: Swift.Int? = nil) {
                self.id = v_id
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case version = "version"
            }
        }
    }

    public struct Changes: Odin.RawModel {
        public var commits: [CommitsItem]
        public var head: Swift.Int
        public init(commits v_commits: [CommitsItem], head v_head: Swift.Int) {
            self.commits = v_commits
            self.head = v_head
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commits = "commits"
            case head = "head"
        }
        public struct CommitsItem: Odin.RawModel {
            public var at: Swift.String
            public var author: Swift.String
            public var changes: [MuninnRaw.Changed]
            public var number: Swift.Int
            public init(at v_at: Swift.String, author v_author: Swift.String, changes v_changes: [MuninnRaw.Changed], number v_number: Swift.Int) {
                self.at = v_at
                self.author = v_author
                self.changes = v_changes
                self.number = v_number
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case at = "at"
                case author = "author"
                case changes = "changes"
                case number = "number"
            }
        }
    }

    public struct Collection: Odin.RawModel {
        /// what it takes of the space, with what was replaced or deleted and is not yet merged away
        public var bytes: Swift.Int
        public var dimension: Swift.Int
        public var distance: Distance
        public var embed: Swift.Bool
        public var id: Swift.String
        /// not in the list
        public var items: Swift.Int?
        /// without .vec
        public var path: Swift.String
        public var segments: Swift.Int
        public init(bytes v_bytes: Swift.Int, dimension v_dimension: Swift.Int, distance v_distance: Distance, embed v_embed: Swift.Bool, id v_id: Swift.String, items v_items: Swift.Int? = nil, path v_path: Swift.String, segments v_segments: Swift.Int) {
            self.bytes = v_bytes
            self.dimension = v_dimension
            self.distance = v_distance
            self.embed = v_embed
            self.id = v_id
            self.items = v_items
            self.path = v_path
            self.segments = v_segments
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case dimension = "dimension"
            case distance = "distance"
            case embed = "embed"
            case id = "id"
            case items = "items"
            case path = "path"
            case segments = "segments"
        }
        public struct Distance: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let cosine = Self(rawValue: "cosine")
            public static let dot = Self(rawValue: "dot")
            public static let l2 = Self(rawValue: "l2")
        }
    }

    /// Either dimension, for vectors that the caller brings, or embed true.
    public struct CollectionCreate: Odin.RawModel {
        public var dimension: Swift.Int?
        public var distance: Distance?
        public var embed: Swift.Bool?
        public var path: Swift.String
        public init(dimension v_dimension: Swift.Int? = nil, distance v_distance: Distance? = nil, embed v_embed: Swift.Bool? = nil, path v_path: Swift.String) {
            self.dimension = v_dimension
            self.distance = v_distance
            self.embed = v_embed
            self.path = v_path
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case dimension = "dimension"
            case distance = "distance"
            case embed = "embed"
            case path = "path"
        }
        public struct Distance: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let cosine = Self(rawValue: "cosine")
            public static let dot = Self(rawValue: "dot")
            public static let l2 = Self(rawValue: "l2")
        }
    }

    public struct CollectionList: Odin.RawModel {
        public var collections: [CollectionsItem]
        public init(collections v_collections: [CollectionsItem]) {
            self.collections = v_collections
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case collections = "collections"
        }
        public enum CollectionsItem: Odin.RawModel {
            case collection(MuninnRaw.Collection)
            case damagedCollection(MuninnRaw.DamagedCollection)
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (MuninnRaw.Collection).init(from: decoder) { self = .collection(v); return }
                if let v = try? (MuninnRaw.DamagedCollection).init(from: decoder) { self = .damagedCollection(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .collection(let v): try v.encode(to: encoder)
                case .damagedCollection(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
        }
    }

    public struct CommitResult: Odin.RawModel {
        public var commit: Swift.Int
        public var files: [MuninnRaw.File]
        public init(commit v_commit: Swift.Int, files v_files: [MuninnRaw.File]) {
            self.commit = v_commit
            self.files = v_files
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case files = "files"
        }
    }

    public struct Committed: Odin.RawModel {
        public var commit: Swift.Int
        public init(commit v_commit: Swift.Int) {
            self.commit = v_commit
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
        }
    }

    public struct CreateSpaceAccessRequestBody: Odin.RawModel {
        public var reason: Swift.String
        public init(reason v_reason: Swift.String) {
            self.reason = v_reason
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case reason = "reason"
        }
    }

    public struct CreateSpaceCollectionItemAnswer: Odin.RawModel {
        public var commit: Swift.Int
        public var items: Swift.Int
        public init(commit v_commit: Swift.Int, items v_items: Swift.Int) {
            self.commit = v_commit
            self.items = v_items
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case items = "items"
        }
    }

    public struct CreateSpaceCommitBody: Odin.RawModel {
        /// the first part, at most 256 KB
        public var changes: [MuninnRaw.Change]
        public init(changes v_changes: [MuninnRaw.Change]) {
            self.changes = v_changes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case changes = "changes"
        }
    }

    public struct CreateTemplateVersionAnswer: Odin.RawModel {
        public var activatedAt: Swift.String?
        public var corrects: Swift.Int?
        public var madeAt: Swift.String?
        public var madeBy: Swift.String?
        /// names the steps and corrects that are stored
        public var revision: Swift.String?
        public var spacesDone: Swift.Int?
        public var spacesFailed: Swift.Int?
        public var state: State?
        public var steps: [[Swift.String: Odin.JSONValue]]?
        public var version: Swift.Int?
        public init(activatedAt v_activatedAt: Swift.String? = nil, corrects v_corrects: Swift.Int? = nil, madeAt v_madeAt: Swift.String? = nil, madeBy v_madeBy: Swift.String? = nil, revision v_revision: Swift.String? = nil, spacesDone v_spacesDone: Swift.Int? = nil, spacesFailed v_spacesFailed: Swift.Int? = nil, state v_state: State? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]? = nil, version v_version: Swift.Int? = nil) {
            self.activatedAt = v_activatedAt
            self.corrects = v_corrects
            self.madeAt = v_madeAt
            self.madeBy = v_madeBy
            self.revision = v_revision
            self.spacesDone = v_spacesDone
            self.spacesFailed = v_spacesFailed
            self.state = v_state
            self.steps = v_steps
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case activatedAt = "activated_at"
            case corrects = "corrects"
            case madeAt = "made_at"
            case madeBy = "made_by"
            case revision = "revision"
            case spacesDone = "spaces_done"
            case spacesFailed = "spaces_failed"
            case state = "state"
            case steps = "steps"
            case version = "version"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let draft = Self(rawValue: "draft")
            public static let waiting = Self(rawValue: "waiting")
            public static let active = Self(rawValue: "active")
            public static let past = Self(rawValue: "past")
        }
    }

    public struct CreateTemplateVersionBody: Odin.RawModel {
        /// the version before, when this one takes its place for the spaces that have not had it; it is active or waiting
        public var corrects: Swift.Int?
        public var steps: [[Swift.String: Odin.JSONValue]]
        public init(corrects v_corrects: Swift.Int? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]) {
            self.corrects = v_corrects
            self.steps = v_steps
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case corrects = "corrects"
            case steps = "steps"
        }
    }

    /// A collection whose description cannot be read. It is deleted by its path.
    public struct DamagedCollection: Odin.RawModel {
        public var bytes: Swift.Int
        public var damaged: Swift.Bool
        /// without .vec
        public var path: Swift.String
        public var segments: Swift.Int
        public init(bytes v_bytes: Swift.Int, damaged v_damaged: Swift.Bool, path v_path: Swift.String, segments v_segments: Swift.Int) {
            self.bytes = v_bytes
            self.damaged = v_damaged
            self.path = v_path
            self.segments = v_segments
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case damaged = "damaged"
            case path = "path"
            case segments = "segments"
        }
    }

    public struct DeleteSpaceCollectionAnswer: Odin.RawModel {
        public var commit: Swift.Int
        public init(commit v_commit: Swift.Int) {
            self.commit = v_commit
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
        }
    }

    public struct DeleteSpaceCollectionItemsAnswer: Odin.RawModel {
        public var commit: Swift.Int
        public var deleted: Swift.Int?
        public init(commit v_commit: Swift.Int, deleted v_deleted: Swift.Int?) {
            self.commit = v_commit
            self.deleted = v_deleted
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case deleted = "deleted"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(commit, forKey: .commit)
            try c.encode(deleted, forKey: .deleted)
        }
    }

    public struct DeleteSpaceFilePurge: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let `true` = Self(rawValue: "true")
        public static let `false` = Self(rawValue: "false")
    }

    public struct File: Odin.RawModel {
        public var changedAt: Swift.String
        public var changedBy: Swift.String
        public var deletedAt: Swift.String?
        public var id: Swift.String
        public var kind: Kind
        public var mediaType: Swift.String
        public var path: Swift.String
        public var sha256: Swift.String
        public var size: Swift.Int
        public var tags: [Swift.String]
        public var version: Swift.Int
        public init(changedAt v_changedAt: Swift.String, changedBy v_changedBy: Swift.String, deletedAt v_deletedAt: Swift.String?, id v_id: Swift.String, kind v_kind: Kind, mediaType v_mediaType: Swift.String, path v_path: Swift.String, sha256 v_sha256: Swift.String, size v_size: Swift.Int, tags v_tags: [Swift.String], version v_version: Swift.Int) {
            self.changedAt = v_changedAt
            self.changedBy = v_changedBy
            self.deletedAt = v_deletedAt
            self.id = v_id
            self.kind = v_kind
            self.mediaType = v_mediaType
            self.path = v_path
            self.sha256 = v_sha256
            self.size = v_size
            self.tags = v_tags
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case changedAt = "changed_at"
            case changedBy = "changed_by"
            case deletedAt = "deleted_at"
            case id = "id"
            case kind = "kind"
            case mediaType = "media_type"
            case path = "path"
            case sha256 = "sha256"
            case size = "size"
            case tags = "tags"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(changedAt, forKey: .changedAt)
            try c.encode(changedBy, forKey: .changedBy)
            try c.encode(deletedAt, forKey: .deletedAt)
            try c.encode(id, forKey: .id)
            try c.encode(kind, forKey: .kind)
            try c.encode(mediaType, forKey: .mediaType)
            try c.encode(path, forKey: .path)
            try c.encode(sha256, forKey: .sha256)
            try c.encode(size, forKey: .size)
            try c.encode(tags, forKey: .tags)
            try c.encode(version, forKey: .version)
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let note = Self(rawValue: "note")
            public static let table = Self(rawValue: "table")
            public static let vectors = Self(rawValue: "vectors")
            public static let text = Self(rawValue: "text")
            public static let blob = Self(rawValue: "blob")
        }
    }

    public struct FileList: Odin.RawModel {
        public var files: [MuninnRaw.File]
        public var nextAfter: Swift.String?
        public init(files v_files: [MuninnRaw.File], nextAfter v_nextAfter: Swift.String?) {
            self.files = v_files
            self.nextAfter = v_nextAfter
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case files = "files"
            case nextAfter = "next_after"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(files, forKey: .files)
            try c.encode(nextAfter, forKey: .nextAfter)
        }
    }

    public struct FileWritten: Odin.RawModel {
        public var commit: Swift.Int
        public var file: MuninnRaw.File?
        public init(commit v_commit: Swift.Int, file v_file: MuninnRaw.File? = nil) {
            self.commit = v_commit
            self.file = v_file
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case file = "file"
        }
    }

    public struct GetReindexAnswer: Odin.RawModel {
        public var orders: [[Swift.String: Odin.JSONValue]]
        public init(orders v_orders: [[Swift.String: Odin.JSONValue]]) {
            self.orders = v_orders
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case orders = "orders"
        }
    }

    public struct GetSpaceAccessRequestAnswer: Odin.RawModel {
        public var request: Request?
        public init(request v_request: Request?) {
            self.request = v_request
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case request = "request"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(request, forKey: .request)
        }
        public struct Request: Odin.RawModel {
            public var askedAt: Swift.String
            public var retryAfter: Swift.Int
            public var state: State
            public var until: Swift.String?
            public init(askedAt v_askedAt: Swift.String, retryAfter v_retryAfter: Swift.Int, state v_state: State, until v_until: Swift.String?) {
                self.askedAt = v_askedAt
                self.retryAfter = v_retryAfter
                self.state = v_state
                self.until = v_until
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case askedAt = "asked_at"
                case retryAfter = "retry_after"
                case state = "state"
                case until = "until"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(askedAt, forKey: .askedAt)
                try c.encode(retryAfter, forKey: .retryAfter)
                try c.encode(state, forKey: .state)
                try c.encode(until, forKey: .until)
            }
            public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let asked = Self(rawValue: "asked")
                public static let granted = Self(rawValue: "granted")
                public static let refused = Self(rawValue: "refused")
                public static let ended = Self(rawValue: "ended")
            }
        }
    }

    /// Either ids or filter.
    public struct ItemsDelete: Odin.RawModel {
        public var filter: MuninnRaw.Tags?
        public var ids: [Swift.String]?
        public init(filter v_filter: MuninnRaw.Tags? = nil, ids v_ids: [Swift.String]? = nil) {
            self.filter = v_filter
            self.ids = v_ids
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case filter = "filter"
            case ids = "ids"
        }
    }

    public struct ItemsFound: Odin.RawModel {
        public var commit: Swift.Int
        public var items: [ItemsItem]
        public init(commit v_commit: Swift.Int, items v_items: [ItemsItem]) {
            self.commit = v_commit
            self.items = v_items
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case items = "items"
        }
        public struct ItemsItem: Odin.RawModel {
            /// the smaller the nearer: the length of the difference (l2), 1 less the cosine (cosine), or the product with its sign turned (dot)
            public var distance: Swift.Double
            public var id: Swift.String
            public var tags: MuninnRaw.Tags
            public var text: Swift.String?
            public init(distance v_distance: Swift.Double, id v_id: Swift.String, tags v_tags: MuninnRaw.Tags, text v_text: Swift.String?) {
                self.distance = v_distance
                self.id = v_id
                self.tags = v_tags
                self.text = v_text
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case distance = "distance"
                case id = "id"
                case tags = "tags"
                case text = "text"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(distance, forKey: .distance)
                try c.encode(id, forKey: .id)
                try c.encode(tags, forKey: .tags)
                try c.encode(text, forKey: .text)
            }
        }
    }

    public struct ItemsPut: Odin.RawModel {
        public var items: [ItemsItem]
        public init(items v_items: [ItemsItem]) {
            self.items = v_items
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case items = "items"
        }
        public struct ItemsItem: Odin.RawModel {
            /// compared byte by byte; no control characters; each one once in a request
            public var id: Swift.String
            public var tags: MuninnRaw.Tags?
            /// at most 8 KB. A collection with embed takes the text and no vector, every other one needs the vector
            public var text: Swift.String?
            public var vector: MuninnRaw.Vector?
            public init(id v_id: Swift.String, tags v_tags: MuninnRaw.Tags? = nil, text v_text: Swift.String? = nil, vector v_vector: MuninnRaw.Vector? = nil) {
                self.id = v_id
                self.tags = v_tags
                self.text = v_text
                self.vector = v_vector
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case tags = "tags"
                case text = "text"
                case vector = "vector"
            }
        }
    }

    /// Either vector, or for a collection with embed the text that Muninn makes one of. An embedding name other than the one of the collection is 409 embed_unavailable with the reason changed.
    public struct ItemsQuery: Odin.RawModel {
        public var filter: MuninnRaw.Tags?
        public var k: Swift.Int
        public var text: Swift.String?
        public var vector: MuninnRaw.Vector?
        public init(filter v_filter: MuninnRaw.Tags? = nil, k v_k: Swift.Int, text v_text: Swift.String? = nil, vector v_vector: MuninnRaw.Vector? = nil) {
            self.filter = v_filter
            self.k = v_k
            self.text = v_text
            self.vector = v_vector
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case filter = "filter"
            case k = "k"
            case text = "text"
            case vector = "vector"
        }
    }

    /// language (en, de, fa, ...) to text; a title has the installation's default language
    public typealias LanguageTexts = [Swift.String: Swift.String]

    public struct ListAllSpacesAnswer: Odin.RawModel {
        public var nextCursor: Swift.String?
        public var spaces: [SpacesItem]
        public init(nextCursor v_nextCursor: Swift.String?, spaces v_spaces: [SpacesItem]) {
            self.nextCursor = v_nextCursor
            self.spaces = v_spaces
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextCursor = "next_cursor"
            case spaces = "spaces"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextCursor, forKey: .nextCursor)
            try c.encode(spaces, forKey: .spaces)
        }
        public struct SpacesItem: Odin.RawModel {
            public var bytes: Swift.Int
            public var changedAt: Swift.String?
            /// null where the release before wrote the entry
            public var files: Swift.Int?
            public var user: Swift.String
            public init(bytes v_bytes: Swift.Int, changedAt v_changedAt: Swift.String?, files v_files: Swift.Int?, user v_user: Swift.String) {
                self.bytes = v_bytes
                self.changedAt = v_changedAt
                self.files = v_files
                self.user = v_user
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case bytes = "bytes"
                case changedAt = "changed_at"
                case files = "files"
                case user = "user"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(bytes, forKey: .bytes)
                try c.encode(changedAt, forKey: .changedAt)
                try c.encode(files, forKey: .files)
                try c.encode(user, forKey: .user)
            }
        }
    }

    public struct ListAllSpacesSort: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let user = Self(rawValue: "user")
        public static let files = Self(rawValue: "files")
        public static let bytes = Self(rawValue: "bytes")
        public static let changedAt = Self(rawValue: "changed_at")
    }

    public struct ListSpaceFilesKind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let note = Self(rawValue: "note")
        public static let table = Self(rawValue: "table")
        public static let vectors = Self(rawValue: "vectors")
        public static let text = Self(rawValue: "text")
        public static let blob = Self(rawValue: "blob")
    }

    public struct ListSpaceFilesTrash: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let v0 = Self(rawValue: "0")
        public static let v1 = Self(rawValue: "1")
    }

    public struct ListTemplateVersionFailuresAnswer: Odin.RawModel {
        public var cursor: Swift.String?
        public var failed: [FailedItem]?
        public init(cursor v_cursor: Swift.String? = nil, failed v_failed: [FailedItem]? = nil) {
            self.cursor = v_cursor
            self.failed = v_failed
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case cursor = "cursor"
            case failed = "failed"
        }
        public struct FailedItem: Odin.RawModel {
            public var reason: Reason?
            public var user: Swift.String?
            public init(reason v_reason: Reason? = nil, user v_user: Swift.String? = nil) {
                self.reason = v_reason
                self.user = v_user
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case reason = "reason"
                case user = "user"
            }
            public struct Reason: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let sqlError = Self(rawValue: "sql_error")
                public static let timeout = Self(rawValue: "timeout")
                public static let tooLarge = Self(rawValue: "too_large")
                public static let conflict = Self(rawValue: "conflict")
                public static let `internal` = Self(rawValue: "internal")
                public static let unreadable = Self(rawValue: "unreadable")
                public static let tooManyFiles = Self(rawValue: "too_many_files")
            }
        }
    }

    public struct ListTemplateVersionsAnswer: Odin.RawModel {
        public var versions: [VersionsItem]?
        public init(versions v_versions: [VersionsItem]? = nil) {
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case versions = "versions"
        }
        public struct VersionsItem: Odin.RawModel {
            public var activatedAt: Swift.String?
            public var corrects: Swift.Int?
            public var madeAt: Swift.String?
            public var madeBy: Swift.String?
            /// names the steps and corrects that are stored
            public var revision: Swift.String?
            public var spacesDone: Swift.Int?
            public var spacesFailed: Swift.Int?
            public var state: State?
            public var steps: [[Swift.String: Odin.JSONValue]]?
            public var version: Swift.Int?
            public init(activatedAt v_activatedAt: Swift.String? = nil, corrects v_corrects: Swift.Int? = nil, madeAt v_madeAt: Swift.String? = nil, madeBy v_madeBy: Swift.String? = nil, revision v_revision: Swift.String? = nil, spacesDone v_spacesDone: Swift.Int? = nil, spacesFailed v_spacesFailed: Swift.Int? = nil, state v_state: State? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]? = nil, version v_version: Swift.Int? = nil) {
                self.activatedAt = v_activatedAt
                self.corrects = v_corrects
                self.madeAt = v_madeAt
                self.madeBy = v_madeBy
                self.revision = v_revision
                self.spacesDone = v_spacesDone
                self.spacesFailed = v_spacesFailed
                self.state = v_state
                self.steps = v_steps
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case activatedAt = "activated_at"
                case corrects = "corrects"
                case madeAt = "made_at"
                case madeBy = "made_by"
                case revision = "revision"
                case spacesDone = "spaces_done"
                case spacesFailed = "spaces_failed"
                case state = "state"
                case steps = "steps"
                case version = "version"
            }
            public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let draft = Self(rawValue: "draft")
                public static let waiting = Self(rawValue: "waiting")
                public static let active = Self(rawValue: "active")
                public static let past = Self(rawValue: "past")
            }
        }
    }

    /// base and at least one more.
    public struct MemoryChange: Odin.RawModel {
        public var base: Swift.Int
        /// a time, or empty: then it never expires
        public var expires: Swift.String?
        public var kind: Swift.String?
        /// empty takes it away
        public var subject: Swift.String?
        public var tags: [Swift.String]?
        public var text: Swift.String?
        public init(base v_base: Swift.Int, expires v_expires: Swift.String? = nil, kind v_kind: Swift.String? = nil, subject v_subject: Swift.String? = nil, tags v_tags: [Swift.String]? = nil, text v_text: Swift.String? = nil) {
            self.base = v_base
            self.expires = v_expires
            self.kind = v_kind
            self.subject = v_subject
            self.tags = v_tags
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case base = "base"
            case expires = "expires"
            case kind = "kind"
            case subject = "subject"
            case tags = "tags"
            case text = "text"
        }
    }

    public struct MemoryFound: Odin.RawModel {
        public var commit: Swift.Int
        /// as in SearchAnswer
        public var incomplete: Swift.Bool?
        public var items: [ItemsItem]
        public var meaning: Swift.Bool
        public init(commit v_commit: Swift.Int, incomplete v_incomplete: Swift.Bool? = nil, items v_items: [ItemsItem], meaning v_meaning: Swift.Bool) {
            self.commit = v_commit
            self.incomplete = v_incomplete
            self.items = v_items
            self.meaning = v_meaning
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case incomplete = "incomplete"
            case items = "items"
            case meaning = "meaning"
        }
        public struct ItemsItem: Odin.RawModel {
            public var at: Swift.String
            /// who wrote its first version
            public var author: Swift.String
            public var expires: Swift.String?
            public var id: Swift.String
            public var kind: Swift.String
            public var score: Swift.Double
            public var source: Swift.String?
            public var subject: Swift.String?
            public var tags: [Swift.String]
            public var text: Swift.String
            public var version: Swift.Int
            public init(at v_at: Swift.String, author v_author: Swift.String, expires v_expires: Swift.String?, id v_id: Swift.String, kind v_kind: Swift.String, score v_score: Swift.Double, source v_source: Swift.String?, subject v_subject: Swift.String?, tags v_tags: [Swift.String], text v_text: Swift.String, version v_version: Swift.Int) {
                self.at = v_at
                self.author = v_author
                self.expires = v_expires
                self.id = v_id
                self.kind = v_kind
                self.score = v_score
                self.source = v_source
                self.subject = v_subject
                self.tags = v_tags
                self.text = v_text
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case at = "at"
                case author = "author"
                case expires = "expires"
                case id = "id"
                case kind = "kind"
                case score = "score"
                case source = "source"
                case subject = "subject"
                case tags = "tags"
                case text = "text"
                case version = "version"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(at, forKey: .at)
                try c.encode(author, forKey: .author)
                try c.encode(expires, forKey: .expires)
                try c.encode(id, forKey: .id)
                try c.encode(kind, forKey: .kind)
                try c.encode(score, forKey: .score)
                try c.encode(source, forKey: .source)
                try c.encode(subject, forKey: .subject)
                try c.encode(tags, forKey: .tags)
                try c.encode(text, forKey: .text)
                try c.encode(version, forKey: .version)
            }
        }
    }

    public struct MemoryItem: Odin.RawModel {
        public var at: Swift.String
        /// who wrote its first version
        public var author: Swift.String
        public var expires: Swift.String?
        public var id: Swift.String
        public var kind: Swift.String
        public var source: Swift.String?
        public var subject: Swift.String?
        public var tags: [Swift.String]
        public var text: Swift.String
        public var version: Swift.Int
        public init(at v_at: Swift.String, author v_author: Swift.String, expires v_expires: Swift.String?, id v_id: Swift.String, kind v_kind: Swift.String, source v_source: Swift.String?, subject v_subject: Swift.String?, tags v_tags: [Swift.String], text v_text: Swift.String, version v_version: Swift.Int) {
            self.at = v_at
            self.author = v_author
            self.expires = v_expires
            self.id = v_id
            self.kind = v_kind
            self.source = v_source
            self.subject = v_subject
            self.tags = v_tags
            self.text = v_text
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case at = "at"
            case author = "author"
            case expires = "expires"
            case id = "id"
            case kind = "kind"
            case source = "source"
            case subject = "subject"
            case tags = "tags"
            case text = "text"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(at, forKey: .at)
            try c.encode(author, forKey: .author)
            try c.encode(expires, forKey: .expires)
            try c.encode(id, forKey: .id)
            try c.encode(kind, forKey: .kind)
            try c.encode(source, forKey: .source)
            try c.encode(subject, forKey: .subject)
            try c.encode(tags, forKey: .tags)
            try c.encode(text, forKey: .text)
            try c.encode(version, forKey: .version)
        }
    }

    public struct MemoryList: Odin.RawModel {
        public var items: [ItemsItem]
        /// null at the end
        public var nextAfter: Swift.String?
        public init(items v_items: [ItemsItem], nextAfter v_nextAfter: Swift.String?) {
            self.items = v_items
            self.nextAfter = v_nextAfter
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case items = "items"
            case nextAfter = "next_after"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(items, forKey: .items)
            try c.encode(nextAfter, forKey: .nextAfter)
        }
        public struct ItemsItem: Odin.RawModel {
            public var at: Swift.String
            /// who wrote its first version
            public var author: Swift.String
            public var expires: Swift.String?
            public var id: Swift.String
            public var kind: Swift.String
            public var source: Swift.String?
            public var subject: Swift.String?
            public var tags: [Swift.String]
            public var version: Swift.Int
            public init(at v_at: Swift.String, author v_author: Swift.String, expires v_expires: Swift.String?, id v_id: Swift.String, kind v_kind: Swift.String, source v_source: Swift.String?, subject v_subject: Swift.String?, tags v_tags: [Swift.String], version v_version: Swift.Int) {
                self.at = v_at
                self.author = v_author
                self.expires = v_expires
                self.id = v_id
                self.kind = v_kind
                self.source = v_source
                self.subject = v_subject
                self.tags = v_tags
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case at = "at"
                case author = "author"
                case expires = "expires"
                case id = "id"
                case kind = "kind"
                case source = "source"
                case subject = "subject"
                case tags = "tags"
                case version = "version"
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(at, forKey: .at)
                try c.encode(author, forKey: .author)
                try c.encode(expires, forKey: .expires)
                try c.encode(id, forKey: .id)
                try c.encode(kind, forKey: .kind)
                try c.encode(source, forKey: .source)
                try c.encode(subject, forKey: .subject)
                try c.encode(tags, forKey: .tags)
                try c.encode(version, forKey: .version)
            }
        }
    }

    public struct MemoryNew: Odin.RawModel {
        public var expires: Swift.String?
        public var kind: Swift.String?
        public var source: Swift.String?
        public var subject: Swift.String?
        public var tags: [Swift.String]?
        public var text: Swift.String
        public init(expires v_expires: Swift.String? = nil, kind v_kind: Swift.String? = nil, source v_source: Swift.String? = nil, subject v_subject: Swift.String? = nil, tags v_tags: [Swift.String]? = nil, text v_text: Swift.String) {
            self.expires = v_expires
            self.kind = v_kind
            self.source = v_source
            self.subject = v_subject
            self.tags = v_tags
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case expires = "expires"
            case kind = "kind"
            case source = "source"
            case subject = "subject"
            case tags = "tags"
            case text = "text"
        }
    }

    public struct MemoryRecall: Odin.RawModel {
        public var k: Swift.Int?
        public var kinds: [Swift.String]?
        public var q: Swift.String
        public var since: Swift.String?
        public var subject: Swift.String?
        /// an item has to have all of them
        public var tags: [Swift.String]?
        public init(k v_k: Swift.Int? = nil, kinds v_kinds: [Swift.String]? = nil, q v_q: Swift.String, since v_since: Swift.String? = nil, subject v_subject: Swift.String? = nil, tags v_tags: [Swift.String]? = nil) {
            self.k = v_k
            self.kinds = v_kinds
            self.q = v_q
            self.since = v_since
            self.subject = v_subject
            self.tags = v_tags
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case k = "k"
            case kinds = "kinds"
            case q = "q"
            case since = "since"
            case subject = "subject"
            case tags = "tags"
        }
    }

    public struct MoveSpaceFileBody: Odin.RawModel {
        public var base: Swift.Int
        public var path: Swift.String
        public init(base v_base: Swift.Int, path v_path: Swift.String) {
            self.base = v_base
            self.path = v_path
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case base = "base"
            case path = "path"
        }
    }

    public struct OrderViewsBody: Odin.RawModel {
        public var ids: [Swift.String]
        public init(ids v_ids: [Swift.String]) {
            self.ids = v_ids
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case ids = "ids"
        }
    }

    public struct PublishTemplateVersionAnswer: Odin.RawModel {
        public var activatedAt: Swift.String?
        public var corrects: Swift.Int?
        public var madeAt: Swift.String?
        public var madeBy: Swift.String?
        /// names the steps and corrects that are stored
        public var revision: Swift.String?
        public var spacesDone: Swift.Int?
        public var spacesFailed: Swift.Int?
        public var state: State?
        public var steps: [[Swift.String: Odin.JSONValue]]?
        public var version: Swift.Int?
        public init(activatedAt v_activatedAt: Swift.String? = nil, corrects v_corrects: Swift.Int? = nil, madeAt v_madeAt: Swift.String? = nil, madeBy v_madeBy: Swift.String? = nil, revision v_revision: Swift.String? = nil, spacesDone v_spacesDone: Swift.Int? = nil, spacesFailed v_spacesFailed: Swift.Int? = nil, state v_state: State? = nil, steps v_steps: [[Swift.String: Odin.JSONValue]]? = nil, version v_version: Swift.Int? = nil) {
            self.activatedAt = v_activatedAt
            self.corrects = v_corrects
            self.madeAt = v_madeAt
            self.madeBy = v_madeBy
            self.revision = v_revision
            self.spacesDone = v_spacesDone
            self.spacesFailed = v_spacesFailed
            self.state = v_state
            self.steps = v_steps
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case activatedAt = "activated_at"
            case corrects = "corrects"
            case madeAt = "made_at"
            case madeBy = "made_by"
            case revision = "revision"
            case spacesDone = "spaces_done"
            case spacesFailed = "spaces_failed"
            case state = "state"
            case steps = "steps"
            case version = "version"
        }
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let draft = Self(rawValue: "draft")
            public static let waiting = Self(rawValue: "waiting")
            public static let active = Self(rawValue: "active")
            public static let past = Self(rawValue: "past")
        }
    }

    public struct PublishTemplateVersionBody: Odin.RawModel {
        /// the one that was read: 409 version_conflict and nothing changed when another is stored
        public var revision: Swift.String?
        public init(revision v_revision: Swift.String? = nil) {
            self.revision = v_revision
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case revision = "revision"
        }
    }

    public struct PutSpaceFileOdinKind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
        public var rawValue: Swift.String
        public init(rawValue: Swift.String) { self.rawValue = rawValue }
        public static let note = Self(rawValue: "note")
        public static let table = Self(rawValue: "table")
        public static let vectors = Self(rawValue: "vectors")
        public static let text = Self(rawValue: "text")
        public static let blob = Self(rawValue: "blob")
    }

    public struct Ref: Odin.RawModel {
        public var id: Swift.String
        public init(id v_id: Swift.String) {
            self.id = v_id
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case id = "id"
        }
    }

    public struct Reference: Odin.RawModel {
        public var broken: Swift.Bool
        public var file: MuninnRaw.File?
        public var heading: Swift.String
        public var hidden: Swift.Bool
        public var how: How
        /// the target as the note writes it; empty for a stated reference
        public var name: Swift.String
        /// the space of the target, when it is another one
        public var space: Swift.String?
        public init(broken v_broken: Swift.Bool, file v_file: MuninnRaw.File?, heading v_heading: Swift.String, hidden v_hidden: Swift.Bool, how v_how: How, name v_name: Swift.String, space v_space: Swift.String? = nil) {
            self.broken = v_broken
            self.file = v_file
            self.heading = v_heading
            self.hidden = v_hidden
            self.how = v_how
            self.name = v_name
            self.space = v_space
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case broken = "broken"
            case file = "file"
            case heading = "heading"
            case hidden = "hidden"
            case how = "how"
            case name = "name"
            case space = "space"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(broken, forKey: .broken)
            try c.encode(file, forKey: .file)
            try c.encode(heading, forKey: .heading)
            try c.encode(hidden, forKey: .hidden)
            try c.encode(how, forKey: .how)
            try c.encode(name, forKey: .name)
            try c.encodeIfPresent(space, forKey: .space)
        }
        public struct How: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let link = Self(rawValue: "link")
            public static let embed = Self(rawValue: "embed")
            public static let stated = Self(rawValue: "stated")
        }
    }

    public struct RefsIn: Odin.RawModel {
        public var nextAfter: Swift.String?
        /// file is the file that points
        public var refs: [MuninnRaw.Reference]
        public init(nextAfter v_nextAfter: Swift.String?, refs v_refs: [MuninnRaw.Reference]) {
            self.nextAfter = v_nextAfter
            self.refs = v_refs
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextAfter = "next_after"
            case refs = "refs"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextAfter, forKey: .nextAfter)
            try c.encode(refs, forKey: .refs)
        }
    }

    public struct RefsOpen: Odin.RawModel {
        public var nextAfter: Swift.String?
        public var refs: [RefsItem]
        public init(nextAfter v_nextAfter: Swift.String?, refs v_refs: [RefsItem]) {
            self.nextAfter = v_nextAfter
            self.refs = v_refs
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case nextAfter = "next_after"
            case refs = "refs"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(nextAfter, forKey: .nextAfter)
            try c.encode(refs, forKey: .refs)
        }
        public struct RefsItem: Odin.RawModel {
            public var from: MuninnRaw.File
            public var name: Swift.String
            public init(from v_from: MuninnRaw.File, name v_name: Swift.String) {
                self.from = v_from
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case from = "from"
                case name = "name"
            }
        }
    }

    public struct RefsOut: Odin.RawModel {
        public var refs: [MuninnRaw.Reference]
        public var unread: [UnreadItem]
        public init(refs v_refs: [MuninnRaw.Reference], unread v_unread: [UnreadItem]) {
            self.refs = v_refs
            self.unread = v_unread
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case refs = "refs"
            case unread = "unread"
        }
        public struct UnreadItem: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let body = Self(rawValue: "body")
            public static let links = Self(rawValue: "links")
            public static let tags = Self(rawValue: "tags")
            public static let front = Self(rawValue: "front")
        }
    }

    public struct Reindex: Odin.RawModel {
        public var what: What
        public init(what v_what: What) {
            self.what = v_what
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case what = "what"
        }
        public struct What: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let meaning = Self(rawValue: "meaning")
            public static let all = Self(rawValue: "all")
        }
    }

    public struct RestoreSpaceFileBody: Odin.RawModel {
        public var base: Swift.Int
        public var version: Swift.Int?
        public init(base v_base: Swift.Int, version v_version: Swift.Int? = nil) {
            self.base = v_base
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case base = "base"
            case version = "version"
        }
    }

    public struct SearchAnswer: Odin.RawModel {
        /// the commit up to which the index has followed; 0 when there is none yet
        public var commit: Swift.Int
        public var hits: [HitsItem]
        /// true when the index has stopped at its largest size, so that what was written since is not found; else absent
        public var incomplete: Swift.Bool?
        public var meaning: Swift.Bool
        public init(commit v_commit: Swift.Int, hits v_hits: [HitsItem], incomplete v_incomplete: Swift.Bool? = nil, meaning v_meaning: Swift.Bool) {
            self.commit = v_commit
            self.hits = v_hits
            self.incomplete = v_incomplete
            self.meaning = v_meaning
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case commit = "commit"
            case hits = "hits"
            case incomplete = "incomplete"
            case meaning = "meaning"
        }
        public struct HitsItem: Odin.RawModel {
            public var file: Swift.String
            /// the last heading before the piece, or empty
            public var heading: Swift.String
            public var path: Swift.String
            /// it compares the hits of one answer and nothing else
            public var score: Swift.Double
            public var text: Swift.String
            public var version: Swift.Int
            public init(file v_file: Swift.String, heading v_heading: Swift.String, path v_path: Swift.String, score v_score: Swift.Double, text v_text: Swift.String, version v_version: Swift.Int) {
                self.file = v_file
                self.heading = v_heading
                self.path = v_path
                self.score = v_score
                self.text = v_text
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case file = "file"
                case heading = "heading"
                case path = "path"
                case score = "score"
                case text = "text"
                case version = "version"
            }
        }
    }

    public struct SearchRequest: Odin.RawModel {
        public var k: Swift.Int?
        public var kinds: [Swift.String]?
        public var mode: Mode?
        /// of the path
        public var prefix: Swift.String?
        public var q: Swift.String
        /// a file has to have all of them
        public var tags: [Swift.String]?
        public init(k v_k: Swift.Int? = nil, kinds v_kinds: [Swift.String]? = nil, mode v_mode: Mode? = nil, prefix v_prefix: Swift.String? = nil, q v_q: Swift.String, tags v_tags: [Swift.String]? = nil) {
            self.k = v_k
            self.kinds = v_kinds
            self.mode = v_mode
            self.prefix = v_prefix
            self.q = v_q
            self.tags = v_tags
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case k = "k"
            case kinds = "kinds"
            case mode = "mode"
            case prefix = "prefix"
            case q = "q"
            case tags = "tags"
        }
        public struct Mode: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let hybrid = Self(rawValue: "hybrid")
            public static let words = Self(rawValue: "words")
            public static let meaning = Self(rawValue: "meaning")
        }
    }

    public struct SharedSpace: Odin.RawModel {
        public var createdAt: Swift.String
        public var createdBy: Swift.String
        public var description: Swift.String
        public var id: Swift.String
        public var name: Swift.String
        public var read: Read
        /// making: nobody reaches it yet
        public var state: State
        public var templateId: Swift.String?
        public var updatedAt: Swift.String
        public var version: Swift.Int
        public var write: [Swift.String]
        public init(createdAt v_createdAt: Swift.String, createdBy v_createdBy: Swift.String, description v_description: Swift.String, id v_id: Swift.String, name v_name: Swift.String, read v_read: Read, state v_state: State, templateId v_templateId: Swift.String?, updatedAt v_updatedAt: Swift.String, version v_version: Swift.Int, write v_write: [Swift.String]) {
            self.createdAt = v_createdAt
            self.createdBy = v_createdBy
            self.description = v_description
            self.id = v_id
            self.name = v_name
            self.read = v_read
            self.state = v_state
            self.templateId = v_templateId
            self.updatedAt = v_updatedAt
            self.version = v_version
            self.write = v_write
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case createdBy = "created_by"
            case description = "description"
            case id = "id"
            case name = "name"
            case read = "read"
            case state = "state"
            case templateId = "template_id"
            case updatedAt = "updated_at"
            case version = "version"
            case write = "write"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(createdAt, forKey: .createdAt)
            try c.encode(createdBy, forKey: .createdBy)
            try c.encode(description, forKey: .description)
            try c.encode(id, forKey: .id)
            try c.encode(name, forKey: .name)
            try c.encode(read, forKey: .read)
            try c.encode(state, forKey: .state)
            try c.encode(templateId, forKey: .templateId)
            try c.encode(updatedAt, forKey: .updatedAt)
            try c.encode(version, forKey: .version)
            try c.encode(write, forKey: .write)
        }
        public enum Read: Odin.RawModel {
            case option1(Read1)
            case option2([Swift.String])
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Read1).init(from: decoder) { self = .option1(v); return }
                if let v = try? ([Swift.String]).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct Read1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let allUsers = Self(rawValue: "all_users")
            }
        }
        /// making: nobody reaches it yet
        public struct State: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let making = Self(rawValue: "making")
            public static let ready = Self(rawValue: "ready")
        }
    }

    public struct SharedSpaceList: Odin.RawModel {
        public var spaces: [MuninnRaw.SharedSpace]
        public init(spaces v_spaces: [MuninnRaw.SharedSpace]) {
            self.spaces = v_spaces
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case spaces = "spaces"
        }
    }

    public struct SharedSpaceRequest: Odin.RawModel {
        public var description: Swift.String?
        public var name: Swift.String?
        public var read: Read?
        /// on making only: a template for shared spaces. Left out, the default one is taken. One that is not there is 400 invalid_request with reason unknown_template
        public var templateId: Swift.String?
        /// of the row, for a change
        public var version: Swift.Int?
        /// grp_ ids, each also in read unless read is all_users
        public var write: [Swift.String]?
        public init(description v_description: Swift.String? = nil, name v_name: Swift.String? = nil, read v_read: Read? = nil, templateId v_templateId: Swift.String? = nil, version v_version: Swift.Int? = nil, write v_write: [Swift.String]? = nil) {
            self.description = v_description
            self.name = v_name
            self.read = v_read
            self.templateId = v_templateId
            self.version = v_version
            self.write = v_write
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case description = "description"
            case name = "name"
            case read = "read"
            case templateId = "template_id"
            case version = "version"
            case write = "write"
        }
        public enum Read: Odin.RawModel {
            case option1(Read1)
            case option2([Swift.String])
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Read1).init(from: decoder) { self = .option1(v); return }
                if let v = try? ([Swift.String]).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct Read1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let allUsers = Self(rawValue: "all_users")
            }
        }
    }

    public struct Space: Odin.RawModel {
        /// of a shared space
        public var id: Swift.String?
        public var kind: Kind
        public var name: Swift.String
        public var read: Swift.Bool
        /// of the caller own space
        public var user: Swift.String?
        public var write: Swift.Bool
        public init(id v_id: Swift.String? = nil, kind v_kind: Kind, name v_name: Swift.String, read v_read: Swift.Bool, user v_user: Swift.String? = nil, write v_write: Swift.Bool) {
            self.id = v_id
            self.kind = v_kind
            self.name = v_name
            self.read = v_read
            self.user = v_user
            self.write = v_write
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case id = "id"
            case kind = "kind"
            case name = "name"
            case read = "read"
            case user = "user"
            case write = "write"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let shared = Self(rawValue: "shared")
        }
    }

    public struct SpaceList: Odin.RawModel {
        public var spaces: [MuninnRaw.Space]
        public init(spaces v_spaces: [MuninnRaw.Space]) {
            self.spaces = v_spaces
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case spaces = "spaces"
        }
    }

    public struct SpaceNumbers: Odin.RawModel {
        /// with versions and the trash
        public var bytes: Swift.Int
        public var changedAt: Swift.String?
        /// not in the trash; a space holds at most 100000
        public var files: Swift.Int
        public var head: Swift.Int
        public var kind: Kind
        public var limitBytes: Swift.Int
        public var template: Template
        public init(bytes v_bytes: Swift.Int, changedAt v_changedAt: Swift.String?, files v_files: Swift.Int, head v_head: Swift.Int, kind v_kind: Kind, limitBytes v_limitBytes: Swift.Int, template v_template: Template) {
            self.bytes = v_bytes
            self.changedAt = v_changedAt
            self.files = v_files
            self.head = v_head
            self.kind = v_kind
            self.limitBytes = v_limitBytes
            self.template = v_template
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case bytes = "bytes"
            case changedAt = "changed_at"
            case files = "files"
            case head = "head"
            case kind = "kind"
            case limitBytes = "limit_bytes"
            case template = "template"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(bytes, forKey: .bytes)
            try c.encode(changedAt, forKey: .changedAt)
            try c.encode(files, forKey: .files)
            try c.encode(head, forKey: .head)
            try c.encode(kind, forKey: .kind)
            try c.encode(limitBytes, forKey: .limitBytes)
            try c.encode(template, forKey: .template)
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let shared = Self(rawValue: "shared")
        }
        public struct Template: Odin.RawModel {
            public var id: Swift.String
            public var version: Swift.Int
            public init(id v_id: Swift.String, version v_version: Swift.Int) {
                self.id = v_id
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case id = "id"
                case version = "version"
            }
        }
    }

    public struct SqlChanged: Odin.RawModel {
        /// rows that the statements changed themselves, without those of triggers
        public var changed: Swift.Int?
        public var commit: Swift.Int
        public var version: Swift.Int
        public init(changed v_changed: Swift.Int?, commit v_commit: Swift.Int, version v_version: Swift.Int) {
            self.changed = v_changed
            self.commit = v_commit
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case changed = "changed"
            case commit = "commit"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(changed, forKey: .changed)
            try c.encode(commit, forKey: .commit)
            try c.encode(version, forKey: .version)
        }
    }

    public struct SqlCreate: Odin.RawModel {
        public var path: Swift.String
        public var statements: [MuninnRaw.SqlStatement]?
        public init(path v_path: Swift.String, statements v_statements: [MuninnRaw.SqlStatement]? = nil) {
            self.path = v_path
            self.statements = v_statements
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case path = "path"
            case statements = "statements"
        }
    }

    public struct SqlExec: Odin.RawModel {
        /// the newest version, as the caller knows it
        public var base: Swift.Int
        /// a fil_ id, or the path
        public var file: Swift.String
        public var statements: [MuninnRaw.SqlStatement]
        public init(base v_base: Swift.Int, file v_file: Swift.String, statements v_statements: [MuninnRaw.SqlStatement]) {
            self.base = v_base
            self.file = v_file
            self.statements = v_statements
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case base = "base"
            case file = "file"
            case statements = "statements"
        }
    }

    public struct SqlQuery: Odin.RawModel {
        /// a fil_ id, or the path
        public var file: Swift.String
        /// one value for each place
        public var params: [MuninnRaw.SqlValue?]?
        /// one statement
        public var sql: Swift.String
        /// 0 or left out is the newest
        public var version: Swift.Int?
        public init(file v_file: Swift.String, params v_params: [MuninnRaw.SqlValue?]? = nil, sql v_sql: Swift.String, version v_version: Swift.Int? = nil) {
            self.file = v_file
            self.params = v_params
            self.sql = v_sql
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case file = "file"
            case params = "params"
            case sql = "sql"
            case version = "version"
        }
    }

    public struct SqlRows: Odin.RawModel {
        public var columns: [Swift.String]
        public var rows: [[MuninnRaw.SqlValue?]]
        /// there are more rows than are here
        public var truncated: Swift.Bool
        public var version: Swift.Int
        public init(columns v_columns: [Swift.String], rows v_rows: [[MuninnRaw.SqlValue?]], truncated v_truncated: Swift.Bool, version v_version: Swift.Int) {
            self.columns = v_columns
            self.rows = v_rows
            self.truncated = v_truncated
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case columns = "columns"
            case rows = "rows"
            case truncated = "truncated"
            case version = "version"
        }
    }

    public struct SqlSchema: Odin.RawModel {
        public var tables: [TablesItem]
        public var userVersion: Swift.Int
        public init(tables v_tables: [TablesItem], userVersion v_userVersion: Swift.Int) {
            self.tables = v_tables
            self.userVersion = v_userVersion
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case tables = "tables"
            case userVersion = "user_version"
        }
        public struct TablesItem: Odin.RawModel {
            public var columns: [ColumnsItem]
            public var indexes: [IndexesItem]
            public var name: Swift.String
            public init(columns v_columns: [ColumnsItem], indexes v_indexes: [IndexesItem], name v_name: Swift.String) {
                self.columns = v_columns
                self.indexes = v_indexes
                self.name = v_name
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case columns = "columns"
                case indexes = "indexes"
                case name = "name"
            }
            public struct ColumnsItem: Odin.RawModel {
                /// the expression
                public var `default`: Swift.String?
                public var name: Swift.String
                public var notnull: Swift.Bool
                /// its place in the primary key, from 1; else 0
                public var pk: Swift.Int
                public var type: Swift.String
                public init(`default` v_default: Swift.String?, name v_name: Swift.String, notnull v_notnull: Swift.Bool, pk v_pk: Swift.Int, type v_type: Swift.String) {
                    self.`default` = v_default
                    self.name = v_name
                    self.notnull = v_notnull
                    self.pk = v_pk
                    self.type = v_type
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case `default` = "default"
                    case name = "name"
                    case notnull = "notnull"
                    case pk = "pk"
                    case type = "type"
                }
                public func encode(to encoder: any Swift.Encoder) throws {
                    var c = encoder.container(keyedBy: CodingKeys.self)
                    try c.encode(`default`, forKey: .`default`)
                    try c.encode(name, forKey: .name)
                    try c.encode(notnull, forKey: .notnull)
                    try c.encode(pk, forKey: .pk)
                    try c.encode(type, forKey: .type)
                }
            }
            public struct IndexesItem: Odin.RawModel {
                /// null where it is an expression
                public var columns: [Swift.String?]
                public var name: Swift.String
                public var unique: Swift.Bool
                public init(columns v_columns: [Swift.String?], name v_name: Swift.String, unique v_unique: Swift.Bool) {
                    self.columns = v_columns
                    self.name = v_name
                    self.unique = v_unique
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case columns = "columns"
                    case name = "name"
                    case unique = "unique"
                }
            }
        }
    }

    public struct SqlStatement: Odin.RawModel {
        /// one value for each place
        public var params: [MuninnRaw.SqlValue?]?
        /// one statement
        public var sql: Swift.String
        public init(params v_params: [MuninnRaw.SqlValue?]? = nil, sql v_sql: Swift.String) {
            self.params = v_params
            self.sql = v_sql
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case params = "params"
            case sql = "sql"
        }
    }

    /// null, a number, a text, or a blob as {"$blob": "<base64>"}. In an answer an integer beyond 2^53 is a text, and an endless number is Infinity or -Infinity.
    public enum SqlValue: Odin.RawModel {
        case number(Swift.Double)
        case string(Swift.String)
        case option3(SqlValue3)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (Swift.Double).init(from: decoder) { self = .number(v); return }
            if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
            if let v = try? (SqlValue3).init(from: decoder) { self = .option3(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .number(let v): try v.encode(to: encoder)
            case .string(let v): try v.encode(to: encoder)
            case .option3(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
        public struct SqlValue3: Odin.RawModel {
            public var blob: Swift.String
            public init(blob v_blob: Swift.String) {
                self.blob = v_blob
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case blob = "$blob"
            }
        }
    }

    /// Keys of 1 to 128 bytes without quotation marks, backslashes and control characters; at most 4 KB as JSON.
    public typealias Tags = [Swift.String: TagsElementValue]
    public enum TagsElementValue: Odin.RawModel {
        case string(Swift.String)
        case number(Swift.Double)
        case boolean(Swift.Bool)
        /// Something this version of the library does not know.
        case other(Odin.JSONValue)
        public init(from decoder: any Swift.Decoder) throws {
            if let v = try? (Swift.String).init(from: decoder) { self = .string(v); return }
            if let v = try? (Swift.Double).init(from: decoder) { self = .number(v); return }
            if let v = try? (Swift.Bool).init(from: decoder) { self = .boolean(v); return }
            self = .other(try Odin.JSONValue(from: decoder))
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            switch self {
            case .string(let v): try v.encode(to: encoder)
            case .number(let v): try v.encode(to: encoder)
            case .boolean(let v): try v.encode(to: encoder)
            case .other(let v): try v.encode(to: encoder)
            }
        }
    }

    public struct Template: Odin.RawModel {
        public var createdAt: Swift.String
        public var `for`: For
        public var id: Swift.String
        /// a space was made from it, or was about to be; it cannot be deleted
        public var inUse: Swift.Bool
        public var isDefault: Swift.Bool
        public var name: Swift.String
        public var updatedAt: Swift.String
        /// of the row, for a change
        public var version: Swift.Int
        public var versions: [MuninnRaw.TemplateVersion]
        public init(createdAt v_createdAt: Swift.String, `for` v_for: For, id v_id: Swift.String, inUse v_inUse: Swift.Bool, isDefault v_isDefault: Swift.Bool, name v_name: Swift.String, updatedAt v_updatedAt: Swift.String, version v_version: Swift.Int, versions v_versions: [MuninnRaw.TemplateVersion]) {
            self.createdAt = v_createdAt
            self.`for` = v_for
            self.id = v_id
            self.inUse = v_inUse
            self.isDefault = v_isDefault
            self.name = v_name
            self.updatedAt = v_updatedAt
            self.version = v_version
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case createdAt = "created_at"
            case `for` = "for"
            case id = "id"
            case inUse = "in_use"
            case isDefault = "is_default"
            case name = "name"
            case updatedAt = "updated_at"
            case version = "version"
            case versions = "versions"
        }
        public struct For: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let shared = Self(rawValue: "shared")
        }
    }

    public struct TemplateChange: Odin.RawModel {
        public var isDefault: Swift.Bool?
        public var name: Swift.String?
        public var version: Swift.Int
        public init(isDefault v_isDefault: Swift.Bool? = nil, name v_name: Swift.String? = nil, version v_version: Swift.Int) {
            self.isDefault = v_isDefault
            self.name = v_name
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case isDefault = "is_default"
            case name = "name"
            case version = "version"
        }
    }

    /// A path by the rules of files, and exactly one of note, table, collection and folder.
    public struct TemplateItem: Odin.RawModel {
        /// embed, or a dimension of 1 to 4096
        public var collection: Collection?
        public var folder: Swift.Bool?
        public var note: Swift.String?
        /// of a note it ends .md, of a table .db or .sqlite
        public var path: Swift.String
        /// SQL statements by the rules of sql/exec, run on an empty file
        public var table: [Swift.String]?
        public init(collection v_collection: Collection? = nil, folder v_folder: Swift.Bool? = nil, note v_note: Swift.String? = nil, path v_path: Swift.String, table v_table: [Swift.String]? = nil) {
            self.collection = v_collection
            self.folder = v_folder
            self.note = v_note
            self.path = v_path
            self.table = v_table
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case collection = "collection"
            case folder = "folder"
            case note = "note"
            case path = "path"
            case table = "table"
        }
        /// embed, or a dimension of 1 to 4096
        public struct Collection: Odin.RawModel {
            public var dimension: Swift.Int?
            public var distance: Distance?
            public var embed: Swift.Bool?
            public init(dimension v_dimension: Swift.Int? = nil, distance v_distance: Distance? = nil, embed v_embed: Swift.Bool? = nil) {
                self.dimension = v_dimension
                self.distance = v_distance
                self.embed = v_embed
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case dimension = "dimension"
                case distance = "distance"
                case embed = "embed"
            }
            public struct Distance: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let cosine = Self(rawValue: "cosine")
                public static let dot = Self(rawValue: "dot")
                public static let l2 = Self(rawValue: "l2")
            }
        }
    }

    public struct TemplateList: Odin.RawModel {
        public var templates: [MuninnRaw.Template]
        public init(templates v_templates: [MuninnRaw.Template]) {
            self.templates = v_templates
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case templates = "templates"
        }
    }

    public struct TemplateRequest: Odin.RawModel {
        public var `for`: For
        public var isDefault: Swift.Bool?
        public var items: [MuninnRaw.TemplateItem]
        public var name: Swift.String
        public init(`for` v_for: For, isDefault v_isDefault: Swift.Bool? = nil, items v_items: [MuninnRaw.TemplateItem], name v_name: Swift.String) {
            self.`for` = v_for
            self.isDefault = v_isDefault
            self.items = v_items
            self.name = v_name
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case `for` = "for"
            case isDefault = "is_default"
            case items = "items"
            case name = "name"
        }
        public struct For: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let user = Self(rawValue: "user")
            public static let shared = Self(rawValue: "shared")
        }
    }

    public struct TemplateStep: Odin.RawModel {
        public var dimension: Swift.Int?
        public var distance: Distance?
        public var embed: Swift.Bool?
        /// of embed: the name whose dimension was learned when the version was made
        public var embedName: Swift.String?
        public var path: Swift.String
        /// of a table
        public var statements: [Swift.String]?
        public var step: Step
        /// of a note
        public var text: Swift.String?
        public init(dimension v_dimension: Swift.Int? = nil, distance v_distance: Distance? = nil, embed v_embed: Swift.Bool? = nil, embedName v_embedName: Swift.String? = nil, path v_path: Swift.String, statements v_statements: [Swift.String]? = nil, step v_step: Step, text v_text: Swift.String? = nil) {
            self.dimension = v_dimension
            self.distance = v_distance
            self.embed = v_embed
            self.embedName = v_embedName
            self.path = v_path
            self.statements = v_statements
            self.step = v_step
            self.text = v_text
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case dimension = "dimension"
            case distance = "distance"
            case embed = "embed"
            case embedName = "embed_name"
            case path = "path"
            case statements = "statements"
            case step = "step"
            case text = "text"
        }
        public struct Distance: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let cosine = Self(rawValue: "cosine")
            public static let dot = Self(rawValue: "dot")
            public static let l2 = Self(rawValue: "l2")
        }
        public struct Step: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let note = Self(rawValue: "note")
            public static let table = Self(rawValue: "table")
            public static let collection = Self(rawValue: "collection")
            public static let folder = Self(rawValue: "folder")
        }
    }

    public struct TemplateVersion: Odin.RawModel {
        public var activatedAt: Swift.String?
        public var madeAt: Swift.String
        public var madeBy: Swift.String
        public var spacesDone: Swift.Int
        public var spacesFailed: Swift.Int
        /// active: new spaces start from the newest of these
        public var state: Swift.String
        /// only from the route of one template
        public var steps: [MuninnRaw.TemplateStep]?
        public var version: Swift.Int
        public init(activatedAt v_activatedAt: Swift.String?, madeAt v_madeAt: Swift.String, madeBy v_madeBy: Swift.String, spacesDone v_spacesDone: Swift.Int, spacesFailed v_spacesFailed: Swift.Int, state v_state: Swift.String, steps v_steps: [MuninnRaw.TemplateStep]? = nil, version v_version: Swift.Int) {
            self.activatedAt = v_activatedAt
            self.madeAt = v_madeAt
            self.madeBy = v_madeBy
            self.spacesDone = v_spacesDone
            self.spacesFailed = v_spacesFailed
            self.state = v_state
            self.steps = v_steps
            self.version = v_version
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case activatedAt = "activated_at"
            case madeAt = "made_at"
            case madeBy = "made_by"
            case spacesDone = "spaces_done"
            case spacesFailed = "spaces_failed"
            case state = "state"
            case steps = "steps"
            case version = "version"
        }
        public func encode(to encoder: any Swift.Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(activatedAt, forKey: .activatedAt)
            try c.encode(madeAt, forKey: .madeAt)
            try c.encode(madeBy, forKey: .madeBy)
            try c.encode(spacesDone, forKey: .spacesDone)
            try c.encode(spacesFailed, forKey: .spacesFailed)
            try c.encode(state, forKey: .state)
            try c.encodeIfPresent(steps, forKey: .steps)
            try c.encode(version, forKey: .version)
        }
    }

    public struct TryTemplateVersionAnswer: Odin.RawModel {
        public var changes: [ChangesItem]?
        public init(changes v_changes: [ChangesItem]? = nil) {
            self.changes = v_changes
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case changes = "changes"
        }
        public struct ChangesItem: Odin.RawModel {
            public var from: Swift.String?
            public var op: Swift.String?
            public var path: Swift.String?
            public init(from v_from: Swift.String? = nil, op v_op: Swift.String? = nil, path v_path: Swift.String? = nil) {
                self.from = v_from
                self.op = v_op
                self.path = v_path
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case from = "from"
                case op = "op"
                case path = "path"
            }
        }
    }

    public struct TryTemplateVersionBody: Odin.RawModel {
        public var space: Swift.String
        public init(space v_space: Swift.String) {
            self.space = v_space
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case space = "space"
        }
    }

    /// As many numbers as the dimension says, each one that a 32-bit float can hold.
    public typealias Vector = [Swift.Double]

    public struct VersionList: Odin.RawModel {
        public var versions: [VersionsItem]
        public init(versions v_versions: [VersionsItem]) {
            self.versions = v_versions
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case versions = "versions"
        }
        public struct VersionsItem: Odin.RawModel {
            public var at: Swift.String
            public var author: Swift.String
            public var commit: Swift.Int
            public var size: Swift.Int
            public var version: Swift.Int
            public init(at v_at: Swift.String, author v_author: Swift.String, commit v_commit: Swift.Int, size v_size: Swift.Int, version v_version: Swift.Int) {
                self.at = v_at
                self.author = v_author
                self.commit = v_commit
                self.size = v_size
                self.version = v_version
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case at = "at"
                case author = "author"
                case commit = "commit"
                case size = "size"
                case version = "version"
            }
        }
    }

    public struct View: Odin.RawModel {
        public var canEdit: Swift.Bool
        public var config: MuninnRaw.ViewConfig
        public var description: MuninnRaw.LanguageTexts
        public var icon: Swift.String
        public var id: Swift.String
        public var kind: Kind
        public var minTemplateVersion: Swift.Int
        public var position: Swift.Int
        public var source: MuninnRaw.ViewSource
        public var title: MuninnRaw.LanguageTexts
        public init(canEdit v_canEdit: Swift.Bool, config v_config: MuninnRaw.ViewConfig, description v_description: MuninnRaw.LanguageTexts, icon v_icon: Swift.String, id v_id: Swift.String, kind v_kind: Kind, minTemplateVersion v_minTemplateVersion: Swift.Int, position v_position: Swift.Int, source v_source: MuninnRaw.ViewSource, title v_title: MuninnRaw.LanguageTexts) {
            self.canEdit = v_canEdit
            self.config = v_config
            self.description = v_description
            self.icon = v_icon
            self.id = v_id
            self.kind = v_kind
            self.minTemplateVersion = v_minTemplateVersion
            self.position = v_position
            self.source = v_source
            self.title = v_title
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case canEdit = "can_edit"
            case config = "config"
            case description = "description"
            case icon = "icon"
            case id = "id"
            case kind = "kind"
            case minTemplateVersion = "min_template_version"
            case position = "position"
            case source = "source"
            case title = "title"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let notes = Self(rawValue: "notes")
            public static let table = Self(rawValue: "table")
            public static let form = Self(rawValue: "form")
            public static let memory = Self(rawValue: "memory")
            public static let files = Self(rawValue: "files")
        }
    }

    public struct ViewChange: Odin.RawModel {
        public var canEdit: Swift.Bool?
        public var config: MuninnRaw.ViewConfig?
        public var description: MuninnRaw.LanguageTexts?
        public var enabled: Swift.Bool?
        public var icon: Swift.String?
        public var kind: Kind?
        public var minTemplateVersion: Swift.Int?
        public var source: MuninnRaw.ViewSource?
        public var title: MuninnRaw.LanguageTexts?
        public var version: Swift.Int
        /// all, or ids of groups; an empty list is nobody
        public var visibleTo: VisibleTo?
        public init(canEdit v_canEdit: Swift.Bool? = nil, config v_config: MuninnRaw.ViewConfig? = nil, description v_description: MuninnRaw.LanguageTexts? = nil, enabled v_enabled: Swift.Bool? = nil, icon v_icon: Swift.String? = nil, kind v_kind: Kind? = nil, minTemplateVersion v_minTemplateVersion: Swift.Int? = nil, source v_source: MuninnRaw.ViewSource? = nil, title v_title: MuninnRaw.LanguageTexts? = nil, version v_version: Swift.Int, visibleTo v_visibleTo: VisibleTo? = nil) {
            self.canEdit = v_canEdit
            self.config = v_config
            self.description = v_description
            self.enabled = v_enabled
            self.icon = v_icon
            self.kind = v_kind
            self.minTemplateVersion = v_minTemplateVersion
            self.source = v_source
            self.title = v_title
            self.version = v_version
            self.visibleTo = v_visibleTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case canEdit = "can_edit"
            case config = "config"
            case description = "description"
            case enabled = "enabled"
            case icon = "icon"
            case kind = "kind"
            case minTemplateVersion = "min_template_version"
            case source = "source"
            case title = "title"
            case version = "version"
            case visibleTo = "visible_to"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let notes = Self(rawValue: "notes")
            public static let table = Self(rawValue: "table")
            public static let form = Self(rawValue: "form")
            public static let memory = Self(rawValue: "memory")
            public static let files = Self(rawValue: "files")
        }
        /// all, or ids of groups; an empty list is nobody
        public enum VisibleTo: Odin.RawModel {
            case option1(VisibleTo1)
            case option2([Swift.String])
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (VisibleTo1).init(from: decoder) { self = .option1(v); return }
                if let v = try? ([Swift.String]).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct VisibleTo1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let all = Self(rawValue: "all")
            }
        }
    }

    public struct ViewColumn: Odin.RawModel {
        /// needed for choice and many_choices
        public var choices: [ChoicesItem]?
        public var inList: Swift.Bool?
        public var input: Input
        public var label: MuninnRaw.LanguageTexts
        /// a column of the table
        public var name: Swift.String
        public var readOnly: Swift.Bool?
        public var required: Swift.Bool?
        public init(choices v_choices: [ChoicesItem]? = nil, inList v_inList: Swift.Bool? = nil, input v_input: Input, label v_label: MuninnRaw.LanguageTexts, name v_name: Swift.String, readOnly v_readOnly: Swift.Bool? = nil, required v_required: Swift.Bool? = nil) {
            self.choices = v_choices
            self.inList = v_inList
            self.input = v_input
            self.label = v_label
            self.name = v_name
            self.readOnly = v_readOnly
            self.required = v_required
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case choices = "choices"
            case inList = "in_list"
            case input = "input"
            case label = "label"
            case name = "name"
            case readOnly = "read_only"
            case required = "required"
        }
        public struct ChoicesItem: Odin.RawModel {
            public var label: MuninnRaw.LanguageTexts
            public var value: Swift.String
            public init(label v_label: MuninnRaw.LanguageTexts, value v_value: Swift.String) {
                self.label = v_label
                self.value = v_value
            }
            enum CodingKeys: Swift.String, Swift.CodingKey {
                case label = "label"
                case value = "value"
            }
        }
        public struct Input: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let text = Self(rawValue: "text")
            public static let longText = Self(rawValue: "long_text")
            public static let number = Self(rawValue: "number")
            public static let money = Self(rawValue: "money")
            public static let date = Self(rawValue: "date")
            public static let time = Self(rawValue: "time")
            public static let dateTime = Self(rawValue: "date_time")
            public static let yesNo = Self(rawValue: "yes_no")
            public static let choice = Self(rawValue: "choice")
            public static let manyChoices = Self(rawValue: "many_choices")
            public static let email = Self(rawValue: "email")
            public static let phone = Self(rawValue: "phone")
            public static let link = Self(rawValue: "link")
            public static let file = Self(rawValue: "file")
        }
    }

    /// Each field belongs to some kinds, and another kind refuses it. notes: sort (name or changed), subfolders, starter. files: types, max_mb, subfolders. table: columns (needed), sort {column, dir}, page_size, key. form: columns (needed), key. memory: kinds, labels, group_by, can_add. key is the column that names a row; without it, rowid.
    public struct ViewConfig: Odin.RawModel {
        public var canAdd: Swift.Bool?
        public var columns: [MuninnRaw.ViewColumn]?
        public var groupBy: GroupBy?
        public var key: Swift.String?
        public var kinds: [Swift.String]?
        public var labels: [Swift.String: MuninnRaw.LanguageTexts]?
        public var maxMb: Swift.Int?
        public var pageSize: Swift.Int?
        /// notes: name or changed; table: {column, dir}
        public var sort: Sort?
        public var starter: Swift.String?
        public var subfolders: Swift.Bool?
        /// media types, such as image/* or application/pdf
        public var types: [Swift.String]?
        public init(canAdd v_canAdd: Swift.Bool? = nil, columns v_columns: [MuninnRaw.ViewColumn]? = nil, groupBy v_groupBy: GroupBy? = nil, key v_key: Swift.String? = nil, kinds v_kinds: [Swift.String]? = nil, labels v_labels: [Swift.String: MuninnRaw.LanguageTexts]? = nil, maxMb v_maxMb: Swift.Int? = nil, pageSize v_pageSize: Swift.Int? = nil, sort v_sort: Sort? = nil, starter v_starter: Swift.String? = nil, subfolders v_subfolders: Swift.Bool? = nil, types v_types: [Swift.String]? = nil) {
            self.canAdd = v_canAdd
            self.columns = v_columns
            self.groupBy = v_groupBy
            self.key = v_key
            self.kinds = v_kinds
            self.labels = v_labels
            self.maxMb = v_maxMb
            self.pageSize = v_pageSize
            self.sort = v_sort
            self.starter = v_starter
            self.subfolders = v_subfolders
            self.types = v_types
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case canAdd = "can_add"
            case columns = "columns"
            case groupBy = "group_by"
            case key = "key"
            case kinds = "kinds"
            case labels = "labels"
            case maxMb = "max_mb"
            case pageSize = "page_size"
            case sort = "sort"
            case starter = "starter"
            case subfolders = "subfolders"
            case types = "types"
        }
        public struct GroupBy: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let kind = Self(rawValue: "kind")
            public static let month = Self(rawValue: "month")
        }
        /// notes: name or changed; table: {column, dir}
        public enum Sort: Odin.RawModel {
            case option1(Sort1)
            case option2(Sort2)
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Sort1).init(from: decoder) { self = .option1(v); return }
                if let v = try? (Sort2).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct Sort1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let name = Self(rawValue: "name")
                public static let changed = Self(rawValue: "changed")
            }
            public struct Sort2: Odin.RawModel {
                public var column: Swift.String
                public var dir: Dir
                public init(column v_column: Swift.String, dir v_dir: Dir) {
                    self.column = v_column
                    self.dir = v_dir
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case column = "column"
                    case dir = "dir"
                }
                public struct Dir: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                    public var rawValue: Swift.String
                    public init(rawValue: Swift.String) { self.rawValue = rawValue }
                    public static let asc = Self(rawValue: "asc")
                    public static let desc = Self(rawValue: "desc")
                }
            }
        }
    }

    public struct ViewList: Odin.RawModel {
        public var views: [MuninnRaw.View]
        public init(views v_views: [MuninnRaw.View]) {
            self.views = v_views
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case views = "views"
        }
    }

    public struct ViewNew: Odin.RawModel {
        public var canEdit: Swift.Bool?
        public var config: MuninnRaw.ViewConfig?
        public var description: MuninnRaw.LanguageTexts?
        public var enabled: Swift.Bool?
        public var icon: Swift.String?
        public var kind: Kind
        public var minTemplateVersion: Swift.Int?
        public var source: MuninnRaw.ViewSource
        public var title: MuninnRaw.LanguageTexts
        /// all, or ids of groups; an empty list is nobody
        public var visibleTo: VisibleTo?
        public init(canEdit v_canEdit: Swift.Bool? = nil, config v_config: MuninnRaw.ViewConfig? = nil, description v_description: MuninnRaw.LanguageTexts? = nil, enabled v_enabled: Swift.Bool? = nil, icon v_icon: Swift.String? = nil, kind v_kind: Kind, minTemplateVersion v_minTemplateVersion: Swift.Int? = nil, source v_source: MuninnRaw.ViewSource, title v_title: MuninnRaw.LanguageTexts, visibleTo v_visibleTo: VisibleTo? = nil) {
            self.canEdit = v_canEdit
            self.config = v_config
            self.description = v_description
            self.enabled = v_enabled
            self.icon = v_icon
            self.kind = v_kind
            self.minTemplateVersion = v_minTemplateVersion
            self.source = v_source
            self.title = v_title
            self.visibleTo = v_visibleTo
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case canEdit = "can_edit"
            case config = "config"
            case description = "description"
            case enabled = "enabled"
            case icon = "icon"
            case kind = "kind"
            case minTemplateVersion = "min_template_version"
            case source = "source"
            case title = "title"
            case visibleTo = "visible_to"
        }
        public struct Kind: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
            public var rawValue: Swift.String
            public init(rawValue: Swift.String) { self.rawValue = rawValue }
            public static let notes = Self(rawValue: "notes")
            public static let table = Self(rawValue: "table")
            public static let form = Self(rawValue: "form")
            public static let memory = Self(rawValue: "memory")
            public static let files = Self(rawValue: "files")
        }
        /// all, or ids of groups; an empty list is nobody
        public enum VisibleTo: Odin.RawModel {
            case option1(VisibleTo1)
            case option2([Swift.String])
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (VisibleTo1).init(from: decoder) { self = .option1(v); return }
                if let v = try? ([Swift.String]).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct VisibleTo1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let all = Self(rawValue: "all")
            }
        }
    }

    /// notes and files: {space?, folder}. table: {space?, file, table}. form: {space?, file, table, row}. memory: {}. Without space it is the user's own space.
    public struct ViewSource: Odin.RawModel {
        public var file: Swift.String?
        public var folder: Swift.String?
        public var row: Row?
        /// a spc_ id
        public var space: Swift.String?
        public var table: Swift.String?
        public init(file v_file: Swift.String? = nil, folder v_folder: Swift.String? = nil, row v_row: Row? = nil, space v_space: Swift.String? = nil, table v_table: Swift.String? = nil) {
            self.file = v_file
            self.folder = v_folder
            self.row = v_row
            self.space = v_space
            self.table = v_table
        }
        enum CodingKeys: Swift.String, Swift.CodingKey {
            case file = "file"
            case folder = "folder"
            case row = "row"
            case space = "space"
            case table = "table"
        }
        public enum Row: Odin.RawModel {
            case option1(Row1)
            case option2(Row2)
            /// Something this version of the library does not know.
            case other(Odin.JSONValue)
            public init(from decoder: any Swift.Decoder) throws {
                if let v = try? (Row1).init(from: decoder) { self = .option1(v); return }
                if let v = try? (Row2).init(from: decoder) { self = .option2(v); return }
                self = .other(try Odin.JSONValue(from: decoder))
            }
            public func encode(to encoder: any Swift.Encoder) throws {
                switch self {
                case .option1(let v): try v.encode(to: encoder)
                case .option2(let v): try v.encode(to: encoder)
                case .other(let v): try v.encode(to: encoder)
                }
            }
            public struct Row1: Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {
                public var rawValue: Swift.String
                public init(rawValue: Swift.String) { self.rawValue = rawValue }
                public static let first = Self(rawValue: "first")
            }
            public struct Row2: Odin.RawModel {
                public var key: Swift.String
                public init(key v_key: Swift.String) {
                    self.key = v_key
                }
                enum CodingKeys: Swift.String, Swift.CodingKey {
                    case key = "key"
                }
            }
        }
    }

    /// The user answers yes or no.
    /// A yes names the hours the user was shown, as the list of requests gives them, and holds that long. Without them, or outside 1 to 168, 400 invalid_request with field hours. When muninn.members.consent_hours gives another number by now, 409 version_conflict with details hours, and nothing is changed. A no ignores hours. A given answer is not changed (409 version_conflict).
    public static func answerMySpaceAccessRequest(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: AnswerMySpaceAccessRequestBody) async throws -> MuninnRaw.AccessRequest {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/me/access/requests/\(try Odin.PathValue.encode(p_id))/answer")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.AccessRequest).self)
    }

    /// Bring every space of the template up to the active version.
    public static func catchUpTemplate(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/catch-up")
        _ = try await http.send(request)
    }

    /// Change a shared space.
    /// For a member, or a key, with muninn.shared.manage. version is the version of the row that was read; another is 409 version_conflict with the version. A field that is left out stays. The rules of making one hold.
    /// - id:
    /// a spc_ id
    public static func changeSharedSpace(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: MuninnRaw.SharedSpaceRequest) async throws -> MuninnRaw.SharedSpace {
        var request = Odin.RawRequest(method: "PATCH", path: "/muninn/v1/admin/shared/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.SharedSpace).self)
    }

    /// Change an item.
    /// A new version of its note. What is not said stays. base is the version that the change is made from: 409 version_conflict when it is not the newest.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - id:
    /// a mem_ id
    public static func changeSpaceMemory(over http: any Odin.RawHTTP, space p_space: Swift.String, id p_id: Swift.String, body p_body: MuninnRaw.MemoryChange) async throws -> MuninnRaw.MemoryItem {
        var request = Odin.RawRequest(method: "PATCH", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.MemoryItem).self)
    }

    /// Rename a template, or make it the default or not.
    /// For a member, or a key, with muninn.config.write. version is the version of the row that was read; another is 409 version_conflict with the version. What a version holds never changes.
    /// - id:
    /// a tpl_ id
    public static func changeTemplate(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: MuninnRaw.TemplateChange) async throws -> MuninnRaw.Template {
        var request = Odin.RawRequest(method: "PATCH", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.Template).self)
    }

    /// Write the steps of a draft.
    /// For a member, or a key, with muninn.config.write.
    public static func changeTemplateVersion(over http: any Odin.RawHTTP, id p_id: Swift.String, n p_n: Swift.String, body p_body: ChangeTemplateVersionBody) async throws -> ChangeTemplateVersionAnswer {
        var request = Odin.RawRequest(method: "PATCH", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions/\(try Odin.PathValue.encode(p_n))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((ChangeTemplateVersionAnswer).self)
    }

    /// Changes a section.
    /// Members with muninn.config.write. version is the one that was read (else 409 version_conflict with details version). A field left out stays. The result is checked as a new section is.
    public static func changeView(over http: any Odin.RawHTTP, id p_id: Swift.String, body p_body: MuninnRaw.ViewChange) async throws -> MuninnRaw.AdminView {
        var request = Odin.RawRequest(method: "PATCH", path: "/muninn/v1/admin/views/\(try Odin.PathValue.encode(p_id))")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.AdminView).self)
    }

    /// Make a shared space.
    /// For a member, or a key, with muninn.shared.manage. name and read are needed. A name that is taken is 409 version_conflict. While another request makes a space of that name it is 503 store_unavailable with reason busy. A group that is not there, or a group that may write and not read, is 400 invalid_request with field, reason and groups. While Muninn cannot tell which groups there are, a list that names groups is 503 store_unavailable. At most 1,000 that are not removed: one more is 400 invalid_request with reason too_many and max. After another error the same request a little later finishes what was begun.
    public static func createSharedSpace(over http: any Odin.RawHTTP, body p_body: MuninnRaw.SharedSpaceRequest) async throws -> MuninnRaw.SharedSpace {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/shared")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.SharedSpace).self)
    }

    /// A member with muninn.content.read asks to see a user's content (consent only).
    /// One request is open per member and user; asking again gives it. After a no, 429 rate_limited with Retry-After for 24 hours. Takes Idempotency-Key. A member's own sign-in only.
    public static func createSpaceAccessRequest(over http: any Odin.RawHTTP, user p_user: Swift.String, body p_body: CreateSpaceAccessRequestBody) async throws -> MuninnRaw.AccessRequest {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_user))/access/requests")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.AccessRequest).self)
    }

    /// Make a collection.
    /// Its folder is the path with .vec behind it, and no caller writes there. The dimension and the distance never change. A path that is taken is 409 version_conflict. 413 space_full with the reason collections at 1,000 of them in the space. With embed true Muninn makes the vectors: 409 embed_unavailable without an embedding name, and 503 store_unavailable when it does not answer.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - idempotencyKey:
    /// a repeated request with it gets the first answer, for 24 hours
    public static func createSpaceCollection(over http: any Odin.RawHTTP, space p_space: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.CollectionCreate) async throws -> MuninnRaw.Collection {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.Collection).self)
    }

    /// Put items into a collection.
    /// All of them in one commit, or none. An item with a known id replaces the old one with everything it had. 400 dimension_mismatch names the item by its place, from 0, and the dimension. 413 space_full with the reason collection past muninn.vectors.max_items, and without a reason when the space is full. 413 segments_full when it would be the 1,000th write that is not merged yet: writes are merged in the background, so try again later, and send many items at once. The body is at most 32 MB.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - collection:
    /// a col_ id
    /// - idempotencyKey:
    /// a repeated request with it gets the first answer, for 24 hours
    public static func createSpaceCollectionItem(over http: any Odin.RawHTTP, space p_space: Swift.String, collection p_collection: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.ItemsPut) async throws -> CreateSpaceCollectionItemAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections/\(try Odin.PathValue.encode(p_collection))/items", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateSpaceCollectionItemAnswer).self)
    }

    /// Several changes, all or nothing.
    /// The part changes first, then exactly one part for each put, in the order of the list, each as long as its size. At most 100 changes. A part that is missing, extra, out of order, longer or shorter than its size, or a list over 256 KB or over 100 changes, is 400 invalid_request. A base that is not the newest version is 409 version_conflict with details.file and details.version. 413 file_too_large (muninn.file.max_mb) and 413 space_full (muninn.space.max_mb or muninn.shared.max_mb) are answered from the declared length, and nothing of a refused body is kept.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit; another request under it is 409 idempotency_conflict
    /// - parts: the files, sent after the fields in this order.
    public static func createSpaceCommit(over http: any Odin.RawHTTP, space p_space: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateSpaceCommitBody, parts p_parts: [Odin.RawPart] = []) async throws -> MuninnRaw.CommitResult {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/commits", headers: headers, idempotent: true)
        var parts: [Odin.RawPart] = []
        parts.append(try Odin.RawPart(name: "changes", json: p_body.changes))
        request.body = try Odin.RawBody.parts(parts + p_parts)
        return try await http.send(request).json((MuninnRaw.CommitResult).self)
    }

    /// Make a table file.
    /// Empty, or with what the statements make. A path that is taken is 409 version_conflict.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit and the file as it is now, or 404 file_not_found when it was removed; another request under it is 409 idempotency_conflict
    public static func createSpaceSql(over http: any Odin.RawHTTP, space p_space: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.SqlCreate) async throws -> MuninnRaw.FileWritten {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/sql/create", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.FileWritten).self)
    }

    /// Make a template.
    /// For a member, or a key, with muninn.config.write. The items become version 1, which is active at once and never changes. Everything is tried first: a refused item is 400 invalid_request with step (its place, from 0), reason and, for a statement, statement (its place). At most 50 items, 100 statements, 1 MiB as stored, and 4 MiB of tables. A statement may not call the clock, chance or what counts changes (CURRENT_TIMESTAMP, date, random, changes and the like), nor put it into a default, check, generated column, index, trigger or view: reason not_allowed. All tables together may take 2 seconds, or a fifth of muninn.sql.exec_ms if that is less: else reason sql_timeout with took_ms and max_ms. embed is 409 embed_unavailable without an embedding name. A name that is taken is 409 version_conflict. is_default takes the place of the default before it. The answer leaves the steps out.
    /// - idempotencyKey:
    /// a repeat with the same key gives the first answer
    public static func createTemplate(over http: any Odin.RawHTTP, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.TemplateRequest) async throws -> MuninnRaw.Template {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.Template).self)
    }

    /// A new draft. A template has one at a time.
    /// For a member, or a key, with muninn.config.write. A step is folder, note, table, collection, sql (path, statements, unless) or move (from, to). No step drops or deletes; a refused one is 400 invalid_request with step and reason.
    /// - idempotencyKey:
    /// a repeat within 24 hours gets the first answer; with it the answer leaves out the steps
    public static func createTemplateVersion(over http: any Odin.RawHTTP, id p_id: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: CreateTemplateVersionBody) async throws -> CreateTemplateVersionAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((CreateTemplateVersionAnswer).self)
    }

    /// Makes a section, at the end.
    /// Members with muninn.config.write, signed in themselves. 400 invalid_request with details field and reason; at most 30 sections (field views, reason too_many, max 30). A table, form, folder or column must be in the newest active version of the default user template; with source.space, in that shared space, which the caller must be able to read.
    public static func createView(over http: any Odin.RawHTTP, body p_body: MuninnRaw.ViewNew) async throws -> MuninnRaw.AdminView {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/views")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.AdminView).self)
    }

    /// The user ends what that member may see, at once.
    /// Ends every grant of the member of this request for this user.
    public static func deleteMySpaceAccessGrant(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/spaces/me/access/grants/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Remove a shared space.
    /// For a member, or a key, with muninn.shared.manage. From then on nobody reaches it and its content cannot be read; the objects are removed later. A repeat does no harm. After an error the space is removed or unchanged, and Muninn finishes a removal that was begun.
    /// - id:
    /// a spc_ id
    public static func deleteSharedSpace(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/admin/shared/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Delete a collection with everything in it.
    /// There is no trash for it. After 503 nobody finds the collection any more, or it is whole; the same request finishes the work.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - collection:
    /// a col_ id, or path: and the path, percent-encoded with its slashes: the way to delete a damaged collection
    /// - idempotencyKey:
    /// a repeat within 24 hours gets the first answer, finishes a removal that broke off, and leaves alone a collection that was made at the path since
    public static func deleteSpaceCollection(over http: any Odin.RawHTTP, space p_space: Swift.String, collection p_collection: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil) async throws -> DeleteSpaceCollectionAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections/\(try Odin.PathValue.encode(p_collection))", headers: headers, idempotent: true)
        return try await http.send(request).json((DeleteSpaceCollectionAnswer).self)
    }

    /// Delete items by their ids, or by their tags.
    /// An id that is not there is passed over. When there is nothing to delete nothing is written, and commit is the newest one. It works in a full space too. 400 invalid_request with the reason too_many when a filter finds more than one commit takes: nothing is deleted, and a narrower filter or ids go on. 413 segments_full past 1,099 writes.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - collection:
    /// a col_ id
    /// - idempotencyKey:
    /// a repeat within 24 hours deletes nothing more and gets the first answer; deleted is null when only the commit is known any more
    public static func deleteSpaceCollectionItems(over http: any Odin.RawHTTP, space p_space: Swift.String, collection p_collection: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.ItemsDelete) async throws -> DeleteSpaceCollectionItemsAnswer {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections/\(try Odin.PathValue.encode(p_collection))/items", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((DeleteSpaceCollectionItemsAnswer).self)
    }

    /// To the trash, or with purge=true gone for good.
    /// A purge commits and then removes every object of the file before the answer. A base that is not the newest version is 409 version_conflict with details.file and details.version.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    /// - odinBase:
    /// the newest version of the file as the caller knows it; 0 to make one
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit; another request under it is 409 idempotency_conflict
    public static func deleteSpaceFile(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, odinBase p_odinBase: Swift.Int, purge p_purge: DeleteSpaceFilePurge? = nil, idempotencyKey p_idempotencyKey: Swift.String? = nil) async throws -> MuninnRaw.Committed {
        var query: [Foundation.URLQueryItem] = []
        if let p_purge { query.append(Foundation.URLQueryItem(name: "purge", value: p_purge.rawValue)) }
        var headers: [Swift.String: Swift.String] = [:]
        headers["odin-base"] = Swift.String(p_odinBase)
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))", query: query, headers: headers, idempotent: true)
        return try await http.send(request).json((MuninnRaw.Committed).self)
    }

    /// Forget an item.
    /// Its note is purged with every version. This cannot be undone.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - id:
    /// a mem_ id
    /// - idempotencyKey:
    /// a repeat within 24 hours answers 204 too
    public static func deleteSpaceMemory(over http: any Odin.RawHTTP, space p_space: Swift.String, id p_id: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil) async throws {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory/\(try Odin.PathValue.encode(p_id))", headers: headers, idempotent: true)
        _ = try await http.send(request)
    }

    /// Delete a template that no space was made from.
    /// For a member, or a key, with muninn.config.write. One that a space was ever made from, or was about to be, is 409 in_use for good. A repeat does no harm.
    /// - id:
    /// a tpl_ id
    public static func deleteTemplate(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Removes a section. No data of any user is touched.
    /// Members with muninn.config.write.
    public static func deleteView(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws {
        let request = Odin.RawRequest(method: "DELETE", path: "/muninn/v1/admin/views/\(try Odin.PathValue.encode(p_id))")
        _ = try await http.send(request)
    }

    /// Change a table file.
    /// All statements in one transaction on the version base, which has to be the newest: else 409 version_conflict with the version. After an error nothing is changed; sql_refused then names the statement by its place, from 0. The values of columns whose name ends in _ref become references of the new version, where they name files that the caller may read.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - idempotencyKey:
    /// a repeat within 24 hours changes nothing again and gets the first answer; changed is null when only the commit is known any more
    public static func execSpaceSql(over http: any Odin.RawHTTP, space p_space: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.SqlExec) async throws -> MuninnRaw.SqlChanged {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/sql/exec", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.SqlChanged).self)
    }

    /// The user's record of members who opened their content, newest first.
    public static func getMySpaceAccess(over http: any Odin.RawHTTP, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.AccessRecordList {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/me/access", query: query)
        return try await http.send(request).json((MuninnRaw.AccessRecordList).self)
    }

    /// How the orders to build anew go or ended.
    /// For a member, or a key, with muninn.config.write. The newest order of each kind: what, name, dimension, state running or done, ordered_by, ordered_at, waiting (embedding, store, no_name or space_full) while it is held up, items and characters that are to be embedded (items of embedded collections and pieces of notes, characters of collections alone; counted before the first collection is paid for, then counted is true), spaces_followed, spaces_failed, and at most 100 failures with space, collection, item (the first 16 characters of the SHA-256 of its id, for one item that keeps its text and has no vector) and reason, with missing_bytes where room is missing in a full space (a collection that longer vectors would not fit is left as it is and nothing is paid for it; one that is built already waits, and goes on when there is room): key, log, damaged, space_full, too_large, memory, text_not_taken, item_without_text or other (it failed five times for a reason that is not known).
    public static func getReindex(over http: any Odin.RawHTTP) async throws -> GetReindexAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/reindex")
        return try await http.send(request).json((GetReindexAnswer).self)
    }

    /// One shared space.
    /// - id:
    /// a spc_ id
    public static func getSharedSpace(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> MuninnRaw.SharedSpace {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/shared/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((MuninnRaw.SharedSpace).self)
    }

    /// The numbers of a space.
    /// Needs no right to the content and writes no access record. As with every route that names the caller own space, the first use makes it. 503 space_not_made when its template cannot be applied: an administrator has been told, and the next request tries again. 409 space_not_opened, here and on every route of a user own space, when its key is missing although it has something: nothing is changed, and an administrator has been told.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func getSpace(over http: any Odin.RawHTTP, space p_space: Swift.String) async throws -> MuninnRaw.SpaceNumbers {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))")
        return try await http.send(request).json((MuninnRaw.SpaceNumbers).self)
    }

    /// How the member's own newest request to this user stands.
    /// For a member with muninn.content.read, signed in themselves, and only their own request. request is null when there is none. retry_after is the seconds before they may ask again after a no, else 0.
    public static func getSpaceAccessRequest(over http: any Odin.RawHTTP, user p_user: Swift.String) async throws -> GetSpaceAccessRequestAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_user))/access/requests")
        return try await http.send(request).json((GetSpaceAccessRequestAnswer).self)
    }

    /// One collection, with the number of its items.
    /// 404 file_not_found when there is none, also when it is one of another space. A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - collection:
    /// a col_ id
    public static func getSpaceCollection(over http: any Odin.RawHTTP, space p_space: Swift.String, collection p_collection: Swift.String) async throws -> MuninnRaw.Collection {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections/\(try Odin.PathValue.encode(p_collection))")
        return try await http.send(request).json((MuninnRaw.Collection).self)
    }

    /// The whole space as a compressed tar, newest versions.
    /// A PAX tar in gzip: every file that is not in the trash, without .muninn/, under its path, with the time of its version. A backslash is written %5C and a drive letter's colon %3A; a file whose name is a folder of another, or taken, has ~ and its id at the end. The files are those of the commit in the header odin-head. A fault after the first byte (a damaged or purged object, a store that fails, a consent that ended) breaks the connection: an archive that was not received to the end of its gzip stream is not whole. At most 2 archives of one caller at a time in one copy of the service; more is 429 rate_limited with Retry-After.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func getSpaceExport(over http: any Odin.RawHTTP, space p_space: Swift.String) async throws -> Foundation.Data {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/export")
        return try await http.send(request).body
    }

    /// The whole space as a compressed tar, newest versions.
    /// A PAX tar in gzip: every file that is not in the trash, without .muninn/, under its path, with the time of its version. A backslash is written %5C and a drive letter's colon %3A; a file whose name is a folder of another, or taken, has ~ and its id at the end. The files are those of the commit in the header odin-head. A fault after the first byte (a damaged or purged object, a store that fails, a consent that ended) breaks the connection: an archive that was not received to the end of its gzip stream is not whole. At most 2 archives of one caller at a time in one copy of the service; more is 429 rate_limited with Retry-After.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func getSpaceExport_stream(over http: any Odin.RawHTTP, space p_space: Swift.String) async throws -> Odin.ByteStream {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/export")
        return try await http.stream(request)
    }

    /// The bytes of a file.
    /// Streamed. HEAD answers the headers alone. Always Content-Disposition attachment, X-Content-Type-Options nosniff and Content-Security-Policy sandbox. Content-Type is one of text/plain, text/markdown, text/csv, application/json, application/pdf, image/png, image/jpeg, image/gif, image/webp, else application/octet-stream. A download that meets a damaged piece after bytes went out breaks the connection. A caller who takes nothing for 2 minutes is broken off. At most 16 downloads of one caller at a time in one copy of the service; more is 429 rate_limited with Retry-After. One byte range is honoured; several ranges or a malformed one give the whole file; If-Range takes the ETag.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    public static func getSpaceFile(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, version p_version: Swift.Int? = nil, range p_range: Swift.String? = nil) async throws -> Foundation.Data {
        var query: [Foundation.URLQueryItem] = []
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))", query: query, headers: headers)
        return try await http.send(request).body
    }

    /// What the listing says of one file, also of one in the trash.
    /// A member opening is recorded. 404 file_not_found.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    public static func getSpaceFileFacts(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String) async throws -> MuninnRaw.File {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))/facts")
        return try await http.send(request).json((MuninnRaw.File).self)
    }

    /// The bytes of a file.
    /// Streamed. HEAD answers the headers alone. Always Content-Disposition attachment, X-Content-Type-Options nosniff and Content-Security-Policy sandbox. Content-Type is one of text/plain, text/markdown, text/csv, application/json, application/pdf, image/png, image/jpeg, image/gif, image/webp, else application/octet-stream. A download that meets a damaged piece after bytes went out breaks the connection. A caller who takes nothing for 2 minutes is broken off. At most 16 downloads of one caller at a time in one copy of the service; more is 429 rate_limited with Retry-After. One byte range is honoured; several ranges or a malformed one give the whole file; If-Range takes the ETag.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    public static func getSpaceFile_stream(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, version p_version: Swift.Int? = nil, range p_range: Swift.String? = nil) async throws -> Odin.ByteStream {
        var query: [Foundation.URLQueryItem] = []
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        var headers: [Swift.String: Swift.String] = [:]
        if let p_range { headers["Range"] = p_range }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))", query: query, headers: headers)
        return try await http.stream(request)
    }

    /// One item.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - id:
    /// a mem_ id
    public static func getSpaceMemory(over http: any Odin.RawHTTP, space p_space: Swift.String, id p_id: Swift.String) async throws -> MuninnRaw.MemoryItem {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((MuninnRaw.MemoryItem).self)
    }

    /// What points at a file.
    /// From files of this space that are not in the trash, by path. A reference from another space is not listed. A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    /// - after:
    /// next_after of the page before
    /// - limit:
    /// the most referring files; each is told whole
    public static func getSpaceRefIn(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, after p_after: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.RefsIn {
        var query: [Foundation.URLQueryItem] = []
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: p_after)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/refs/\(try Odin.PathValue.encode(p_file))/in", query: query)
        return try await http.send(request).json((MuninnRaw.RefsIn).self)
    }

    /// What a file points at.
    /// The references of the newest version, in the order they are written, then the stated ones. file null without broken or hidden is a link that points at nothing. broken: the target is in the trash (file is given) or gone (file null). A target in another space the reader may not see is hidden, and nothing else of it is told, whether it is there or not. unread names what of a note was past a bound. A member opening is recorded, of this file and of the listing, and of each file of another space.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    public static func getSpaceRefOut(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String) async throws -> MuninnRaw.RefsOut {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/refs/\(try Odin.PathValue.encode(p_file))/out")
        return try await http.send(request).json((MuninnRaw.RefsOut).self)
    }

    /// Links that point at nothing.
    /// By the path of the file that holds them; a name once per file. A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - after:
    /// next_after of the page before
    /// - limit:
    /// the most referring files; each is told whole
    public static func getSpaceRefsOpen(over http: any Odin.RawHTTP, space p_space: Swift.String, after p_after: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.RefsOpen {
        var query: [Foundation.URLQueryItem] = []
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: p_after)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/refs/open", query: query)
        return try await http.send(request).json((MuninnRaw.RefsOpen).self)
    }

    /// The tables, columns and indexes of a table file.
    /// Views and the tables that SQLite keeps for itself are left out. A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or the path
    /// - version:
    /// without it the newest
    public static func getSpaceSqlSchema(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, version p_version: Swift.Int? = nil) async throws -> MuninnRaw.SqlSchema {
        var query: [Foundation.URLQueryItem] = []
        query.append(Foundation.URLQueryItem(name: "file", value: p_file))
        if let p_version { query.append(Foundation.URLQueryItem(name: "version", value: Swift.String(p_version))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/sql/schema", query: query)
        return try await http.send(request).json((MuninnRaw.SqlSchema).self)
    }

    /// One template, with the steps of its versions.
    /// - id:
    /// a tpl_ id
    public static func getTemplate(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> MuninnRaw.Template {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((MuninnRaw.Template).self)
    }

    /// One section.
    /// Members with muninn.spaces.read.
    public static func getView(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> MuninnRaw.AdminView {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/views/\(try Odin.PathValue.encode(p_id))")
        return try await http.send(request).json((MuninnRaw.AdminView).self)
    }

    /// The numbers of the users' spaces, a page at a time.
    /// For a member, or a key with muninn.spaces.read. Numbers only, never a path. A space appears with its first write, or with the daily work after the cache was emptied. 400 invalid_request for a wrong sort, limit or cursor.
    /// - sort:
    /// user ascending; the others the largest or newest first
    /// - cursor:
    /// next_cursor of the page before
    public static func listAllSpaces(over http: any Odin.RawHTTP, sort p_sort: ListAllSpacesSort? = nil, cursor p_cursor: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> ListAllSpacesAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_sort { query.append(Foundation.URLQueryItem(name: "sort", value: p_sort.rawValue)) }
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/spaces", query: query)
        return try await http.send(request).json((ListAllSpacesAnswer).self)
    }

    /// All sections, by position.
    /// Members with muninn.spaces.read, signed in themselves: no key and no application.
    public static func listAllViews(over http: any Odin.RawHTTP) async throws -> MuninnRaw.AdminViewList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/views")
        return try await http.send(request).json((MuninnRaw.AdminViewList).self)
    }

    /// What members asked of the signed-in user, newest first, at most 100.
    /// The user's own sign-in only: no key and no other application.
    public static func listMySpaceAccessRequests(over http: any Odin.RawHTTP) async throws -> MuninnRaw.AccessRequestList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/me/access/requests")
        return try await http.send(request).json((MuninnRaw.AccessRequestList).self)
    }

    /// The shared spaces, by name.
    /// For a member, or a key with muninn.spaces.read. A space that is deleted is not listed.
    public static func listSharedSpaces(over http: any Odin.RawHTTP) async throws -> MuninnRaw.SharedSpaceList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/shared")
        return try await http.send(request).json((MuninnRaw.SharedSpaceList).self)
    }

    /// The commits after a number, without bytes; with wait, when there is one.
    /// Apply them in order, keyed by file id. To begin, read head of the space, then the listing, then follow from that head; applying a commit twice does no harm. put, move and restore say what the file was after the change (nothing of it if it was purged since); delete and purge take it away. Files that Muninn keeps for itself are left out: a commit of these alone has an empty list of changes, and its number counts. Ask again with after set to the last number until it is head. 410 changes_gone (details.head): the commits are not there any more, begin again from the listing. With wait the answer comes when there is a commit, when the wait ends (then with no commits) or when the service stops. At most 8 requests of one caller wait in one copy of the service; more is 429 rate_limited with Retry-After. A member opening is recorded once; a consent that ends during a wait is 403 consent_needed.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - wait:
    /// seconds
    /// - limit:
    /// commits in one answer
    public static func listSpaceChanges(over http: any Odin.RawHTTP, space p_space: Swift.String, after p_after: Swift.Int? = nil, wait p_wait: Swift.Int? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.Changes {
        var query: [Foundation.URLQueryItem] = []
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: Swift.String(p_after))) }
        if let p_wait { query.append(Foundation.URLQueryItem(name: "wait", value: Swift.String(p_wait))) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/changes", query: query)
        return try await http.send(request).json((MuninnRaw.Changes).self)
    }

    /// The collections of vectors of a space, by path.
    /// Without the number of items, which takes reading each of them. One whose description cannot be read is shown as damaged, without an id. A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func listSpaceCollections(over http: any Odin.RawHTTP, space p_space: Swift.String) async throws -> MuninnRaw.CollectionList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections")
        return try await http.send(request).json((MuninnRaw.CollectionList).self)
    }

    /// The versions of a file that are kept.
    /// A member opening is recorded.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    public static func listSpaceFileVersions(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String) async throws -> MuninnRaw.VersionList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))/versions")
        return try await http.send(request).json((MuninnRaw.VersionList).self)
    }

    /// The files, ordered by path, a page at a time.
    /// A member opening is recorded. 400 invalid_request for a wrong filter, limit or cursor.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - trash:
    /// 1 lists only the trash
    /// - after:
    /// next_after of the page before
    public static func listSpaceFiles(over http: any Odin.RawHTTP, space p_space: Swift.String, prefix p_prefix: Swift.String? = nil, kind p_kind: ListSpaceFilesKind? = nil, trash p_trash: ListSpaceFilesTrash? = nil, after p_after: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.FileList {
        var query: [Foundation.URLQueryItem] = []
        if let p_prefix { query.append(Foundation.URLQueryItem(name: "prefix", value: p_prefix)) }
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind.rawValue)) }
        if let p_trash { query.append(Foundation.URLQueryItem(name: "trash", value: p_trash.rawValue)) }
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: p_after)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files", query: query)
        return try await http.send(request).json((MuninnRaw.FileList).self)
    }

    /// The items of the memory, the newest first, without their texts.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - after:
    /// next_after of the page before
    public static func listSpaceMemories(over http: any Odin.RawHTTP, space p_space: Swift.String, kind p_kind: Swift.String? = nil, subject p_subject: Swift.String? = nil, after p_after: Swift.String? = nil, limit p_limit: Swift.Int? = nil) async throws -> MuninnRaw.MemoryList {
        var query: [Foundation.URLQueryItem] = []
        if let p_kind { query.append(Foundation.URLQueryItem(name: "kind", value: p_kind)) }
        if let p_subject { query.append(Foundation.URLQueryItem(name: "subject", value: p_subject)) }
        if let p_after { query.append(Foundation.URLQueryItem(name: "after", value: p_after)) }
        if let p_limit { query.append(Foundation.URLQueryItem(name: "limit", value: Swift.String(p_limit))) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory", query: query)
        return try await http.send(request).json((MuninnRaw.MemoryList).self)
    }

    /// The spaces the caller may reach.
    /// The caller own space and the shared spaces it may read. Makes no space.
    public static func listSpaces(over http: any Odin.RawHTTP) async throws -> MuninnRaw.SpaceList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/spaces")
        return try await http.send(request).json((MuninnRaw.SpaceList).self)
    }

    /// The spaces that a version failed for, whose they are and a fixed word.
    public static func listTemplateVersionFailures(over http: any Odin.RawHTTP, id p_id: Swift.String, n p_n: Swift.String, cursor p_cursor: Swift.String? = nil) async throws -> ListTemplateVersionFailuresAnswer {
        var query: [Foundation.URLQueryItem] = []
        if let p_cursor { query.append(Foundation.URLQueryItem(name: "cursor", value: p_cursor)) }
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions/\(try Odin.PathValue.encode(p_n))/failed", query: query)
        return try await http.send(request).json((ListTemplateVersionFailuresAnswer).self)
    }

    /// Every version of a template with its state, counters and steps.
    public static func listTemplateVersions(over http: any Odin.RawHTTP, id p_id: Swift.String) async throws -> ListTemplateVersionsAnswer {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions")
        return try await http.send(request).json((ListTemplateVersionsAnswer).self)
    }

    /// The templates of new spaces, by name.
    /// For a member, or a key, with muninn.spaces.read. The steps of the versions are left out.
    public static func listTemplates(over http: any Odin.RawHTTP) async throws -> MuninnRaw.TemplateList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/admin/templates")
        return try await http.send(request).json((MuninnRaw.TemplateList).self)
    }

    /// The sections of the safe that the signed-in user may see, by position.
    /// The user's own sign-in only: no key and no other application. Only sections that are enabled and whose visible_to is all or names a group of the user, by the published record of the user. A section whose min_template_version is above template.version of GET /muninn/v1/spaces/me is not available yet: the page says so. can_edit false is a matter of display: the page shows no control that writes, and the server does not refuse a write to the user's own space because of it.
    public static func listViews(over http: any Odin.RawHTTP) async throws -> MuninnRaw.ViewList {
        let request = Odin.RawRequest(method: "GET", path: "/muninn/v1/views")
        return try await http.send(request).json((MuninnRaw.ViewList).self)
    }

    /// A new path.
    /// A base that is not the newest version is 409 version_conflict with details.file and details.version. 400 path_invalid with details.reason taken or case_clash among others.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit; another request under it is 409 idempotency_conflict
    public static func moveSpaceFile(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MoveSpaceFileBody) async throws -> MuninnRaw.FileWritten {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))/move", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.FileWritten).self)
    }

    /// Sets the order of the sections.
    /// Members with muninn.config.write. ids names every section once (else 400, field ids).
    public static func orderViews(over http: any Odin.RawHTTP, body p_body: OrderViewsBody) async throws -> MuninnRaw.AdminViewList {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/views/order")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.AdminViewList).self)
    }

    /// Make a draft active, or waiting while a space is behind the active version.
    /// For a member, or a key, with muninn.config.write. Refused while another version is waiting.
    public static func publishTemplateVersion(over http: any Odin.RawHTTP, id p_id: Swift.String, n p_n: Swift.String, body p_body: PublishTemplateVersionBody? = nil) async throws -> PublishTemplateVersionAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions/\(try Odin.PathValue.encode(p_n))/publish")
        if let p_body {
            request.body = try Odin.RawBody.json(p_body)
        }
        return try await http.send(request).json((PublishTemplateVersionAnswer).self)
    }

    /// Writes a file.
    /// The path form of {file} only. Content-Length is required. A note (.md) of at most 4 MiB is read for its links, tags and front matter; a larger one is stored and not read. 400 invalid_request for a stated reference that the writer may not make; why is not told. 404 file_not_found for a version that is not there; 400 path_invalid with details.reason. A base that is not the newest version is 409 version_conflict with details.file and details.version. 413 file_too_large (muninn.file.max_mb) and 413 space_full (muninn.space.max_mb or muninn.shared.max_mb) are answered from the declared length, and nothing of a refused body is kept.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    /// - odinBase:
    /// the newest version of the file as the caller knows it; 0 to make one
    /// - odinRefs:
    /// the files this version refers to, separated by commas: a fil_ id of this space, or odin-file://<space>/<file id>[@<version>] for a file of another space the writer may read; at most 1000, of them 100 of other spaces
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit; another request under it is 409 idempotency_conflict
    public static func putSpaceFile(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, odinBase p_odinBase: Swift.Int, odinKind p_odinKind: PutSpaceFileOdinKind? = nil, odinRefs p_odinRefs: Swift.String? = nil, contentType p_contentType: Swift.String? = nil, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: Foundation.Data) async throws -> MuninnRaw.FileWritten {
        var headers: [Swift.String: Swift.String] = [:]
        headers["odin-base"] = Swift.String(p_odinBase)
        if let p_odinKind { headers["odin-kind"] = p_odinKind.rawValue }
        if let p_odinRefs { headers["odin-refs"] = p_odinRefs }
        if let p_contentType { headers["Content-Type"] = p_contentType }
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "PUT", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))", headers: headers, idempotent: true)
        request.body = Odin.RawBody.bytes(p_body, as: "application/octet-stream")
        return try await http.send(request).json((MuninnRaw.FileWritten).self)
    }

    /// Find the items nearest to a vector.
    /// Exact: every item is looked at. The nearest is first, and of two equally far the one whose id is first by its bytes. 400 dimension_mismatch for a vector of another length. A member opening is recorded, without anything of the query.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - collection:
    /// a col_ id
    public static func querySpaceCollection(over http: any Odin.RawHTTP, space p_space: Swift.String, collection p_collection: Swift.String, body p_body: MuninnRaw.ItemsQuery) async throws -> MuninnRaw.ItemsFound {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/collections/\(try Odin.PathValue.encode(p_collection))/query")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.ItemsFound).self)
    }

    /// Run one statement that reads.
    /// On the version named, or the newest. The answer ends at 10,000 rows or 8 MB with truncated true. 400 sql_refused with a reason, 408 sql_timeout, 413 file_too_large. At most 4 statements of one user at once in a copy, with whatever keys: more are 429 rate_limited. A member opening is recorded, without the statement.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func querySpaceSql(over http: any Odin.RawHTTP, space p_space: Swift.String, body p_body: MuninnRaw.SqlQuery) async throws -> MuninnRaw.SqlRows {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/sql/query")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.SqlRows).self)
    }

    /// Search the memory.
    /// As the search in the mode hybrid, over the items alone. Those that have expired are left out, each item comes once, and among equals the newest is first. A member opening is recorded, with each item that is given.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func recallSpaceMemory(over http: any Odin.RawHTTP, space p_space: Swift.String, body p_body: MuninnRaw.MemoryRecall) async throws -> MuninnRaw.MemoryFound {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory/recall")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.MemoryFound).self)
    }

    /// Have the search indexes built anew.
    /// For a member, or a key, with muninn.config.write. meaning makes all vectors again, as after a change of the embedding name, and is paid from the embedding key; all makes the words again too. Collections made with embed are built anew as well, part by part beside the old vectors, and the templates take the new name and length. Two spaces at a time are worked on, the order goes on after a restart, and nothing is embedded twice. GET of the same path tells how many items and characters are embedded. While a copy of the release before may still run, an order is 409 upgrade_running. While an order of the same kind runs, another is 409 already_running; details say what, state, name, ordered_by, ordered_at and spaces_followed.
    public static func reindex(over http: any Odin.RawHTTP, body p_body: MuninnRaw.Reindex) async throws -> MuninnRaw.Reindex {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/reindex")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.Reindex).self)
    }

    /// Remember something.
    /// It becomes a note of the space, memory/<year>/<month>/<id>.md, and all that is true of a file is true of it. Muninn sets the author.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - idempotencyKey:
    /// a repeated request with it makes one item
    public static func rememberSpaceMemory(over http: any Odin.RawHTTP, space p_space: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: MuninnRaw.MemoryNew) async throws -> MuninnRaw.MemoryItem {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/memory", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.MemoryItem).self)
    }

    /// Out of the trash, or an older version made the newest.
    /// Without version the file must be in the trash. A base that is not the newest version is 409 version_conflict with details.file and details.version. 413 space_full as for a write.
    /// - space:
    /// me, a usr_ id or a spc_ id
    /// - file:
    /// a fil_ id, or path: and the percent-encoded path
    /// - idempotencyKey:
    /// a repeat within 24 hours answers the first commit; another request under it is 409 idempotency_conflict
    public static func restoreSpaceFile(over http: any Odin.RawHTTP, space p_space: Swift.String, file p_file: Swift.String, idempotencyKey p_idempotencyKey: Swift.String? = nil, body p_body: RestoreSpaceFileBody) async throws -> MuninnRaw.FileWritten {
        var headers: [Swift.String: Swift.String] = [:]
        if let p_idempotencyKey { headers["Idempotency-Key"] = p_idempotencyKey }
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/files/\(try Odin.PathValue.encode(p_file))/restore", headers: headers, idempotent: true)
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.FileWritten).self)
    }

    /// Try the failed spaces again now.
    public static func retryTemplateVersion(over http: any Odin.RawHTTP, id p_id: Swift.String, n p_n: Swift.String) async throws {
        let request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions/\(try Odin.PathValue.encode(p_n))/retry")
        _ = try await http.send(request)
    }

    /// Search the notes and texts of a space.
    /// By words, by meaning, or both (hybrid). The answer names the commit up to which the index has followed; what is deleted since is not in it. meaning says whether the meaning was searched: hybrid goes on with the words alone when the embedding name is unset, refused, away or changed, where the mode meaning answers 409 embed_unavailable or 503 store_unavailable; while the vectors are not made yet it answers 409 embed_unavailable with the reason not_ready. A member opening is recorded, without the question.
    /// - space:
    /// me, a usr_ id or a spc_ id
    public static func searchSpace(over http: any Odin.RawHTTP, space p_space: Swift.String, body p_body: MuninnRaw.SearchRequest) async throws -> MuninnRaw.SearchAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/spaces/\(try Odin.PathValue.encode(p_space))/search")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((MuninnRaw.SearchAnswer).self)
    }

    /// What the version would change in a space. Nothing is written.
    /// For a member, or a key, with muninn.config.write. The caller has to be one who may read what the space holds.
    public static func tryTemplateVersion(over http: any Odin.RawHTTP, id p_id: Swift.String, n p_n: Swift.String, body p_body: TryTemplateVersionBody) async throws -> TryTemplateVersionAnswer {
        var request = Odin.RawRequest(method: "POST", path: "/muninn/v1/admin/templates/\(try Odin.PathValue.encode(p_id))/versions/\(try Odin.PathValue.encode(p_n))/try")
        request.body = try Odin.RawBody.json(p_body)
        return try await http.send(request).json((TryTemplateVersionAnswer).self)
    }
}
