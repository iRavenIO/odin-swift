import Foundation
import Testing
@testable import Odin

/// One call of a generated function. `RawCalls.swift` holds one for every function.
struct RawCall: Sendable, CustomTestStringConvertible {
    let product: String, id: String, ending: String
    let run: @Sendable (any RawHTTP, Samples) async throws -> Void

    init(_ product: String, _ id: String, _ ending: String, _ run: @escaping @Sendable (any RawHTTP, Samples) async throws -> Void) {
        (self.product, self.id, self.ending, self.run) = (product, id, ending, run)
    }

    var testDescription: String { "\(product).\(id)\(ending)" }
}

/// An operation as its description has it, read here a second time, without the generator.
struct Operation: @unchecked Sendable {
    let method: String, path: String
    let parameters: [[String: Any]]
    let body: (type: String, schema: [String: Any])?
    let answers: [(status: Int, type: String?, schema: [String: Any])]
    let document: [String: Any]

    func resolve(_ schema: Any?) -> [String: Any] {
        let schema = schema as? [String: Any] ?? [:]
        guard let ref = schema["$ref"] as? String else { return schema }
        var found: Any? = document
        for step in ref.split(separator: "/").dropFirst() { found = (found as? [String: Any])?[String(step)] }
        return resolve(found)
    }

    /// A value of a schema, with every property.
    func sample(_ schema: Any?, _ depth: Int = 0) -> Any {
        let s = resolve(schema)
        if let value = s["const"] { return value }
        if let list = s["oneOf"] as? [Any] { return sample(list.first, depth) }
        if let list = s["enum"] as? [Any] { return list.first ?? NSNull() }
        let types = (s["type"] as? [String]) ?? (s["type"] as? String).map { [$0] } ?? []
        switch types.first {
        case "string": return "a/b ü"
        case "integer": return 7
        case "number": return 1.5
        case "boolean": return true
        case "null": return NSNull()
        case "array": return depth > 6 ? [] : [sample(s["items"], depth + 1)]
        case "object":
            var result: [String: Any] = [:]
            for (name, value) in s["properties"] as? [String: Any] ?? [:] { result[name] = sample(value, depth + 1) }
            if let extra = s["additionalProperties"] as? [String: Any], extra["format"] as? String != "binary" { result["further"] = sample(extra, depth + 1) }
            if (s["additionalProperties"] as? Bool) == true { result["further"] = ["a": 1] }
            return result
        default: return ["any": [1, "b"]]
        }
    }
}

private let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

private func read(_ name: String) -> [String: Any] {
    let data = (try? Data(contentsOf: root.appendingPathComponent("api/" + name))) ?? Data()
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
}

private let products = ["heimdall", "huginn", "muninn", "odin", "saga"]

/// "product.name" to the operation, for every one that does not answer with a redirect only.
private let operations: [String: Operation] = {
    let names = read("names.json")
    var result: [String: Operation] = [:]
    for product in products {
        let document = read(product + ".yaml")
        for (path, item) in document["paths"] as? [String: [String: Any]] ?? [:] {
            for (method, value) in item {
                guard let value = value as? [String: Any], let responses = value["responses"] as? [String: Any] else { continue }
                let line = "\(method.uppercased()) \(path)"
                let name = value["operationId"] as? String ?? (names[product] as? [String: String])?[line] ?? "nameless \(line)"
                func resolve(_ v: Any?) -> [String: Any] {
                    Operation(method: "", path: "", parameters: [], body: nil, answers: [], document: document).resolve(v)
                }
                var answers: [(Int, String?, [String: Any])] = []
                // In order: that of a dictionary changes from start to start.
                for (status, answer) in responses.sorted(by: { $0.key < $1.key }) where status.hasPrefix("2") {
                    let content = resolve(answer)["content"] as? [String: [String: Any]] ?? [:]
                    if content.isEmpty { answers.append((Int(status) ?? 0, nil, [:])) }
                    // Beside JSON, protobuf is a second form of the same message, which this library does not write.
                    for (type, entry) in content.sorted(by: { $0.key < $1.key }) where type != "application/x-protobuf" { answers.append((Int(status) ?? 0, type, entry["schema"] as? [String: Any] ?? [:])) }
                }
                if answers.isEmpty { continue }
                let content = (value["requestBody"] as? [String: Any])?["content"] as? [String: [String: Any]]
                result["\(product).\(name)"] = Operation(
                    method: method.uppercased(), path: path,
                    parameters: (item["parameters"] as? [[String: Any]] ?? []) + (value["parameters"] as? [[String: Any]] ?? []),
                    body: content?.sorted { $0.key < $1.key }.first { $0.key != "application/x-protobuf" }.map { ($0.key, $0.value["schema"] as? [String: Any] ?? [:]) }, answers: answers, document: document)
            }
        }
    }
    return result
}()

