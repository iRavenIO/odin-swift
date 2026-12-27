import Foundation
import os

/// What became of the traces and scores of an app, in numbers. They hold for every client with the same address, client
/// id and token store.
public struct TraceStats: Sendable, Hashable {
    /// Ended and not sent yet.
    public internal(set) var spansWaiting = 0
    /// Taken by the installation.
    public internal(set) var spansAccepted = 0
    /// Lost.
    public internal(set) var spansDropped = 0
    /// Spans that went without their content, because too much content was waiting.
    public internal(set) var contentsDropped = 0
    /// Not sent yet.
    public internal(set) var scoresWaiting = 0
    /// Kept by the installation.
    public internal(set) var scoresStored = 0
    /// Taken by the installation, which keeps a user's score only on a stored trace.
    public internal(set) var scoresAccepted = 0
    /// Lost.
    public internal(set) var scoresDropped = 0
    /// Why spans, contents and scores were lost, and how many for each reason: `queue_full`, `signed_out`, `unreachable`,
    /// `unavailable`, `rate_limited`, `forbidden`, `refused`, `closed`.
    public internal(set) var reasons: [String: Int] = [:]
}

/// What waits to be sent, for all clients of one session. The app puts an item in and goes on: nothing here waits for the
/// network on its path, throws, or grows without a bound. A task of its own sends, and ends when nothing waits.
final class TraceQueue: Sendable, Hidden {
    /// Spans and scores together.
    static let mostWaiting = 2000
    /// Of the texts that wait. Less than on a server, because an extension of an app has little memory.
    static let mostBytes = 16 << 20
    private static let every = Duration.seconds(2)
    private static let batch = 50
    /// Bytes of one request: the server takes 4 MiB.
    private static let mostBody = 4_000_000
    /// Bytes of one side of a record that alone is too long: JSON writes a byte with at most six.
    private static let shorterSide = 300_000
    private static let firstRest = Duration.seconds(2), longestRest = Duration.seconds(60)
    /// So often one item that the server refuses is taken out of a batch.
    private static let mostRefused = 5
    /// A user's score is kept only on a stored trace, so it goes out this much later.
    private static let scoreLater = Duration.seconds(3)
    private static let longestFlush = Duration.seconds(600)
    private static let tellEvery = Duration.seconds(60)

    private struct SpanItem {
        let id: Int, number: Int, added: Duration, bytes: Int
        let body: SagaRaw.NewSpan
    }
    private struct ScoreItem {
        let id: Int, number: Int, added: Duration, bytes: Int
        /// Moved when its trace goes out.
        var notBefore: Duration
        let body: SagaRaw.NewScore
    }
    private struct Flush {
        /// What was added up to this item is waited for.
        let upTo: Int
        let end: Duration
        /// The app ends: the scores have no time to wait for their traces to be stored.
        let atOnce: Bool
        var result: Bool?
        var reader: CheckedContinuation<Bool, Never>?
    }
    private struct State {
        var spans: [SpanItem] = []
        var scores: [ScoreItem] = []
        var bytes = 0
        var last = 0
        var stats = TraceStats()
        /// Whether the task that sends is there.
        var running = false
        /// Its wait, which a new item or a flush may end.
        var nap: Task<Void, Never>?
        /// Nothing at all is sent before, because the server said so.
        var notBefore = Duration.zero
        /// After a failure, unless somebody waits for a flush.
        var restUntil = Duration.zero
        var rest = TraceQueue.firstRest
        var flushes: [Int: Flush] = [:]
        var lastFlush = 0
        var untold: [String: Int] = [:]
        var toldAt: Duration?
    }

    private let session: Session
    private let timing: any Timing
    private let state = OSAllocatedUnfairLock(uncheckedState: State())
    private let teller = OSAllocatedUnfairLock<@Sendable (String) -> Void>(initialState: TraceQueue.log)

    init(session: Session) {
        self.session = session
        timing = session.timing
        watchTheApp()
    }

    var stats: TraceStats {
        state.withLock { state in
            var stats = state.stats
            stats.spansWaiting = state.spans.count
            stats.scoresWaiting = state.scores.count
            return stats
        }
    }

    // MARK: on the path of the app

