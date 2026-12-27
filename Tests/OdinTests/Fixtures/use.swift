import Foundation

struct Fake: RawHTTP {
    func send(_ request: RawRequest) async throws -> RawAnswer {
        let query = request.query.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&")
        print(request.method, request.path, query, request.headers["Idempotency-Key"] ?? "-", request.headers["Odin-Tag-team"] ?? "-", request.idempotent)
        if let body = request.body { print(body.type, String(decoding: body.data, as: UTF8.self)) }
        return RawAnswer(status: 200, body: Data(#"{"id":"a","kind":"from-a-later-server","parent_id":null,"default":true,"words":"yes"}"#.utf8))
    }

    func stream(_ request: RawRequest) async throws -> ByteStream { throw CancellationError() }

    func events(_ request: RawRequest) async throws -> EventStream {
        print("events", request.path)
        throw CancellationError()
    }
}

@main struct Use {
    static func main() async throws {
        let item = try await DriveRaw.getItem(over: Fake(), itemId: "a/../b?#%", idempotencyKey: "k1", kinds: [.file, .`default`])
        print(item.kind.rawValue, item.parentId ?? "nil", item.`default` ?? false)
        try await DriveRaw.putItem(over: Fake(), itemId: "a", body: DriveRaw.Item(id: "a", kind: .folder, parentId: nil))
        do { _ = try await DriveRaw.getContent(over: Fake(), itemId: "..") } catch is PathValueError { print("refused") }

        let body = DriveRaw.AskBody(from: .integer(3), who: .option2(["a", "b"]), additional: ["later": .bool(true)])
        let asked = try await DriveRaw.ask(over: Fake(), odinTag: ["team": "blue"], body: body)
        print("asked", asked.words)
        do { _ = try await DriveRaw.ask_stream(over: Fake(), body: body) } catch is CancellationError {}
        try await DriveRaw.sendForm(over: Fake(), body: DriveRaw.SendFormBody(a: "x&y=z +"))
        try await DriveRaw.sendParts(over: Fake(), body: DriveRaw.SendPartsBody(info: .init(a: "b")), parts: [RawPart(name: "one", data: Data("1".utf8))])
        print("traces", try await DriveRaw.sendTraces(over: Fake(), body: DriveRaw.SendTracesBody(only: true)).words)
    }
}
