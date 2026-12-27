import Foundation
import Testing
@testable import Odin

/// What is sent again, the time limit, the bounds and the errors. Every test talks to a server on the loopback address.
@Suite(.timeLimit(.minutes(5))) struct ClientTests {
    // MARK: what is sent again

    @Test(arguments: [502, 503, 504]) func aFailingServerIsAskedFourTimesWithOneKey(_ status: Int) async throws {
        let server = try Listener { _, wire, _ in wire.answer(status, error("store_unavailable")) }
        let time = FakeTime()
        let odin = try client(server.url, time: time)
        for request in [get, keyed, RawRequest(method: "PUT", path: "/x"), RawRequest(method: "DELETE", path: "/x")] {
            let before = server.requests.count, pauses = time.pauses.count
            let error = await failure { try await odin.http.send(request) }
            #expect(error?.status == status && error?.code == "store_unavailable")
            let seen = server.requests[before...]
            #expect(seen.count == 4, "\(request.method)")
            #expect(Array(time.pauses[pauses...]) == [.milliseconds(500), .seconds(1), .seconds(2)])
            let keys = Set(seen.map { $0.headers["idempotency-key"] })
            #expect(keys.count == 1)
            #expect((keys.first ?? nil) == nil ? request.method == "GET" : request.method != "GET")
        }
    }

    @Test func aWriteThatDeclaresNoKeyIsSentOnce() async throws {
        let server = try Listener { _, wire, _ in wire.answer(503, error("store_unavailable")) }
        let odin = try client(server.url)
        for method in ["POST", "PATCH"] {
            let before = server.requests.count
            #expect(await failure { try await odin.http.send(RawRequest(method: method, path: "/x")) }?.status == 503)
            #expect(server.requests.count == before + 1)
            #expect(server.requests.last?.headers["idempotency-key"]?.count == 22)
        }
    }

    @Test(arguments: [400, 401, 403, 404, 409, 422, 500, 501]) func noOtherStatusIsSentAgain(_ status: Int) async throws {
        let server = try Listener { _, wire, _ in wire.answer(status, error("x")) }
        let odin = try client(server.url)
        #expect(await failure { try await odin.http.send(get) }?.status == status)
        #expect(server.requests.count == 1)
    }

    @Test func aLostAnswerIsAskedForAgainOnlyWhenThatIsSafe() async throws {
        let server = try Listener(connection: { wire, listener in
            if let request = wire.request() { listener.note(request) }
        })
        let odin = try client(server.url)
        #expect(await failure { try await odin.http.send(keyed) }?.reason == .incomplete)
        #expect(server.requests.count == 4)
        #expect(Set(server.requests.map { $0.headers["idempotency-key"] }).count == 1)
        #expect(await failure { try await odin.http.send(post) }?.reason == .incomplete)
        #expect(server.requests.count == 5)
    }

    /// The system sends some requests again by itself when a kept connection turns out to be closed.
    @Test func aWriteOnAKeptConnectionArrivesOnce() async throws {
        let server = try Listener(connection: { wire, listener in
            while let request = wire.request() {
                listener.note(request)
                if request.method == "POST" { return }
                wire.answer(200, "{}")
            }
        })
        let odin = try client(server.url)
        for _ in 0..<5 {
            _ = try await odin.http.send(get)
            #expect(await failure { try await odin.http.send(post) }?.reason == .incomplete)
        }
        #expect(server.requests.filter { $0.method == "POST" }.count == 5)
    }

    @Test func withoutAConnectionEveryCallIsTriedAgain() async throws {
        for request in [get, post] {
            let time = FakeTime()
            let odin = try client(Listener.nobody, time: time)
            #expect(await failure { try await odin.http.send(request) }?.reason == .notConnected)
            #expect(time.pauses.count == 3)
        }
    }

    @Test func aHandshakeThatFailsIsNoConnection() async throws {
        let server = try Listener(connection: { wire, _ in wire.write("HTTP/1.1 400 no TLS here\r\n\r\n") })
        // The system names this failure in two ways, by chance.
        for _ in 0..<20 {
            let time = FakeTime()
            let odin = try client(URL(string: "https://127.0.0.1:\(server.port)")!, time: time)
            #expect(await failure { try await odin.http.send(post) }?.reason == .notConnected)
            #expect(time.pauses.count == 3)
        }
    }

    @Test func aCertificateThatIsRefusedIsNotTriedAgain() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("odin-tls-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let key = folder.appendingPathComponent("key").path, certificate = folder.appendingPathComponent("certificate").path
        let made = try run(["/usr/bin/openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2", "-subj", "/CN=localhost",
                            "-keyout", key, "-out", certificate], in: folder)
        try #require(made.status == 0, "\(made.output)")
        /// Starts the server on a free port. Nil when another program took the port first.
        func start() throws -> (server: Process, port: UInt16)? {
            let server = Process(), words = Pipe(), port = try Listener.freePort()
            server.executableURL = URL(fileURLWithPath: "/usr/bin/openssl")
            server.arguments = ["s_server", "-accept", "\(port)", "-key", key, "-cert", certificate, "-www"]
            server.standardOutput = words
            server.standardError = words
            server.standardInput = FileHandle.nullDevice
            try server.run()
            var said = ""
            while !said.contains("ACCEPT") {
                let more = words.fileHandleForReading.availableData
                if more.isEmpty { return nil }
                said += String(decoding: more, as: UTF8.self)
            }
            return (server, port)
        }
        var started = try start()
        for _ in 0..<5 where started == nil { started = try start() }
        let (server, port) = try #require(started)
        defer { server.terminate() }
        let time = FakeTime()
        let odin = try client(URL(string: "https://127.0.0.1:\(port)")!, time: time)
        #expect(await failure { try await odin.http.send(get) }?.reason == .notConnected)
        #expect(time.pauses.isEmpty)
    }

    /// One table for all that sends: the calls of the app and the batches of traces.
    @Test func oneTableSaysWhatIsSentAgain() {
        typealias Row = (failed: Sender.Failed, asked: TimeInterval?, repeatable: Duration?, other: Duration?)
        let half = Duration.milliseconds(500)
        let rows: [Row] = [
            (.broken(sent: false, lasting: false), nil, half, half), (.broken(sent: false, lasting: true), nil, nil, nil), (.broken(sent: true, lasting: false), nil, half, nil),
            (.broken(sent: true, lasting: true), nil, nil, nil), (.status(429), nil, nil, nil), (.status(429), 0, .zero, .zero), (.status(429), 10, .seconds(10), .seconds(10)),
            (.status(429), 10.5, nil, nil), (.status(429), 40, nil, nil),
        ] + [502, 503, 504].flatMap { status -> [Row] in
            [(.status(status), nil, half, nil), (.status(status), 0, half, nil), (.status(status), 10, .seconds(10), nil), (.status(status), 11, nil, nil)]
        } + [300, 307, 400, 401, 403, 404, 408, 409, 413, 422, 499, 500, 501, 505, 507, 599].flatMap { status -> [Row] in [(.status(status), nil, nil, nil), (.status(status), 1, nil, nil)] }
        for row in rows {
            #expect(Sender.wait(after: row.failed, asked: row.asked, repeatable: true, tried: 0, chance: 0) == row.repeatable, "\(row)")
            #expect(Sender.wait(after: row.failed, asked: row.asked, repeatable: false, tried: 0, chance: 0) == row.other, "\(row)")
        }
        // Three more tries, a batch two, and the waits grow.
        func waits(_ most: Int) -> [Duration?] { (0..<4).map { Sender.wait(after: .status(503), asked: nil, repeatable: true, tried: $0, most: most, chance: 0) } }
        #expect(waits(3) == [half, .seconds(1), .seconds(2), nil] && waits(BatchTry.most) == [half, .seconds(1), nil, nil])
        #expect(Sender.wait(after: .status(429), asked: 1, repeatable: true, tried: 3, chance: 0) == nil)
    }

    @Test func theWaitsGrowAndHaveAPartOfChance() async throws {
        let server = try Listener { _, wire, _ in wire.answer(502) }
        let time = FakeTime(chance: 1)
        _ = await failure { try await client(server.url, time: time).http.send(get) }
        #expect(time.pauses == [.milliseconds(625), .milliseconds(1250), .milliseconds(2500)])
    }

    // MARK: Retry-After

    @Test func nothingIsSentBeforeAShortRetryAfterEnds() async throws {
        // The time of day of the test is 15 January 2027, 08:00:00.
        let cases: [(status: Int, value: String, pause: Duration)] = [
            (429, "0", .zero), (429, "7", .seconds(7)), (429, "10", .seconds(10)), (429, "Fri, 15 Jan 2027 08:00:04 GMT", .seconds(4)),
            (429, "Fri, 15 Jan 2027 07:00:00 GMT", .zero), (503, "7", .seconds(7)), (502, "3", .seconds(3)), (504, "0", .milliseconds(500)),
            (503, "Fri, 15 Jan 2027 08:00:09 GMT", .seconds(9)),
        ]
        for (status, value, pause) in cases {
            let time = FakeTime()
            let server = try Listener { _, wire, index in
                if index == 0 { wire.answer(status, "", ["Retry-After": value]) } else { wire.answer(200, "{}") }
            }
            let sent = Box<Int>()
            time.beforePause { sent.add(server.requests.count) }
            let odin = try client(server.url, time: time)
            #expect(try await odin.http.send(get).status == 200)
            #expect(time.pauses == [pause], "\(status) \(value)")
            #expect(sent.values == [1])
        }
        // A 429 was turned away at the door, so any write may come again.
        let server = try Listener { _, wire, index in
            if index == 0 { wire.answer(429, "", ["Retry-After": "1"]) } else { wire.answer(200, "{}") }
        }
        #expect(try await client(server.url).http.send(post).status == 200)
    }

    @Test func aLongOrStrangeRetryAfterGoesToTheCaller() async throws {
        let cases: [(status: Int, value: String?, told: Double?, tries: Int)] = [
            (429, "11", 11, 1), (503, "11", 11, 1), (502, "3600", 3600, 1), (429, "99999999999999999999999999999", 999_999_999_999, 1),
            (429, "00000000000000000030", 30, 1), (429, String(repeating: "9", count: 400), 999_999_999_999, 1),
            (429, nil, nil, 1), (429, "-1", nil, 1), (429, "soon", nil, 1), (429, "1.5", nil, 1), (429, "1e3", nil, 1), (429, "", nil, 1),
            (429, "Fri, 15 Jan 2027 09:00:00 GMT", 3600, 1), (429, "Fri, 32 Jan 2027 08:00:01 GMT", nil, 1),
            // It cannot be read, so it says nothing, and the library waits its own time.
            (503, "-1", nil, 4), (503, "soon", nil, 4),
        ]
        for (status, value, told, tries) in cases {
            let server = try Listener { _, wire, _ in wire.answer(status, error("x"), value.map { ["Retry-After": $0] } ?? [:]) }
            let odin = try client(server.url)
            let found = await failure { try await odin.http.send(get) }
            #expect(found?.status == status && found?.retryAfter == told, "\(status) \(value ?? "none")")
            #expect(server.requests.count == tries, "\(status) \(value ?? "none")")
        }
    }

    // MARK: the time limit

    @Test func theLimitCoversEveryPartOfACall() async throws {
        // The server is silent before the headers, inside the headers, and after a part of the body.
        for part in ["", "HTTP/1.1 200 OK\r\nContent-", "HTTP/1.1 200 OK\r\nContent-Length: 9\r\n\r\n{\"a\""] {
            let time = FakeTime(), reached = Signal(), gone = Signal()
            let server = try Listener(connection: { wire, listener in
                if let request = wire.request() { listener.note(request) }
                wire.write(part)
                reached.fire()
                wire.untilClosed()
                gone.fire()
            })
            let odin = try client(server.url, time: time)
            async let error = failure { try await odin.http.send(get) }
            await reached.wait()
            time.advance(.seconds(59))
            #expect(time.pauses.isEmpty)
            time.advance(.seconds(1))
            #expect(await error?.reason == .timeout)
            await gone.wait()
            #expect(server.requests.count == 1)
        }
    }

    @Test func aServerThatSendsALittleAtATimeDoesNotLengthenTheLimit() async throws {
        let time = FakeTime(), begun = Signal(), gone = Signal()
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("application/json")
            // It never stops by itself: only the end of the connection ends it.
            while wire.chunk(" ") { begun.fire() }
            gone.fire()
        })
        let odin = try client(server.url, time: time)
        async let error = failure { try await odin.http.send(get) }
        await begun.wait()
        time.advance(.seconds(60))
        #expect(await error?.reason == .timeout)
        await gone.wait()
    }

    @Test func theLimitHoldsOverAllTriesAndNoWaitPassesIt() async throws {
        let server = try Listener { _, wire, _ in wire.answer(503) }
        let time = FakeTime()
        // 0.5 fits into 1.2 seconds; the next wait of 1 second does not.
        let odin = try client(server.url, time: time).withTimeout(.milliseconds(1200))
        #expect(await failure { try await odin.http.send(get) }?.status == 503)
        #expect(time.pauses == [.milliseconds(500)])
        #expect(server.requests.count == 2)

        let slow = try Listener { _, wire, _ in wire.answer(429, "", ["Retry-After": "9"]) }
        let other = FakeTime()
        #expect(await failure { try await client(slow.url, time: other, timeout: .seconds(9)).http.send(get) }?.status == 429)
        #expect(other.pauses.isEmpty)
    }

    @Test func theSystemsClockEndsACallToo() async throws {
        let server = try Listener(connection: { wire, _ in wire.untilClosed() })
        let odin = try client(server.url, time: SystemTiming(), timeout: .milliseconds(50))
        #expect(await failure { try await odin.http.send(get) }?.reason == .timeout)
    }

    // MARK: cancellation

    @Test func cancellingTheTaskEndsTheRequestAndItsConnection() async throws {
        for part in ["", "HTTP/1.1 200 OK\r\nContent-Length: 9\r\n\r\n{"] {
            let reached = Signal(), gone = Signal()
            let server = try Listener(connection: { wire, listener in
                if let request = wire.request() { listener.note(request) }
                wire.write(part)
                reached.fire()
                wire.untilClosed()
                gone.fire()
            })
            let odin = try client(server.url)
            let task = Task { try await odin.http.send(get) }
            await reached.wait()
            task.cancel()
            await #expect(throws: CancellationError.self) { try await task.value }
            await gone.wait()
            #expect(server.requests.count == 1)
        }
    }

    @Test func aCancelledTaskSendsNothingMore() async throws {
        let time = FakeTime()
        let server = try Listener { _, wire, _ in wire.answer(503) }
        let odin = try client(server.url, time: time)
        let task = Task { try await odin.http.send(get) }
        time.beforePause { task.cancel() }
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(server.requests.count == 1)
    }

    // MARK: the bounds and the end of an answer

    @Test func anAnswerIsRefusedWhileItIsRead() async throws {
        let gone = Signal()
        let server = try Listener(connection: { wire, listener in
            if let request = wire.request() { listener.note(request) }
            wire.begin("application/json")
            while wire.chunk(Data(repeating: 0x20, count: 65_536)) {}
            gone.fire()
        })
        let odin = try client(server.url, answer: 1_000_000)
        #expect(await failure { try await odin.http.send(get) }?.reason == .answerTooLarge)
        await gone.wait()
        #expect(server.requests.count == 1)

        let exact = try Listener { _, wire, _ in wire.answer(200, "[1234567]") }
        #expect(try await client(exact.url, answer: 9).http.send(get).body.count == 9)
        #expect(await failure { try await client(exact.url, answer: 8).http.send(get) }?.reason == .answerTooLarge)
    }

    @Test func aLargeErrorKeepsItsStatus() async throws {
        let server = try Listener { _, wire, _ in wire.answer(404, String(repeating: " ", count: 5000) + error("not_found")) }
        let found = await failure { try await client(server.url, answer: 1000).http.send(get) }
        #expect(found?.status == 404 && found?.code == "")
    }

    @Test(arguments: [
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: 20\r\n\r\n{\"a\":1}",
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nTransfer-Encoding: chunked\r\n\r\n7\r\n{\"a\":1}\r\n9\r\n",
        // Closed between two chunks: the system reports success for these.
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nTransfer-Encoding: chunked\r\n\r\n7\r\n{\"a\":{}\r\n",
        "HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\nTransfer-Encoding: chunked\r\n\r\n7\r\n{\"a\":1}\r\n",
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n\r\n{\"a\":",
        "HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\n\r\nbytes}",
    ]) func anAnswerThatBreaksOffIsNoAnswer(_ part: String) async throws {
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.write(part)
        })
        // In bytes that show nothing, such a break cannot be seen. They are not taken for whole either.
        let unseen = part.contains("octet-stream")
        #expect(await failure { try await client(server.url).http.send(get) }?.reason == (unseen ? .endUnknown : .incomplete))
    }

    @Test func aWholeObjectWithoutALengthIsTaken() async throws {
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.write("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n\r\n{\"a\":1}\n")
        })
        #expect(try await client(server.url).http.send(get).json([String: Int].self) == ["a": 1])
    }

    /// A server or a proxy that sends two answers to one request must not give the second one to the next caller.
    @Test func aSecondAnswerIsNotGivenToTheNextCall() async throws {
        let server = try Listener(connection: { wire, listener in
            while let request = wire.request() {
                listener.note(request)
                let one = "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: 7\r\n\r\n"
                if request.path == "/twice" { wire.write(one + "{\"a\":1}" + one + "{\"a\":2}") } else { wire.answer(200, #"{"a":3}"#) }
            }
        })
        let odin = try client(server.url)
        for _ in 0..<5 {
            #expect(try await odin.http.send(RawRequest(method: "GET", path: "/twice")).json([String: Int].self) == ["a": 1])
            #expect(try await odin.http.send(get).json([String: Int].self) == ["a": 3])
        }
    }

    // MARK: where the credential goes

    @Test func aRedirectIsNotFollowed() async throws {
        let other = try Listener { _, wire, _ in wire.answer(200, "{}") }
        let server = try Listener { _, wire, _ in wire.answer(302, "", ["Location": other.url.absoluteString + "/x"]) }
        let odin = try client(server.url)
        let error = await failure { try await odin.http.send(get) }
        #expect(error?.status == 302)
        #expect(other.requests.isEmpty)
        #expect(server.requests.count == 1)
    }

    @Test func aPasswordIsNotOffered() async throws {
        for kind in ["Basic realm=\"x\"", "Digest realm=\"x\", nonce=\"a\"", "Negotiate", "NTLM"] {
            let server = try Listener { _, wire, _ in wire.answer(401, "", ["WWW-Authenticate": kind, "Odin-Request-Id": "req_1"]) }
            let error = await failure { try await client(server.url).http.send(post) }
            #expect(error?.status == 401 && error?.requestId == "req_1", "\(kind)")
            #expect(server.requests.count == 1, "\(kind)")
            #expect(server.requests.first?.headers["authorization"] == nil)
        }
        let server = try Listener { _, wire, _ in wire.answer(401, error("missing_credentials"), ["WWW-Authenticate": "Bearer"]) }
        #expect(await failure { try await client(server.url).http.send(get) }?.code == "missing_credentials")
        #expect(server.requests.count == 1)
    }

    @Test func noCookieIsKept() async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, "{}", ["Set-Cookie": "a=b; Path=/"]) }
        let odin = try client(server.url)
        for _ in 0..<2 { _ = try await odin.http.send(get) }
        #expect(server.requests.map { $0.headers["cookie"] } == [nil, nil])
    }

    @Test(arguments: ["http://odin.example.com", "ftp://odin.example.com", "https://user:pw@odin.example.com", "https://odin.example.com?a=b",
                      "https://odin.example.com#a", "/only/a/path", "https://", "http://127.0.0.1.example.com", "http://localhost.example.com",
                      "http://127.1", "http://10.0.0.1"])
    func anAddressThatIsNotSafeIsRefused(_ address: String) throws {
        let url = try #require(URL(string: address))
        let error = #expect(throws: OdinError.self) { try OdinClient(baseURL: url, clientId: "cli_app", tokenStore: MemoryStore()) }
        #expect(error?.reason == .invalidUse)
        #expect(error?.message.contains("example") == false && error?.message.contains("pw") == false)
    }

    @Test(arguments: ["https://odin.example.com", "https://odin.example.com:8443/a/", "http://localhost:1", "http://127.0.0.1", "http://[::1]:80",
                      "HTTPS://ODIN.example.com//"])
    func aSafeAddressIsTaken(_ address: String) throws {
        let odin = try OdinClient(baseURL: try #require(URL(string: address)), clientId: "cli_app", tokenStore: MemoryStore())
        #expect(!odin.baseURL.absoluteString.hasSuffix("/"))
        #expect(odin.baseURL.absoluteString.hasPrefix(address.hasPrefix("HTTPS") ? "https://odin.example.com" : String(address.prefix(12))))
    }

    @Test func wrongOptionsAreRefused() {
        let url = URL(string: "https://odin.example.com")!
        func refused(_ make: () throws -> OdinClient) -> Bool {
            do { _ = try make() } catch { return (error as? OdinError)?.reason == .invalidUse }
            return false
        }
        let store = MemoryStore()
        for id in ["", "a b", "a\nb", "odin"] { #expect(refused { try OdinClient(baseURL: url, clientId: id, tokenStore: store) }) }
        for time in [Duration.zero, .seconds(-1), .seconds(604_801)] { #expect(refused { try OdinClient(baseURL: url, clientId: "a", timeout: time, tokenStore: store) }) }
        #expect(refused { try OdinClient(baseURL: url, clientId: "a", tokenStore: store).withTimeout(.zero) })
        #expect(refused { try OdinClient(baseURL: url, clientId: "a", maxAnswerBytes: 0, tokenStore: store) })
        #expect(refused { try OdinClient(baseURL: url, clientId: "a", maxEventBytes: 0, tokenStore: store) })
        for scope in ["", "A", "a b", "a\n", String(repeating: "a", count: 65)] {
            #expect(refused { try OdinClient(baseURL: url, clientId: "a", scopes: [scope], tokenStore: store) }, "\(scope)")
        }
        #expect(refused { try OdinClient(baseURL: url, clientId: "a", scopes: (0..<17).map { "s\($0)" }, tokenStore: store) })
        for back in ["http://localhost/callback", "app:/callback", "com.example.app://callback", "com.example.app:/callback?a=b",
                     "https://odin.example.com/callback#a", "com.Example.app:/callback", "https:///callback", "/callback"] {
            #expect(refused { try OdinClient(baseURL: url, clientId: "a", redirectURL: URL(string: back), tokenStore: store) }, "\(back)")
        }
    }

    @Test func aRequestCannotLeaveTheInstallationOrCarryAnotherCredential() async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, "{}") }
        let odin = try client(server.url)
        for path in ["x", "@example.com/", "", "/a?b=c", "/a#b", "/a b", "/a\r\nx: y", "/é"] {
            #expect(await failure { try await odin.http.send(RawRequest(method: "GET", path: path)) }?.reason == .invalidUse, "\(path)")
        }
        for (name, value) in [("Authorization", "Bearer x"), ("x-api-key", "x"), ("Host", "x"), ("Cookie", "a=b"), ("a b", "x"), ("", "x"),
                              ("a", "x\r\ny: z"), ("a", "é")] {
            #expect(await failure { try await odin.http.send(RawRequest(method: "GET", path: "/x", headers: [name: value])) }?.reason == .invalidUse, "\(name)")
        }
        #expect(server.requests.isEmpty)
    }

    // MARK: errors and lists

    @Test func anErrorCarriesTheCodeAndTheRequest() async throws {
        let server = try Listener { _, wire, index in
            switch index {
            case 0: wire.answer(409, error("version_conflict", "The file has changed"))
            case 1: wire.answer(400, #"{"error":"invalid_grant","error_description":"secret words"}"#, ["Odin-Request-Id": "req_2"])
            case 2: wire.answer(500, "<html>the user's text</html>", ["Odin-Request-Id": "req_3"])
            case 3: wire.answer(200, "the user's text", ["Odin-Request-Id": "req_4"])
            default: wire.answer(404, #"{"error":{"code":"the user's text, not a code","message":7,"request_id":"a\nb"}}"#)
            }
        }
        let odin = try client(server.url)
        let one = await failure { try await odin.http.send(get) }
        #expect(one?.code == "version_conflict" && one?.status == 409 && one?.requestId == "req_1")
        #expect(one?.message == "The file has changed" && one?.details == ["a": .integer(1)] && one?.reason == nil)
        #expect("\(one!)" == "OdinError(status 409, code version_conflict, request req_1)")
        let two = await failure { try await odin.http.send(get) }
        #expect(two?.code == "invalid_grant" && two?.requestId == "req_2" && two?.message == "HTTP 400")
        let three = await failure { try await odin.http.send(get) }
        #expect(three?.code == "" && three?.requestId == "req_3" && three?.message == "HTTP 500")
        let four = await failure { try await odin.http.send(get).json([String: Int].self) }
        #expect(four?.reason == .unexpectedAnswer && four?.status == 200 && four?.requestId == "req_4")
        let five = await failure { try await odin.http.send(get) }
        #expect(five?.code == "" && five?.requestId == "" && five?.message == "HTTP 404")
    }

    @Test func aListFollowsTheCursor() async throws {
        let asked = Box<String?>()
        let list = Paginated<Int> { cursor in
            asked.add(cursor)
            return switch cursor {
            case nil: ([1, 2], "a")
            case "a": ([], "b")
            default: ([3], "")
            }
        }
        var found: [Int] = []
        for try await item in list { found.append(item) }
        #expect(found == [1, 2, 3])
        #expect(asked.values == [nil, "a", "b"])
    }

    @Test func aListThatGoesRoundEndsWithAnError() async throws {
        let list = Paginated<Int> { cursor in ([1], cursor == "a" ? "b" : "a") }
        var found = 0
        let error = await failure { for try await item in list { found += item } }
        #expect(error?.reason == .repeatedCursor)
        #expect(found < 5)
    }
}
