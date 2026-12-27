import CryptoKit
import Foundation
import os
import Testing
@testable import Odin

/// A sign-in whose user the test changes in the middle of something.
final class Users: TokenSource {
    private let number = OSAllocatedUnfairLock(initialState: 1)
    var session: Int { number.withLock { $0 } }
    func next() { number.withLock { $0 += 1 } }
    func token(of session: Int) throws -> Secret? {
        guard session == self.session else { throw OdinError.ended }
        return Secret("user-\(session)")
    }
    func token(of session: Int, after used: Secret) throws -> Secret? { try token(of: session) }
    func refuse(_ used: Secret, of session: Int) {}
}

/// A sign-in that takes its time: something happens meanwhile.
struct Busy: TokenSource {
    let first: (@Sendable () -> Void)?, again: (@Sendable () -> Void)?
    var session: Int { 1 }
    func token(of session: Int) -> Secret? {
        first?()
        return Secret("first")
    }
    func token(of session: Int, after used: Secret) -> Secret? {
        again?()
        return Secret("second")
    }
    func refuse(_ used: Secret, of session: Int) {}
}

/// A folder that goes with the test.
final class Folder: Sendable {
    let url: URL
    init() throws {
        url = FileManager.default.temporaryDirectory.appendingPathComponent("odin-space-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }
    deinit { try? FileManager.default.removeItem(at: url) }
    var names: [String] { ((try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []).sorted() }
    func file(_ name: String) -> URL { url.appendingPathComponent(name, isDirectory: false) }
    func made(_ name: String, _ text: String) throws -> URL {
        try Data(text.utf8).write(to: file(name))
        return file(name)
    }
    func text(_ name: String) -> String? { try? String(contentsOf: file(name), encoding: .utf8) }
}

func space(_ server: Listener, _ users: Users = Users(), _ time: FakeTime = FakeTime(), largest: Int = 100_000_000) -> Space {
    Space(Sender(base: server.url.absoluteString, maxAnswerBytes: largest, tokens: users, timing: time), "me")
}

func checksum(_ data: Data) -> String { SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined() }

extension Wire {
    /// `answer`, where nothing may be given back.
    func reply(_ status: Int, _ body: String = "") { answer(status, body) }

    /// A file as Muninn sends it. `of` is what the checksum is made of.
    func file(_ text: String, version: Int = 3, status: Int = 200, of whole: String? = nil, _ more: [String: String] = [:]) {
        answer(status, text, ["Odin-Version": "\(version)", "Odin-File-Id": "fil_1", "ETag": "\"\(checksum(Data((whole ?? text).utf8)))\"",
                              "Content-Type": "text/markdown"].merging(more) { $1 })
    }
}

/// A file in the answers of Muninn.
func entry(_ path: String, version: Int = 1) -> String {
    #"{"id":"fil_1","path":"\#(path)","kind":"note","media_type":"text/markdown","version":\#(version),"size":1,"sha256":"","changed_at":"","changed_by":"usr_1","deleted_at":null,"tags":[]}"#
}

let written = #"{"commit":9,"file":\#(entry("a.md", version: 4))}"#
private let files = "/muninn/v1/spaces/me/files"

@Suite(.timeLimit(.minutes(5))) struct SpaceTests {
    // MARK: paths

    @Test(arguments: [("notes/today.md", "notes%2Ftoday.md"), ("a b?c#d", "a%20b%3Fc%23d"), ("%2e%2e%2fx", "%252e%252e%252fx"), ("a\\b", "a%5Cb"),
                      ("..a/b..", "..a%2Fb.."), ("\u{E9}/e\u{301}", "%C3%A9%2Fe%CC%81"), ("a\u{202E}b", "a%E2%80%AEb"), ("path:x", "path%3Ax")])
    func aPathIsOneSegment(_ path: String, _ sent: String) async throws {
        let server = try Listener { request, wire, _ in
            if request.method == "GET" { wire.file("x") } else { wire.answer(200, written) }
        }
        let files = space(server).files
        _ = await failure { try await files.read(path) }
        _ = await failure { try await files.write(path, "x", base: 0) }
        _ = await failure { try await files.delete(path, base: 1) }
        #expect(server.requests.map(\.path) == Array(repeating: "/muninn/v1/spaces/me/files/path%3A" + sent, count: 3))
    }

    @Test(arguments: ["", ".", "..", "/a", "a/", "a//b", "../x", "a/../b", "a/./b", "a\\..\\b", "..\\b", "a\0b", "a\nb", "a\u{7F}", String(repeating: "a", count: 1025)])
    func aPathThatCouldBeAnotherIsRefused(_ path: String) async throws {
        let server = try Listener { _, wire, _ in wire.file("x") }
        let space = space(server), folder = try Folder(), local = try folder.made("a", "b")
        let calls: [() async throws -> Void] = [
            { _ = try await space.files.read(path) }, { _ = try await space.files.write(path, "x", base: 0) },
            { _ = try await space.files.update(path) { $0 } }, { _ = try await space.files.upload(path, from: local, base: 0) },
            { _ = try await space.files.download(path, to: folder.file("new")) }, { _ = try await space.files.versions(path) },
            { _ = try await space.files.move(path, to: "b", base: 1) }, { _ = try await space.files.move("b", to: path, base: 1) },
            { _ = try await space.files.restore(path, base: 1) }, { _ = try await space.files.delete(path, base: 1) },
            { _ = try await space.table(path).query("select 1") }, { _ = try await space.table(path).exec(base: 1, ["x"]) },
            { _ = try await space.table(path).create() }, { _ = try await space.table(path).schema() },
            { _ = try await space.collection(path).info() }, { _ = try await space.collection(path).create(dimension: 1) },
            { _ = try await space.collection(path).delete() },
        ]
        for (index, call) in calls.enumerated() { #expect(await failure(call)?.reason == .invalidUse, "call \(index)") }
        #expect(server.requests.isEmpty)
        #expect(folder.names == ["a"])
    }

    @Test func aSpaceHasAPlainId() async throws {
        let server = try Listener { _, wire, _ in wire.file("x") }
        let odin = try client(server.url)
        for id in ["", ".", "..", "a/b", "a b", "a%2F", "\u{E9}", "a?b", "a\\b"] {
            #expect(await failure { try odin.space(id) }?.reason == .invalidUse, "\(id)")
        }
        _ = try await odin.space("spc_1").files.read("a")
        _ = try await odin.space().files.read("a")
        #expect(server.requests.map(\.path) == ["/muninn/v1/spaces/spc_1/files/path%3Aa", files + "/path%3Aa"])
    }

    // MARK: read

    @Test func aFileComesWithItsVersion() async throws {
        let server = try Listener { _, wire, _ in wire.file("h\u{E9}llo") }
        let found = try await space(server).files.read("a.md", version: 3)
        #expect(try found.text == "h\u{E9}llo" && found.data == Data("h\u{E9}llo".utf8))
        #expect(found.version.number == 3 && found.version.fileId == "fil_1" && found.version.sha256 == checksum(found.data))
        #expect(server.requests.first?.query == [URLQueryItem(name: "version", value: "3")])
    }

    @Test func aFileThatIsNoTextIsNotQuoted() async throws {
        let server = try Listener { _, wire, _ in
            wire.write("HTTP/1.1 200 X\r\nContent-Length: 2\r\nOdin-Version: 1\r\nETag: \"\(checksum(Data([0xFF, 0xFE])))\"\r\n\r\n")
            wire.write(Data([0xFF, 0xFE]))
        }
        let found = try await space(server).files.read("a")
        #expect(found.data == Data([0xFF, 0xFE]))
        #expect(await failure { try found.text }?.reason == .invalidUse)
    }

    /// Only a whole answer with a version and a checksum that agrees is the file.
    @Test(arguments: [(206, "3", nil as String?, false), (200, "", nil, false), (200, "x", nil, false), (200, "3", "\"abc\"", false), (200, "3", nil, true)])
    func anythingElseIsNotTheFile(_ status: Int, _ version: String, _ etag: String?, _ wrong: Bool) async throws {
        let server = try Listener { _, wire, _ in
            wire.file("text", status: status, of: wrong ? "other" : nil, ["Odin-Version": version].merging(etag.map { ["ETag": $0] } ?? [:]) { $1 })
        }
        let folder = try Folder(), files = space(server).files
        let expected: OdinError.Reason = wrong ? .incomplete : .unexpectedAnswer
        #expect(await failure { try await files.read("a") }?.reason == expected)
        #expect(await failure { try await files.download("a", to: folder.file("a")) }?.reason == expected)
        #expect(folder.names.isEmpty)
        #expect(server.requests.count == 2)
    }

    /// The media type is the word of whoever wrote the file, and says nothing about its end: the checksum does.
    @Test(arguments: ["application/json", "application/gzip", "text/plain"]) func theChecksumShowsTheEnd(_ type: String) async throws {
        let server = try Listener { _, wire, index in
            wire.begin(type, "Odin-Version: 1\r\nETag: \"\(checksum(Data("[1,2".utf8)))\"\r\n")
            wire.chunk("[1")
            // The first read and the first download break off between two chunks.
            if index == 0 || index == 2 { return wire.close() }
            wire.chunk(",2")
            wire.finish()
            wire.close()
        }
        let folder = try Folder(), files = space(server).files
        #expect(try await files.read("a").text == "[1,2")
        #expect(await failure { try await files.download("a", to: folder.file("a")) }?.status == 0)
        #expect(folder.names.isEmpty)
        _ = try await files.download("a", to: folder.file("a"))
        #expect(folder.text("a") == "[1,2")
        #expect(server.requests.count == 4)
    }

    // MARK: write and update

    @Test func aWriteKeepsItsBaseAndItsKey() async throws {
        let server = try Listener { _, wire, index in
            if index == 0 { wire.answer(503) } else { wire.answer(200, written) }
        }
        let made = try await space(server).files.write("a.md", "text", base: 3, mediaType: "text/markdown")
        #expect(made.commit == 9 && made.file?.version == 4)
        let requests = server.requests
        #expect(requests.count == 2 && requests.allSatisfy { $0.method == "PUT" && $0.text == "text" && $0.headers["odin-base"] == "3" })
        #expect(requests.allSatisfy { $0.headers["content-type"] == "text/markdown" })
        #expect(Set(requests.map { $0.headers["idempotency-key"] ?? "" }).count == 1)
    }

    @Test func Update_RetriesOnConflict_FiveTimes() async throws {
        let server = try Listener { request, wire, index in
            if request.method == "GET" { wire.file("v\(index)", version: index) } else { wire.answer(index < 20 ? 409 : 400, error("version_conflict")) }
        }
        #expect(await failure { try await space(server).files.update("a") { $0 + "+" } }?.code == "version_conflict")
        let puts = server.requests.enumerated().filter { $0.element.method == "PUT" }
        #expect(server.requests.count == 12 && puts.count == 6)
        // Each write builds on what the read before it gave.
        #expect(puts.allSatisfy { $0.element.text == "v\($0.offset - 1)+" && $0.element.headers["odin-base"] == "\($0.offset - 1)" })
        #expect(Set(puts.map { $0.element.headers["idempotency-key"] ?? "" }).count == 6)
    }

    @Test func anUpdateEndsAfterAGoodWriteAndAtAnyOtherError() async throws {
        let server = try Listener { request, wire, index in
            if request.method == "GET" { return wire.file("old") }
            if index == 1 { wire.answer(409, error("version_conflict")) } else if index == 3 { wire.answer(200, written) } else { wire.answer(409, error("idempotency_conflict")) }
        }
        let files = space(server).files
        #expect(try await files.update("a") { $0 + "+" }.commit == 9)
        #expect(server.requests.count == 4)
        #expect(await failure { try await files.update("a") { $0 } }?.code == "idempotency_conflict")
        #expect(server.requests.count == 6)
        struct Mine: Error {}
        await #expect(throws: Mine.self) { try await files.update("a") { _ in throw Mine() } }
        #expect(server.requests.count == 7)
    }

    @Test func movesRestoresDeletesAndVersions() async throws {
        let server = try Listener { request, wire, _ in
            if request.path.hasSuffix("/versions") { return wire.reply(200, #"{"versions":[]}"#) }
            wire.answer(200, written)
        }
        let files = space(server).files
        _ = try await files.move("a", to: "b/c", base: 2)
        _ = try await files.restore("a", base: 3)
        _ = try await files.restore("a", base: 3, version: 1)
        #expect(try await files.delete("a", base: 4) == 9)
        _ = try await files.delete("a", base: 5, purge: true)
        #expect(try await files.versions("a").isEmpty)
        let requests = server.requests
        #expect(requests[0].json == ["path": "b/c", "base": 2] as NSDictionary)
        #expect(requests[1].json == ["base": 3] as NSDictionary && requests[2].json == ["base": 3, "version": 1] as NSDictionary)
        #expect(requests[3].headers["odin-base"] == "4" && requests[3].query.isEmpty)
        #expect(requests[4].headers["odin-base"] == "5" && requests[4].query == [URLQueryItem(name: "purge", value: "true")])
    }

    @Test func aListGoesOnAfterItsLastPath() async throws {
        let server = try Listener { _, wire, index in
            wire.answer(200, #"{"files":[\#(entry(index == 0 ? "a" : "b"))],"next_after":\#(index == 0 ? "\"a\"" : "null")}"#)
        }
        var paths: [String] = []
        for try await file in space(server).files.list(prefix: "n/", kind: .note, trash: true) { paths.append(file.path) }
        #expect(paths == ["a", "b"])
        #expect(server.requests.map { $0.query.first { $0.name == "after" }?.value } == [nil, "a"])
        #expect(server.requests.allSatisfy { request in
            ["prefix": "n/", "kind": "note", "trash": "1"].allSatisfy { name, value in request.query.contains(URLQueryItem(name: name, value: value)) }
        })
    }

    // MARK: whose call it is

    /// What began for one user is not sent for the next.
    @Test func nothingOfOneUserIsSentForTheNext() async throws {
        let folder = try Folder(), local = try folder.made("local", "mine")
        func ends(_ name: String, after answers: Int, _ answer: @escaping @Sendable (Received, Wire) -> Void, _ call: (Space) async throws -> Void) async throws {
            let users = Users()
            let server = try Listener { request, wire, index in
                if index == answers - 1 { users.next() }
                if index < answers { answer(request, wire) } else { wire.answer(400) }
            }
            #expect(await failure { try await call(space(server, users)) }?.code == OdinError.ended.code, "\(name)")
            #expect(server.requests.count == answers, "\(name)")
            #expect(server.requests.allSatisfy { $0.headers["authorization"] == "Bearer user-1" }, "\(name)")
        }
        try await ends("update", after: 1, { _, wire in wire.file("old") }) { _ = try await $0.files.update("a") { $0 } }
        try await ends("upload", after: 1, { _, wire in wire.answer(503) }) { _ = try await $0.files.upload("a", from: local, base: 0) }
        try await ends("write", after: 1, { _, wire in wire.answer(503) }) { _ = try await $0.files.write("a", "mine", base: 0) }
        try await ends("list", after: 1, { _, wire in wire.answer(200, #"{"files":[],"next_after":"a"}"#) }) { for try await _ in $0.files.list() {} }
        try await ends("changes", after: 1, { _, wire in wire.answer(200, #"{"commits":[],"head":1}"#) }) { for try await _ in $0.changes(after: 1) {} }
        try await ends("collection", after: 1, { _, wire in wire.answer(200, collections) }) { _ = try await $0.collection("docs").info() }
    }

    // MARK: upload

    @Test func aFileOfTheDiskIsSent() async throws {
        let folder = try Folder(), local = try folder.made("local", "from the disk")
        let server = try Listener { _, wire, index in
            if index == 0 { wire.answer(503) } else { wire.answer(200, written) }
        }
        _ = try await space(server).files.upload("a.md", from: local, base: 2, mediaType: "text/markdown")
        let requests = server.requests
        #expect(requests.count == 2 && requests.allSatisfy { $0.text == "from the disk" && $0.headers["content-length"] == "13" })
        #expect(requests.allSatisfy { $0.headers["odin-base"] == "2" && $0.headers["content-type"] == "text/markdown" && $0.headers["transfer-encoding"] == nil })
        #expect(Set(requests.map { $0.headers["idempotency-key"] ?? "" }).count == 1)
        _ = try await space(server).files.upload("a.md", from: try folder.made("nothing", ""), base: 2)
        #expect(server.requests.last?.body.isEmpty == true && server.requests.last?.headers["content-length"] == "0")
    }

    /// A body that is another one by now is not sent under the same version and key.
    @Test func aFileThatChangedIsNotSentAgain() async throws {
        let folder = try Folder(), local = try folder.made("local", "first")
        let server = try Listener { _, wire, index in
            _ = try? folder.made("local", "second \(index)")
            if index == 0 { wire.answer(503) } else { wire.answer(200, written) }
        }
        #expect(await failure { try await space(server).files.upload("a", from: local, base: 0) }?.status == 503)
        #expect(server.requests.count == 1)
        // It changed while it was sent, so what the server has may be a mix.
        #expect(await failure { try await space(server).files.upload("a", from: local, base: 0) }?.reason == .incomplete)
        #expect(server.requests.count == 2)
    }

    @Test func onlyARegularFileIsSent() async throws {
        let folder = try Folder(), server = try Listener { _, wire, _ in wire.answer(200, written) }
        let pipe = folder.file("pipe")
        #expect(mkfifo(pipe.path, 0o600) == 0)
        for place in [pipe, folder.url, URL(fileURLWithPath: "/dev/zero"), URL(string: "https://example.com/a")!] {
            #expect(await failure { try await space(server).files.upload("a", from: place, base: 0) }?.reason == .invalidUse, "\(place)")
        }
        await #expect(throws: POSIXError(.ENOENT)) { try await space(server).files.upload("a", from: folder.file("none"), base: 0) }
        #expect(server.requests.isEmpty)
    }

    // MARK: an answer before the body was sent

    /// The server answers when it has a part of the request, and takes nothing more.
    @Test(arguments: [(409, "version_conflict"), (413, "space_full")], [true, false])
    func anEarlyRefusalIsTheAnswer(_ refusal: (Int, String), _ fromDisk: Bool) async throws {
        let done = Signal()
        defer { done.fire() }
        let server = try Listener(connection: { wire, listener in
            guard let request = wire.head() else { return }
            listener.note(request)
            // A part of the body first, so that the answer comes in the middle of the sending.
            var rest = 4_000_000
            while rest > 0, let piece = wire.piece(rest) { rest -= piece.count }
            wire.answer(refusal.0, error(refusal.1))
            done.block()
        })
        let folder = try Folder(), local = folder.file("large"), large = Data(count: 12_000_000)
        try large.write(to: local)
        let files = space(server).files
        let found = await failure { fromDisk ? try await files.upload("a", from: local, base: 1) : try await files.write("a", large, base: 1) }
        #expect(found?.status == refusal.0 && found?.code == refusal.1)
        #expect(server.requests.count == 1)
    }

    @Test(arguments: [true, false], [true, false]) func anEarlySuccessIsNone(_ fromDisk: Bool, _ closes: Bool) async throws {
        let done = Signal()
        defer { done.fire() }
        let server = try Listener(connection: { wire, listener in
            guard let request = wire.head() else { return }
            listener.note(request)
            wire.answer(200, written)
            done.block()
        })
        let folder = try Folder(), local = folder.file("large"), large = Data(count: 12_000_000), time = FakeTime()
        try large.write(to: local)
        let files = space(server, Users(), time).files
        let found = Task { await failure { fromDisk ? try await files.upload("a", from: local, base: 1) : try await files.write("a", large, base: 1) } }
        // The system has 5 seconds to say that the rest was sent, and the server may close before they are over.
        if closes {
            try await until { time.limits.contains(.seconds(5)) }
            done.fire()
        } else {
            try await time.reach(.seconds(5))
        }
        #expect(await found.value?.reason == .incomplete)
        #expect(server.requests.count == 1)
    }

    /// Without an answer nobody knows why. A small request has three more tries, a large one a single one.
    @Test func aLargeUploadThatBreaksIsSentOnceMore() async throws {
        let server = try Listener(connection: { wire, listener in
            guard let request = wire.head() else { return }
            listener.note(request)
        })
        #expect(await failure { try await space(server).files.write("a", Data(count: 5_000_000), base: 1) }?.status == 0)
        #expect(server.requests.count == 2)
        #expect(server.requests.allSatisfy { $0.headers["odin-base"] == "1" })
    }

    /// `limit` is the time of the call. HTML never shows that it is whole: what then counts is a wait of 5 seconds, or the
    /// end of the call when that is sooner.
    @Test(arguments: [("length", 4), ("chunks", 4), ("gzip", 4), ("html", 3), ("html", 20)])
    func anEarlyRefusalIsTheAnswerInEveryForm(_ form: String, _ limit: Int) async throws {
        let done = Signal()
        defer { done.fire() }
        let words = Data(error("version_conflict").utf8), packed = try gzip(words)
        let server = try Listener(connection: { wire, listener in
            guard let request = wire.head() else { return }
            listener.note(request)
            var rest = 4_000_000
            while rest > 0, let piece = wire.piece(rest) { rest -= piece.count }
            let head = "HTTP/1.1 409 X\r\nContent-Type: \(form == "html" ? "text/html" : "application/json")\r\n"
            switch form {
            case "length": wire.write(Data("\(head)Content-Length: \(words.count)\r\n\r\n".utf8) + words)
            case "gzip": wire.write(Data("\(head)Content-Encoding: gzip\r\nContent-Length: \(packed.count)\r\n\r\n".utf8) + packed)
            default:
                wire.write("\(head)Transfer-Encoding: chunked\r\n\r\n")
                wire.chunk(words)
                if form == "chunks" { wire.finish() }
            }
            done.block()
        })
        let folder = try Folder(), local = folder.file("large")
        try Data(count: 12_000_000).write(to: local)
        var sender = Sender(base: server.url.absoluteString, tokens: Users(), timing: SystemTiming())
        sender.timeout = .seconds(limit)
        let files = Space(sender, "me").files
        // The system shows the end of such an answer in some tries and not in others.
        let found = await withTaskGroup(of: OdinError?.self) { group in
            for _ in 0..<4 { group.addTask { await failure { try await files.upload("a", from: local, base: 1) } } }
            return await group.reduce(into: []) { $0.append($1) }
        }
        #expect(found.allSatisfy { $0?.status == 409 }, "\(found)")
        if form != "html" { #expect(found.allSatisfy { $0?.code == "version_conflict" }, "\(found)") }
        #expect(server.requests.count == 4)
    }

    // MARK: what a write must not do by itself

    /// The space keeps the type that the file has only when none is sent.
    @Test func aWriteWithoutATypeSendsNone() async throws {
        let folder = try Folder()
        let server = try Listener { request, wire, _ in request.method == "GET" ? wire.file("old") : wire.reply(200, written) }
        let files = space(server).files
        _ = try await files.update("a") { $0 + "x" }
        _ = try await files.write("a", "text", base: 1)
        _ = try await files.write("a", Data(), base: 1)
        // The system could guess a type by the end of the name.
        _ = try await files.upload("a", from: try folder.made("local.png", "text"), base: 1)
        let bare = server.requests.filter { $0.method == "PUT" }
        // Muninn takes an empty one for none.
        #expect(bare.count == 4 && bare.allSatisfy { ($0.headers["content-type"] ?? "").isEmpty }, "\(bare.map { $0.headers["content-type"] ?? "none" })")
        _ = try await files.write("a", "text", base: 1, mediaType: "application/octet-stream")
        #expect(server.requests.last?.headers["content-type"] == "application/octet-stream")
    }

    /// The system would send a file that is gone as an empty one, and the space would take it for the newest version.
    @Test func aFileThatGoesBeforeItIsSentSendsNothing() async throws {
        let folder = try Folder(), local = try folder.made("local", "text")
        let server = try Listener { _, wire, _ in wire.answer(401, error("invalid_token")) }
        func upload(_ first: (@Sendable () -> Void)?, _ again: (@Sendable () -> Void)? = nil) async throws {
            let users = Busy(first: first, again: again)
            _ = try await Space(Sender(base: server.url.absoluteString, tokens: users, timing: FakeTime()), "me").files.upload("a", from: local, base: 1)
        }
        await #expect(throws: POSIXError(.ENOENT)) { try await upload { try? FileManager.default.removeItem(at: local) } }
        #expect(server.requests.isEmpty)
        _ = try folder.made("local", "text")
        #expect(await failure { try await upload { _ = try? folder.made("local", "another text") } }?.reason == .invalidUse)
        #expect(server.requests.isEmpty)
        // After the renewal of the token too: the refusal is the answer then.
        #expect(await failure { try await upload(nil) { _ = try? folder.made("local", "the third") } }?.status == 401)
        #expect(server.requests.count == 1)
        #expect(await failure { try await upload(nil) { try? FileManager.default.removeItem(at: local) } }?.status == 401)
        #expect(server.requests.count == 2)
    }

    @Test func aFileThatCannotBeOpenedFailsAtOnce() async throws {
        let folder = try Folder(), local = try folder.made("local", "text")
        let server = try Listener { _, wire, _ in wire.answer(200, written) }
        #expect(chmod(local.path, 0) == 0)
        var sender = Sender(base: server.url.absoluteString, tokens: Users(), timing: SystemTiming())
        sender.timeout = .seconds(3)
        let files = Space(sender, "me").files
        await #expect(throws: POSIXError(.EACCES)) { try await files.upload("a", from: local, base: 1) }
        #expect(server.requests.isEmpty)
    }

    /// The file goes in the moment between the last look and the system's own.
    @Test func aGoodAnswerToLessThanTheFileIsNone() async throws {
        let folder = try Folder(), server = try Listener { _, wire, _ in wire.answer(200, written) }
        var file = try LocalFile(try folder.made("local", "text"))
        file.url = folder.file("gone")
        var sender = Sender(base: server.url.absoluteString, tokens: Users(), timing: FakeTime())
        sender.upload = file
        #expect(await failure { try await MuninnRaw.putSpaceFile(over: sender, space: "me", file: "path:a", odinBase: 1, body: Data()) }?.reason == .incomplete)
        #expect(server.requests.count == 1 && server.requests.first?.length == 0)
    }

    /// The bytes, and not what Swift takes for equal.
    @Test func aMarkAtTheBeginningStays() async throws {
        let marked = "\u{FEFF}text"
        let server = try Listener { request, wire, _ in request.method == "GET" ? wire.file(marked) : wire.reply(200, written) }
        _ = try await space(server).files.update("a") { $0 }
        #expect(server.requests.last?.body == Data(marked.utf8))
    }

    @Test func aListTellsPathsApartByTheirBytes() async throws {
        let pages = Box<Int>()
        let list = Paginated<Int> { _ in
            pages.add(1)
            return ([1], pages.values.count == 1 ? "caf\u{E9}" : pages.values.count == 2 ? "cafe\u{301}" : nil)
        }
        #expect(await failure { for try await _ in list {} } == nil)
        #expect(pages.values.count == 3)
    }

    // MARK: download

    @Test func aDownloadTakesItsPlaceWhenItIsWhole() async throws {
        let folder = try Folder(), place = try folder.made("a", "old")
        let server = try Listener { _, wire, _ in
            #expect(folder.text("a") == "old")
            wire.file("new", ["Content-Disposition": "attachment; filename=\"../../other\""])
        }
        let found = try await space(server).files.download("a", to: place, version: 3)
        #expect(found.number == 3 && found.sha256 == checksum(Data("new".utf8)))
        #expect(folder.names == ["a"] && folder.text("a") == "new")
        #expect(try FileManager.default.attributesOfItem(atPath: place.path)[.posixPermissions] as? Int == 0o600)
    }

    @Test func aDownloadThatBreaksChangesNothing() async throws {
        let folder = try Folder(), place = try folder.made("a", "old")
        let server = try Listener { _, wire, index in
            if index == 0 { return wire.file("new", of: "other") }
            wire.write("HTTP/1.1 200 X\r\nContent-Length: 9\r\nOdin-Version: 1\r\nETag: \"\(checksum(Data("123456789".utf8)))\"\r\n\r\n1234")
            wire.close()
        }
        for _ in 0..<2 {
            #expect(await failure { try await space(server).files.download("a", to: place) }?.reason == .incomplete)
            #expect(folder.names == ["a"] && folder.text("a") == "old")
        }
    }

    @Test func aCancelledDownloadLeavesNothing() async throws {
        let folder = try Folder(), ended = Box<Bool>(), done = Signal()
        defer { done.fire() }
        let server = try Listener { _, wire, _ in
            // With `text/plain` or no media type the system would wait for more bytes, to guess one.
            wire.write("HTTP/1.1 200 X\r\nContent-Type: text/markdown\r\nContent-Length: 9\r\nOdin-Version: 1\r\nETag: \"\(checksum(Data()))\"\r\n\r\n1234")
            done.block()
        }
        let space = space(server)
        let task = Task {
            defer { ended.add(true) }
            return try await space.files.download("a", to: folder.file("a"))
        }
        try await until { !folder.names.isEmpty || !ended.values.isEmpty }
        #expect(folder.names.first?.hasPrefix(".odin-") == true)
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(folder.names.isEmpty)
    }

    /// Nothing but a file is replaced, and nothing behind a link is written.
    @Test func onlyARegularFileIsReplaced() async throws {
        let folder = try Folder(), server = try Listener { _, wire, _ in wire.file("new") }
        let other = try folder.made("other", "kept")
        try FileManager.default.createSymbolicLink(at: folder.file("link"), withDestinationURL: other)
        #expect(mkfifo(folder.file("pipe").path, 0o600) == 0)
        try FileManager.default.createDirectory(at: folder.file("folder"), withIntermediateDirectories: false)
        let before = folder.names
        for place in [folder.file("link"), folder.file("pipe"), folder.file("folder"), folder.url, URL(string: folder.url.absoluteString + "/..")!,
                      URL(string: folder.url.absoluteString + "/a%00b")!, URL(string: "https://example.com/a")!, URL(string: "file://elsewhere/a")!] {
            #expect(await failure { try await space(server).files.download("a", to: place) }?.reason == .invalidUse, "\(place)")
            #expect(await failure { try await space(server).export(to: place) }?.reason == .invalidUse, "\(place)")
        }
        await #expect(throws: POSIXError(.ENOENT)) { try await space(server).files.download("a", to: folder.file("none/a")) }
        #expect(server.requests.isEmpty)
        #expect(folder.names == before && folder.text("other") == "kept")
    }

    @Test func aLinkThatComesDuringTheDownloadIsNotReplaced() async throws {
        let folder = try Folder(), other = try folder.made("other", "kept")
        let server = try Listener { _, wire, _ in
            try? FileManager.default.createSymbolicLink(at: folder.file("a"), withDestinationURL: other)
            wire.file("new")
        }
        #expect(await failure { try await space(server).files.download("a", to: folder.file("a")) }?.reason == .invalidUse)
        #expect(folder.names == ["a", "other"] && folder.text("other") == "kept")
    }

    /// 600 MB go up and down, and the process does not hold them. Other tests run beside it in the same process, and one of
    /// them holds 400 MB for a while. So one round of five has to stay below the bound: a file that is held is held in all.
    @Test func LargeFile_Streamed() async throws {
        let size = 600_000_000, piece = Data((0..<1_000_000).map { UInt8(truncatingIfNeeded: $0 &* 31 >> 3) })
        var hash = SHA256()
        for _ in 0..<(size / piece.count) { hash.update(data: piece) }
        let whole = hash.finalize().map { String(format: "%02x", $0) }.joined()
        let most = OSAllocatedUnfairLock(initialState: 0)
        @Sendable func look() { let now = footprint(); most.withLock { $0 = max($0, now) } }
        let server = try Listener(connection: { wire, listener in
            while let request = wire.head() {
                listener.note(request)
                if request.method == "GET" {
                    wire.write("HTTP/1.1 200 X\r\nContent-Length: \(size)\r\nOdin-Version: 1\r\nETag: \"\(whole)\"\r\n\r\n")
                    for _ in 0..<(size / piece.count) {
                        wire.write(piece)
                        look()
                    }
                } else {
                    var left = request.length, hash = SHA256(), count = 0
                    while left > 0, let part = wire.piece(left) {
                        hash.update(data: part)
                        left -= part.count
                        count += 1
                        if count % 50 == 0 { look() }
                    }
                    let same = hash.finalize().map { String(format: "%02x", $0) }.joined() == whole
                    wire.answer(same ? 200 : 400, same ? written : error("other_bytes"))
                }
            }
        })
        let folder = try Folder(), before = footprint(), files = space(server).files
        var grown: [Int] = []
        while grown.count < 5 && grown.allSatisfy({ $0 >= size / 2 }) {
            most.withLock { $0 = 0 }
            _ = try await files.download("a", to: folder.file("a"))
            #expect(try FileManager.default.attributesOfItem(atPath: folder.file("a").path)[.size] as? Int == size)
            _ = try await files.upload("a", from: folder.file("a"), base: 1)
            grown.append(most.withLock { $0 } - before)
        }
        #expect(grown.contains { $0 < size / 2 }, "\(grown)")
    }

    // MARK: export

    @Test func anExportIsWrittenWithItsNumber() async throws {
        let folder = try Folder(), archive = try gzip(Data("the archive".utf8))
        let server = try Listener { _, wire, index in
            wire.begin("application/gzip", "Odin-Head: 12\r\n")
            wire.chunk(index == 0 ? archive.prefix(9) : archive)
            if index > 0 { wire.finish() }
            wire.close()
        }
        #expect(await failure { try await space(server).export(to: folder.file("a.tar.gz")) }?.reason == .incomplete)
        #expect(folder.names.isEmpty)
        #expect(try await space(server).export(to: folder.file("a.tar.gz")) == 12)
        #expect(try Data(contentsOf: folder.file("a.tar.gz")) == archive)
        #expect(server.requests.last?.path == "/muninn/v1/spaces/me/export")
    }

    // MARK: changes

    private static func commits(_ numbers: Int...) -> String {
        #"{"head":9,"commits":[\#(numbers.map { #"{"number":\#($0),"at":"","author":"usr_1","changes":[]}"# }.joined(separator: ","))]}"#
    }

    @Test func Changes_ReconnectsAndContinues() async throws {
        let time = FakeTime()
        let server = try Listener { _, wire, index in
            switch index {
            case 0: wire.answer(200, Self.commits(5, 6))
            case 1: wire.answer(503)
            // Inside the answer: before its first byte the system would ask again by itself.
            case 2:
                wire.write("HTTP/1.1 200 X\r\nContent-Type: application/json\r\nContent-Length: 90\r\n\r\n{")
                wire.close()
            case 3: wire.answer(429, error("rate_limited"), ["Retry-After": "40"])
            case 4: wire.answer(200, Self.commits(7))
            case 5: wire.answer(200, Self.commits())
            case 6: wire.answer(503)
            default: wire.answer(410, error("changes_gone"))
            }
        }
        var seen: [Int] = []
        let found = await failure { for try await commit in space(server, Users(), time).changes(after: 4) { seen.append(commit.number) } }
        #expect(found?.code == "changes_gone")
        #expect(seen == [5, 6, 7])
        #expect(server.requests.map { $0.query.first { $0.name == "after" }?.value } == ["4", "6", "6", "6", "6", "7", "7", "7"])
        #expect(server.requests.allSatisfy { $0.query.contains(URLQueryItem(name: "wait", value: "30")) })
        // Doubled while it fails, the server's own time when it is longer, and from the beginning after an answer.
        #expect(time.pauses == [.seconds(1), .seconds(2), .seconds(40), .seconds(1), .seconds(1)])
    }

    @Test func changesThatDoNotGoForwardEnd() async throws {
        let server = try Listener { _, wire, index in
            if index < 5 { wire.answer(200, Self.commits(index == 0 ? 5 : 4)) } else { wire.answer(400) }
        }
        var seen: [Int] = []
        let found = await failure { for try await commit in space(server).changes(after: 4) { seen.append(commit.number) } }
        #expect(found?.reason == .repeatedCursor && seen == [5] && server.requests.count == 2)
    }

    @Test func aFirstQuestionThatFailsEnds() async throws {
        let server = try Listener { _, wire, _ in wire.answer(503) }
        var changes = space(server).changes(after: 0).makeAsyncIterator()
        #expect(await failure { try await changes.next() }?.status == 503)
        #expect(server.requests.count == 4)
        // A failure is the end.
        #expect(try await changes.next() == nil)
        #expect(server.requests.count == 4)
    }
}

/// The memory that the system counts for this process.
private func footprint() -> Int {
    var info = task_vm_info_data_t()
    var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
    let result = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count) }
    }
    return result == KERN_SUCCESS ? Int(info.phys_footprint) : 0
}
