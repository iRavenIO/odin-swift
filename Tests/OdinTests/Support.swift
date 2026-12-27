import Foundation
import os
@testable import Odin

/// Time that the test moves. A pause between two tries takes no time and moves it.
final class FakeTime: Timing {
    private struct Waiter {
        let id: Int
        let end: Duration
        let reader: CheckedContinuation<Void, any Error>
    }
    private struct State {
        var now = Duration.zero
        var pauses: [Duration] = []
        var limits: [Waiter] = []
        var cancelled: Set<Int> = []
        var next = 0
        var watchers: [(CheckedContinuation<Void, Never>)] = []
        var beforePause: (@Sendable () -> Void)?
    }
    private let state = OSAllocatedUnfairLock(uncheckedState: State())
    let chance: Double
    /// Of its own: the end of the app in one test is not the end of all.
    let center = NotificationCenter()
    static let start = Date(timeIntervalSince1970: 1_800_000_000)

    init(chance: Double = 0) { self.chance = chance }

    var now: Duration { state.withLock { $0.now } }
    var date: Date { Self.start.addingTimeInterval(Double(now.components.seconds)) }
    var pauses: [Duration] { state.withLock { $0.pauses } }
    func random() -> Double { chance }
    func beforePause(_ work: @escaping @Sendable () -> Void) { state.withLock { $0.beforePause = work } }

    func pause(_ time: Duration) async throws {
        state.withLock { $0.beforePause }?()
        try Task.checkCancellation()
        state.withLock { $0.pauses.append(time) }
        advance(time)
    }

    func advance(_ time: Duration) {
        let due = state.withLockUnchecked { state in
            state.now += time
            let due = state.limits.filter { $0.end <= state.now }
            state.limits.removeAll { $0.end <= state.now }
            return due
        }
        for waiter in due { waiter.reader.resume() }
    }

    func limit(until end: Duration) async throws {
        let id = state.withLock { state in
            state.next += 1
            return state.next
        }
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (reader: CheckedContinuation<Void, any Error>) in
                let (result, watchers) = state.withLockUnchecked { state -> (Result<Void, any Error>?, [CheckedContinuation<Void, Never>]) in
                    if state.cancelled.contains(id) { return (.failure(CancellationError()), []) }
                    if end <= state.now { return (.success(()), []) }
                    state.limits.append(Waiter(id: id, end: end, reader: reader))
                    defer { state.watchers = [] }
                    return (nil, state.watchers)
                }
                if let result { reader.resume(with: result) }
                for watcher in watchers { watcher.resume() }
            }
        } onCancel: {
            let waiter = state.withLockUnchecked { state in
                state.cancelled.insert(id)
                let found = state.limits.first { $0.id == id }
                state.limits.removeAll { $0.id == id }
                return found
            }
            waiter?.reader.resume(throwing: CancellationError())
        }
    }

    /// The times that something waits for.
    var limits: [Duration] { state.withLockUnchecked { $0.limits.map(\.end) } }

    /// Moves to `end` as soon as something waits for exactly that time.
    func reach(_ end: Duration, file: String = #fileID, line: Int = #line) async throws {
        try await until(file: file, line: line) { limits.contains(end) }
        advance(end - now)
    }

    /// Returns when something waits for a limit.
    func untilLimited() async {
        await withCheckedContinuation { watcher in
            let already = state.withLockUnchecked { state in
                if state.limits.isEmpty { state.watchers.append(watcher) }
                return !state.limits.isEmpty
            }
            if already { watcher.resume() }
        }
    }
}

/// Collects what a listener or a server saw.
final class Box<T: Sendable>: Sendable {
    private let state: OSAllocatedUnfairLock<[T]>
    init(_ values: [T] = []) { state = OSAllocatedUnfairLock(initialState: values) }
    var values: [T] { state.withLock { $0 } }
    func add(_ value: T) { state.withLock { $0.append(value) } }
}

/// The browser of a test: it is given the address and says where it came back to.
struct FakeWeb: WebSignIn {
    let visit: @Sendable (URL, URL) async throws -> URL
    func open(_ address: URL, callback: URL) async throws -> URL { try await visit(address, callback) }
}

struct FakeSheet: PasskeySheet {
    let ask: @Sendable (Data, String) async throws -> PasskeyProof
    func sign(_ challenge: Data, for host: String) async throws -> PasskeyProof { try await ask(challenge, host) }
}

let noWeb = FakeWeb { _, _ in throw OdinError(reason: .signInCancelled, message: "no browser in this test") }

func client(_ url: URL, time: any Timing = FakeTime(), store: any TokenStore = MemoryStore(), web: any WebSignIn = noWeb,
            sheet: any PasskeySheet = FakeSheet { _, _ in throw CancellationError() }, timeout: Duration = .seconds(60),
            answer: Int = 100_000_000, event: Int = 10_000_000, scopes: [String] = []) throws -> OdinClient {
    try OdinClient(baseURL: url, clientId: "cli_app", redirectURL: URL(string: "com.example.app:/callback"), scopes: scopes, timeout: timeout,
                   maxAnswerBytes: answer, maxEventBytes: event, tokenStore: store, webSignIn: web, passkeySheet: sheet, timing: time)
}

/// The error of `work`, or nil when it threw none or another one.
func failure<T>(_ work: () async throws -> T) async -> OdinError? {
    do {
        _ = try await work()
        return nil
    } catch {
        return error as? OdinError
    }
}

struct NeverHappened: Error {
    let file: String, line: Int
}

/// Lets the others run until `done`. What does not happen within two minutes never does, and the test fails there; the
/// time limit of the test ends it too.
func until(file: String = #fileID, line: Int = #line, _ done: () -> Bool) async throws {
    let end = ContinuousClock.now + .seconds(120)
    var asked = 0
    while !done() {
        guard ContinuousClock.now < end else { throw NeverHappened(file: file, line: line) }
        asked += 1
        // After a while the question is asked less often, so that the machine is free for what is waited for.
        if asked < 1000 { await Task.yield() } else { try await Task.sleep(for: .milliseconds(2)) }
        try Task.checkCancellation()
    }
}

let get = RawRequest(method: "GET", path: "/x")
let post = RawRequest(method: "POST", path: "/x")
let keyed = RawRequest(method: "POST", path: "/x", idempotent: true)

func error(_ code: String, _ message: String = "words", id: String = "req_1") -> String {
    #"{"error":{"code":"\#(code)","message":"\#(message)","request_id":"\#(id)","details":{"a":1}}}"#
}
