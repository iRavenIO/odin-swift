import Foundation
import os

/// An item for a collection. You make the vector, for example with an embeddings call to Huginn.
public struct CollectionItem: Sendable, Hidden {
    /// Its id. An item with the same one is replaced.
    public let id: String
    /// As many numbers as the dimension of the collection says, each one that a 32-bit float can hold.
    public let vector: [Double]
    /// Its text.
    public let text: String?
    /// Texts, numbers, `true` and `false` by name, for a filter.
    public let tags: [String: JSONValue]

    /// An item.
    public init(id: String, vector: [Double], text: String? = nil, tags: [String: JSONValue] = [:]) {
        (self.id, self.vector, self.text, self.tags) = (id, vector, text, tags)
    }
}

/// An item that was found.
public struct CollectionHit: Sendable, Hidden {
    /// Its id.
    public let id: String
    /// The smaller, the nearer. What it measures depends on the `distance` of the collection.
    public let distance: Double
    /// Its text.
    public let text: String?
    /// Its tags.
    public let tags: [String: JSONValue]
}

/// `space.collection`: items with a vector, a text and tags, found by the nearest vector.
///
/// The routes for the items know a collection by its id alone. The library asks for it at the first use, and again when
/// the installation does not know it any more. Keep the value to spare that question.
public struct SpaceCollection: Sendable, Hidden {
    /// The id, and the session that got it: the next user has other collections under the same paths.
    private final class Known: Sendable {
        private let id = OSAllocatedUnfairLock<(session: Int, id: String)?>(initialState: nil)
        func of(_ session: Int) -> String? { id.withLock { $0?.session == session ? $0?.id : nil } }
        func keep(_ new: String, _ session: Int) { id.withLock { $0 = (session, new) } }
        func forget() { id.withLock { $0 = nil } }
    }

    let sender: Sender
    let space: String
    let path: String
    private let known = Known()

    init(sender: Sender, space: String, path: String) { (self.sender, self.space, self.path) = (sender, space, path) }

    /// Makes the collection. Each of its vectors has `dimension` numbers, at most 4096.
    @discardableResult public func create(dimension: Int, distance: MuninnRaw.CollectionCreate.Distance = .cosine) async throws -> MuninnRaw.Collection {
        try require((1...4096).contains(dimension), "A dimension is from 1 to 4096")
        let sender = sender.pinned()
        let made = try await MuninnRaw.createSpaceCollection(over: sender, space: space, body: .init(dimension: dimension, distance: distance, path: checked(path)))
        known.keep(made.id, sender.current)
        return made
    }

    /// What the collection is: its dimension, its distance and its size.
    public func info() async throws -> MuninnRaw.Collection {
        try await with { try await MuninnRaw.getSpaceCollection(over: $0, space: space, collection: $1) }
    }

    /// Puts at most 500 items in, all or none. One with an id that is there already is replaced.
    @discardableResult public func upsert(_ items: [CollectionItem]) async throws -> MuninnRaw.CreateSpaceCollectionItemAnswer {
        try require((1...500).contains(items.count), "A request has 1 to 500 items")
        try items.forEach { try check(id: $0.id) }
        let body = MuninnRaw.ItemsPut(items: try items.map { .init(id: $0.id, tags: $0.tags.isEmpty ? nil : try sent($0.tags), text: $0.text, vector: try sent($0.vector)) })
        return try await with { try await MuninnRaw.createSpaceCollectionItem(over: $0, space: space, collection: $1, body: body) }
    }

    /// The `k` items nearest to a vector, the nearest first, at most 100. With a `filter` only items that have these tags.
    public func query(_ vector: [Double], k: Int = 10, filter: [String: JSONValue]? = nil) async throws -> [CollectionHit] {
        try require((1...100).contains(k), "k is from 1 to 100")
        let body = MuninnRaw.ItemsQuery(filter: try filter.map(sent), k: k, vector: try sent(vector))
        let found = try await with { try await MuninnRaw.querySpaceCollection(over: $0, space: space, collection: $1, body: body) }.items
        guard found.count <= k else { throw OdinError(status: 200, reason: .unexpectedAnswer, message: "The answer has more items than were asked for") }
        return found.map { CollectionHit(id: $0.id, distance: $0.distance, text: $0.text, tags: $0.tags.mapValues(Self.value)) }
    }

