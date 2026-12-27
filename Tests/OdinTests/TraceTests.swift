import Foundation
import os
import Testing
@testable import Odin

typealias Fields = [String: JSONValue]

/// The spans or scores of one request.
func records(_ request: Received) -> [Fields] {
    let body = try? JSONDecoder().decode([String: [Fields]].self, from: request.body)
    return body?["spans"] ?? body?["scores"] ?? []
}

extension FakeHeimdall {
    var batches: [[Fields]] { requests("/saga/v1/spans").map(records) }
    var spans: [Fields] { batches.flatMap { $0 } }
    var scores: [Fields] { requests("/saga/v1/scores").flatMap(records) }
    func span(_ name: String) throws -> Fields { try #require(spans.last { $0["name"]?.string == name }) }

    /// A client whose user has signed in.
    func signedIn(capture: Capture = .content) async throws -> OdinClient {
        let odin = try OdinClient(baseURL: url, clientId: "cli_app", redirectURL: URL(string: "com.example.app:/callback"), capture: capture,
                                  tokenStore: store, webSignIn: browser(), timing: time)
        _ = try await odin.auth.signIn()
        return odin
    }
}

private struct Wrong: Error, CustomStringConvertible {
    let description = "sEcReT-message"
}

private func fail(_ error: any Error) async throws {
    await Task.yield()
    throw error
}

/// The blocks of a trace, and how they are sent, against a fake installation on the loopback address.
@Suite(.timeLimit(.minutes(5))) struct TraceTests {
    // MARK: blocks

    @available(iOS 18, macOS 15, *) @Test func Span_RecordsTimeResultFailure() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        time.advance(.seconds(5))
        let result = await odin.trace("answer", kind: .agent, session: "chat 1", tags: ["feature": "x"], meta: ["n": "1"], input: "question") { t in
            time.advance(.milliseconds(1500))
            let found = odin.span("search", kind: .retrieval, input: ["q": "a"]) { inner in
                time.advance(.milliseconds(250))
                inner.record(output: [1, 2])
                return 7
            }
            t.record(output: "answer")
            await Task.yield()
            return found
        }
        #expect(result == 7)
        await #expect(throws: Wrong.self) { try await odin.trace("bad") { _ in try await fail(Wrong()) } }
        #expect(throws: Wrong.self) { try odin.span("bad too") { _ in throw Wrong() } }
        #expect(await odin.flush())

        let outer = try heimdall.span("answer"), inner = try heimdall.span("search")
        #expect(outer["kind"] == "agent" && outer["session"] == "chat 1" && outer["tags"] == .object(["feature": "x"]) && outer["meta"] == .object(["n": "1"]))
        #expect(outer["at"] == "2027-01-15T08:00:05.000Z" && outer["ms"] == 1750 && outer["status"] == "ok")
        #expect(outer["input"] == "question" && outer["output"] == "answer" && outer["parent"] == nil)
        #expect(inner["kind"] == "retrieval" && inner["at"] == "2027-01-15T08:00:06.500Z" && inner["ms"] == 250 && inner["session"] == "chat 1")
        #expect(inner["input"] == #"{"q":"a"}"# && inner["output"] == "[1,2]" && inner["parent"] == outer["span"] && inner["trace"] == outer["trace"])
        for name in ["bad", "bad too"] {
            let bad = try heimdall.span(name)
            #expect(bad["status"] == "error" && bad["meta"] == .object(["error": "Wrong"]) && bad["parent"] == nil && bad["kind"] == "step")
        }
        #expect(outer["trace"]?.string?.wholeMatch(of: /trc_[0-9a-f]{32}/) != nil && outer["span"]?.string?.wholeMatch(of: /spn_[0-9a-f]{32}/) != nil)
        #expect(heimdall.requests("/saga/v1/spans").allSatisfy { !$0.text.contains("sEcReT") && $0.headers["authorization"] != nil })
        #expect(odin.traceStats.spansAccepted == 4 && odin.traceStats.spansWaiting == 0 && odin.traceStats.spansDropped == 0)
    }

