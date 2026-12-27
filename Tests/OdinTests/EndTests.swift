import Foundation
import Testing
import zlib
@testable import Odin

/// How an answer of HTTP/1.1 shows its end.
enum Framing: CaseIterable, Sendable {
    /// `Content-Length`.
    case length
    /// Chunks with a last one.
    case chunks
    /// The end of the connection.
    case closing
}

/// The bytes in gzip, as one member (RFC 1952).
func gzip(_ data: Data) throws -> Data {
    let packed = try (data as NSData).compressed(using: .zlib)
    let sum = data.withUnsafeBytes { crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, UInt32($0.count)) }
    var end = Data()
    for number in [UInt32(sum), UInt32(data.count)] { withUnsafeBytes(of: number.littleEndian) { end.append(contentsOf: $0) } }
    return Data([0x1F, 0x8B, 8, 0, 0, 0, 0, 0, 0, 0xFF]) + (packed as Data) + end
}

/// Whether an answer is whole. Every test talks to a server of HTTP/1.1 on the loopback address.
@Suite(.timeLimit(.minutes(5))) struct EndTests {
    /// An export of a megabyte that packs badly, as Muninn sends it.
    private static let archive: Data = {
        var seed: UInt64 = 7
        return (try? gzip(Data((0..<1_000_000).map { _ in
            seed = seed &* 6_364_136_223_846_793_005 &+ 1
            return UInt8(truncatingIfNeeded: seed >> 40)
        }))) ?? Data()
    }()

    /// Answers every request with the first `sent` bytes of `body`, and closes the connection. The end of the framing
    /// comes only when `ended` is true.
    private func server(_ body: Data, _ framing: Framing, sent: Int, ended: Bool, type: String = "application/gzip") throws -> Listener {
        try Listener(connection: { wire, listener in
            guard let request = wire.request() else { return }
            listener.note(request)
            let part = body.prefix(sent), head = "HTTP/1.1 200 OK\r\nContent-Type: \(type)\r\n"
            switch framing {
            case .length:
                wire.write(head + "Content-Length: \(body.count)\r\n\r\n")
                wire.write(part)
            case .closing:
                wire.write(head + "\r\n")
                wire.write(part)
            case .chunks:
                wire.write(head + "Transfer-Encoding: chunked\r\n\r\n")
                for start in stride(from: 0, to: part.count, by: 65_536) { wire.chunk(Data(part.dropFirst(start).prefix(65_536))) }
                if ended { wire.finish() }
            }
        })
    }

    private func read(_ server: Listener) async throws -> (bytes: Data, error: OdinError?) {
        var found = Data()
        let error = await failure { for try await piece in try await client(server.url).http.stream(get) { found += piece } }
        return (found, error)
    }

    @Test(arguments: Framing.allCases) func anExportThatIsWholeIsTaken(_ framing: Framing) async throws {
        let body = Self.archive
        let server = try server(body, framing, sent: body.count, ended: true)
        #expect(try await MuninnRaw.getSpaceExport(over: client(server.url).http, space: "spc_1") == body)
        #expect(server.requests.count == 1)
        let (bytes, error) = try await read(server)
        #expect(bytes == body && error == nil)
        #expect(server.requests.count == 2)
    }

    /// In the middle, in the checksum, and just before the last byte.
    @Test(arguments: Framing.allCases, [500_000, 8, 1]) func anExportThatBreaksOffIsNoExport(_ framing: Framing, _ missing: Int) async throws {
        let body = Self.archive
        let server = try server(body, framing, sent: body.count - missing, ended: false)
        let (bytes, error) = try await read(server)
        #expect(error?.reason == .incomplete)
        #expect(body.starts(with: bytes) && bytes.count <= body.count - missing)
        #expect(server.requests.count == 1)
        // A break may be gone at the next try.
        #expect(await failure { try await client(server.url).http.send(get) }?.reason == .incomplete)
        #expect(server.requests.count == 5)
    }

    /// More than 1 MiB is asked for twice, not four times. With a length, what was announced counts.
    @Test func aLargeAnswerThatBreaksOffIsAskedForOnceMore() async throws {
        let large = Self.archive + Self.archive
        for (framing, sent) in [(Framing.length, large.count - 1), (.length, 1000), (.chunks, large.count - 1), (.closing, large.count - 1)] {
            let server = try server(large, framing, sent: sent, ended: false)
            #expect(await failure { try await MuninnRaw.getSpaceExport(over: client(server.url).http, space: "spc_1") }?.reason == .incomplete)
            // The archive after an archive is refused as wrong and not as cut, so it is asked for once.
            #expect(server.requests.count == (framing == .length ? 2 : 1), "\(framing) \(sent)")
        }
        let whole = try gzip(Self.archive + Self.archive)
        for framing in Framing.allCases {
            let server = try server(whole, framing, sent: whole.count - 1, ended: false)
            #expect(await failure { try await MuninnRaw.getSpaceExport(over: client(server.url).http, space: "spc_1") }?.reason == .incomplete)
            #expect(server.requests.count == 2, "\(framing)")
        }
    }

    @Test(arguments: [Framing.chunks, .closing]) func anArchiveThatIsNotTrueToItsEndIsRefusedOnce(_ framing: Framing) async throws {
        let good = try gzip(Data("the words of a user".utf8))
        var sum = good, size = good, head = good, more = good
        sum[sum.count - 8] ^= 1
        size[size.count - 4] ^= 1
        head[0] = 0
        more.append(0)
        for body in [sum, size, head, more, good + good] {
            let server = try server(body, framing, sent: body.count, ended: true)
            let (bytes, error) = try await read(server)
            #expect(bytes == body && error?.reason == .incomplete)
            // It would be the same again.
            #expect(await failure { try await client(server.url).http.send(get) }?.reason == .incomplete)
            #expect(server.requests.count == 2)
        }
    }

    /// Nothing says whether these bytes are all. Another try would not say it either.
    @Test(arguments: [Framing.chunks, .closing]) func bytesOfAnotherKindAreAskedForOnce(_ framing: Framing) async throws {
        let server = try server(Data("abc".utf8), framing, sent: 3, ended: true, type: "application/octet-stream")
        #expect(await failure { try await client(server.url).http.send(get) }?.reason?.rawValue == "end_unknown")
        #expect(server.requests.count == 1)
        let (bytes, error) = try await read(server)
        #expect(bytes == Data("abc".utf8) && error?.reason?.rawValue == "end_unknown")
    }

    @Test func aLengthIsBelievedWhateverTheBytesAre() async throws {
        let body = Data("no gzip".utf8)
        let server = try server(body, .length, sent: body.count, ended: true)
        #expect(try await client(server.url).http.send(get).body == body)
        let (bytes, error) = try await read(server)
        #expect(bytes == body && error == nil)
    }

    // MARK: events

    private func events(_ body: String, _ path: String, _ framing: Framing) async throws -> (data: [String], error: OdinError?, requests: Int) {
        let server = try server(Data(body.utf8), framing, sent: body.utf8.count, ended: true, type: "text/event-stream")
        var found: [String] = []
        let error = await failure {
            for try await event in try await client(server.url).http.events(RawRequest(method: "POST", path: path)) { found.append(event.data) }
        }
        return (found, error, server.requests.count)
    }

    private static let chat = "/huginn/v1/chat/completions", messages = "/huginn/v1/messages", responses = "/huginn/v1/responses"

    @Test(arguments: [
        (chat, "data: [DONE]\n\n"), (chat, "data: {\"error\":{\"message\":\"m\"}}\n\n"), (messages, "event: message_stop\ndata: {\"type\":\"message_stop\"}\n\n"),
        (messages, "data: {\"type\":\"message_stop\"}\n\n"), (messages, "event: error\ndata: {}\n\n"), (responses, "event: response.completed\ndata: {}\n\n"),
        (responses, "data: {\"type\":\"response.incomplete\"}\n\n"), (responses, "event: response.failed\ndata: {}\n\n"), ("/huginn/p/openai/v1/x", "data: [DONE]\n\n"),
        (chat, "data: [DONE]\n\n: a comment\n\n"),
    ]) func theLastEventIsAnEnd(_ path: String, _ last: String) async throws {
        for framing in Framing.allCases {
            let (data, error, _) = try await events("data: {\"error\":null}\n\n" + last, path, framing)
            #expect(data.count == 2 && error == nil, "\(framing)")
        }
    }

    /// Cut between two events, where nothing of an event is left behind.
    @Test(arguments: [chat, messages, responses]) func anAnswerOfAModelWithoutItsLastEventIsBroken(_ path: String) async throws {
        for body in ["", "data: {\"a\":1}\n\n", "data: [DONE]\n\ndata: {\"a\":1}\n\n", "data: {\"type\":\"message\",\"x\":\"message_stop\"}\n\n", "data: [DONE] \n\n"] {
            for framing in Framing.allCases {
                let (data, error, requests) = try await events(body, path, framing)
                #expect(error?.reason == .incomplete && requests == 1, "\(body) \(framing)")
                #expect(data.count == body.components(separatedBy: "\n\n").count - 1)
            }
        }
    }

    /// The live view of Saga and a provider's own stream have no last event.
    @Test func aStreamWithoutALastEventEndsOnlyWhereTheNetworkShowsIt() async throws {
        for path in ["/saga/v1/live", "/huginn/p/other/v1/x"] {
            for framing in Framing.allCases {
                let (data, error, _) = try await events("data: 1\n\n", path, framing)
                #expect(data == ["1"] && error?.reason?.rawValue == (framing == .length ? nil : "end_unknown"), "\(framing)")
                // In the middle of an event it is a break, whatever the stream.
                let cut = try await events("data: 1\n\ndata: 2\n", path, framing)
                #expect(cut.data == ["1"] && cut.error?.reason == .incomplete, "\(framing)")
            }
        }
    }

    /// A break that the network does report stays a break.
    @Test func aBreakOfAStreamWithoutALastEventIsABreak() async throws {
        let body = Data("data: 1\n\n".utf8)
        let server = try Listener { _, wire, _ in
            wire.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nTransfer-Encoding: chunked\r\n\r\nff\r\n")
            wire.write(body)
            wire.close()
        }
        let error = await failure { for try await _ in try await client(server.url).http.events(RawRequest(method: "GET", path: "/saga/v1/live")) {} }
        #expect(error?.reason == .incomplete)
    }

    /// Over HTTP/3 the system says 0 for a body that went out whole. Over the others its count is the one to believe.
    @Test func aBodyThatWentOutOverHTTP3IsCounted() {
        #expect(Exchange.bodySent(over: "h3", counted: 0, byTask: 46) == 46)
        #expect(Exchange.bodySent(over: "h3", counted: 0, byTask: 10) == 10)
        #expect(Exchange.bodySent(over: "h2", counted: 10, byTask: 46) == 10)
        #expect(Exchange.bodySent(over: "http/1.1", counted: 10, byTask: 46) == 10)
        #expect(Exchange.bodySent(over: nil, counted: 0, byTask: 46) == 0)
    }
}
