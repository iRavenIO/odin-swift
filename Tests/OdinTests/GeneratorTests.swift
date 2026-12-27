import Foundation
import Testing
@testable import Odin

private let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
private let fixtures = root.appendingPathComponent("Tests/OdinTests/Fixtures")

/// Runs a program in the repository's folder and returns its status and all it wrote.
func run(_ arguments: [String], in folder: URL) throws -> (status: Int32, output: String) {
    let log = folder.appendingPathComponent("output-\(UUID().uuidString)")
    _ = FileManager.default.createFile(atPath: log.path, contents: nil)
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = arguments
    process.currentDirectoryURL = root
    let handle = try FileHandle(forWritingTo: log)
    process.standardOutput = handle
    process.standardError = handle
    try process.run()
    process.waitUntilExit()
    try handle.close()
    return (process.terminationStatus, try String(contentsOf: log, encoding: .utf8))
}

private func generate(_ api: URL, into folder: URL, check: Bool = false) throws -> (status: Int32, output: String) {
    try run(["swift", "Scripts/gen.swift", "--api", api.path, "--out", folder.appendingPathComponent("out").path]
        + (check ? ["--check"] : []), in: folder)
}

private func temporary() throws -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("odin-test-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

/// Writes one description holding `paths` and `schemas`, and returns its folder.
private func description(_ folder: URL, paths: String, schemas: String = "{}") throws -> URL {
    let api = folder.appendingPathComponent("api")
    try FileManager.default.createDirectory(at: api, withIntermediateDirectories: true)
    let text = #"{"openapi":"3.1.0","info":{"title":"t","version":"0.0.0"},"components":{"schemas":\#(schemas)},"paths":\#(paths)}"#
    try Data(text.utf8).write(to: api.appendingPathComponent("toy.yaml"))
    return api
}

private let ok = #""responses":{"204":{"description":"done"}}"#

/// The operations of a description, and whether each answers with something else than a redirect.
private func operationIds(_ url: URL) throws -> [(id: String, made: Bool)] {
    let document = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
    return (document["paths"] as! [String: [String: Any]]).values.flatMap { item in
        item.values.compactMap { value in
            guard let operation = value as? [String: Any], let id = operation["operationId"] as? String else { return nil }
            return (id, (operation["responses"] as? [String: Any] ?? [:]).keys.contains { $0.hasPrefix("2") })
        }
    }
}

@Test func everyOperationHasAFunction() throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let rich = fixtures.appendingPathComponent("rich")
    #expect(try generate(rich, into: folder).status == 0)
    var count = 0
    for (api, raw) in [(root.appendingPathComponent("api"), root.appendingPathComponent("Sources/Odin/Raw")),
                       (rich, folder.appendingPathComponent("out"))] {
        for file in try FileManager.default.contentsOfDirectory(atPath: api.path) where file.hasSuffix(".yaml") {
            let name = file.dropLast(5).prefix(1).uppercased() + file.dropLast(5).dropFirst()
            let code = try String(contentsOf: raw.appendingPathComponent(name + ".swift"), encoding: .utf8)
            for (id, made) in try operationIds(api.appendingPathComponent(file)) {
                count += 1
                #expect((code.contains("static func \(id)(") || code.contains("static func `\(id)`(")) == made, "\(file): \(id)")
            }
        }
    }
    #expect(count >= 5)
}

@Test func checkPassesForTheRepository() throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let result = try run(["swift", "Scripts/gen.swift", "--check"], in: folder)
    #expect(result.status == 0, "\(result.output)")
}