    func add(_ span: SagaRaw.NewSpan, of number: Int) {
        let content = (span.input?.utf8.count ?? 0) + (span.output?.utf8.count ?? 0)
        var bytes = 200 + content + span.name.utf8.count + (span.session?.utf8.count ?? 0)
        for pairs in [span.tags, span.meta] { for (name, value) in pairs ?? [:] { bytes += name.utf8.count + value.utf8.count } }
        let size = bytes
        change { state in
            // Inside the lock: a session that ends takes out what is here, and nothing of it can come after that.
            guard number == self.session.session else { return Self.lose(&state, \.spansDropped, "signed_out") }
            guard state.spans.count + state.scores.count < Self.mostWaiting else { return Self.lose(&state, \.spansDropped, "queue_full") }
            var span = span, bytes = size
            if state.bytes + bytes > Self.mostBytes, content > 0 {
                // The span is worth more than its content.
                (span.input, span.output) = (nil, nil)
                bytes -= content
                Self.lose(&state, \.contentsDropped, "queue_full")
            }
            guard state.bytes + bytes <= Self.mostBytes else { return Self.lose(&state, \.spansDropped, "queue_full") }
            state.last += 1
            state.bytes += bytes
            state.spans.append(SpanItem(id: state.last, number: number, added: self.timing.now, bytes: bytes, body: span))
            if [1, Self.batch].contains(state.spans.count) { state.nap?.cancel() }
        }
    }

    func add(_ score: SagaRaw.NewScore, of number: Int) {
        // The name, the ids and a number are short.
        let value = if case .string(let text) = score.value { text.utf8.count } else { 0 }
        let bytes = 500 + value + (score.comment?.utf8.count ?? 0)
        change { state in
            guard number == self.session.session else { return Self.lose(&state, \.scoresDropped, "signed_out") }
            guard state.spans.count + state.scores.count < Self.mostWaiting, state.bytes + bytes <= Self.mostBytes else {
                return Self.lose(&state, \.scoresDropped, "queue_full")
            }
            state.last += 1
            state.bytes += bytes
            let now = self.timing.now
            state.scores.append(ScoreItem(id: state.last, number: number, added: now, bytes: bytes, notBefore: now + Self.scoreLater, body: score))
            if [1, Self.batch].contains(state.scores.count) { state.nap?.cancel() }
        }
    }

    /// Counts what never came here: a score that is none, or what the work of another session gave.
    func lose(_ what: WritableKeyPath<TraceStats, Int> & Sendable, _ reason: String) { change { Self.lose(&$0, what, reason) } }

    /// A session has ended or begun. What was made in another one is dropped at once, so that nothing of a user who has
    /// left stays here or goes out.
    func forgetOthers() {
        change { state in
            let number = self.session.session
            let spans = state.spans.filter { $0.number != number }.count, scores = state.scores.filter { $0.number != number }.count
            state.spans.removeAll { $0.number != number }
            state.scores.removeAll { $0.number != number }
            state.bytes = state.spans.reduce(0) { $0 + $1.bytes } + state.scores.reduce(0) { $0 + $1.bytes }
            Self.lose(&state, \.spansDropped, "signed_out", spans)
            Self.lose(&state, \.scoresDropped, "signed_out", scores)
            state.nap?.cancel()
        }
    }

    private static func lose(_ state: inout State, _ what: WritableKeyPath<TraceStats, Int>, _ reason: String, _ count: Int = 1) {
        guard count > 0 else { return }
        state.stats[keyPath: what] += count
        state.stats.reasons[reason, default: 0] += count
        state.untold[reason, default: 0] += count
    }

    /// Every change goes through here: it tells who waits, and begins the task that sends.
    private func change(_ work: @Sendable (inout State) -> Void) {
        let told = state.withLock { state -> String? in
            work(&state)
            Self.settle(&state)
            if !state.running, !(state.spans.isEmpty && state.scores.isEmpty) {
                state.running = true
                // Detached: it is no part of the block that happened to be the first.
                Task.detached(priority: .utility) { await self.run() }
            }
            return self.told(&state)
        }
        if let told { teller.withLock { $0 }(told) }
    }

    // MARK: flushes

    func flush(within time: Duration, atOnce: Bool = false) async -> Bool {
        let now = timing.now
        let end = now + min(max(.zero, time), Self.longestFlush)
        let (number, known) = state.withLock { state -> (Int, Bool?) in
            if state.spans.isEmpty && state.scores.isEmpty { return (0, true) }
            if end <= now || state.notBefore > end { return (0, false) }
            state.lastFlush += 1
            state.flushes[state.lastFlush] = Flush(upTo: state.last, end: end, atOnce: atOnce)
            state.nap?.cancel()
            return (state.lastFlush, nil)
        }
        if let known { return known }
        do {
            return try await timing.within(end) { await self.result(of: number) }
        } catch {
            return false
        }
    }

