import Foundation
import os
import Testing
@testable import Odin

private let chat = "/huginn/v1/chat/completions"
private func call(_ path: String = chat, _ headers: [String: String] = [:]) -> RawRequest { RawRequest(method: "POST", path: path, headers: headers) }

/// How a model call finds its block, and how a stream keeps its block open.
@Suite(.timeLimit(.minutes(5))) struct JoinTests {
    private func marks(_ request: Received) -> [String: String] {
        ["odin-trace-id", "odin-parent-id", "odin-session-id", "odin-trace"].reduce(into: [:]) { $0[$1] = request.headers[$1] }
    }

    @available(iOS 18, macOS 15, *) @Test func ModelCall_CarriesTraceHeaders() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        _ = try await odin.http.send(call("/huginn/v1/outside"))
        let ids = try await odin.trace("root", session: "chat-1") { root in
            _ = try await HuginnRaw.createChatCompletion(over: odin.http, body: .init(messages: .array([]), model: "chat"))
            return try await odin.span("in") { inner in
                // In a child task and through a stream too.
                async let child = odin.http.send(call("/huginn/v1/messages"))
                _ = try await child
                try await odin.http.events(call("/huginn/v1/responses")).close()
                try await odin.http.stream(call("/huginn/p/openai/v1/x")).close()
                _ = try await odin.http.send(call("/huginn/v1/embeddings"))
                // No model is called by these.
                _ = try await odin.http.send(call("/huginn/v1/usage"))
                _ = try await odin.http.send(get)
                return (root.traceId, root.spanId, inner.spanId)
            }
        }
        _ = try await odin.http.send(call())
        func seen(_ path: String) -> [[String: String]] { heimdall.requests(path).map(marks) }
        #expect(seen(chat) == [["odin-trace-id": ids.0, "odin-parent-id": ids.1, "odin-session-id": "chat-1"], [:]])
        for path in ["/huginn/v1/messages", "/huginn/v1/responses", "/huginn/p/openai/v1/x", "/huginn/v1/embeddings"] {
            #expect(seen(path) == [["odin-trace-id": ids.0, "odin-parent-id": ids.2, "odin-session-id": "chat-1"]], "\(path)")
        }
        for path in ["/huginn/v1/usage", "/huginn/v1/outside", "/x"] { #expect(seen(path) == [[:]], "\(path)") }
        // The gateway takes a conversation in the form of an id alone.
        for session in ["not an id", "not/an/id", String(repeating: "a", count: 65)] {
            try await odin.trace("root", session: session) { _ in _ = try await odin.http.send(call("/huginn/v1/messages")) }
            #expect(seen("/huginn/v1/messages").last?.keys.sorted() == ["odin-parent-id", "odin-trace-id"], "\(session)")
        }
    }

    /// Every route of the description that takes the headers is known, and no other.
    @available(iOS 18, macOS 15, *) @Test func everyRouteThatTakesTheHeadersIsKnown() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("api/huginn.yaml")
        // The file is JSON, which is YAML too.
        let paths = try #require(try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: file)).object?["paths"]?.object)
        var known = 0
        for (path, item) in paths {
            let takes = item.object?.values.contains { ($0.object?["parameters"]?.array ?? []).contains { $0.object?["name"]?.string?.lowercased() == "odin-trace-id" } } ?? false
            #expect(Frame.isModelCall(path.replacing(/\{\w+\}/, with: "a")) == takes, "\(path)")
            known += takes ? 1 : 0
        }
        #expect(known >= 5)
    }

    @available(iOS 18, macOS 15, *) @Test func theHeadersOfTheCallerWinAndWhatIsKeptIsOnlyLowered() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let whole = try OdinClient(baseURL: heimdall.url, clientId: "cli_app", capture: .facts, tokenStore: heimdall.store, webSignIn: noWeb, timing: heimdall.time)
        func last() -> [String: String] { heimdall.requests(chat).last.map(marks) ?? [:] }

        try await odin.trace("content") { _ in
            _ = try await odin.http.send(call(chat, ["Odin-Trace-Id": "mine"]))
            #expect(last() == ["odin-trace-id": "mine"])
            _ = try await odin.http.send(call(chat, ["odin-parent-id": "mine", "ODIN-TRACE": "facts"]))
            #expect(last() == ["odin-parent-id": "mine", "odin-trace": "facts"])
        }
        try await odin.trace("facts", capture: .facts) { t in
            for (given, sent) in [(nil, "facts"), ("off", "off"), ("facts", "facts"), ("content", "facts"), ("OFF", "facts"), ("", "facts")] {
                _ = try await odin.http.send(call(chat, given.map { ["Odin-Trace": $0] } ?? [:]))
                #expect(last()["odin-trace"] == sent && last()["odin-trace-id"] == t.traceId, "\(given ?? "none")")
            }
            // In what runs inside, whatever it asks for.
            try await odin.trace("wider", capture: .content) { _ in _ = try await odin.http.send(call()) }
            #expect(last()["odin-trace"] == "facts")
            _ = try await Task { try await odin.http.send(call()) }.value
            #expect(last()["odin-trace"] == "facts")
            // A detached task knows of no block: there only the switch of the client helps.
            _ = try await Task.detached { try await odin.http.send(call()) }.value
            #expect(last() == [:])
            _ = try await Task.detached { try await whole.http.send(call()) }.value
            #expect(last() == ["odin-trace": "facts"])
        }
        _ = try await whole.http.send(call("/huginn/p/a/b"))
        #expect(heimdall.requests("/huginn/p/a/b").map(marks) == [["odin-trace": "facts"]])
        _ = try await whole.withTimeout(.seconds(9)).http.send(call())
        #expect(last() == ["odin-trace": "facts"])
    }

    /// Another installation learns nothing of the trace, and a call of the next user is no part of the trace of the one
    /// before: the installation would drop it.
    @available(iOS 18, macOS 15, *) @Test func aCallOfAnotherUserOrPlaceIsNotJoined() async throws {
        let heimdall = try FakeHeimdall(), second = try FakeHeimdall()
        let odin = try await heimdall.signedIn(), other = try await second.signedIn()
        try await odin.trace("root") { t in
            _ = try await other.http.send(call())
            #expect(second.requests(chat).map(marks) == [[:]])
            heimdall.change { $0.subject = "usr_2" }
            _ = try await odin.auth.signIn()
            _ = try await odin.http.send(call())
            #expect(heimdall.requests(chat).map(marks) == [[:]])
            #expect(t.headers == [:])
        }
    }

    @available(iOS 18, macOS 15, *) @Test func theHeadersForARequestOfTheApp() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        odin.trace("root", session: "s") { t in
            #expect(t.headers == ["odin-trace-id": t.traceId, "odin-parent-id": t.spanId, "odin-session-id": "s"])
        }
        odin.trace("root", capture: .facts) { t in
            #expect(t.headers == ["odin-trace-id": t.traceId, "odin-parent-id": t.spanId, "odin-trace": "facts"])
        }
    }

    // MARK: streams

    /// The answer of a model is read after the block has given it back.
    @available(iOS 18, macOS 15, *) @Test func aBlockThatGivesBackAStreamEndsWithIt() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        let events = try await odin.span("outer") { _ in try await odin.span("model") { _ in try await odin.http.events(call()) } }
        time.advance(.seconds(3))
        #expect(odin.traceStats.spansWaiting == 0)
        var read = 0
        for try await _ in events { read += 1 }
        #expect(read == 2 && odin.traceStats.spansWaiting == 2)
        // Closed, let go in the middle, and broken.
        let closed = try await odin.span("closed") { _ in try await odin.http.stream(call()) }
        await closed.close()
        await closed.close()
        #expect(odin.traceStats.spansWaiting == 3)
        func leave() async throws {
            let left = try await odin.span("left") { _ in try await odin.http.events(call()) }
            for try await _ in left { break }
        }
        try await leave()
        try await until { odin.traceStats.spansWaiting == 4 }
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk("data: one\n\n")
        })
        let bare = try OdinTests.client(server.url)
        let broken = try await odin.span("broken") { _ in try await bare.http.events(call()) }
        #expect(await failure { for try await _ in broken {} }?.reason == .incomplete)
        #expect(await odin.flush())
        for name in ["outer", "model"] {
            let span = try heimdall.span(name)
            #expect(span["ms"] == 3000 && span["status"] == "ok" && span["meta"] == nil, "\(name)")
        }
        for name in ["closed", "left"] { #expect(try heimdall.span(name)["status"] == "ok" && heimdall.span(name)["meta"] == nil, "\(name)") }
        #expect(try heimdall.span("broken")["meta"] == .object(["error": "OdinError"]))
    }

    @available(iOS 18, macOS 15, *) @Test func aStreamThatIsCancelledIsNoFailure() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let begun = Signal()
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk("data: one\n\n")
            wire.untilClosed()
        })
        let bare = try OdinTests.client(server.url)
        let events = try await odin.span("stopped") { _ in try await bare.http.events(call()) }
        let reader = Task { for try await _ in events { begun.fire() } }
        await begun.wait()
        reader.cancel()
        _ = await reader.result
        #expect(await odin.flush())
        #expect(try heimdall.span("stopped")["meta"] == .object(["cancelled": "true"]) && heimdall.span("stopped")["status"] == "ok")
    }

    /// Nobody reads on, and nobody lets go.
    @available(iOS 18, macOS 15, *) @Test func aStreamThatNobodyReadsEndsItsBlockAsUnfinished() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        let events = try await odin.span("forgotten") { _ in try await odin.http.events(call()) }
        let reader = events.makeAsyncIterator()
        try await until { time.limits.contains(.seconds(60)) }
        time.advance(.seconds(4))
        _ = try await reader.next()
        // Counted from the last use.
        time.advance(.seconds(56))
        try await until { time.limits.contains(.seconds(64)) }
        #expect(odin.traceStats.spansWaiting == 0)
        time.advance(.seconds(4))
        try await until { odin.traceStats.spansWaiting == 1 }
        #expect(await odin.flush())
        let span = try heimdall.span("forgotten")
        #expect(span["ms"] == 4000 && span["status"] == "ok" && span["meta"] == .object(["unfinished": "true"]))
        // The stream itself is as it was.
        #expect(try await reader.next()?.data == "[DONE]")
        #expect(try await reader.next() == nil)
        #expect(odin.traceStats.spansAccepted == 1)
    }

    /// A model that thinks for long is asked, not forgotten.
    @available(iOS 18, macOS 15, *) @Test func aStreamThatIsWaitedForIsNotForgotten() async throws {
        let heimdall = try FakeHeimdall(), time = heimdall.time
        let odin = try await heimdall.signedIn()
        let go = Signal()
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk("data: one\n\n")
            go.block()
            wire.chunk("data: [DONE]\n\n")
            wire.finish()
        })
        let bare = try OdinTests.client(server.url, time: time, timeout: .seconds(300))
        let events = try await odin.span("slow") { _ in try await bare.http.events(call()) }
        let first = Signal()
        let reader = Task { for try await _ in events { first.fire() } }
        await first.wait()
        try await until { time.limits.contains(.seconds(60)) }
        time.advance(.seconds(60))
        try await until { time.limits.contains(.seconds(120)) }
        #expect(odin.traceStats.spansWaiting == 0)
        go.fire()
        try await reader.value
        #expect(await odin.flush())
        #expect(try heimdall.span("slow")["meta"] == nil && heimdall.span("slow")["ms"] == 60_000)
    }

    // MARK: the end of the app, and the log

    @available(iOS 18, macOS 15, *) @Test func theLogHasNumbersAndReasonsAlone() async throws {
        let heimdall = try FakeHeimdall { $0.saga = [(403, error("forbidden", "sEcReT"), nil)] }
        let odin = try await heimdall.signedIn()
        let told = Box<String>()
        odin.auth.session.traces.tell { told.add($0) }
        odin.trace("sEcReT", tags: ["a": "sEcReT"], input: "sEcReT") { _ in }
        #expect(await odin.flush())
        // The flush may be told first.
        try await until { !told.values.isEmpty }
        #expect(told.values == ["Traces: spans, contents or scores were not sent: forbidden 1. The user or the client has no right to send traces."])
        // Once a minute at most, and then all of it.
        odin.trace("a") { $0.score("", 1) }
        odin.trace("b") { $0.score("", 1) }
        #expect(told.values.count == 1)
        heimdall.time.advance(.seconds(60))
        odin.trace("c") { $0.score("", 1) }
        #expect(told.values.last == "Traces: spans, contents or scores were not sent: refused 3." && told.values.count == 2)
    }

    /// What the system calls when the app leaves the screen or ends: it waits for what is sent, and not longer than it may.
    @available(iOS 18, macOS 15, *) @Test func whatWaitsIsSentWhenTheAppLeaves() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let queue = odin.auth.session.traces
        let center = NotificationCenter(), name = Notification.Name("leaves")
        let left = Box<Bool>()
        TraceQueue.watch(center, [name]) { left.add(queue.leave(within: 60)) }
        odin.trace("one") { _ in }
        await onAThread { center.post(name: name, object: nil) }
        #expect(left.values == [true] && heimdall.spans.count == 1)
        // Nothing waits: it asks nothing.
        await onAThread { center.post(name: name, object: nil) }
        #expect(left.values == [true, true] && heimdall.batches.count == 1)

        heimdall.change { $0.sagaHold = hold }
        odin.trace("two") { _ in }
        // The time ends here before the server answers.
        #expect(await onAThread { queue.leave(within: 0.05) } == false)
        #expect(odin.traceStats.spansWaiting == 1)
        let told = Box<String>()
        queue.tell { told.add($0) }
        queue.giveUp()
        #expect(odin.traceStats.spansWaiting == 0 && odin.traceStats.reasons == ["closed": 1])
        #expect(told.values == ["Traces: spans, contents or scores were not sent: closed 1."])
        hold.fire()
    }

    /// A score waits three seconds for its trace to be stored. An app that ends has not so long.
    @available(iOS 18, macOS 15, *) @Test func aScoreGoesOutAtOnceWhenTheAppEnds() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try await heimdall.signedIn()
        let queue = odin.auth.session.traces
        odin.trace("one") { $0.score("s", 1) }
        await onAThread { queue.quit(within: 20) }
        #expect(heimdall.scores.count == 1 && odin.traceStats.scoresAccepted == 1 && odin.traceStats.reasons.isEmpty)
        // The trace comes first, and no time has passed.
        #expect(heimdall.listener.requests.map(\.path).filter { $0.hasPrefix("/saga/") } == ["/saga/v1/spans", "/saga/v1/scores"])
        #expect(heimdall.time.now == .zero)
    }

    #if os(macOS)
    /// The word of the system reaches the queue of a client that has made one.
    @available(iOS 18, macOS 15, *) @Test func theQueueHearsThatTheAppEnds() async throws {
        #expect(SystemTiming().center === NotificationCenter.default)
        let hold = Signal()
        defer { hold.fire() }
        let heimdall = try FakeHeimdall { $0.sagaHold = hold }, time = heimdall.time
        let odin = try await heimdall.signedIn()
        odin.trace("one") { _ in }
        let ended = Task { await onAThread { time.center.post(name: Notification.Name("NSApplicationWillTerminateNotification"), object: nil) } }
        // The two seconds end here at once, or by the clock of the system.
        try await until { time.limits.contains(.seconds(2)) || odin.traceStats.spansWaiting == 0 }
        time.advance(.seconds(2))
        await ended.value
        #expect(odin.traceStats.reasons == ["closed": 1] && odin.traceStats.spansWaiting == 0)
    }
    #endif

    /// On a thread that may be blocked, as the main thread at the end of an app.
    private func onAThread<T: Sendable>(_ work: @escaping @Sendable () -> T) async -> T {
        await withCheckedContinuation { done in Thread.detachNewThread { done.resume(returning: work()) } }
    }
}
