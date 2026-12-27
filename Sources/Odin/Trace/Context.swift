import Foundation
import os

/// How much of a block is sent.
public enum Capture: Sendable {
    /// Also the inputs, the outputs and the comments that the app gives.
    case content
    /// None of them.
    case facts
}

/// What work inside a block has to know of it.
final class Frame: Sendable, Hidden {
    /// The installation and the client of the app.
    let session: Session
    /// The session of the user who was signed in when the outermost block began. What runs inside belongs to it, so what
    /// was made for one user never goes out as the next one.
    let number: Int
    /// The same for every client that has a block around this one, and for its own.
    let numbers: [ObjectIdentifier: Int]
    let trace: String
    let span: String
    let conversation: String?
    /// Handed down to all that runs inside, and never taken back.
    let facts: Bool
    let at: Date
    /// By the steady clock.
    let begun: Duration
    private let ended = OSAllocatedUnfairLock(initialState: false)

    /// `around` are the blocks that the new one is a part of: the one that runs now, and the one that it is put below.
    init(session: Session, around: [Frame], trace: String, span: String, conversation: String?, facts: Bool, at: Date, begun: Duration) {
        // Where two of them disagree the older session holds. It has ended, so nothing of it is sent.
        var numbers = around.reduce(into: [:]) { $0.merge($1.numbers) { min($0, $1) } }
        let own = ObjectIdentifier(session), number = numbers[own] ?? session.session
        numbers[own] = number
        self.session = session
        self.number = number
        self.numbers = numbers
        self.trace = trace
        self.span = span
        self.conversation = conversation
        self.facts = facts
        self.at = at
        self.begun = begun
    }

    /// What joins a call to this block, by names in small letters. A call of another user than the block's is no part of
    /// it: the installation would drop it.
    func headers(facts: Bool) -> [String: String] {
        var headers = facts ? ["odin-trace": "facts"] : [:]
        guard session.session == number else { return headers }
        headers["odin-trace-id"] = trace
        headers["odin-parent-id"] = span
        // The gateway takes an id alone.
        if let conversation, isPlain(conversation, atMost: 64), conversation.utf8.allSatisfy({ isLetterOrDigit($0) || "._:-".utf8.contains($0) }) {
            headers["odin-session-id"] = conversation
        }
        return headers
    }

    /// Whether the route takes the headers that join a call.
    static func isModelCall(_ path: String) -> Bool {
        if ["chat/completions", "responses", "messages", "embeddings"].contains(where: { path == "/huginn/v1/" + $0 }) { return true }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        return path.hasPrefix("/huginn/p/") && parts.count > 4 && !parts[3].isEmpty && !parts[4].isEmpty
    }

    var isOpen: Bool { !ended.withLock { $0 } }

    /// False when it had ended before.
    func end() -> Bool {
        ended.withLock { ended in
            defer { ended = true }
            return !ended
        }
    }
}

/// The block that runs now. It travels with the task: into child tasks, groups and `Task { }`, and not into
/// `Task.detached`, a queue of Dispatch or a callback.
///
/// The runtime of iOS 17 and macOS 14 does not let a value be bound in the body of a task group. Therefore the forms of
/// `trace` and `span` without `await` need a newer system: `withValue` without `await` is a function of the system that
/// stops the app there. The one with `await` is compiled into this library without that check. A task that is added to
/// the group meanwhile would still read the value after its end, so those forms take an escaping function: the compiler
/// lets none use the group, which is `inout`.
enum Present {
    @TaskLocal static var frame: Frame?

    /// Whether a block around the work that runs now sends facts alone.
    static var facts: Bool { frame?.facts ?? false }

    /// Whether the work that runs now is that of the session of `other`, or of none that is known.
    static func belongs(to other: Frame) -> Bool { (frame?.numbers[ObjectIdentifier(other.session)] ?? other.number) == other.number }
}
