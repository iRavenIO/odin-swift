import Foundation

/// The commits of a space after a number, in order and without an end: each is given as soon as it is there.
///
/// ```swift
/// for try await commit in space.changes(after: last) {
///     apply(commit.changes)
///     last = commit.number
/// }
/// ```
///
/// Once the first answer has come, a lost connection and a server that has much to do are waited out. Any other error
/// ends it. With the code `changes_gone` the commits are not there any more: list the files again, and begin from there.
/// It belongs to the user who was signed in when it was made, and ends when that session does.
public struct SpaceChanges: AsyncSequence, Sendable, Hidden {
    /// What an iteration gives.
    public typealias Element = MuninnRaw.Changes.CommitsItem
    let sender: Sender
    let space: String
    let after: Int

    /// Starts after the number that was given.
    public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(sender: sender, space: space, after: after) }

    /// One run through the commits.
    public struct AsyncIterator: AsyncIteratorProtocol, Hidden {
        /// How long the server holds a question, in seconds.
        private static let hold = 30
        /// What passes by itself.
        private static let passing: Set = [429, 502, 503, 504]
        private static let broken: Set<OdinError.Reason?> = [.notConnected, .timeout, .incomplete]

        private var sender: Sender
        private let space: String
        private var after: Int
        private var ready: ArraySlice<Element> = []
        private var pause = 1.0
        private var ended = false

        fileprivate init(sender: Sender, space: String, after: Int) {
            self.sender = sender
            self.sender.timeout = .seconds(2 * Self.hold)
            self.space = space
            self.after = after
        }

        /// The next commit. Nil only after an error.
        public mutating func next() async throws -> Element? {
            while ready.isEmpty {
                if ended { return nil }
                // A failure is the end of this run.
                ended = true
                try await ask()
                ended = false
            }
            return ready.popFirst()
        }

        private mutating func ask() async throws {
            let timing = sender.timing, asked = timing.now
            do {
                let page = try await MuninnRaw.listSpaceChanges(over: sender, space: space, after: after, wait: Self.hold)
                // Until the first answer the ordinary tries hold. From here on this type decides.
                sender.once = true
                pause = 1
                for commit in page.commits {
                    guard commit.number > after else { throw OdinError(reason: .repeatedCursor, message: "The changes do not go forward") }
                    after = commit.number
                }
                ready = page.commits[...]
                // A server that has nothing holds the question. One that says so at once is about to stop.
                if ready.isEmpty && timing.now - asked < .seconds(1) { try await timing.pause(.seconds(1)) }
            } catch let error as OdinError where sender.once && (Self.passing.contains(error.status) || (error.status == 0 && Self.broken.contains(error.reason))) {
                let wait = Swift.max(pause, Swift.min(error.retryAfter ?? 0, 86_400))
                pause = Swift.min(pause * 2, 30)
                try await timing.pause(.seconds(wait))
            }
        }
    }
}