/// Gives a call its arguments and takes its result.
struct Samples: Sendable {
    let operation: Operation
    let result = Box<Data>()
    var files: [RawPart] { (try? [RawPart(name: "file one", data: Data([0, 1, 13, 10]))]) ?? [] }

    func value<T: Decodable>(_ name: String) throws -> T {
        var sample: Any = "bytes"
        if name == "body", let body = operation.body {
            if T.self == Data.self { return Data("the bytes".utf8) as! T }
            sample = operation.sample(body.schema)
        } else if let parameter = operation.parameters.first(where: { $0["name"] as? String == name }) {
            sample = name.contains("{") ? ["x": "y"] : operation.sample(parameter["schema"])
            if parameter["in"] as? String == "header" && sample is String { sample = "plain" }
        }
        return try JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: sample, options: .fragmentsAllowed))
    }

    func see(_ value: some Encodable) async throws { result.add(try JSONEncoder().encode(value)) }
    func see(_ value: Data) async throws { result.add(value) }
    func see(_ value: ByteStream) async throws {
        var all = Data()
        for try await piece in value { all += piece }
        result.add(all)
    }
    func see(_ value: EventStream) async throws {
        for try await event in value { result.add(Data(event.data.utf8)) }
    }
}

private func json(_ value: Any) -> NSObject? {
    guard let data = try? JSONSerialization.data(withJSONObject: value, options: .fragmentsAllowed) else { return nil }
    return try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? NSObject
}