    private func result(of number: Int) async -> Bool {
        await withTaskCancellationHandler {
            await withCheckedContinuation { reader in
                state.withLock { state in
                    if let result = state.flushes[number]?.result {
                        state.flushes[number] = nil
                        reader.resume(returning: result)
                    } else {
                        state.flushes[number]?.reader = reader
                    }
                }
            }
        } onCancel: {
            state.withLock { Self.finish(&$0, number, false) }
        }
    }

    private static func finish(_ state: inout State, _ number: Int, _ result: Bool) {
        guard let flush = state.flushes[number], flush.result == nil else { return }
        if let reader = flush.reader {
            state.flushes[number] = nil
            reader.resume(returning: result)
        } else {
            state.flushes[number]?.result = result
        }
    }

    /// Ends the flushes that have nothing to wait for, and those whose time ends before anything may be sent.
    private static func settle(_ state: inout State) {
        guard !state.flushes.isEmpty else { return }
        let first = min(state.spans.first?.id ?? .max, state.scores.first?.id ?? .max)
        for (number, flush) in state.flushes {
            if first > flush.upTo { finish(&state, number, true) } else if state.notBefore > flush.end { finish(&state, number, false) }
        }
    }

    // MARK: the task that sends

    private enum Step {
        case spans([SpanItem]), scores([ScoreItem]), nap(Task<Void, Never>), done
    }

    private func run() async {
        while true {
            switch next() {
            case .spans(let items): await send(items)
            case .scores(let items): await send(items)
            case .nap(let nap): await nap.value
            case .done: return
            }
        }
    }

    private func next() -> Step {
        state.withLockUnchecked { state in
            let now = timing.now
            let hurry = state.flushes.contains { $0.value.result == nil }, atOnce = state.flushes.contains { $0.value.result == nil && $0.value.atOnce }
            func due(_ first: Duration, _ count: Int) -> Duration {
                max(state.notBefore, hurry ? .zero : state.restUntil, hurry || count >= Self.batch ? .zero : first + Self.every)
            }
            var next: Duration?
            if let first = state.spans.first {
                let due = due(first.added, state.spans.count)
                if due <= now { return .spans(Array(state.spans.prefix(Self.batch))) }
                next = due
            }
            if !state.scores.isEmpty {
                // A score waits for the spans of its trace that were given before it.
                let traces = Dictionary(state.spans.map { ($0.body.trace, $0.id) }, uniquingKeysWith: min)
                var ready: [ScoreItem] = []
                for score in state.scores where traces[score.body.trace].map({ $0 > score.id }) ?? true {
                    let due = max(atOnce ? .zero : score.notBefore, due(score.added, state.scores.count))
                    if due <= now { ready.append(score) } else { next = min(next ?? due, due) }
                    if ready.count == Self.batch { break }
                }
                if !ready.isEmpty { return .scores(ready) }
            }
            guard let next else {
                state.running = false
                return .done
            }
            return .nap(self.nap(&state, until: next))
        }
    }

    private func nap(_ state: inout State, until end: Duration) -> Task<Void, Never> {
        let nap = Task.detached(priority: .utility) { [timing] in
            // Either the time has come or it was ended early. Both times the state is looked at again.
            _ = try? await timing.limit(until: end)
        }
        state.nap = nap
        return nap
    }

    /// Waits until `end` and until the server lets something be sent. False when the session of the items has ended.
    private func rest(until end: Duration, of number: Int) async -> Bool {
        while session.session == number {
            let nap = state.withLockUnchecked { state -> Task<Void, Never>? in
                let end = max(end, state.notBefore)
                return end <= timing.now ? nil : self.nap(&state, until: end)
            }
            guard let nap else { return true }
            await nap.value
        }
        return false
    }

    private func send(_ items: [SpanItem]) async {
        var ids: [Int] = [], traces: [String] = [], texts: [Data] = [], size = 100
        guard let number = items.first?.number else { return }
        for item in items where item.number == number {
            let text = Self.text(of: item.body)
            size += text.count + 1
            // The others stay where they are.
            if !texts.isEmpty && size > Self.mostBody { break }
            ids.append(item.id)
            traces.append(item.body.trace)
            texts.append(text)
        }
        guard let (sent, answer) = await deliver("spans", ids, texts, of: number, lost: { self.remove(spans: $0, lost: $1) }) else { return }
        // An answer that cannot be read is still a yes. A number that cannot be is none.
        var taken = sent.count
        if case .integer(let said)? = (try? answer?.json([String: JSONValue].self))?["accepted"] { taken = min(max(said, 0), sent.count) }
        let later = timing.now + Self.scoreLater
        let known = Set(traces)
        remove(spans: sent, lost: nil) { [taken] state, removed in
            let lost = min(removed, sent.count - taken)
            state.stats.spansAccepted += removed - lost
            Self.lose(&state, \.spansDropped, "refused", lost)
            for index in state.scores.indices where known.contains(state.scores[index].body.trace) {
                state.scores[index].notBefore = max(state.scores[index].notBefore, later)
            }
        }
    }

