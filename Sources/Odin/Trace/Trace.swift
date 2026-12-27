import Foundation
import os

/// What the blocks of one client share.
struct Tracer: Sendable {
    let session: Session
    let facts: Bool

    /// The block under which new work begins: the one that runs now, if it is of this installation and client.
    var parent: Frame? {
        guard let frame = Present.frame, frame.isOpen, frame.session === session else { return nil }
        return frame
    }
}

/// One block of a trace: a piece of work with its time, its result and its failure.
///
/// It ends with the function that it was made for. After that only `trace`, `span`, `score` and `headers` do anything.
public final class Span: Sendable, Hidden {
    /// What a block does.
    public enum Kind: String, Sendable {
        case agent, tool, retrieval, step, event, custom
    }

    /// How a block ended.
    enum Ending: Sendable {
        case done, cancelled
        /// With the type of the error.
        case failed(String)
        /// Its end was not seen. When something was last seen of it.
        case unfinished(Duration)

        init(_ error: any Error) {
            // The error is not asked anything: its message can hold content, and its code is the app's.
            let kind = type(of: error)
            // An error of the network arrives as an object of the system.
            let network = kind == URLError.self || kind is NSError.Type ? error as? URLError : nil
            let stopped = error is CancellationError || network?.code == .cancelled
            self = stopped ? .cancelled : .failed(network == nil ? String(describing: kind) : "URLError")
        }
    }

    private struct State {
        var input: String?
        var output: String?
        var scores: [SagaRaw.NewScore] = []
    }

    private static let mostScores = 100
    private static let longest = Duration.milliseconds(86_400_000)

    /// The id of the trace, for a score that comes later.
    public let traceId: String
    /// The id of this block.
    public let spanId: String
    let frame: Frame
    private let tracer: Tracer
    private let parent: String?
    private let name: String
    private let kind: Kind
    private let tags: [String: String]
    private let meta: [String: String]
    private let state = OSAllocatedUnfairLock(initialState: State())

    init(_ tracer: Tracer, under parent: Frame?, _ name: String, _ kind: Kind, conversation: String?, tags: [String: String], meta: [String: String],
         input: Any?, capture: Capture) {
        let around = Present.frame
        let now = tracer.session.timing.now
        traceId = parent?.trace ?? Self.id("trc_")
        spanId = Self.id("spn_")
        self.tracer = tracer
        self.parent = parent?.span
        self.name = name.isEmpty ? "unnamed" : Record.label(name, Record.longestName)
        self.kind = kind
        self.tags = Record.pairs(tags)
        self.meta = Record.pairs(meta)
        frame = Frame(
            // Work that goes on after its block has ended begins a trace of its own, and is still that user's.
            session: tracer.session, around: [around, parent].compactMap(\.self), trace: traceId, span: spanId,
            conversation: parent == nil ? conversation.map { Record.label($0, Record.longestValue) } : parent?.conversation,
            // Only ever lowered: nothing that begins inside a block of facts sends content, whatever it asks for.
            facts: tracer.facts || capture == .facts || parent?.facts ?? false || around?.facts ?? false,
            // From the block around by the steady clock, so that a clock that is set meanwhile bends no trace.
            at: parent.map { $0.at.addingTimeInterval((now - $0.begun).inSeconds) } ?? tracer.session.timing.date, begun: now)
        record(input: input)
    }

    /// Not from a generator that the app could give a seed.
    private static func id(_ prefix: String) -> String {
        var source = SystemRandomNumberGenerator()
        return prefix + (0..<2).map { _ in
            let part = String(source.next(), radix: 16)
            return String(repeating: "0", count: 16 - part.count) + part
        }.joined()
    }