    /// The task was stopped, so nothing is wrong with the work.
    @available(iOS 18, macOS 15, *) @Test func aCancelledBlockIsNoFailure() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let begun = Signal()
        let work = Task {
            try await odin.trace("stopped") { _ in
                begun.fire()
                try await until { false }
            }
        }
        await begun.wait()
        work.cancel()
        await #expect(throws: CancellationError.self) { try await work.value }
        await #expect(throws: URLError.self) { try await odin.trace("url") { _ in try await fail(URLError(.cancelled)) } }
        await #expect(throws: URLError.self) { try await odin.trace("lost") { _ in try await fail(URLError(.networkConnectionLost)) } }
        #expect(await odin.flush())
        for name in ["stopped", "url"] {
            let span = try heimdall.span(name)
            #expect(span["status"] == "ok" && span["meta"] == .object(["cancelled": "true"]))
        }
        #expect(try heimdall.span("lost")["meta"] == .object(["error": "URLError"]))
    }

    @available(iOS 18, macOS 15, *) @Test func Nested_And_Parallel_RightParents() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let after = Signal()
        let late = Box<Task<Void, Never>>()
        await odin.trace("root") { root in
            async let left: Void = odin.span("left") { _ in await odin.span("left in") { _ in await Task.yield() } }
            async let right: Void = odin.span("right") { _ in await odin.span("right in") { _ in await Task.yield() } }
            _ = await (left, right)
            await withTaskGroup(of: Void.self) { group in
                for index in 0..<20 { group.addTask { await odin.span("group \(index)") { _ in await Task.yield() } } }
                // A block of the body itself, beside the tasks of the group.
                odin.span("body") { _ in }
            }
            await Task { odin.span("task") { _ in } }.value
            // It knows nothing of the block around it, but the block can be named.
            await Task.detached { odin.span("detached") { _ in } }.value
            await Task.detached { root.span("named") { _ in odin.span("named in") { _ in } } }.value
            late.add(Task {
                await after.wait()
                odin.span("late") { _ in }
                root.span("late named") { _ in }
            })
            odin.trace("own") { _ in }
        }
        after.fire()
        await late.values.first?.value
        #expect(await odin.flush())

        let root = try heimdall.span("root")
        for name in ["left", "right", "body", "task", "named", "late named"] + (0..<20).map({ "group \($0)" }) {
            #expect(try heimdall.span(name)["parent"] == root["span"], "\(name)")
            #expect(try heimdall.span(name)["trace"] == root["trace"], "\(name)")
        }
        for (name, parent) in [("left in", "left"), ("right in", "right"), ("named in", "named")] {
            #expect(try heimdall.span(name)["parent"] == heimdall.span(parent)["span"], "\(name)")
        }
        for name in ["detached", "late", "own"] {
            #expect(try heimdall.span(name)["parent"] == nil && heimdall.span(name)["trace"] != root["trace"], "\(name)")
        }
    }

    /// The block is a part of the caller: a closure of the main actor runs there and may use what belongs to it.
    @MainActor @Test func aBlockRunsWhereItsCallerRuns() async throws {
        final class Model { var count = 0 }
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let model = Model()
        let same = await odin.trace("screen") { t in
            model.count += 1
            await t.span("inner") { _ in
                MainActor.assertIsolated()
                model.count += 1
                await Task.yield()
            }
            return model
        }
        #expect(same === model && model.count == 2)
    }

    @available(iOS 18, macOS 15, *) @Test func aValueThatTheServerWouldRefuseIsMadeToFit() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        odin.trace("", session: String(repeating: "s", count: 300), tags: ["Not A Tag": "x", "password": "sEcReT"],
                   meta: Dictionary(uniqueKeysWithValues: (10..<40).map { ("m\($0)", "x") }), input: ["token": "sEcReT"]) { _ in }
        #expect(throws: Wrong.self) {
            try odin.trace(String(repeating: "n", count: 300), meta: Dictionary(uniqueKeysWithValues: (10..<40).map { ("m\($0)", "x") })) { _ in throw Wrong() }
        }
        #expect(await odin.flush())
        let first = try heimdall.span("unnamed"), second = try heimdall.span(String(repeating: "n", count: 200))
        #expect(first["session"]?.string?.count == 256 && first["tags"] == .object(["password": "[hidden]"]) && first["meta"]?.object?.count == 16)
        #expect(first["input"] == #"{"token":"[hidden]"}"#)
        #expect(second["meta"]?.object?.count == 16 && second["meta"]?.object?["error"] == "Wrong")
    }

    // MARK: how much is sent

    @available(iOS 18, macOS 15, *) @Test func CaptureFacts_SendsNoContent() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let whole = try OdinClient(baseURL: heimdall.url, clientId: "cli_app", capture: .facts, tokenStore: heimdall.store, webSignIn: noWeb, timing: heimdall.time)
        // An installation of its own, inside a block of facts of another one.
        let second = try FakeHeimdall()
        let other = try await second.signedIn()
        @Sendable func fill(_ t: Span) {
            t.record(input: "sEcReT", output: ["a": "sEcReT"])
            t.score("good", 1, comment: "sEcReT")
        }
        await odin.trace("facts", input: "sEcReT", capture: .facts) { t in
            fill(t)
            odin.span("inner", input: "sEcReT") { fill($0) }
            t.span("named", input: "sEcReT") { fill($0) }
            // It asks for more than the block around it lets it have.
            odin.trace("wider", input: "sEcReT", capture: .content) { fill($0) }
            other.trace("other", input: "sEcReT") { fill($0) }
            await Task.detached { t.span("detached", input: "sEcReT") { fill($0) } }.value
            await Task { odin.trace("task", input: "sEcReT") { fill($0) } }.value
            _ = try? await odin.score(trace: t.traceId, "later", 1, comment: "sEcReT")
        }
        whole.trace("whole", input: "sEcReT", capture: .content) { fill($0) }
        _ = try await whole.score(trace: "trc_1", "later", 1, comment: "sEcReT")
        #expect(try whole.withTimeout(.seconds(5)).capture == .facts)
        for (client, server) in [(odin, heimdall), (other, second)] {
            async let all = client.flush()
            // The scores wait for their traces.
            try await server.time.reach(.seconds(3))
            #expect(await all)
        }
        #expect(heimdall.spans.count == 7 && second.spans.count == 1 && heimdall.scores.count == 9 && second.scores.count == 1)
        for request in heimdall.listener.requests + second.listener.requests { #expect(!request.text.contains("sEcReT"), "\(request.path)") }
        #expect(heimdall.spans.allSatisfy { $0["input"] == nil && $0["output"] == nil } && heimdall.scores.allSatisfy { $0["comment"] == nil })
    }

    /// The block that is written to may ask for content: the blocks around the call count as well.
    @available(iOS 18, macOS 15, *) @Test func insideABlockOfFactsNothingIsWrittenIntoAnotherOne() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let whole = try OdinClient(baseURL: heimdall.url, clientId: "cli_app", capture: .facts, tokenStore: heimdall.store, webSignIn: noWeb, timing: heimdall.time)
        await odin.trace("outer", input: "kept") { t in
            @Sendable func fill() {
                t.record(input: "sEcReT", output: "sEcReT")
                t.score("good", 1, comment: "sEcReT")
                // For a request that the app sends itself.
                #expect(t.headers["odin-trace"] == "facts" && t.headers["odin-trace-id"] == t.traceId)
            }
            #expect(t.headers["odin-trace"] == nil)
            odin.trace("facts", capture: .facts) { _ in fill() }
            odin.trace("facts", capture: .facts) { _ in odin.span("deeper") { _ in fill() } }
            whole.trace("of the client") { _ in fill() }
            await odin.trace("task", capture: .facts) { _ in await Task { fill() }.value }
            // What it asked for itself is still written.
            t.record(output: "kept too")
        }
        async let all = odin.flush()
        try await heimdall.time.reach(.seconds(3))
        #expect(await all)
        for request in heimdall.listener.requests { #expect(!request.text.contains("sEcReT"), "\(request.path)") }
        let outer = try heimdall.span("outer")
        #expect(outer["input"] == "kept" && outer["output"] == "kept too" && heimdall.scores.count == 4)
    }

    // MARK: batches

    @available(iOS 18, macOS 15, *) @Test func Batch_Every2sOr50() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("first") { _ in }
        try await until { time.limits.contains(.seconds(2)) }
        time.advance(.milliseconds(1900))
        odin.trace("second") { _ in }
        #expect(heimdall.batches.isEmpty && odin.traceStats.spansWaiting == 2)
        // Counted from the first one.
        try await time.reach(.seconds(2))
        try await until { odin.traceStats.spansAccepted == 2 }
        #expect(heimdall.batches.map(\.count) == [2])
        // Fifty do not wait.
        let now = time.now
        for index in 0..<120 { odin.trace("n\(index)") { _ in } }
        try await until { odin.traceStats.spansAccepted >= 102 }
        #expect(time.now == now)
        #expect(heimdall.batches.allSatisfy { $0.count <= 50 })
        // The rest waits its two seconds.
        try await until { time.limits.contains(now + .seconds(2)) || odin.traceStats.spansWaiting == 0 }
        time.advance(.seconds(2))
        try await until { odin.traceStats.spansAccepted == 122 }
        #expect(heimdall.spans.map { $0["name"]?.string ?? "" } == ["first", "second"] + (0..<120).map { "n\($0)" })
    }

    @available(iOS 18, macOS 15, *) @Test func Queue_Bounded_DropsAndCounts() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }
        let odin = try await heimdall.signedIn()
        for index in 0..<2100 { odin.trace("n\(index)") { _ in } }
        #expect(odin.traceStats.spansWaiting == 2000 && odin.traceStats.spansDropped == 100 && odin.traceStats.reasons == ["queue_full": 100])
        hold.fire()
        #expect(await odin.flush())
        // What was given first stays whole.
        #expect(odin.traceStats.spansAccepted == 2000 && heimdall.spans.last?["name"] == "n1999")

        // The content has a bound of its own: a span goes without it, and is not lost.
        let again = Signal()
        heimdall.change { $0.sagaHold = again }
        let megabyte = String(repeating: "x", count: 1 << 20)
        for index in 0..<20 { odin.trace("big\(index)", input: megabyte) { _ in } }
        let stats = odin.traceStats
        #expect(stats.contentsDropped >= 4 && stats.contentsDropped <= 6 && stats.spansWaiting == 20 && stats.spansDropped == 100)
        again.fire()
        #expect(await odin.flush())
        #expect(heimdall.spans.filter { $0["input"] != nil }.count == 20 - stats.contentsDropped && odin.traceStats.spansAccepted == 2020)
        // One request has at most 4 MB.
        #expect(heimdall.requests("/saga/v1/spans").allSatisfy { $0.body.count <= 4_000_000 })
    }

    @available(iOS 18, macOS 15, *) @Test func aRecordThatIsTooLargeAloneIsMadeShorter() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        // Each byte is six in JSON.
        let control = String(repeating: "\u{1}", count: 1 << 20)
        odin.trace("big", input: control) { $0.record(output: control) }
        #expect(await odin.flush())
        let span = try heimdall.span("big")
        #expect(span["input"]?.string?.isEmpty == false && span["output"]?.string?.isEmpty == false)
        #expect(heimdall.requests("/saga/v1/spans").allSatisfy { $0.body.count <= 4_000_000 })
    }

    /// The program waits for nothing: no time passes, and the server never answers.
    @available(iOS 18, macOS 15, *) @Test func SagaStopped_ProgramNotSlower() async throws {
        let hold = Signal()
        defer { hold.fire() }
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }
        let odin = try await heimdall.signedIn()
        let before = heimdall.time.now
        var sum = 0
        for index in 0..<3000 { sum += odin.trace("n") { t in t.span("in", input: index) { _ in index } } }
        #expect(sum == 2999 * 1500 && heimdall.time.now == before)
        #expect(odin.traceStats.spansDropped == 4000 && odin.traceStats.spansAccepted == 0)
    }

    @available(iOS 18, macOS 15, *) @Test func Flush_Waits() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        // Nothing waits, so there is nothing to wait for.
        #expect(await odin.flush(within: .zero))
        odin.trace("one") { _ in }
        #expect(await odin.flush(within: .zero) == false)
        #expect(await odin.flush(within: .seconds(-5)) == false)

        let ended = Box<Bool>()
        let waiting = Task { ended.add(await odin.flush()) }
        try await until { heimdall.batches.count == 1 }
        #expect(ended.values.isEmpty)
        // What comes later is not waited for.
        odin.trace("two") { _ in }
        // Its time ends, also when the server never answers.
        async let short = odin.flush(within: .seconds(1))
        try await time.reach(.seconds(1))
        #expect(await short == false && ended.values.isEmpty)
        // A caller that is cancelled is let go.
        let stopped = Task { await odin.flush(within: .seconds(100_000)) }
        try await until { time.limits.contains(.seconds(601)) }
        stopped.cancel()
        #expect(await stopped.value == false)
        hold.fire()
        await waiting.value
        #expect(ended.values == [true] && odin.traceStats.spansAccepted >= 1)
        #expect(await odin.flush())
        #expect(heimdall.batches.map(\.count) == [1, 1])
    }

    // MARK: failures

    @available(iOS 18, macOS 15, *) @Test func aBatchIsTriedThreeTimesAndTheNextOneWaits() async throws {
        let heimdall = try FakeHeimdall { $0.saga = [(503, "", nil), (0, "", nil), (502, "", nil)] }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("lost") { _ in }
        try await time.reach(.seconds(2))
        try await time.reach(.milliseconds(2500))
        try await time.reach(.milliseconds(3500))
        // The other is the pause before a fourth try.
        try await until { odin.traceStats.spansDropped == 1 || time.limits.contains(.milliseconds(5500)) }
        try #require(heimdall.batches.count == 3 && odin.traceStats.reasons == ["unavailable": 1])
        // The same record each time, so it is stored once.
        #expect(Set(heimdall.requests("/saga/v1/spans").map(\.text)).count == 1)
        #expect(Set(heimdall.requests("/saga/v1/spans").compactMap { $0.headers["idempotency-key"] }).count == 1)
        // The next one rests two seconds, although there are fifty.
        for index in 0..<50 { odin.trace("n\(index)") { _ in } }
        try await until { time.limits.contains(.milliseconds(5500)) }
        #expect(heimdall.batches.count == 3)
        time.advance(.seconds(2))
        try await until { odin.traceStats.spansAccepted == 50 }
        // Somebody who waits for a flush does not wait for the rest.
        heimdall.change { $0.saga = [(403, error("forbidden"), nil)] }
        odin.trace("refused") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.reasons == ["unavailable": 1, "forbidden": 1])
        odin.trace("good") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansAccepted == 51 && heimdall.batches.count == 6)
    }

    /// The table of what is sent again, for a call that may be made twice and for a batch: the outcomes are the same.
    /// A call has three more tries, and a batch two.
    @available(iOS 18, macOS 15, *) @Test(arguments: [(500, nil, false), (501, nil, false), (505, nil, false), (400, nil, false), (403, nil, false), (404, nil, false), (429, nil, false),
                      (429, "soon", false), (429, "40", false), (429, "11", false), (502, "11", false), (503, "40", false), (504, "11", false), (502, nil, true), (503, nil, true),
                      (504, nil, true), (0, nil, true), (429, "7", true), (503, "7", true), (503, "soon", true)] as [(Int, String?, Bool)])
    func aBatchIsSentAgainAsACallIs(_ status: Int, _ after: String?, _ again: Bool) async throws {
        let server = try Listener(connection: { wire, listener in
            guard let request = wire.request() else { return }
            listener.note(request)
            if status != 0 { wire.answer(status, error("x"), after.map { ["Retry-After": $0] } ?? [:]) }
        })
        #expect(await failure { try await client(server.url).http.send(keyed) }?.status == status)
        #expect(server.requests.count == (again ? 4 : 1))

        let heimdall = try FakeHeimdall { $0.saga = Array(repeating: (status, error("x"), after), count: 9) }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        try await time.reach(.seconds(2))
        for wait in [Duration.milliseconds(500), .seconds(1)] {
            let next = time.now + (after == "7" ? .seconds(7) : wait)
            // The others are the pauses of a batch that would wait for the end of a longer time.
            let waits = [next, time.now + .seconds(11), time.now + .seconds(40)]
            try await until { odin.traceStats.spansDropped == 1 || waits.contains { time.limits.contains($0) } }
            if !again { break }
            time.advance(next - time.now)
        }
        // The others are the pauses before a fourth try.
        if again { try await until { odin.traceStats.spansDropped == 1 || [2, 7].contains { time.limits.contains(time.now + .seconds($0)) } } }
        #expect(odin.traceStats.spansDropped == 1)
        #expect(heimdall.batches.count == (again ? 3 : 1))
    }

    /// Saga takes no token of this user, also a fresh one. The trace is lost, and the app does not notice.
    @available(iOS 18, macOS 15, *) @Test func aBatchThatIsRefusedTwiceDoesNotSignTheUserOut() async throws {
        let refusal = (401, error("invalid_token"), String?.none)
        let heimdall = try FakeHeimdall { $0.saga = [refusal, refusal] }
        let odin = try await heimdall.signedIn()
        let told = Box<String>(), users = Box<String?>()
        odin.auth.session.traces.tell { told.add($0) }
        let listening = await odin.auth.onChange { users.add($0?.id) }
        odin.trace("one") { _ in }
        #expect(await odin.flush())
        #expect(heimdall.batches.count == 2 && odin.traceStats.reasons == ["forbidden": 1])
        #expect(odin.auth.user?.id == "usr_1" && heimdall.revoked.isEmpty && heimdall.kept != nil && !users.values.contains(nil))
        try await until { !told.values.isEmpty }
        #expect(told.values.count == 1)
        #expect(await failure { try await odin.http.send(get) } == nil)
        odin.trace("two") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansAccepted == 1)
        withExtendedLifetime(listening) {}
    }

    /// Nothing at all is sent before the time that the server named, whatever its status, and for a flush neither. A
    /// batch that was refused does not wait for it.
    @available(iOS 18, macOS 15, *) @Test(arguments: [429, 503, 202]) func NothingIsSentBeforeARetryAfterEnds(_ status: Int) async throws {
        let heimdall = try FakeHeimdall { $0.saga = [(status, #"{"accepted":1}"#, "40")] }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        try await time.reach(.seconds(2))
        try await until { heimdall.batches.count == 1 && (odin.traceStats.spansWaiting == 0 || time.limits.contains(.seconds(42))) }
        #expect(odin.traceStats.spansWaiting == 0)
        odin.trace("two") { _ in }
        // It would end before anything may be sent, so it says so at once.
        #expect(await odin.flush(within: .seconds(10)) == false)
        async let long = odin.flush(within: .seconds(60))
        try await until { time.limits.contains(.seconds(62)) && time.limits.contains(.seconds(42)) }
        time.advance(.seconds(39))
        for _ in 0..<1000 { await Task.yield() }
        #expect(heimdall.batches.count == 1)
        try await time.reach(.seconds(42))
        #expect(await long)
        #expect(odin.traceStats.spansAccepted == (status == 202 ? 2 : 1) && odin.traceStats.spansDropped == (status == 202 ? 0 : 1))
    }

    /// After each lost batch the queue rests twice as long, and after a good one it begins anew.
    @available(iOS 18, macOS 15, *) @Test func theRestDoublesUpToAMinute() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        for rests in [[2, 4, 8, 16, 32, 60, 60], [2, 4]] {
            heimdall.change { $0.saga = Array(repeating: (403, error("forbidden"), nil), count: rests.count) }
            odin.trace("lost") { _ in }
            try await time.reach(time.now + .seconds(2))
            for rest in rests {
                try await until { odin.traceStats.spansWaiting == 0 }
                let lost = time.now
                odin.trace("next") { _ in }
                let next = lost + .seconds(rest)
                try await until { time.limits.contains(next) || time.limits.contains(lost + .seconds(2)) }
                #expect(time.limits.contains(next), "\(rest)")
                time.advance(.seconds(60))
            }
            try await until { odin.traceStats.spansWaiting == 0 }
            time.advance(.seconds(60))
        }
        #expect(odin.traceStats.spansAccepted == 2 && odin.traceStats.spansDropped == 9)
    }

    @available(iOS 18, macOS 15, *) @Test func oneSpanThatTheServerRefusesDoesNotCostTheOthers() async throws {
        let refusal = #"{"error":{"code":"span_invalid","message":"x","details":{"index":1,"field":"at","rule":"x"}}}"#
        let heimdall = try FakeHeimdall { $0.saga = [(400, refusal, nil)] }
        let odin = try await heimdall.signedIn()
        for name in ["a", "b", "c"] { odin.trace(name) { _ in } }
        #expect(await odin.flush())
        #expect(heimdall.batches.last?.map { $0["name"] } == ["a", "c"] && odin.traceStats.spansAccepted == 2 && odin.traceStats.reasons == ["refused": 1])
        // Not for ever, and a place that is not there is no place.
        heimdall.change { $0.saga = Array(repeating: (400, refusal, nil), count: 6) }
        for index in 0..<20 { odin.trace("n\(index)") { _ in } }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansDropped == 21 && odin.traceStats.spansWaiting == 0)
        heimdall.change { $0.saga = [(400, refusal.replacingOccurrences(of: "1,", with: "-7,"), nil)] }
        odin.trace("last") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansDropped == 22)
    }

    /// Whatever the server says, the numbers stay possible, and nothing hangs or ends the app.
    @available(iOS 18, macOS 15, *) @Test(arguments: [#"{"accepted":-5}"#, #"{"accepted":7}"#, #"{"accepted":99999999999999999999}"#, #"{"accepted":"x"}"#, "[]", "no JSON", "", String(repeating: "[", count: 5000),
                      String(repeating: "x", count: 3 << 20)])
    func anAnswerThatIsNoAnswer(_ body: String) async throws {
        let heimdall = try FakeHeimdall { $0.saga = [(202, body, nil)] }
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        #expect(await odin.flush())
        let stats = odin.traceStats
        #expect(stats.spansAccepted + stats.spansDropped == 1 && stats.spansWaiting == 0 && heimdall.batches.count == 1)
        odin.trace("two") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansAccepted == stats.spansAccepted + 1)
    }

    /// A server that takes the request and stays silent costs ten seconds a try.
    @available(iOS 18, macOS 15, *) @Test func aTryWithoutAnAnswerEnds() async throws {
        let hold = Signal()
        defer { hold.fire() }
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        try await time.reach(.seconds(2))
        try await time.reach(.seconds(12))
        try await time.reach(.milliseconds(12500))
        try await time.reach(.milliseconds(22500))
        try await time.reach(.milliseconds(23500))
        try await time.reach(.milliseconds(33500))
        try await until { odin.traceStats.spansDropped == 1 }
        #expect(odin.traceStats.reasons == ["unreachable": 1])
    }

    // MARK: scores

    @available(iOS 18, macOS 15, *) @Test func aScoreGoesOutThreeSecondsAfterItsTrace() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        let ids = odin.trace("one") { t in
            t.score("helpful", 1, comment: "good")
            let inner = t.span("in") { inner in
                inner.score(config: "tone", "polite")
                return inner.spanId
            }
            t.score("no number", .number(.nan))
            t.score("", true)
            t.score("list", .array([]))
            return (t.traceId, inner)
        }
        #expect(odin.traceStats.scoresWaiting == 2 && odin.traceStats.scoresDropped == 3 && odin.traceStats.reasons == ["refused": 3])
        async let all = odin.flush()
        try await until { odin.traceStats.spansAccepted == 2 }
        #expect(heimdall.scores.isEmpty)
        try await time.reach(.seconds(3))
        #expect(await all)
        #expect(odin.traceStats.scoresAccepted == 2 && odin.traceStats.scoresStored == 0)
        #expect(heimdall.scores.contains(["trace": .string(ids.0), "name": "helpful", "value": 1, "comment": "good"]))
        #expect(heimdall.scores.contains(["trace": .string(ids.0), "span": .string(ids.1), "config": "tone", "value": "polite"]))
    }

    /// Its trace goes out after two seconds, and the score three seconds after that.
    @available(iOS 18, macOS 15, *) @Test func aScoreIsPutBackWhenItsTraceGoesOutLater() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { $0.score("s", 1) }
        try await time.reach(.seconds(2))
        try await until { odin.traceStats.spansAccepted == 1 && (time.limits.contains(.seconds(3)) || time.limits.contains(.seconds(5))) }
        #expect(time.limits.contains(.seconds(5)) && !time.limits.contains(.seconds(3)))
        time.advance(.seconds(3))
        try await until { odin.traceStats.scoresAccepted == 1 }
    }

    @available(iOS 18, macOS 15, *) @Test func aBlockHasAtMostAHundredScores() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        odin.trace("one") { t in for _ in 0..<130 { t.score("s", 1) } }
        #expect(odin.traceStats.scoresWaiting == 100 && odin.traceStats.scoresDropped == 30 && odin.traceStats.reasons == ["queue_full": 30])
    }

    /// Two thousand wait at most, spans and scores together.
    @available(iOS 18, macOS 15, *) @Test func scoresCountInTheQueueToo() async throws {
        let hold = Signal()
        defer { hold.fire() }
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }
        let odin = try await heimdall.signedIn()
        let span = odin.trace("first") { $0 }
        for _ in 0..<1000 { span.score("s", 1) }
        for _ in 0..<1010 { odin.trace("n") { _ in } }
        #expect(odin.traceStats.scoresWaiting == 1000 && odin.traceStats.spansWaiting == 1000 && odin.traceStats.spansDropped == 11)
        span.score("s", 1)
        #expect(odin.traceStats.scoresWaiting == 1000 && odin.traceStats.scoresDropped == 1)
    }

    /// The server takes no longer one.
    @available(iOS 18, macOS 15, *) @Test func aBlockIsNeverLongerThanADay() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("long") { _ in time.advance(.seconds(90_000)) }
        #expect(await odin.flush())
        #expect(try heimdall.span("long")["ms"] == 86_400_000)
    }

    /// 1500 scores with 16,000 bytes of text each are more than may wait.
    @available(iOS 18, macOS 15, *) @Test func theTextsOfScoresHaveTheSameBound() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let long = String(repeating: "\u{1F600}", count: 2000)
        let span = odin.trace("one") { $0 }
        for _ in 0..<1500 { span.score("s", .string(long), comment: long) }
        let stats = odin.traceStats
        #expect(stats.scoresWaiting > 900 && stats.scoresWaiting < 1100 && stats.scoresWaiting + stats.scoresDropped == 1500)
        #expect(stats.reasons == ["queue_full": stats.scoresDropped])
    }

    @available(iOS 18, macOS 15, *) @Test func aScoreOfItsOwnSaysWhetherItIsStored() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        #expect(try await odin.score(trace: "trc_1", span: "spn_1", "helpful", true) == ("scr_1", false))
        heimdall.change { $0.scored = 201 }
        #expect(try await odin.score(trace: "trc_1", config: "stars", 4.5, comment: "x").stored)
        #expect(heimdall.scores == [["trace": "trc_1", "span": "spn_1", "name": "helpful", "value": true], ["trace": "trc_1", "config": "stars", "value": 4.5, "comment": "x"]])
        for value in [JSONValue.null, .number(.infinity), "", .object([:])] {
            #expect(await failure { try await odin.score(trace: "trc_1", "a", value) }?.reason == .invalidUse)
        }
        #expect(await failure { try await odin.score(trace: "", "a", 1) }?.reason == .invalidUse)
        #expect(heimdall.scores.count == 2)
    }

    // MARK: whose it is

    /// What was made under one user never goes out as another, nor after the sign-out.
    @available(iOS 18, macOS 15, *) @Test func aSpanStaysWithItsUser() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let first = try #require(heimdall.refresh)
        odin.trace("waits", input: "of one") { $0.score("s", 1) }
        await odin.trace("open", input: "of one") { t in
            _ = try? await odin.auth.signOut()
            #expect(heimdall.revoked == [first])
            #expect(odin.traceStats.spansWaiting == 0 && odin.traceStats.scoresWaiting == 0)
            #expect(odin.traceStats.spansDropped == 1 && odin.traceStats.scoresDropped == 1 && odin.traceStats.reasons == ["signed_out": 2])
            heimdall.change { $0.subject = "usr_2" }
            _ = try? await odin.auth.signIn()
            #expect(odin.auth.user?.id == "usr_2")
            // The work began for the first user, so all of it is that user's.
            odin.span("inside", input: "of one") { _ in }
            odin.trace("new inside", input: "of one") { _ in }
            t.span("named", input: "of one") { _ in }
            await Task { odin.span("task", input: "of one") { _ in } }.value
            // Not even kept.
            #expect(odin.traceStats.spansWaiting == 0)
        }
        odin.trace("of two", input: "of two") { _ in }
        #expect(await odin.flush())
        #expect(heimdall.spans.map { $0["name"] } == ["of two"])
        #expect(!heimdall.listener.requests.contains { $0.text.contains("of one") })
        #expect(odin.traceStats.spansDropped == 6 && odin.traceStats.reasons == ["signed_out": 7])
    }

    /// Two installations: the block of the second stands between the work and the user it was begun for.
    @available(iOS 18, macOS 15, *) @Test func aBlockOfAnotherClientDoesNotHideWhoseWorkItIs() async throws {
        let heimdall = try FakeHeimdall(), second = try FakeHeimdall()
        let odin = try await heimdall.signedIn(), other = try await second.signedIn()
        let begun = Box<Span>(), done = Signal()
        await odin.trace("open", input: "of one") { _ in
            await other.trace("between") { b in
                heimdall.change { $0.subject = "usr_2" }
                _ = try? await odin.auth.signIn()
                #expect(odin.auth.user?.id == "usr_2")
                odin.trace("trace", input: "of one") { _ in }
                odin.span("span", input: "of one") { _ in }
                other.span("deeper") { _ in odin.trace("behind two", input: "of one") { _ in } }
                await Task { odin.trace("task", input: "of one") { _ in } }.value
                // The block is named, and the work is still that of the first user.
                await Task.detached { b.span("named") { _ in odin.trace("in a named one", input: "of one") { _ in } } }.value
                // A block of the second user, which the work of the first one can reach.
                let two = Task.detached {
                    await odin.trace("of two", input: "of two") { t in
                        begun.add(t)
                        await done.wait()
                    }
                }
                try? await until { !begun.values.isEmpty }
                begun.values.first?.record(output: "of one")
                begun.values.first?.score("s", "of one")
                begun.values.first?.span("below", input: "of one") { _ in }
                done.fire()
                await two.value
                #expect(odin.traceStats.spansWaiting == 1 && odin.traceStats.scoresWaiting == 0)
            }
        }
        // Not by a flush: it would wait for a score that is wrongly there.
        heimdall.time.advance(.seconds(2))
        try await until { odin.traceStats.spansAccepted > 0 }
        #expect(heimdall.spans.map { $0["name"] } == ["of two"] && !heimdall.listener.requests.contains { $0.text.contains("of one") })
        #expect(odin.traceStats.spansDropped == 7 && odin.traceStats.contentsDropped == 1 && odin.traceStats.scoresDropped == 1 && odin.traceStats.reasons == ["signed_out": 9])
        // The other client has the same user as before.
        #expect(await other.flush())
        #expect(other.traceStats.spansAccepted == 3 && other.traceStats.spansDropped == 0)
    }

    /// Many threads, batches on their way, and a user who leaves in the middle: each span is counted once, and none of the
    /// first user comes with the token of the second.
    @available(iOS 18, macOS 15, *) @Test func everySpanIsCountedOnce() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        _ = try await odin.http.send(get)
        let first = try #require(heimdall.requests("/x").last?.headers["authorization"])
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<8 { group.addTask { for _ in 0..<200 { await odin.trace("one") { _ in await Task.yield() } } } }
            group.addTask {
                try? await until { odin.traceStats.spansAccepted > 0 }
                heimdall.change { $0.subject = "usr_2" }
                _ = try? await odin.auth.signIn()
                odin.trace("two") { _ in }
            }
        }
        #expect(await odin.flush())
        let stats = odin.traceStats
        #expect(stats.spansAccepted + stats.spansDropped == 1601 && stats.spansWaiting == 0)
        #expect(heimdall.requests("/saga/v1/spans").allSatisfy { !records($0).contains { $0["name"] == "two" } || $0.headers["authorization"] != first })
        #expect(heimdall.spans.contains { $0["name"] == "two" })
    }

    /// The user leaves while a batch is between two tries.
    @available(iOS 18, macOS 15, *) @Test func aBatchIsNotTriedAgainAfterItsUserHasLeft() async throws {
        let heimdall = try FakeHeimdall { $0.saga = [(503, "", nil)] }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        try await time.reach(.seconds(2))
        try await until { time.limits.contains(.milliseconds(2500)) }
        heimdall.change { $0.subject = "usr_2" }
        _ = try await odin.auth.signIn()
        #expect(odin.traceStats.spansWaiting == 0)
        time.advance(.seconds(1))
        odin.trace("two") { _ in }
        #expect(await odin.flush())
        #expect(heimdall.spans.map { $0["name"] } == ["one", "two"] && odin.traceStats.reasons == ["signed_out": 1])
    }

    @available(iOS 18, macOS 15, *) @Test func withoutAUserNothingIsSent() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        odin.trace("nobody") { _ in }
        #expect(await odin.flush())
        #expect(heimdall.batches.isEmpty && odin.traceStats.reasons == ["signed_out": 1])
    }

    /// The app has started anew: a trace may come before `ready()`.
    @available(iOS 18, macOS 15, *) @Test func aUserWhoWasKeptNeedsNoSignIn() async throws {
        let heimdall = try FakeHeimdall()
        _ = try await heimdall.signedIn()
        let store = MemoryStore()
        store.write(try #require(heimdall.kept).secret(), as: "cli_app@\(heimdall.url.absoluteString)")
        let odin = try heimdall.client(store: store)
        odin.trace("early") { _ in }
        #expect(await odin.flush())
        #expect(heimdall.spans.map { $0["name"] } == ["early"] && odin.traceStats.spansAccepted == 1)
    }

    /// Two clients of the app with the same session share one queue.
    @available(iOS 18, macOS 15, *) @Test func theTokenIsRenewedForABatch() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        heimdall.expire()
        try odin.withTimeout(.seconds(5)).trace("one") { _ in }
        #expect(await odin.flush())
        #expect(odin.traceStats.spansAccepted == 1 && heimdall.renewals.count == 1)
    }
}
