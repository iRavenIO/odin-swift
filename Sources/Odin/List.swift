/// Every item of a list, page after page, following the cursor. A page is asked for when its first item is needed.
///
/// ```swift
/// let traces = Paginated { cursor in
///     let page = try await SagaRaw.listTraces(over: odin.http, cursor: cursor)
///     return (page.traces, page.nextCursor)
/// }
/// for try await trace in traces { ... }
/// ```
public struct Paginated<Item: Sendable>: AsyncSequence, Sendable, Hidden {
    /// What an iteration gives.
    public typealias Element = Item
    /// Gets one page: its items, and the cursor of the next one. The first page has no cursor.
    public typealias Page = @Sendable (_ cursor: String?) async throws -> (items: [Item], next: String?)

    private let page: Page

    /// A list whose pages `page` gets.
    public init(page: @escaping Page) { self.page = page }

    /// Starts at the first page.
    public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(page: page) }

    /// One run through the list.
    public struct AsyncIterator: AsyncIteratorProtocol, Hidden {
        private let page: Page
        private var items: ArraySlice<Item> = []
        private var cursor: String?
        private var seen: Set<[UInt8]> = []  // the bytes: Swift takes two spellings of a path for one
        private var ended = false

        fileprivate init(page: @escaping Page) { self.page = page }

        /// The next item, or nil after the last.
        public mutating func next() async throws -> Item? {
            while items.isEmpty {
                if ended { return nil }
                // A failure is the end of this run.
                ended = true
                let answer = try await page(cursor)
                items = answer.items[...]
                guard let next = answer.next, !next.isEmpty else { break }
                guard seen.insert(Array(next.utf8)).inserted else {
                    throw OdinError(reason: .repeatedCursor, message: "The list gave the same cursor twice")
                }
                cursor = next
                ended = false
            }
            return items.popFirst()
        }
    }
}