@Test func checkFailsAfterAChange() throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let api = try description(folder, paths: #"{"/a":{"get":{"operationId":"one",\#(ok)}}}"#)
    let out = folder.appendingPathComponent("out")
    #expect(try generate(api, into: folder).status == 0)
    #expect(try generate(api, into: folder, check: true).status == 0)

    _ = try description(folder, paths: #"{"/a":{"get":{"operationId":"two",\#(ok)}}}"#)
    var result = try generate(api, into: folder, check: true)
    #expect(result.status != 0)
    #expect(result.output.contains("differs: Toy.swift"))

    try FileManager.default.moveItem(at: out.appendingPathComponent("Toy.swift"), to: out.appendingPathComponent("Old.swift"))
    result = try generate(api, into: folder, check: true)
    #expect(result.status != 0)
    #expect(result.output.contains("missing: Toy.swift"))
    #expect(result.output.contains("extra: Old.swift"))
}

/// A field may take several types. A list beside a text is an alternative, and with an object among them it is any JSON.
@Test func aFieldOfSeveralTypesIsRead() throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let api = try description(folder, paths: #"{"/a":{"get":{"operationId":"one",\#(ok)}}}"#, schemas: #"""
        {"Item":{"type":"object","properties":{"body":{"type":["string","array"],"items":{"type":"integer"}},"input":{"type":["object","array","string"]}}}}
        """#)
    let result = try generate(api, into: folder)
    #expect(result.status == 0, "\(result.output)")
    let code = try String(contentsOf: folder.appendingPathComponent("out/Toy.swift"), encoding: .utf8)
    #expect(code.contains("case string(Swift.String)") && code.contains("case option2([Swift.Int])"), "\(code)")
    #expect(code.contains("var input: Odin.JSONValue?"), "\(code)")
}

struct Refusal: Sendable, CustomTestStringConvertible {
    let testDescription: String
    let paths: String
    var schemas = "{}"
    var names: String?
    let place: String
}

private let refusals = [
    Refusal(testDescription: "no operationId", paths: #"{"/a":{"get":{\#(ok)}}}"#,
            place: "$.paths['/a'].get: no operationId"),
    Refusal(testDescription: "used twice", paths: #"{"/a":{"get":{"operationId":"x",\#(ok)},"put":{"operationId":"x",\#(ok)}}}"#,
            place: "$.paths['/a'].put.operationId"),
    Refusal(testDescription: "not an identifier", paths: #"{"/a":{"get":{"operationId":"a-b",\#(ok)}}}"#,
            place: "$.paths['/a'].get.operationId"),
    Refusal(testDescription: "no operationId in names.json", paths: #"{"/a":{"get":{\#(ok)}}}"#, names: #"{"toy":{}}"#,
            place: "$.paths['/a'].get: no operationId, and no line in names.json"),
    Refusal(testDescription: "a name with an operationId of its own", paths: #"{"/a":{"get":{"operationId":"x",\#(ok)}}}"#,
            names: #"{"toy":{"GET /a":"y"}}"#, place: "\"GET /a\""),
    Refusal(testDescription: "a name of an operation that is gone", paths: "{}", names: #"{"toy":{"GET /gone":"y"}}"#, place: "GET /gone"),
    Refusal(testDescription: "a name of an unknown product", paths: "{}", names: #"{"toys":{"GET /a":"y"}}"#, place: "toys"),
    Refusal(testDescription: "allOf", paths: "{}", schemas: #"{"A":{"allOf":[{"type":"string"}]}}"#,
            place: "$.components.schemas.A.allOf"),
    Refusal(testDescription: "oneOf without alternatives", paths: "{}", schemas: #"{"A":{"oneOf":[]}}"#,
            place: "$.components.schemas.A.oneOf"),
    Refusal(testDescription: "a wrong word for required", paths: "{}",
            schemas: #"{"A":{"type":"object","properties":{"a":{"type":"string"}},"required":"a"}}"#, place: "$.components.schemas.A.required"),
    Refusal(testDescription: "two media types of a body", paths: #"{"/a":{"put":{"operationId":"x","requestBody":{"required":true,"content":{"application/json":{"schema":{}},"text/plain":{"schema":{}}}},\#(ok)}}}"#,
            place: "$.paths['/a'].put.requestBody.content"),
    Refusal(testDescription: "a boolean enum of a text", paths: "{}", schemas: #"{"A":{"type":"boolean","enum":["true"]}}"#,
            place: "$.components.schemas.A.enum"),
    Refusal(testDescription: "a boolean enum of a number", paths: "{}", schemas: #"{"A":{"type":"boolean","enum":[1]}}"#,
            place: "$.components.schemas.A.enum: an enum"),
    Refusal(testDescription: "no answer of success", paths: #"{"/a":{"get":{"operationId":"x","responses":{"404":{"description":"none"}}}}}"#,
            place: "$.paths['/a'].get.responses: no answer of success"),
    Refusal(testDescription: "a schema that holds itself", paths: "{}",
            schemas: ##"{"A":{"type":"object","properties":{"a":{"$ref":"#/components/schemas/A"}}}}"##,
            place: "$.components.schemas.A"),
    Refusal(testDescription: "undeclared path parameter", paths: #"{"/a/{id}":{"get":{"operationId":"x",\#(ok)}}}"#,
            place: "undeclared path parameter \"id\""),
    Refusal(testDescription: "cookie", paths: #"{"/a":{"get":{"operationId":"x","parameters":[{"name":"c","in":"cookie","schema":{}}],\#(ok)}}}"#,
            place: "$.paths['/a'].get.parameters[0].in"),
]

@Test(arguments: refusals) func refuses(_ refusal: Refusal) throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let api = try description(folder, paths: refusal.paths, schemas: refusal.schemas)
    if let names = refusal.names { try Data(names.utf8).write(to: api.appendingPathComponent("names.json")) }
    let result = try generate(api, into: folder)
    #expect(result.status != 0)
    #expect(result.output.contains("toy.yaml: ") || result.output.contains("names.json: "), "\(result.output)")
    #expect(result.output.contains(refusal.place), "\(result.output)")
}

@Test func richCodeCompilesAndRuns() throws {
    let folder = try temporary()
    defer { try? FileManager.default.removeItem(at: folder) }
    let made = try generate(fixtures.appendingPathComponent("rich"), into: folder)
    try #require(made.status == 0, "\(made.output)")
    let own = try #require(FileManager.default.enumerator(at: root.appendingPathComponent("Sources/Odin"), includingPropertiesForKeys: nil))
        .compactMap { ($0 as? URL)?.path }.filter { $0.hasSuffix(".swift") }
    let sources = own + [folder.appendingPathComponent("out/Drive.swift").path]
    let flags = ["swiftc", "-swift-version", "6", "-module-name", "Odin"]

    let typecheck = try run(flags + ["-typecheck"] + sources, in: folder)
    try #require(typecheck.status == 0, "\(typecheck.output)")

    // Text of a description stays inside comments and literals.
    let code = try String(contentsOf: folder.appendingPathComponent("out/Drive.swift"), encoding: .utf8)
    for line in code.split(whereSeparator: \.isNewline) where line.contains("injected") || line.contains("let x = 1") {
        #expect(line.trimmingCharacters(in: .whitespaces).hasPrefix("///"))
    }

    let program = folder.appendingPathComponent("use").path
    let build = try run(flags + ["-parse-as-library", "-o", program, fixtures.appendingPathComponent("use.swift").path] + sources, in: folder)
    try #require(build.status == 0, "\(build.output)")
    let used = try run([program], in: folder)
    #expect(used.status == 0, "\(used.output)")
    for expected in ["GET /drive/v1/items/a%2F..%2Fb%3F%23%25 kinds=file&kinds=default k1 - true", "from-a-later-server nil true",
                     #""parent_id":null"#, "PUT /drive/v1/items/a", "refused", "POST /drive/v1/ask  - blue false",
                     #""who":["a","b"]"#, #""from":3"#, #""later":true"#, "asked yes", "events /drive/v1/ask",
                     "application/x-www-form-urlencoded a=x%26y%3Dz%20%2B", "multipart/form-data; boundary=", #"name="info""#, #"name="one""#,
                     #"{"only":true}"#, "traces yes"] {
        #expect(used.output.contains(expected), "\(used.output)")
    }
}

@Test func pathValuesAreEncoded() throws {
    #expect(try PathValue.encode("abc-1._~") == "abc-1._~")
    #expect(try PathValue.encode("a/b?c#d%e f") == "a%2Fb%3Fc%23d%25e%20f")
    #expect(try PathValue.encode("../x") == "..%2Fx")
    #expect(try PathValue.encode("%2e%2e") == "%252e%252e")
    #expect(try PathValue.encode("é\n") == "%C3%A9%0A")
    for value in ["", ".", ".."] {
        #expect(throws: PathValueError(value: value)) { try PathValue.encode(value) }
    }
}