    /// Writes down what went in and what came out, now and on this thread. A text stays as it is; numbers, dates, lists,
    /// dictionaries and `JSONValue` become JSON; of any other type only the name is written. Nothing is written when this
    /// block, or one around the call, sends facts alone.
    ///
    /// A value whose name is that of a secret, such as `password` or `authorization`, is `[hidden]`, also in a list where
    /// it stands behind its name. Any other secret inside a text is not found.
    public func record(input: Any? = nil, output: Any? = nil) {
        guard !frame.facts, !Present.facts, frame.isOpen, input != nil || output != nil else { return }
        guard Present.belongs(to: frame) else { return tracer.session.traces.lose(\.contentsDropped, "signed_out") }
        let input = Record.content(input), output = Record.content(output)
        state.withLock { state in
            if let input { state.input = input }
            if let output { state.output = output }
        }
    }

    /// Runs `work` as a block below this one, wherever it runs, also in a detached task.
    public func span<T>(_ name: String, kind: Kind = .step, tags: [String: String] = [:], meta: [String: String] = [:], input: Any? = nil,
                        isolation: isolated (any Actor)? = #isolation, _ work: @escaping (Span) async throws -> T) async rethrows -> T {
        try await Span(tracer, under: frame, name, kind, conversation: nil, tags: tags, meta: meta, input: input, capture: .content).run(work)
    }

    /// The same for work that does not wait.
    @available(iOS 18, macOS 15, *)
    public func span<T>(_ name: String, kind: Kind = .step, tags: [String: String] = [:], meta: [String: String] = [:], input: Any? = nil,
                        _ work: (Span) throws -> T) rethrows -> T {
        try Span(tracer, under: frame, name, kind, conversation: nil, tags: tags, meta: meta, input: input, capture: .content).run(work)
    }

    /// Scores this block, or the whole trace on its first block. It is sent some seconds after the trace, because a user's
    /// score is kept only on a stored trace. The value is a number, a text or a truth.
    public func score(_ name: String, _ value: JSONValue, comment: String? = nil) {
        score(NewScore(name: name, config: nil, value, comment))
    }

    /// The same by a score config of the installation.
    public func score(config: String, _ value: JSONValue, comment: String? = nil) {
        score(NewScore(name: nil, config: config, value, comment))
    }

    private func score(_ new: NewScore) {
        let queue = tracer.session.traces
        guard Present.belongs(to: frame) else { return queue.lose(\.scoresDropped, "signed_out") }
        guard let score = new.body(trace: traceId, span: parent == nil ? nil : spanId, facts: frame.facts) else { return queue.lose(\.scoresDropped, "refused") }
        // The trace comes first.
        let kept = state.withLock { state -> Bool? in
            guard frame.isOpen else { return nil }
            guard state.scores.count < Self.mostScores else { return false }
            state.scores.append(score)
            return true
        }
        if kept == nil { queue.add(score, of: frame.number) } else if kept == false { queue.lose(\.scoresDropped, "queue_full") }
    }

    /// The headers that join a model call to this block, for a request that the library does not send itself. They hold no
    /// credential. A call through `OdinClient.http` has them already.
    public var headers: [String: String] { frame.headers(facts: frame.facts || Present.facts) }

    // MARK: running and ending

    func run<T>(isolation: isolated (any Actor)? = #isolation, _ work: @escaping (Span) async throws -> T) async rethrows -> T {
        do {
            let result = try await Present.$frame.withValue(frame) { try await work(self) }
            finish(with: result)
            return result
        } catch {
            end(Ending(error))
            throw error
        }
    }

    @available(iOS 18, macOS 15, *)
    func run<T>(_ work: (Span) throws -> T) rethrows -> T {
        do {
            let result = try Present.$frame.withValue(frame) { try work(self) }
            finish(with: result)
            return result
        } catch {
            end(Ending(error))
            throw error
        }
    }

    /// A block that gives back a stream of the library goes on until the stream has ended.
    private func finish(with result: Any) {
        switch result {
        case let events as EventStream: events.reading.watch.follow(self)
        case let bytes as ByteStream: bytes.reading.watch.follow(self)
        default: end(.done)
        }
    }