@Suite(.timeLimit(.minutes(5))) struct RawTests {
    @Test func everyOperationHasOneFunctionAndEveryFunctionAnOperation() {
        let made = Set(rawCalls.map { "\($0.product).\($0.id)" })
        #expect(made == Set(operations.keys))
        #expect(made.count == 87 - 5 + 77 + 68 + 30 + 82)
        for (name, operation) in operations {
            let types = operation.answers.compactMap(\.type)
            let stream = types.contains { $0 != "application/json" && $0 != "text/event-stream" } || (types.contains("text/event-stream") && types.contains("application/json"))
            #expect(rawCalls.contains { "\($0.product).\($0.id)" == name && $0.ending == "_stream" } == stream, "\(name)")
        }
    }

    @Test(arguments: rawCalls) func aFunctionSendsWhatItsDescriptionSays(_ call: RawCall) async throws {
        let operation = try #require(operations["\(call.product).\(call.id)"])
        let types = operation.answers.compactMap(\.type)
        let events = types.contains("text/event-stream") && (call.ending == "_stream" || !types.contains("application/json"))
        let answer = operation.answers.first { events ? $0.type == "text/event-stream" : $0.type != "text/event-stream" }
        let chosen = try #require(answer)
        let bytes = !events && chosen.type != nil && chosen.type != "application/json"
        let sample = operation.sample(chosen.schema)
        let text = events ? "data: [DONE]\n\n" : bytes ? "the answer" : chosen.type == nil ? "" : String(
            decoding: try JSONSerialization.data(withJSONObject: sample, options: .fragmentsAllowed), as: UTF8.self)
        let (status, type) = (chosen.status, chosen.type ?? "x/y")
        let server = try Listener { _, wire, index in
            if index == 0 { wire.answer(503) } else { wire.answer(status, text, ["Content-Type": type]) }
        }
        let odin = try client(server.url)
        let samples = Samples(operation: operation)

        // The first answer is a 503: the call comes again when the method or the declared header allows it, and not else.
        let declared = operation.parameters.contains { ($0["name"] as? String)?.lowercased() == "idempotency-key" }
        let again = declared || ["GET", "HEAD", "PUT", "DELETE"].contains(operation.method)
        if !again {
            #expect(await failure { try await call.run(odin.http, samples) }?.status == 503)
            #expect(server.requests.count == 1)
        }
        try await call.run(odin.http, samples)
        #expect(server.requests.count == 2)

        let request = try #require(server.requests.last)
        #expect(request.method == operation.method)
        var path = operation.path
        for parameter in operation.parameters where parameter["in"] as? String == "path" {
            let name = parameter["name"] as? String ?? ""
            let value = operation.sample(parameter["schema"])
            path = path.replacingOccurrences(of: "{\(name)}", with: value as? String == "a/b ü" ? "a%2Fb%20%C3%BC" : "\(value)")
        }
        #expect(request.path == path)
        #expect(!path.contains("{"))
        for parameter in operation.parameters {
            let name = (parameter["name"] as? String ?? "").replacingOccurrences(of: "\\{[a-z]+\\}", with: "x", options: .regularExpression)
            switch parameter["in"] as? String {
            case "query":
                var value = name.hasSuffix(".x") ? "y" : operation.sample(parameter["schema"])
                if let list = value as? [Any] { value = list.first ?? "" }
                #expect(request.query.first { $0.name == name }?.value == "\(value)", "\(name)")
            case "header":
                // These two go only with a server's key, which this library does not take.
                let ofAKey = ["x-api-key", "odin-user"].contains(name.lowercased())
                #expect((request.headers[name.lowercased()] == nil) == ofAKey, "\(name)")
            default: break
            }
        }
        if let body = operation.body {
            switch body.type {
            case "application/json":
                #expect(request.json == json(operation.sample(body.schema)))
                #expect(request.headers["content-type"] == "application/json")
            case "application/x-www-form-urlencoded":
                let fields = operation.sample(body.schema) as? [String: Any] ?? [:]
                #expect(request.form == fields.mapValues { "\($0)" })
                #expect(request.headers["content-type"] == "application/x-www-form-urlencoded")
            case "multipart/form-data":
                let edge = try #require(request.headers["content-type"]?.components(separatedBy: "boundary=").last)
                let parts = request.text.components(separatedBy: "--\(edge)")
                let fields = operation.sample(body.schema) as? [String: Any] ?? [:]
                #expect(parts.count == fields.count + 3 && parts.last == "--\r\n")
                #expect(parts[1].contains("name=\"changes\"\r\nContent-Type: application/json\r\n\r\n["))
                #expect(parts[fields.count + 1].hasSuffix("name=\"file one\"\r\nContent-Type: application/octet-stream\r\n\r\n\0\u{1}\r\n\r\n"))
            default: #expect(request.text == "the bytes")
            }
        } else {
            #expect(request.body.isEmpty)
        }

        let result = samples.result.values.last
        if events { #expect(result == Data("[DONE]".utf8)) } else if bytes { #expect(result == Data("the answer".utf8)) } else if chosen.type == nil {
            #expect(result == nil || result == Data("null".utf8))
        } else {
            let got = result.flatMap { try? JSONSerialization.jsonObject(with: $0, options: .fragmentsAllowed) } as? NSObject
            #expect(got == withoutNull(json(sample)) || got == json(sample), "\(text)")
        }
    }

    /// An optional field that came as null is left out when it is written again.
    private func withoutNull(_ value: Any?) -> NSObject? {
        switch value {
        case let value as [String: Any]: value.filter { !($0.value is NSNull) }.mapValues { withoutNull($0) ?? NSNull() } as NSDictionary
        case let value as [Any]: value.map { withoutNull($0) ?? NSNull() } as NSArray
        default: value as? NSObject
        }
    }

    @Test func furtherFieldsAreSentAndKept() throws {
        var body = HuginnRaw.CreateChatCompletionBody(model: "chat", additional: ["temperature": .number(0.5), "model": .string("other")])
        body.messages = .array([])
        let sent = try RawBody.json(body)
        #expect(try JSONDecoder().decode(JSONValue.self, from: sent.data) == .object(["model": .string("chat"), "temperature": .number(0.5), "messages": .array([])]))
        let back = try JSONDecoder().decode(HuginnRaw.CreateChatCompletionBody.self, from: sent.data)
        #expect(back.additional == ["temperature": .number(0.5)] && back.model == "chat")
    }

    @Test func alternativesAndLaterValuesAreRead() throws {
        func read(_ text: String) throws -> MuninnRaw.SharedSpace.Read { try JSONDecoder().decode(MuninnRaw.SharedSpace.Read.self, from: Data(text.utf8)) }
        guard case .option1(let who) = try read(#""all_users""#) else { return #expect(Bool(false)) }
        #expect(who.rawValue == "all_users")
        guard case .option2(let groups) = try read(#"["grp_1"]"#) else { return #expect(Bool(false)) }
        #expect(groups == ["grp_1"])
        guard case .other(let later) = try read(#"{"a":1}"#) else { return #expect(Bool(false)) }
        #expect(later == .object(["a": .integer(1)]))
    }

    @Test func aValueThatJSONDoesNotHaveIsRefusedWithoutBeingQuoted() {
        #expect(throws: OdinError.self) { try RawBody.json(["a": Double.infinity]) }
        #expect(throws: OdinError.self) { try RawPart(name: "a\"b", data: Data()) }
        #expect(throws: OdinError.self) { try RawPart(name: "a\r\nb", data: Data()) }
    }
}