    /// Deletes at most 500 items by their ids. An id that is not there is passed over.
    @discardableResult public func deleteItems(ids: [String]) async throws -> MuninnRaw.DeleteSpaceCollectionItemsAnswer {
        try require((1...500).contains(ids.count), "A request has 1 to 500 ids")
        try ids.forEach(check)
        return try await with { try await MuninnRaw.deleteSpaceCollectionItems(over: $0, space: space, collection: $1, body: .init(ids: ids)) }
    }

    /// Deletes all items that have the tags of a filter. A filter without tags is refused: it would be every item.
    @discardableResult public func deleteItems(filter: [String: JSONValue]) async throws -> MuninnRaw.DeleteSpaceCollectionItemsAnswer {
        try require(!filter.isEmpty, "A filter without tags would be every item")
        let body = MuninnRaw.ItemsDelete(filter: try sent(filter))
        return try await with { try await MuninnRaw.deleteSpaceCollectionItems(over: $0, space: space, collection: $1, body: body) }
    }

    /// Deletes the collection with all its items. There is no trash for it. Gives the number of the commit.
    @discardableResult public func delete() async throws -> Int {
        known.forget()
        // By its path: a damaged one has no id.
        return try await MuninnRaw.deleteSpaceCollection(over: sender, space: space, collection: named(path)).commit
    }

    // MARK: the id

    /// Runs a call with the id. The question for it and the call belong to one session.
    private func with<T: Sendable>(_ call: (Sender, String) async throws -> T) async throws -> T {
        let path = try checked(path), sender = sender.pinned()
        var id = known.of(sender.current)
        if id == nil {
            // By the bytes: Swift takes two texts for one that the space keeps apart.
            for case .collection(let one) in try await MuninnRaw.listSpaceCollections(over: sender, space: space).collections where one.path.utf8.elementsEqual(path.utf8) { id = one.id }
        }
        guard let id else { throw OdinError(code: "file_not_found", status: 404, message: "There is no such collection") }
        known.keep(id, sender.current)
        do {
            return try await call(sender, id)
        } catch let error as OdinError where error.code == "file_not_found" {
            // It may be made again under its path, with another id.
            known.forget()
            throw error
        }
    }

    // MARK: what is sent

    private func check(id: String) throws { try require((1...128).contains(id.unicodeScalars.count), "An id has 1 to 128 characters") }

    private func sent(_ vector: [Double]) throws -> [Double] {
        try require((1...4096).contains(vector.count), "A vector has 1 to 4096 numbers")
        try require(vector.allSatisfy { Float($0).isFinite }, "A vector has a number that a 32-bit float cannot hold")
        return vector
    }

    private func sent(_ tags: [String: JSONValue]) throws -> MuninnRaw.Tags {
        try require(tags.count <= 16, "There are at most 16 tags")
        return try tags.mapValues { value in
            switch value {
            case .string(let v): return .string(v)
            case .bool(let v): return .boolean(v)
            case .integer: return .other(value)
            case .number(let v) where v.isFinite: return .number(v)
            default: throw OdinError(reason: .invalidUse, message: "A tag is a text, a number, true or false")
            }
        }
    }

    private static func value(_ tag: MuninnRaw.TagsElementValue) -> JSONValue {
        switch tag {
        case .string(let v): .string(v)
        case .boolean(let v): .bool(v)
        case .number(let v): v == v.rounded() && abs(v) <= 9_007_199_254_740_992 ? .integer(Int(v)) : .number(v)
        case .other(let v): v
        }
    }
}
