import Foundation
import os
import Security
import Testing
@testable import Odin

/// Every way in which Swift turns a value into text.
private func printed(_ value: Any) -> String {
    var dumped = ""
    dump(value, to: &dumped)
    return "\(value) " + String(describing: value) + String(reflecting: value) + dumped + ((value as? any Error).map { $0.localizedDescription } ?? "")
}

/// The same, and what a mirror gives to a debugger.
private func shown(_ value: Any) -> String {
    let mirror = Mirror(reflecting: value)
    return printed(value) + "\(mirror) " + mirror.children.map { "\($0.label ?? "") " + printed($0.value) }.joined()
}

/// Some of these compile the library up to six times, which takes minutes on a busy machine.
@Suite(.timeLimit(.minutes(10))) struct SecretTests {
    @Test func noPrintShowsACredentialOrContent() async throws {
        let secret = "sEcReT-value"
        let session = Session.shared(base: "http://127.0.0.1:1", clientId: secret, store: MemoryStore(), timing: FakeTime())
        let user = User(id: "usr_1", name: secret, groups: [secret], attributes: [secret: .string(secret)])
        let answer = try JSONDecoder().decode(HeimdallRaw.Tokens.self, from: Data(#"{"access_token":"\#(secret)","token_type":"Bearer","expires_in":1,"refresh_token":"\#(secret)"}"#.utf8))
        let values: [Any] = [
            Secret(secret), JSONValue.string(secret), JSONValue.object([secret: .string(secret)]), user, answer, try Tokens(answer),
            Kept(refresh: Secret(secret), user: user), HeimdallRaw.PostTokenBody(codeVerifier: secret, grantType: .refreshToken, refreshToken: secret),
            HeimdallRaw.SignInWithPasswordBody(email: secret, password: secret, transaction: secret),
            HuginnRaw.CreateChatCompletionBody(messages: .string(secret), model: secret, additional: [secret: .string(secret)]),
            RawRequest(method: "GET", path: "/" + secret, headers: ["a": secret], body: try .json(secret)), RawAnswer(status: 200, body: Data(secret.utf8)),
            try RawPart(name: "a", json: secret), ServerEvent(event: secret, data: secret, id: secret),
            PasskeyProof(credential: Data(), clientData: Data(), authenticatorData: Data(), signature: Data(), user: Data()),
            OdinError(code: secret + " ", status: 400, message: secret, requestId: secret + "\n", details: [secret: .string(secret)]),
            try OdinClient(baseURL: URL(string: "https://odin.example.com")!, clientId: "cli_app", tokenStore: MemoryStore()), session,
        ]
        for value in values {
            // The client id is no secret, and it is the only thing of a session that a dump may show.
            if value is Session { continue }
            #expect(!printed(value).contains(secret), "\(type(of: value))")
        }
        #expect(printed(user).contains("usr_1"))
    }

    @Test func aClientAndItsSessionShowNoTokenWhenTheyAreDumped() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let session = odin.auth.session
        let access = try #require(try await session.token(of: session.session)).reveal(), refresh = try #require(heimdall.refresh)
        for value in [odin, odin.auth, odin.auth.session, odin.http, heimdall.store] as [Any] {
            let text = printed(value)
            #expect(!text.contains(access) && !text.contains(refresh), "\(type(of: value))")
        }
    }

    /// A stream holds an event that is not whole yet, and events that nobody has read.
    @Test func noPrintOfAStreamOrAListShowsItsContent() async throws {
        let secret = "sEcReT-value"
        let server = try Listener(connection: { wire, _ in
            _ = wire.request()
            wire.begin("text/event-stream")
            wire.chunk("data: one\n\ndata: \(secret)\n\ndata: \(secret)\ndata: \(secret)")
            wire.untilClosed()
        })
        let http = try client(server.url).http
        let events = try await http.events(get), bytes = try await http.stream(get)
        let event = events.makeAsyncIterator(), piece = bytes.makeAsyncIterator()
        #expect(try await event.next()?.data == "one")
        #expect(try await piece.next()?.isEmpty == false)
        let list = Paginated<String> { _ in ([secret, secret], secret) }
        var item = list.makeAsyncIterator()
        #expect(try await item.next() == secret)
        for value in [events, bytes, event, piece, list, item] as [Any] { #expect(!shown(value).contains(secret), "\(type(of: value))") }
        await events.close()
        await bytes.close()
    }

    /// Every public type is here: those that can hold content or a credential, each with some inside, and those that
    /// cannot. A new type fails the test until somebody has said which it is.
    @available(iOS 18, macOS 15, *) @Test func everyPublicTypeIsHiddenOrHoldsNothing() async throws {
        let secret = "sEcReT-value"
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        _ = try await odin.http.send(get)
        let access = try #require(heimdall.requests("/x").last?.headers["authorization"]?.replacingOccurrences(of: "Bearer ", with: ""))
        let refresh = try #require(heimdall.refresh)
        let direct = try await odin.auth.signInDirectly()
        let store = MemoryStore()
        store.write(Secret(secret), as: secret)
        let keychain = KeychainStore(calls: .init(add: { _ in 0 }, update: { _, _ in 0 }, copy: { _ in (0, Data(secret.utf8)) }, delete: { _ in 0 }))
        let user = User(id: "usr_1", name: secret, groups: [secret], attributes: [secret: .string(secret)])
        let list = Paginated<String> { _ in ([secret], secret) }
        let server = try Listener { _, wire, _ in wire.answer(200, "data: \(secret)", ["Content-Type": "text/event-stream"]) }
        let http = try client(server.url).http
        let events = try await http.events(get), bytes = try await http.stream(get)
        let block = odin.trace(secret, session: secret, tags: ["a": secret], meta: ["a": secret], input: secret) { block in
            block.score(secret, .string(secret), comment: secret)
            #expect(!shown(block).contains(secret) && !shown(block.frame).contains(secret))
            return block
        }
        let head = HTTPURLResponse(url: server.url, statusCode: 200, httpVersion: nil,
                                   headerFields: ["odin-version": "1", "odin-file-id": secret, "etag": "\"\(checksum(Data(secret.utf8)))\""]).flatMap { Head($0) }
        let version = try FileVersion(head)
        let holding: [String: [Any]] = [
            "Secret": [Secret(secret)], "Paginated": [list], "AsyncIterator": [list.makeAsyncIterator(), events.makeAsyncIterator(), bytes.makeAsyncIterator()],
            "ServerEvent": [ServerEvent(event: secret, data: secret, id: secret)], "EventStream": [events], "ByteStream": [bytes],
            "JSONValue": [JSONValue.string(secret), JSONValue.object([secret: .array([.string(secret)])])], "OdinClient": [odin], "Auth": [odin.auth],
            "Listening": [await odin.auth.onChange { _ in }], "DirectSignIn": [direct], "KeychainStore": [keychain], "MemoryStore": [store, heimdall.store],
            "PasskeyProof": [PasskeyProof(credential: Data(secret.utf8), clientData: Data(secret.utf8), authenticatorData: Data(), signature: Data(), user: Data())],
            "OdinError": [OdinError(code: secret + " ", status: 400, message: secret, requestId: secret + "\n", details: [secret: .string(secret)])],
            "User": [user], "RawRequest": [RawRequest(method: "GET", path: "/" + secret, headers: ["a": secret], body: try .json(secret))],
            "RawBody": [RawBody.bytes(Data(secret.utf8), as: secret)], "RawPart": [try RawPart(name: secret, json: secret)],
            "RawAnswer": [RawAnswer(status: 200, requestId: secret, body: Data(secret.utf8))],
            "Span": [block, block.frame, odin.auth.session.traces],
            "Space": [try odin.space(secret)], "SpaceFiles": [try odin.space(secret).files], "SpaceTable": [odin.space().table(secret)],
            "SpaceCollection": [odin.space().collection(secret)], "SpaceChanges": [try odin.space(secret).changes(after: 1)],
            "FileVersion": [version], "FileContent": [FileContent(version: version, data: Data(secret.utf8))],
            "SQLValue": [SQLValue.text(secret), SQLValue.blob(Data(secret.utf8))], "SQLStatement": [SQLStatement(secret, [.text(secret)])],
            "SQLRows": [SQLRows(columns: [secret], rows: [[.text(secret)]], truncated: false, version: 1)],
            "CollectionItem": [CollectionItem(id: secret, vector: [1], text: secret, tags: [secret: .string(secret)])],
            "InstallationDocument": [InstallationDocument.content(Data(secret.utf8), type: secret, version: 1)],
            "CollectionHit": [CollectionHit(id: secret, distance: 1, text: secret, tags: [secret: .string(secret)])],
        ]
        // A reason, a step, a kind and a level of capture are words of a list, `Ways` holds switches and names of providers, a path error an
        // empty text or dots, the sheets a function that gives a window, `TraceStats` numbers and words of the library,
        // and `RawFields` has no value.
        let nothing: Set = ["Reason", "Step", "Kind", "Capture", "Ways", "Provider", "PathValueError", "SystemWebSignIn", "SystemPasskeySheet", "TraceStats", "RawFields"]
        let hidden = [secret, access, refresh, "the-secret", Data(secret.utf8).base64EncodedString()]
        for (name, values) in holding {
            for value in values {
                #expect(hidden.allSatisfy { !shown(value).contains($0) }, "\(name)")
                #expect(Mirror(reflecting: value).children.isEmpty, "\(name)")
            }
        }

        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Odin")
        let files = try #require(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)).compactMap { $0 as? URL }
            .filter { $0.pathExtension == "swift" }
        var found: Set<String> = []
        for file in files {
            for line in try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n") {
                guard let match = line.firstMatch(of: /^\s*public (?:final |indirect )*(?:struct|enum|class|actor) (\w+)(.*)$/) else { continue }
                if file.path.contains("/Raw/") {
                    // A word of a list, the name of a product, or a type that `RawModel` hides.
                    #expect(match.2.contains("Odin.RawModel") || match.2.contains("Swift.RawRepresentable") || match.1.hasSuffix("Raw"), "\(line)")
                } else {
                    found.insert(String(match.1))
                }
            }
        }
        #expect(found == Set(holding.keys).union(nothing))
    }

    /// A server that repeats all it was sent, at every route that the library sends a credential to.
    @Test func aServerThatRepeatsACredentialDoesNotPutItIntoTheError() async throws {
        let server = try Listener { request, wire, _ in
            let start = request.path == "/heimdall/v1/signin/start"
            let said = JSONValue.string(request.text + " " + (request.headers["authorization"] ?? ""))
            // The words as they were sent, and each value by itself.
            let sent = (try? JSONDecoder().decode([String: JSONValue].self, from: request.body)) ?? request.form.mapValues { .string($0) }
            let body: JSONValue = start
                ? .object(["transaction": .string("txn_1"), "mode": .string("direct"), "state": .string("ready"), "transaction_secret": .string("the-transaction-secret"),
                           "ways": .object(["password": .bool(true), "email_code": .bool(true), "passkey": .bool(true), "providers": .array([])]),
                           "client": .object(["id": .string("cli_app"), "name": .string("App")]), "registration": .string("closed"), "scopes": .array([])])
                : .object(["error": .object(["code": .string("invalid_credentials"), "message": said, "request_id": sent["refresh_token"] ?? .string("req_1"),
                                             "details": .object(["sent": .object(sent), "number": .integer(87_654_321)])])])
            wire.answer(start ? 200 : 400, String(decoding: (try? JSONEncoder().encode(body)) ?? Data(), as: UTF8.self))
        }
        func words(_ error: OdinError) -> String {
            let details = (try? JSONEncoder().encode(error.details)).map { String(decoding: $0, as: UTF8.self) } ?? "none"
            return error.code + " " + error.message + " " + error.requestId + " " + details
        }

        // A renewal.
        let store = MemoryStore()
        store.write(Secret(#"{"refresh":"the-refresh-token","id":"usr_1","name":"Ada"}"#), as: "cli_app@\(server.url.absoluteString)")
        let renewing = try client(server.url, store: store)
        let renewal = try #require(await failure { try await renewing.http.send(get) })
        #expect(server.requests.last?.form["refresh_token"] == "the-refresh-token")
        #expect(renewal.message.contains("grant_type=refresh_token") && !words(renewal).contains("the-refresh-token"))

        // The code flow.
        let web = FakeWeb { address, _ in
            let state = URLComponents(url: address, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "state" }?.value ?? ""
            return URL(string: "com.example.app:/callback?code=the-code-of-the-browser&state=\(state)")!
        }
        let signIn = try #require(await failure { try await client(server.url, web: web).auth.signIn() })
        let verifier = try #require(server.requests.last?.form["code_verifier"])
        #expect(signIn.message.contains("grant_type=authorization_code") && !words(signIn).contains(verifier) && !words(signIn).contains("the-code-of-the-browser"))

        // The app's own screens.
        let direct = try await client(server.url).auth.signInDirectly()
        let steps: [(secret: String, work: () async throws -> Void)] = [
            ("the pass\"word", { try await direct.password("the pass\"word", email: "a@example.com") }), ("credentials", { try await direct.password("credentials", email: "a@example.com") }),
            ("87654321", { try await direct.code("87654321") }), ("87654321", { try await direct.secondFactor("87654321") }),
            ("the own one", { try await direct.newPassword("the own one") }),
            ("the-transaction-secret", { try await direct.sendCode(to: "a@example.com") }), ("the-transaction-secret", { _ = try await direct.passkey() }),
            ("the-transaction-secret", { try await direct.refresh() }), ("the-transaction-secret", { _ = try await direct.finish() }),
        ]
        for (index, step) in steps.enumerated() {
            let error = try #require(await failure { try await step.work() })
            // The code is a word of the installation's list, also when a password is a part of it.
            #expect(error.code == "invalid_credentials" && error.requestId == "req_1", "\(index)")
            let said = words(error).replacingOccurrences(of: "invalid_credentials", with: "")
            let json = String(decoding: try JSONEncoder().encode(step.secret), as: UTF8.self).dropFirst().dropLast()
            #expect(!said.contains("the-transaction-secret") && !said.contains(json) && error.message.contains("txn_1"), "\(index)")
        }
        #expect(direct.ways.password)
    }

    @Test func theIdOfARequestThatIsATokenIsNotPrinted() async throws {
        let server = try Listener { request, wire, _ in
            wire.answer(200, "no JSON", ["Odin-Request-Id": request.headers["authorization"]?.replacingOccurrences(of: "Bearer ", with: "") ?? ""])
        }
        let sender = Sender(base: server.url.absoluteString, tokens: FixedTokens(), timing: FakeTime())
        #expect(await failure { try await sender.send(get).json(JSONValue.self) }?.requestId == "")
    }

    @Test func aServerThatRepeatsTheTokenDoesNotPutItIntoTheError() async throws {
        let server = try Listener { request, wire, _ in
            let token = request.headers["authorization"]?.replacingOccurrences(of: "Bearer ", with: "") ?? ""
            wire.answer(400, #"{"error":{"code":"\#(token)","message":"m \#(token)","request_id":"\#(token)","details":{"\#(token)":["\#(token)"]}}}"#)
        }
        let sender = Sender(base: server.url.absoluteString, tokens: FixedTokens(), timing: FakeTime())
        let error = try #require(await failure { try await sender.send(get) })
        #expect(server.requests.first?.headers["authorization"] == "Bearer one")
        #expect(error.message == "m [credential]" && error.code == "" && error.requestId == "")
        #expect(error.details == ["[credential]": .array([.string("[credential]")])])
    }

    @Test func aTokenGoesIntoTheHeaderAloneAndToTheInstallationAlone() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let refresh = try #require(heimdall.refresh)
        _ = try await odin.http.send(get)
        _ = try await odin.auth.signOut()
        #expect(heimdall.listener.requests.allSatisfy { !$0.target.contains(refresh) && !$0.target.contains("eyJ") })
        let signIn = heimdall.requests("/heimdall/token") + heimdall.requests("/heimdall/revoke")
        #expect(signIn.allSatisfy { $0.headers["authorization"] == nil })
    }

    // MARK: the Keychain

    /// The Keychain itself is not touched: the test looks at what the system would be asked.
    @Test func theKeychainIsAskedForThisDeviceAloneWhileItIsUnlocked() throws {
        let asked = Box<[String: String]>()
        let status = OSAllocatedUnfairLock(initialState: errSecSuccess)
        @Sendable func note(_ call: String, _ query: CFDictionary) {
            var fields = (query as? [String: Any] ?? [:]).mapValues { $0 is Data ? "data" : "\($0)" }
            fields["call"] = call
            asked.add(fields)
        }
        let store = KeychainStore(calls: .init(
            add: { note("add", $0); return errSecSuccess },
            update: { note("query", $0); note("update", $1); return status.withLock { $0 } },
            copy: { note("copy", $0); return (status.withLock { $0 }, Data("kept".utf8)) },
            delete: { note("delete", $0); return status.withLock { $0 } }))
        let item = [kSecClass as String: kSecClassGenericPassword as String, kSecAttrService as String: "odin", kSecAttrAccount as String: "name",
                    kSecAttrSynchronizable as String: "0", kSecUseDataProtectionKeychain as String: "1"]
        let value = [kSecValueData as String: "data", kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly as String]

        try store.write(Secret("x"), as: "name")
        #expect(asked.values == [item.merging(["call": "query"]) { $1 }, value.merging(["call": "update"]) { $1 }])
        #expect(try store.read("name")?.reveal() == "kept")
        try store.remove("name")
        status.withLock { $0 = errSecItemNotFound }
        try store.write(Secret("x"), as: "name")
        #expect(asked.values.last == item.merging(value) { $1 }.merging(["call": "add"]) { $1 })
        #expect(try store.read("name") == nil)
        try store.remove("name")

        // A locked device is not an empty Keychain.
        status.withLock { $0 = errSecInteractionNotAllowed }
        #expect(throws: OdinError.self) { try store.read("name") }
        #expect(throws: OdinError.self) { try store.write(Secret("x"), as: "name") }
        #expect(throws: OdinError.self) { try store.remove("name") }
        #expect(asked.values.filter { $0["call"] == "delete" }.count == 3)

        // An app without a keychain access group is told what it lacks.
        status.withLock { $0 = errSecMissingEntitlement }
        let refused = #expect(throws: OdinError.self) { try store.write(Secret("x"), as: "name") }
        #expect(refused?.reason == .storeUnavailable && refused?.message.contains("keychain access group") == true)
    }

    @Test func aComparisonLooksAtEveryByte() {
        #expect(equalInConstantTime("abc", "abc"))
        for other in ["abd", "bbc", "ab", "abcd", ""] { #expect(!equalInConstantTime("abc", other)) }
    }

    // MARK: rules of the source

    /// Things that a library in somebody's app must not do.
    @Test func theSourceHoldsNothingThatCanEndTheAppOrLog() throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Odin")
        let files = try #require(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)).compactMap { $0 as? URL }
            .filter { $0.pathExtension == "swift" }
        #expect(files.count > 15)
        let banned = #"@unchecked|nonisolated\(unsafe\)|try!|as!|fatalError|precondition|assert\(|\bprint\(|NSLog|os_log|Logger|UserDefaults|ProcessInfo|getenv|[\w\)\]]!($|[^=\w"])"#
        // The one line that writes to the log: numbers and words of the library, which `theLogHasNumbersAndReasonsAlone`
        // checks. And the one that asks the system for time when the app leaves the screen.
        var allowed: Set = [#"static let log: @Sendable (String) -> Void = { Logger(subsystem: "odin", category: "traces").warning("\($0, privacy: .public)") }"#,
                            #"ProcessInfo.processInfo.performExpiringActivity(withReason: "odin.traces") { over in"#]
        for file in files {
            let raw = file.path.contains("/Raw/")
            for (index, line) in try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n").enumerated() {
                let code = line.trimmingCharacters(in: .whitespaces)
                if code.hasPrefix("//") || line.contains("!#$%&'*+") || line.contains("!$&'()*") { continue }
                // Each of them once.
                if file.lastPathComponent == "Queue.swift", allowed.remove(code) != nil { continue }
                #expect(code.range(of: raw ? "@unchecked|try!|as!|: Any\\b|\\[Any\\]" : banned, options: .regularExpression) == nil, "\(file.lastPathComponent):\(index + 1)")
            }
        }
        #expect(allowed.isEmpty)
    }

    /// No key option exists: a program that gives one does not compile, and the same program without it does.
    @Test func aKeyIsNotAnOption() throws {
        func compile(_ options: String) throws -> (status: Int32, output: String) {
            try Self.compile("func use(_ url: URL) throws { _ = try OdinClient(baseURL: url, \(options)) }", ["-typecheck"])
        }
        let good = try compile(#"clientId: "cli_app""#)
        #expect(good.status == 0, "\(good.output)")
        for (options, word) in [(#"clientId: "cli_app", key: "k""#, "extra argument 'key'"), (#"key: "k""#, "key")] {
            let bad = try compile(options)
            #expect(bad.status != 0 && bad.output.contains(word), "\(bad.output)")
        }
    }

    /// The runtime of macOS 14 and iOS 17 ends an app that binds a task-local value in the body of a task group with the
    /// synchronous call, or that adds a task to the group while a value is bound. So the form without `await` is not
    /// there, and in the form with it the group cannot be reached.
    @Test func onAnOlderSystemNoBlockCanEndTheApp() throws {
        #if arch(arm64)
        let machine = "arm64"
        #else
        let machine = "x86_64"
        #endif
        func compile(_ line: String, _ version: Int) throws -> (status: Int32, output: String) {
            let program = "func use(_ odin: OdinClient) async {\n await withTaskGroup(of: Void.self) { group in\n group.addTask {}\n \(line)\n }\n}"
            // The whole way to the intermediate code, because the check of captures comes after that of the types.
            return try Self.compile(program, ["-target", "\(machine)-apple-macos\(version)", "-wmo", "-emit-sil", "-o", "/dev/null"])
        }
        let good = #"await odin.trace("a") { t in await odin.span("b") { _ in await Task.yield() }; await t.span("c") { _ in } }"#
        let kept = try compile(good, 14)
        #expect(kept.status == 0, "\(kept.output)")
        for call in [#"odin.trace("a")"#, #"odin.span("a")"#] {
            let reaches = try compile("await \(call) { _ in await Task.yield(); group.addTask {} }", 14)
            #expect(reaches.status != 0 && reaches.output.contains("escaping closure captures 'inout' parameter 'group'"), "\(reaches.output)")
            let direct = try compile("\(call) { _ in }", 14)
            #expect(direct.status != 0 && direct.output.contains("is not marked with 'await'"), "\(direct.output)")
        }
        let later = try compile(#"odin.trace("a") { t in t.span("b") { _ in group.addTask {} } }"#, 15)
        #expect(later.status == 0, "\(later.output)")
    }

    /// Compiles a program together with the source of the library.
    private static func compile(_ text: String, _ options: [String]) throws -> (status: Int32, output: String) {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("odin-use-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: work) }
        let sources = try #require(FileManager.default.enumerator(at: folder.appendingPathComponent("Sources/Odin"), includingPropertiesForKeys: nil))
            .compactMap { ($0 as? URL)?.path }.filter { $0.hasSuffix(".swift") }
        let program = work.appendingPathComponent("Use.swift")
        try Data("import Foundation\n\(text)\n".utf8).write(to: program)
        return try run(["swiftc", "-swift-version", "6", "-module-name", "Odin"] + options + [program.path] + sources, in: work)
    }
}
