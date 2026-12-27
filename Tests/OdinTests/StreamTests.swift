import Foundation
import os
import Testing
@testable import Odin

@Suite(.timeLimit(.minutes(5))) struct StreamTests {
    private func events(_ server: Listener, time: FakeTime = FakeTime(), largest: Int = 10_000_000) async throws -> EventStream {
        try await client(server.url, time: time, event: largest).http.events(get)
    }

    @Test func eventsAreReadAsTheyCome() async throws {
        let first = Signal(), read = Signal()
        let server = try Listener { _, wire, _ in
            wire.begin("text/event-stream; charset=utf-8")
            wire.chunk("\u{FEFF}: hello\r\nid: 1\r\nevent: a\r\ndata: one\r\ndata:two\r\n\r\n")
            first.fire()
            read.block()
            // Cut in the middle of a line end and of a letter.
            wire.chunk("data: é\r".data(using: .utf8)!.dropLast(2))
            wire.chunk(Data([0xA9, 0x0D]))
            wire.chunk("\n\n\nretry: 5\n\ndata\n\ndata: [DONE]\n\n")
            wire.finish()
        }
        let stream = try await events(server)
        let iterator = stream.makeAsyncIterator()
        await first.wait()
        #expect(try await iterator.next() == ServerEvent(event: "a", data: "one\ntwo", id: "1"))
        read.fire()
        #expect(try await iterator.next() == ServerEvent(event: "message", data: "é", id: "1"))
        #expect(try await iterator.next() == ServerEvent(event: "message", data: "", id: "1"))
        #expect(try await iterator.next()?.data == "[DONE]")
        #expect(try await iterator.next() == nil)
        #expect(try await iterator.next() == nil)
        #expect(server.requests.first?.headers["accept"] == "text/event-stream")
    }

    @Test(arguments: ["data: two", "data: two\n", ": a comment"]) func aStreamThatBreaksNeverLooksLikeAnEnd(_ rest: String) async throws {
        for ended in [true, false] {
            let server = try Listener(connection: { wire, listener in
                if let request = wire.request() { listener.note(request) }
                wire.begin("text/event-stream")
                wire.chunk("data: one\n\n" + rest)
                if ended { wire.finish() }
            })
            let iterator = try await events(server).makeAsyncIterator()
            #expect(try await iterator.next()?.data == "one")
            for _ in 0..<2 { #expect(await failure { try await iterator.next() }?.reason == .incomplete) }
            // A stream that began is never asked for again.
            #expect(server.requests.count == 1)
        }
    }

    @Test func aStreamWithoutAnEndOfItsOwnIsBroken() async throws {
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\n\r\ndata: one\n\n")
        })
        let iterator = try await events(server).makeAsyncIterator()
        #expect(try await iterator.next()?.data == "one")
        #expect(await failure { try await iterator.next() }?.reason == .endUnknown)
    }

    @Test func anEventIsRefusedWhileItIsRead() async throws {
        // One line without an end, and many lines of one event.
        for piece in [String(repeating: "a", count: 1000), "data: " + String(repeating: "a", count: 100) + "\n"] {
            let gone = Signal()
            let server = try Listener(connection: { wire, _ in
                _ = wire.request()
                wire.begin("text/event-stream")
                wire.chunk("data: one\n\ndata: ")
                while wire.chunk(piece) {}
                gone.fire()
            })
            let iterator = try await events(server, largest: 100_000).makeAsyncIterator()
            #expect(try await iterator.next()?.data == "one")
            for _ in 0..<2 { #expect(await failure { try await iterator.next() }?.reason == .eventTooLarge) }
            await gone.wait()
        }
    }

    @Test func manyEventsMayBeLargerThanOne() async throws {
        let server = try Listener { _, wire, _ in
            wire.begin("text/event-stream")
            for _ in 0..<49 { wire.chunk("data: 1234567890\n\n") }
            wire.chunk("data: [DONE]\n\n")
            wire.finish()
        }
        var count = 0
        for try await _ in try await events(server, largest: 20) { count += 1 }
        #expect(count == 50)
    }

    @Test func aStreamMayLastLongerThanTheLimitButNotBeSilentForIt() async throws {
        let time = FakeTime(), gone = Signal(), next = Signal()
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk("data: 1\n\n")
            next.block()
            wire.chunk("data: 2\n\n")
            wire.untilClosed()
            gone.fire()
        })
        let stream = try await events(server, time: time)
        #expect(try await stream.makeAsyncIterator().next()?.data == "1")
        time.advance(.seconds(100))
        next.fire()
        #expect(try await stream.makeAsyncIterator().next()?.data == "2")
        async let error = failure { try await stream.makeAsyncIterator().next() }
        await time.untilLimited()
        time.advance(.seconds(60))
        #expect(await error?.reason == .timeout)
        await gone.wait()
    }

    @Test func closingCancellingAndLettingGoGiveTheConnectionBack() async throws {
        for way in ["close", "cancel", "let go"] {
            let gone = Signal()
            let server = try Listener(connection: { wire, _ in
                _ = wire.request()
                wire.begin("text/event-stream")
                wire.chunk("data: 1\n\n")
                wire.untilClosed()
                gone.fire()
            })
            let time = FakeTime()
            var stream: EventStream? = try await events(server, time: time)
            #expect(try await stream?.makeAsyncIterator().next()?.data == "1")
            switch way {
            case "close":
                await stream?.close()
                #expect(await failure { try await stream?.makeAsyncIterator().next() }?.reason == .invalidUse)
            case "cancel":
                let task = Task { [stream] in try await stream?.makeAsyncIterator().next() }
                await time.untilLimited()
                task.cancel()
                await #expect(throws: CancellationError.self) { try await task.value }
            default: stream = nil
            }
            await gone.wait()
        }
    }

    @Test func aStreamHasOneReader() async throws {
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk(":\n")  // the system gives the headers on with the first byte
            wire.untilClosed()
        })
        let time = FakeTime()
        let stream = try await events(server, time: time)
        let first = Task { try await stream.makeAsyncIterator().next() }
        await time.untilLimited()
        #expect(await failure { try await stream.makeAsyncIterator().next() }?.reason == .invalidUse)
        first.cancel()
        _ = await first.result
    }

    @Test func anErrorOrAnotherAnswerInPlaceOfAStream() async throws {
        let server = try Listener { _, wire, index in
            switch index {
            case 0: wire.answer(404, error("not_found"))
            case 1: wire.answer(503)
            case 2: wire.answer(200, "{}")
            default: wire.answer(200, "data: 1\n\n", ["Content-Type": "TEXT/event-stream"])
            }
        }
        let odin = try client(server.url)
        #expect(await failure { try await odin.http.events(get) }?.code == "not_found")
        #expect(await failure { try await odin.http.events(get) }?.reason == .unexpectedAnswer)
        #expect(server.requests.count == 3)
        #expect(try await odin.http.events(get).makeAsyncIterator().next()?.data == "1")
    }

    /// 256 MiB are there for a reader that has not begun. While it waits, the system answers 200 other requests; what
    /// has come for the slow one by then is counted. It is a little more than what may wait, because the system hands on
    /// what it had already taken from the network.
    @Test func theNetworkWaitsForASlowReader() async throws {
        let size = 65_536, count = 4096
        let done = Signal(), other = try Listener { _, wire, _ in wire.answer(200, "{}") }
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("application/octet-stream")
            for _ in 0..<count { if !wire.chunk(Data(repeating: 7, count: size)) { break } }
            wire.finish()
            done.fire()
        })
        let exchange = Exchange(whole: nil)
        exchange.start(URLRequest(url: server.url))
        _ = try await exchange.head()
        try await until { exchange.mostWaited > Exchange.mostWaiting }
        let odin = try client(other.url)
        for _ in 0..<200 { _ = try await odin.http.send(get) }
        #expect(exchange.mostWaited < 16 << 20, "\(exchange.mostWaited)")

        var total = 0, pieces = 0
        while let piece = try await exchange.next() {
            total += piece.count
            pieces += 1
            if pieces % 16 == 0 { await Task.yield() }
        }
        #expect(total == size * count)
        #expect(exchange.mostWaited < 16 << 20, "\(exchange.mostWaited)")
        await done.wait()
    }

    /// A busy device hands on what has come later than it comes. Here nothing is handed on until the server can send no
    /// more, and only then the library can say that it is too much.
    @Test func theNetworkWaitsAlsoWhenTheSystemIsBehind() async throws {
        let size = 65_536, count = 4096
        let sent = OSAllocatedUnfairLock(initialState: 0)
        let behind = Signal(), hold = Signal(), other = try Listener { _, wire, _ in wire.answer(200, "{}") }
        defer { hold.fire() }
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("application/octet-stream")
            wire.chunk(Data(repeating: 7, count: size))
            behind.block()
            for _ in 1..<count {
                if !wire.chunk(Data(repeating: 7, count: size)) { break }
                sent.withLock { $0 += 1 }
            }
            wire.finish()
        })
        let exchange = Exchange(whole: nil), odin = try client(other.url)
        exchange.start(URLRequest(url: server.url))
        try await until { exchange.mostWaited == size }
        try #require(exchange.queue).addOperation {
            behind.fire()
            hold.block()
        }
        var last = 0
        repeat {
            last = sent.withLock { $0 }
            for _ in 0..<200 { _ = try await odin.http.send(get) }
        } while last == 0 || last != sent.withLock { $0 }
        hold.fire()

        try await until { exchange.mostWaited > Exchange.mostWaiting }
        for _ in 0..<200 { _ = try await odin.http.send(get) }
        #expect(exchange.mostWaited < 32 << 20, "\(exchange.mostWaited)")
        var total = 0
        while let piece = try await exchange.next() { total += piece.count }
        #expect(total == size * count)
        #expect(exchange.mostWaited < 32 << 20, "\(exchange.mostWaited)")
    }

    /// A stream that waits for its reader still ends, and nothing of it stays in the system.
    @Test func aStreamThatWaitsIsLetGo() async throws {
        let closed = Signal()
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("application/octet-stream")
            while wire.chunk(Data(repeating: 7, count: 65_536)) {}
            closed.fire()
        })
        var exchange: Exchange? = Exchange(whole: nil)
        weak let left = exchange
        exchange?.start(URLRequest(url: server.url))
        try await until { (left?.mostWaited ?? 0) > Exchange.mostWaiting }
        exchange?.cancel()
        exchange = nil
        await closed.wait()
        let other = try Listener { _, wire, _ in wire.answer(200, "{}") }, odin = try client(other.url)
        for _ in 0..<500 where left != nil { _ = try await odin.http.send(get) }
        #expect(left == nil)
    }

    /// A whole answer does not wait for its reader, so it has its largest size while nobody reads, too.
    @Test func aWholeAnswerIsBrokenOffAtItsLargestSize() async throws {
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("application/json")
            for _ in 0..<4096 { if !wire.chunk(Data(repeating: 32, count: 65_536)) { return } }
            wire.finish()
        })
        let exchange = Exchange(whole: 1 << 20)
        exchange.start(URLRequest(url: server.url))
        try await until { exchange.mostWaited > 1 << 20 }
        do {
            while try await exchange.next() != nil {}
            Issue.record("it was read to its end")
        } catch let broken as Broken {
            #expect(broken.reason == .answerTooLarge && broken.lasting)
        }
        #expect(exchange.mostWaited < 16 << 20, "\(exchange.mostWaited)")
    }

    @Test func bytesComePieceByPieceAndWithoutABound() async throws {
        let server = try Listener { _, wire, _ in
            wire.write("HTTP/1.1 200 OK\r\nContent-Type: application/gzip\r\nContent-Length: 100000\r\n\r\n")
            for _ in 0..<100 { wire.write(Data(repeating: 1, count: 1000)) }
        }
        var total = 0
        for try await piece in try await client(server.url, answer: 10).http.stream(get) { total += piece.count }
        #expect(total == 100_000)
    }

    @Test func manySmallPiecesDoNotSlowTheReader() async throws {
        let exchange = Exchange(whole: nil)
        let server = try Listener { _, wire, _ in
            wire.write("HTTP/1.1 200 OK\r\nContent-Type: a/b\r\nContent-Length: 20000\r\n\r\n")
            for _ in 0..<20_000 { wire.write("x") }
        }
        exchange.start(URLRequest(url: server.url))
        var total = 0
        while let piece = try await exchange.next() { total += piece.count }
        #expect(total == 20_000)
    }
}