    func end(_ ending: Ending) {
        let timing = tracer.session.timing
        // Inside the lock, so that a score goes either with the block or after it.
        guard let last = state.withLock({ state -> State? in
            guard frame.end() else { return nil }
            defer { state = State() }
            return state
        }) else { return }
        var until = timing.now, failed = false, note: (String, String)?
        switch ending {
        case .done: break
        case .cancelled: note = ("cancelled", "true")
        case .failed(let type): (failed, note) = (true, ("error", Record.label(type, Record.longestValue)))
        case .unfinished(let seen): (until, note) = (seen, ("unfinished", "true"))
        }
        var meta = meta
        if let note {
            while meta.count >= Record.mostPairs, meta[note.0] == nil, let name = meta.keys.max() { meta[name] = nil }
            meta[note.0] = note.1
        }
        let took = min(max(.zero, until - frame.begun), Self.longest)
        let queue = tracer.session.traces
        queue.add(SagaRaw.NewSpan(
            at: isoText(frame.at), input: last.input, kind: .init(rawValue: kind.rawValue), meta: meta.isEmpty ? nil : meta, ms: Int((took.inSeconds * 1000).rounded()),
            name: name, output: last.output, parent: parent, session: frame.conversation, span: spanId, status: failed ? .error : .ok,
            tags: tags.isEmpty ? nil : tags, trace: traceId), of: frame.number)
        for score in last.scores { queue.add(score, of: frame.number) }
    }
}

/// A score as the app gives it.
struct NewScore {
    let name: String?
    let config: String?
    let value: JSONValue
    let comment: String?

    init(name: String?, config: String?, _ value: JSONValue, _ comment: String?) {
        self.name = name
        self.config = config
        self.value = value
        self.comment = comment
    }

    /// Nil when it is no score. Whoever has asked for facts gets no comment sent.
    func body(trace: String, span: String?, facts: Bool) -> SagaRaw.NewScore? {
        let made: SagaRaw.NewScore.Value
        switch value {
        case .integer(let number): made = .number(Double(number))
        case .number(let number) where number.isFinite: made = .number(number)
        case .bool(let truth): made = .boolean(truth)
        case .string(let text) where !text.isEmpty: made = .string(Record.label(text, 2000))
        default: return nil
        }
        guard !trace.isEmpty, !(name ?? config ?? "").isEmpty else { return nil }
        return SagaRaw.NewScore(comment: !facts && !Present.facts ? comment.map { Record.label($0, 2000) } : nil, config: config.map { Record.label($0, Record.longestName) },
                                name: name.map { Record.label($0, 60) }, span: span, trace: trace, value: made)
    }
}

extension Duration {
    var inSeconds: Double { Double(components.seconds) + Double(components.attoseconds) / 1e18 }
}

extension OdinClient {
    private var tracer: Tracer { Tracer(session: auth.session, facts: capture == .facts) }

    /// Runs `work` as the first block of a new trace, and gives back what it returns or throws. The trace never changes
    /// what `work` does.
    ///
    /// ```swift
    /// let answer = try await odin.trace("answer", session: chat.id) { t in
    ///     let found = try await t.span("search", kind: .retrieval, input: question) { _ in try await search(question) }
    ///     return try await HuginnRaw.createChatCompletion(over: odin.http, body: ask(question, found))  // joined by itself
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - name: What the work is, at most 200 characters. The name, `session`, `tags` and `meta` are always sent.
    ///   - session: The conversation that the trace belongs to, at most 256 characters.
    ///   - tags: At most 16. A name has 1 to 32 of `a-z0-9_`, a value at most 256 characters. What does not fit is left out.
    ///   - meta: As `tags`.
    ///   - input: What went in; see `Span.record`.
    ///   - capture: `.facts` sends no content of this block and of all that runs inside it. A block cannot widen what the
    ///     client or a block around it has lowered.
    public func trace<T>(_ name: String, kind: Span.Kind = .step, session: String? = nil, tags: [String: String] = [:], meta: [String: String] = [:],
                         input: Any? = nil, capture: Capture = .content, isolation: isolated (any Actor)? = #isolation,
                         _ work: @escaping (Span) async throws -> T) async rethrows -> T {
        try await Span(tracer, under: nil, name, kind, conversation: session, tags: tags, meta: meta, input: input, capture: capture).run(work)
    }