    private func send(_ items: [ScoreItem]) async {
        guard let number = items.first?.number else { return }
        let mine = items.filter { $0.number == number }
        let texts = mine.map { (try? JSONEncoder().encode($0.body)) ?? Data() }
        guard let (sent, answer) = await deliver("scores", mine.map(\.id), texts, of: number, lost: { self.remove(scores: $0, lost: $1) }) else { return }
        let stored = answer?.status == 201
        remove(scores: sent, lost: nil) { state, removed in
            if stored { state.stats.scoresStored += removed } else { state.stats.scoresAccepted += removed }
        }
    }

    /// The JSON of a span, short enough for a request.
    private static func text(of span: SagaRaw.NewSpan) -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        guard let text = try? encoder.encode(span) else { return Data() }
        if text.count < mostBody - 200 { return text }
        var span = span
        span.input = span.input.map { Record.cut($0[...], shorterSide) }
        span.output = span.output.map { Record.cut($0[...], shorterSide) }
        return (try? encoder.encode(span)) ?? Data()
    }

    /// Takes out what is still here, lost or not: the end of a session may have done so already, and has counted it.
    private func remove(spans ids: [Int], lost reason: String?, _ then: @Sendable (inout State, Int) -> Void = { _, _ in }) {
        let ids = Set(ids)
        change { state in
            let gone = state.spans.filter { ids.contains($0.id) }
            state.spans.removeAll { ids.contains($0.id) }
            state.bytes -= gone.reduce(0) { $0 + $1.bytes }
            if let reason { Self.lose(&state, \.spansDropped, reason, gone.count) }
            then(&state, gone.count)
        }
    }

    private func remove(scores ids: [Int], lost reason: String?, _ then: @Sendable (inout State, Int) -> Void = { _, _ in }) {
        let ids = Set(ids)
        change { state in
            let gone = state.scores.filter { ids.contains($0.id) }
            state.scores.removeAll { ids.contains($0.id) }
            state.bytes -= gone.reduce(0) { $0 + $1.bytes }
            if let reason { Self.lose(&state, \.scoresDropped, reason, gone.count) }
            then(&state, gone.count)
        }
    }

    // MARK: requests

    private enum Asked {
        /// Without an answer when it could not be read.
        case taken(RawAnswer?)
        /// With the place of the one item for which the server refused all.
        case failed(String, index: Int?)
    }

    /// Sends the records, without those that the server refuses by themselves. Gives the ids of those that were taken, or
    /// nil when all are lost.
    private func deliver(_ what: String, _ ids: [Int], _ texts: [Data], of number: Int, lost: ([Int], String) -> Void) async -> ([Int], RawAnswer?)? {
        var ids = ids, texts = texts
        for refused in 0... {
            let body = Data("{\"\(what)\":[".utf8) + Data(texts.joined(separator: [0x2C])) + Data("]}".utf8)
            switch await ask("/saga/v1/" + what, body, of: number) {
            case .taken(let answer):
                state.withLock { ($0.rest, $0.restUntil) = (Self.firstRest, .zero) }
                return (ids, answer)
            case .failed(_, let index?) where ids.indices.contains(index) && refused < Self.mostRefused:
                texts.remove(at: index)
                lost([ids.remove(at: index)], "refused")
                if ids.isEmpty { return nil }
            case .failed(let reason, _):
                state.withLock { state in
                    state.restUntil = timing.now + state.rest
                    state.rest = min(state.rest * 2, Self.longestRest)
                }
                lost(ids, reason)
                return nil
            }
        }
        return nil
    }

    /// One request with its tries. The ids and times are the same each time, so nothing is stored twice, and a batch may be
    /// sent again like a call that says so. `Sender` decides whether it is.
    private func ask(_ path: String, _ body: Data, of number: Int) async -> Asked {
        let request = RawRequest(method: "POST", path: path, headers: ["Idempotency-Key": UUID().uuidString], idempotent: true,
                                 body: .bytes(body, as: "application/json"))
        var end = Duration.zero
        for tried in 0... {
            guard await rest(until: end, of: number) else { return .failed("signed_out", index: nil) }
            let heard = OSAllocatedUnfairLock(initialState: (status: 0, again: Duration?.none))
            var index: Int?
            do {
                return .taken(try await session.sender(of: BatchTry(session: number, tried: tried, heard: { head in
                    self.hear(head)
                    heard.withLock { $0.status = head.status }
                }, again: { wait in heard.withLock { $0.again = wait } })).send(request))
            } catch {
                let (status, error) = (heard.withLock { $0.status }, error as? OdinError)
                // The server took it, and only its answer could not be read.
                if (200...299).contains(status) { return .taken(nil) }
                if session.session != number || (status == 0 && error?.code == OdinError.ended.code) { return .failed("signed_out", index: nil) }
                if status == 400, case .integer(let place)? = error?.details["index"] { index = place }
            }
            let (status, again) = heard.withLock { $0 }
            let reason = switch status {
            case 0: "unreachable"
            case 401, 403: "forbidden"
            case 429: "rate_limited"
            case 500...: "unavailable"
            default: "refused"
            }
            guard let again else { return .failed(reason, index: index) }
            end = timing.now + again
        }
        return .failed("unreachable", index: nil)
    }

    /// Whatever the status is, nothing is sent before a `Retry-After` ends.
    private func hear(_ head: Head) {
        guard let after = retryAfter(head.headers["retry-after"], now: timing.date) else { return }
        change { $0.notBefore = max($0.notBefore, self.timing.now + .seconds(after)) }
    }

    // MARK: the log

    /// What to say of what was lost, at most once a minute.
    private func told(_ state: inout State, last: Bool = false) -> String? {
        let now = timing.now
        guard !state.untold.isEmpty, last || state.toldAt.map({ now >= $0 + Self.tellEvery }) ?? true else { return nil }
        let numbers = state.untold.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: ", ")
        let hint = state.untold["forbidden"] == nil ? "" : " The user or the client has no right to send traces."
        (state.untold, state.toldAt) = ([:], now)
        return "Traces: spans, contents or scores were not sent: \(numbers).\(hint)"
    }

    static let log: @Sendable (String) -> Void = { Logger(subsystem: "odin", category: "traces").warning("\($0, privacy: .public)") }

    /// Replaces the log.
    func tell(_ tell: @escaping @Sendable (String) -> Void) { teller.withLock { $0 = tell } }

    // MARK: the end of the app

    /// Calls `work` whenever one of `names` is told. It stays: a session is never let go.
    static func watch(_ center: NotificationCenter, _ names: [Notification.Name], _ work: @escaping @Sendable () -> Void) {
        for name in names { _ = center.addObserver(forName: name, object: nil, queue: nil) { _ in work() } }
    }

    /// Sends what waits when the app leaves the screen or ends, as far as the system gives time.
    private func watchTheApp() {
        #if os(macOS)
        // On the main thread, which the app needs no more.
        Self.watch(timing.center, [Notification.Name("NSApplicationWillTerminateNotification")]) { [weak self] in self?.quit(within: 2) }
        #else
        // What is left stays: the app may come back.
        Self.watch(timing.center, [Notification.Name("UIApplicationDidEnterBackgroundNotification"), .NSExtensionHostDidEnterBackground]) { [weak self] in
            guard let self, self.waits else { return }
            ProcessInfo.processInfo.performExpiringActivity(withReason: "odin.traces") { over in
                if !over { _ = self.leave(within: 5) }
            }
        }
        #endif
    }

    private var waits: Bool { state.withLock { !($0.spans.isEmpty && $0.scores.isEmpty) } }

    /// Holds this thread until all that waits is sent, and no longer than `seconds`. Whether it was.
    func leave(within seconds: Double, atOnce: Bool = false) -> Bool {
        guard waits else { return true }
        let done = DispatchSemaphore(value: 0)
        let sent = OSAllocatedUnfairLock(initialState: false)
        let flush = Task.detached(priority: .userInitiated) {
            let all = await self.flush(within: .seconds(seconds), atOnce: atOnce)
            sent.withLock { $0 = all }
            done.signal()
        }
        // By a clock of its own, also when nothing of the library gets to run.
        if done.wait(timeout: .now() + seconds) == .timedOut { flush.cancel() }
        return sent.withLock { $0 }
    }

    /// The app ends: what waits goes out at once, as far as the time allows.
    func quit(within seconds: Double) {
        _ = leave(within: seconds, atOnce: true)
        giveUp()
    }

    /// What still waits is counted and told.
    func giveUp() {
        let told = state.withLock { state -> String? in
            Self.lose(&state, \.spansDropped, "closed", state.spans.count)
            Self.lose(&state, \.scoresDropped, "closed", state.scores.count)
            (state.spans, state.scores, state.bytes) = ([], [], 0)
            Self.settle(&state)
            state.nap?.cancel()
            return self.told(&state, last: true)
        }
        if let told { teller.withLock { $0 }(told) }
    }
}
