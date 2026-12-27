import Foundation
import os

/// Holds the blocks that gave a stream back, and ends them with the stream, or when nobody has used it for a minute.
final class Watch: Sendable {
    static let longestUnused = Duration.seconds(60)

    private struct State {
        var spans: [Span] = []
        /// How the stream ended.
        var ending: Span.Ending?
        /// The end of the last use.
        var used = Duration.zero
        /// Whether somebody waits for the next piece, which may take as long as it takes.
        var reading = false
        var timer: Task<Void, Never>?
    }

    private let timing: any Timing
    private let state = OSAllocatedUnfairLock(initialState: State())

    init(timing: any Timing) { self.timing = timing }

    func follow(_ span: Span) {
        let ended = state.withLock { state -> Span.Ending? in
            if let ending = state.ending { return ending }
            state.spans.append(span)
            state.used = timing.now
            if state.timer == nil { state.timer = Task.detached(priority: .utility) { await self.watch() } }
            return nil
        }
        if let ended { span.end(ended) }
    }

    func use(_ reading: Bool) {
        state.withLock { state in
            state.reading = reading
            state.used = timing.now
        }
    }

    /// The first end counts.
    func end(_ ending: Span.Ending) {
        let spans = state.withLock { state -> [Span] in
            guard state.ending == nil else { return [] }
            state.ending = ending
            state.timer?.cancel()
            return Self.take(&state)
        }
        for span in spans { span.end(ending) }
    }

    private static func take(_ state: inout State) -> [Span] {
        defer { (state.spans, state.timer) = ([], nil) }
        return state.spans
    }

    /// Holds this object and not the stream, so a stream that is let go still ends.
    private func watch() async {
        while true {
            let (end, spans, used) = state.withLock { state -> (Duration, [Span], Duration) in
                if state.reading { state.used = timing.now }
                let end = state.used + Self.longestUnused
                // The stream itself goes on: only its blocks have waited long enough.
                return (end, end <= timing.now ? Self.take(&state) : [], state.used)
            }
            if !spans.isEmpty {
                for span in spans { span.end(.unfinished(used)) }
                return
            }
            // Cancelled: the stream has ended.
            guard (try? await timing.limit(until: end)) != nil else { return }
        }
    }
}