    /// The same for work that does not wait.
    @available(iOS 18, macOS 15, *)
    public func trace<T>(_ name: String, kind: Span.Kind = .step, session: String? = nil, tags: [String: String] = [:], meta: [String: String] = [:],
                         input: Any? = nil, capture: Capture = .content, _ work: (Span) throws -> T) rethrows -> T {
        try Span(tracer, under: nil, name, kind, conversation: session, tags: tags, meta: meta, input: input, capture: capture).run(work)
    }

    /// Runs `work` as a block below the one that runs now, or as a new trace when there is none.
    ///
    /// The block that runs now is known in child tasks, in task groups and in `Task { }`. It is not known in
    /// `Task.detached`, on a queue of Dispatch and in a callback: there use `Span.span`.
    public func span<T>(_ name: String, kind: Span.Kind = .step, tags: [String: String] = [:], meta: [String: String] = [:], input: Any? = nil,
                        isolation: isolated (any Actor)? = #isolation, _ work: @escaping (Span) async throws -> T) async rethrows -> T {
        try await Span(tracer, under: tracer.parent, name, kind, conversation: nil, tags: tags, meta: meta, input: input, capture: .content).run(work)
    }

    /// The same for work that does not wait.
    @available(iOS 18, macOS 15, *)
    public func span<T>(_ name: String, kind: Span.Kind = .step, tags: [String: String] = [:], meta: [String: String] = [:], input: Any? = nil,
                        _ work: (Span) throws -> T) rethrows -> T {
        try Span(tracer, under: tracer.parent, name, kind, conversation: nil, tags: tags, meta: meta, input: input, capture: .content).run(work)
    }

    /// Scores a trace, or one block of it, at once: for an opinion that comes later, such as the user's. `stored` is false
    /// when the installation has only taken it: a user's score is kept only if the trace is stored, which takes some
    /// seconds after its end. The value is a number, a text or a truth.
    @discardableResult
    public func score(trace: String, span: String? = nil, _ name: String, _ value: JSONValue, comment: String? = nil) async throws -> (id: String, stored: Bool) {
        try await send(NewScore(name: name, config: nil, value, comment), trace, span)
    }

    /// The same by a score config of the installation.
    @discardableResult
    public func score(trace: String, span: String? = nil, config: String, _ value: JSONValue, comment: String? = nil) async throws -> (id: String, stored: Bool) {
        try await send(NewScore(name: nil, config: config, value, comment), trace, span)
    }

    private func send(_ new: NewScore, _ trace: String, _ span: String?) async throws -> (id: String, stored: Bool) {
        guard let score = new.body(trace: trace, span: span, facts: capture == .facts) else {
            throw OdinError(reason: .invalidUse, message: "A score needs a trace, a name, and a value that is a number, a text or a truth")
        }
        // Not the generated function: only the status says whether it is stored.
        let answer = try await http.send(RawRequest(method: "POST", path: "/saga/v1/scores", body: .json(SagaRaw.NewScores(scores: [score]))))
        return (try answer.json(SagaRaw.ScoreIds.self).ids.first ?? "", answer.status == 201)
    }

    /// Waits until the spans and scores that have ended so far are sent or given up, 10 seconds at most unless told
    /// otherwise, and never longer than 10 minutes. False when the time ended first, when the installation asked for a
    /// longer pause, and when the task was cancelled. Call it before `auth.signOut()`, which drops what waits.
    @discardableResult
    public func flush(within time: Duration = .seconds(10)) async -> Bool { await auth.session.traces.flush(within: time) }

    /// What became of the traces and scores.
    public var traceStats: TraceStats { auth.session.traces.stats }
}
