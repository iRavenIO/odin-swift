// Writes Sources/Odin/Raw/<Product>.swift from the descriptions in api/, and with --calls a file for the tests
// that calls every function once.
//
//   swift Scripts/gen.swift [--check] [--api <folder>] [--out <folder>] [--calls <file>]
//
// The descriptions are in the JSON form of YAML. Only the constructs that the products use are
// supported; anything else stops the script with its place named. api/names.json names the operations whose
// description has no operationId yet.
import Foundation

typealias Object = [String: Any]

struct Failure: Error { let message: String }

/// A place in a description, for error messages.
struct Place {
    let file: String
    var path = "$"
    subscript(_ key: String) -> Place {
        let plain = key.range(of: "^[A-Za-z_$][A-Za-z0-9_$-]*$", options: .regularExpression) != nil
        return Place(file: file, path: path + (plain ? ".\(key)" : "['\(key)']"))
    }
    subscript(_ index: Int) -> Place { Place(file: file, path: path + "[\(index)]") }
    func fail(_ reason: String) -> Failure { Failure(message: "\(file): \(path): \(reason)") }
}

// Keys that document a value or limit it, and do not change its type or its form on the wire.
let notes: Set = ["description", "title", "summary", "deprecated", "example", "examples", "externalDocs"]
let limits: Set = ["default", "format", "pattern", "minimum", "maximum", "exclusiveMinimum", "exclusiveMaximum",
                   "multipleOf", "minLength", "maxLength", "minItems", "maxItems", "uniqueItems",
                   "minProperties", "maxProperties", "readOnly", "writeOnly"]
// Header parameters that mean something only beside a server's key. This library has no key.
let ofAKey: Set = ["x-api-key", "odin-user"]

/// JSON's true or false. Foundation also gives the numbers 0 and 1 as a Bool.
func boolean(_ value: Any?) -> Bool? {
    guard let number = value as? NSNumber, CFGetTypeID(number) == CFBooleanGetTypeID() else { return nil }
    return number.boolValue
}

/// What a common field must be when it is not, so that a slip such as "true" for true is seen.
func wrong(_ key: String, _ value: Any) -> String? {
    switch key {
    case "description", "title", "summary", "format", "pattern", "name", "in": return value is String ? nil : "text"
    case "deprecated", "readOnly", "writeOnly", "uniqueItems": return boolean(value) != nil ? nil : "true or false"
    case "tags": return value is [Any] ? nil : "a list"
    case "additionalProperties": return boolean(value) != nil || value is Object ? nil : "true, false or a schema"
    default:
        guard key.range(of: "^(min|max|exclusive|multiple)", options: .regularExpression) != nil else { return nil }
        return value is NSNumber && boolean(value) == nil ? nil : "a number"
    }
}

func object(_ value: Any?, _ place: Place, _ allowed: Set<String>? = nil) throws -> Object {
    guard let result = value as? Object else { throw place.fail("expected an object") }
    if let allowed {
        for key in result.keys.sorted() where !key.hasPrefix("x-") {
            if !allowed.contains(key) && !notes.contains(key) { throw place[key].fail("unsupported construct \"\(key)\"") }
            if let words = wrong(key, result[key]!) { throw place[key].fail("expected \(words)") }
        }
    }
    return result
}

/// Whether a parameter or a body is required.
func flag(_ owner: Object, _ place: Place) throws -> Bool {
    guard let value = owner["required"] else { return false }
    guard let result = boolean(value) else { throw place["required"].fail("expected true or false") }
    return result
}

// MARK: names and text

let keywords: Set = ["associatedtype", "class", "deinit", "enum", "extension", "fileprivate", "func", "import", "init",
    "inout", "internal", "let", "open", "operator", "private", "precedencegroup", "protocol", "public", "rethrows",
    "static", "struct", "subscript", "typealias", "var", "break", "case", "catch", "continue", "default", "defer",
    "do", "else", "fallthrough", "for", "guard", "if", "in", "repeat", "return", "throw", "switch", "where", "while",
    "Any", "as", "await", "false", "is", "nil", "self", "Self", "super", "throws", "true", "try", "Type", "Protocol"]
// Names that backticks do not make safe, or that would hide what the generated code refers to.
let reserved: Set = ["_", "self", "Self", "Type", "Protocol", "Any", "Swift", "Foundation", "Odin", "CodingKeys"]

func isIdentifier(_ s: String) -> Bool { s.range(of: "^[A-Za-z_][A-Za-z0-9_]*\\z", options: .regularExpression) != nil }
func quoted(_ name: String) -> String { keywords.contains(name) ? "`\(name)`" : name }
func capitalised(_ s: String) -> String { s.prefix(1).uppercased() + s.dropFirst() }

func camel(_ wire: String) -> String {
    let parts = wire.split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }.map(String.init)
    guard let first = parts.first else { return "" }
    let head = first == first.uppercased() ? first.lowercased() : first.prefix(1).lowercased() + first.dropFirst()
    return head + parts.dropFirst().map(capitalised).joined()
}

func checked(_ name: String, _ place: Place) throws -> String {
    if !isIdentifier(name) || reserved.contains(name) { throw place.fail("\"\(name)\" cannot be used as a Swift name") }
    return name
}

/// A Swift string literal that holds exactly `s`.
func literal(_ s: String) -> String {
    var result = "\""
    for c in s.unicodeScalars {
        if c == "\\" || c == "\"" { result += "\\\(Character(c))" }
        else if c.value >= 32 && c.value < 127 { result.unicodeScalars.append(c) }
        else { result += "\\u{\(String(c.value, radix: 16))}" }
    }
    return result + "\""
}

/// A description as documentation comments. Every kind of line end starts a new comment line.
func comment(_ text: Any?) -> [String] {
    guard let text = text as? String, !text.isEmpty else { return [] }
    let ends: Set<UInt32> = [10, 11, 12, 13, 0x85, 0x2028, 0x2029]
    return text.unicodeScalars.split(omittingEmptySubsequences: false) { ends.contains($0.value) }.map { line in
        let clean = String(String.UnicodeScalarView(line.filter { $0.value >= 32 || $0 == "\t" }))
        return "/// " + clean
    }
}

func indented(_ lines: [String]) -> [String] { lines.map { $0.isEmpty ? "" : "    " + $0 } }

// MARK: schemas

indirect enum Kind {
    case any, string, integer, number, boolean
    case array(Schema)
    case map(Schema)
    case ref(String)
    case choice([String])
    case union([Schema])
    /// `extra` is the type of the fields that the description lets come beside the named ones.
    case record([Property], extra: Schema?)
}
struct Schema { let kind: Kind; var nullable = false; var note: Any? }
struct Property { let wire: String; let schema: Schema; let required: Bool; let place: Place }

func parse(_ value: Any?, _ place: Place) throws -> Schema {
    let shapes: Set = ["type", "properties", "required", "additionalProperties", "items", "enum", "$ref", "const", "oneOf", "nullable"]
    let raw = try object(value, place, limits.union(shapes))
    let shape = shapes.intersection(raw.keys).subtracting(["nullable"])
    func only(_ allowed: Set<String>) throws {
        for key in shape.subtracting(allowed).sorted() { throw place[key].fail("unsupported construct \"\(key)\" here") }
    }
    if let value = raw["nullable"], boolean(value) != true || raw["type"] == nil {
        throw place["nullable"].fail("\"nullable\" must be true and stand beside a type")
    }
    let note = raw["description"]
    if shape.isEmpty { return Schema(kind: .any, note: note) }
    if let target = raw["$ref"] {
        try only(["$ref"])
        let prefix = "#/components/schemas/"
        guard let target = target as? String, target.hasPrefix(prefix) else { throw place["$ref"].fail("only \(prefix) may be referred to") }
        return Schema(kind: .ref(String(target.dropFirst(prefix.count))), note: note)
    }
    if let value = raw["oneOf"] {
        try only(["oneOf"])
        guard let list = value as? [Any], !list.isEmpty else { throw place["oneOf"].fail("expected alternatives") }
        var others: [Schema] = [], nullable = false
        for (index, item) in list.enumerated() {
            if let item = item as? Object, item["type"] as? String == "null", item.count == 1 { nullable = true; continue }
            others.append(try parse(item, place["oneOf"][index]))
        }
        guard let first = others.first else { throw place["oneOf"].fail("expected an alternative that is not null") }
        if others.count == 1 { return Schema(kind: first.kind, nullable: nullable || first.nullable, note: note ?? first.note) }
        return Schema(kind: .union(others), nullable: nullable || others.contains(where: \.nullable), note: note)
    }
    if let value = raw["const"] {
        try only(["type", "const"])
        let type = value is String ? "string" : "boolean"
        guard value is String || boolean(value) != nil else { throw place["const"].fail("a const must be a string or a boolean") }
        if let given = raw["type"], given as? String != type { throw place["const"].fail("a const of another type than the schema") }
        return Schema(kind: (value as? String).map { .choice([$0]) } ?? .boolean, note: note)
    }
    var types = (raw["type"] as? [String]) ?? (raw["type"] as? String).map { [$0] } ?? []
    let nullable = types.contains("null") || raw["nullable"] != nil
    types.removeAll { $0 == "null" }
    // Always null today: a list that has one page only.
    if types.isEmpty && nullable && shape == ["type"] { return Schema(kind: .any, nullable: true, note: note) }
    let scalars: [String: Kind] = ["string": .string, "integer": .integer, "number": .number, "boolean": .boolean]
    if types.count > 1, types.allSatisfy({ scalars[$0] != nil }) {
        try only(["type"])
        return Schema(kind: .union(types.map { Schema(kind: scalars[$0]!) }), nullable: nullable, note: note)
    }
    // A list beside scalars is one more alternative. With any object among them it is any JSON.
    if types.count > 1, types.allSatisfy({ scalars[$0] != nil || $0 == "object" || $0 == "array" }) {
        if types.contains("object") {
            try only(["type"])
            return Schema(kind: .any, nullable: nullable, note: note)
        }
        try only(["type", "items"])
        let items = try parse(raw["items"] ?? Object(), place["items"])
        return Schema(kind: .union(types.map { Schema(kind: scalars[$0] ?? .array(items)) }), nullable: nullable, note: note)
    }
    guard types.count == 1 else { throw place["type"].fail("expected known types") }
    var kind: Kind
    switch types[0] {
    case "string":
        try only(["type", "enum"])
        kind = .string
        if let values = raw["enum"] {
            guard let values = values as? [Any], values.allSatisfy({ $0 is String || $0 is NSNull }) else {
                throw place["enum"].fail("unsupported construct: an enum of anything but strings")
            }
            kind = .choice(values.compactMap { $0 as? String })
        }
    case "integer": try only(["type"]); kind = .integer
    case "number": try only(["type"]); kind = .number
    case "boolean":
        try only(["type", "enum"])
        if let values = raw["enum"], (values as? [Any])?.allSatisfy({ boolean($0) != nil }) != true {
            throw place["enum"].fail("an enum of booleans must list true or false")
        }
        kind = .boolean
    case "array":
        try only(["type", "items"])
        kind = .array(try parse(raw["items"] ?? Object(), place["items"]))
    case "object":
        try only(["type", "properties", "required", "additionalProperties"])
        let extra = raw["additionalProperties"]
        let closed = boolean(extra) == false
        let open = extra == nil || boolean(extra) == true
        let required = raw["required"] == nil ? [] : raw["required"] as? [String]
        guard let required else { throw place["required"].fail("expected a list of names") }
        let properties = try raw["properties"].map { try object($0, place["properties"]) } ?? [:]
        for name in required where properties[name] == nil { throw place["required"].fail("\"\(name)\" is not among the properties") }
        if !properties.isEmpty {
            // Without a word on further fields none are kept; a description that names them has them in `additional`.
            let more = extra == nil || closed ? nil : open ? Schema(kind: .any) : try parse(extra, place["additionalProperties"])
            kind = .record(try properties.keys.sorted().map {
                let at = place["properties"][$0]
                return Property(wire: $0, schema: try parse(properties[$0], at), required: required.contains($0), place: at)
            }, extra: more)
        } else if closed {
            kind = .record([], extra: nil)
        } else {
            kind = .map(open ? Schema(kind: .any) : try parse(extra, place["additionalProperties"]))
        }
    default: throw place["type"].fail("unsupported construct: type \"\(types[0])\"")
    }
    return Schema(kind: kind, nullable: nullable, note: note)
}

// MARK: types

/// Writes the types of one product.
struct Writer {
    let scope: String
    let components: [String: Schema]

    /// The Swift type of a schema, without its own optionality. Types it needs are added to `nested`, named `name`.
    func type(_ schema: Schema, _ name: String, _ place: Place, _ nested: inout [String: [String]]) throws -> String {
        switch schema.kind {
        case .any: return "Odin.JSONValue"
        case .string: return "Swift.String"
        case .integer: return "Swift.Int"
        case .number: return "Swift.Double"
        case .boolean: return "Swift.Bool"
        case .array(let item): return "[\(try use(item, name + "Item", place["items"], &nested))]"
        case .map(let value): return "[Swift.String: \(try use(value, name + "Value", place["additionalProperties"], &nested))]"
        case .ref(let target):
            guard components[target] != nil else { throw place["$ref"].fail("no schema \"\(target)\"") }
            return "\(scope).\(quoted(target))"
        case .choice, .record, .union:
            _ = try checked(name, place)
            if nested[name] != nil { throw place.fail("two types would be named \"\(name)\"") }
            nested[name] = try declare(name, schema, place)
            return quoted(name)
        }
    }

    func isNullable(_ schema: Schema) -> Bool {
        if case .ref(let target) = schema.kind, let other = components[target] { return schema.nullable || isNullable(other) }
        return schema.nullable
    }

    /// The type as written where it is used: with "?" when the value may be null.
    func use(_ schema: Schema, _ name: String, _ place: Place, _ nested: inout [String: [String]]) throws -> String {
        try type(schema, name, place, &nested) + (isNullable(schema) ? "?" : "")
    }

    func declare(_ name: String, _ schema: Schema, _ place: Place) throws -> [String] {
        var lines = comment(schema.note)
        var nested: [String: [String]] = [:]
        switch schema.kind {
        case .choice(let values):
            lines.append("public struct \(quoted(name)): Swift.RawRepresentable, Swift.Codable, Swift.Sendable, Swift.Hashable {")
            lines.append("    public var rawValue: Swift.String")
            lines.append("    public init(rawValue: Swift.String) { self.rawValue = rawValue }")
            var taken: Set<String> = []
            for value in values {
                var base = camel(value)
                if base.isEmpty { base = "empty" }
                if base.first!.isNumber { base = "v" + base }
                if reserved.union(["rawValue", "hashValue", "init"]).contains(base) { base += "Value" }
                var member = base, n = 2
                while !taken.insert(member).inserted { member = base + "\(n)"; n += 1 }
                lines.append("    public static let \(quoted(member)) = Self(rawValue: \(literal(value)))")
            }
            lines.append("}")
        case .union(let alternatives):
            // The first alternative that reads the value. What none of them reads is kept as it came.
            var cases: [String] = [], reads: [String] = [], writes: [String] = []
            for (index, item) in alternatives.enumerated() {
                let label: String
                switch item.kind {
                case .string: label = "string"
                case .integer: label = "integer"
                case .number: label = "number"
                case .boolean: label = "boolean"
                case .ref(let target): label = camel(target)
                default: label = "option\(index + 1)"
                }
                if label == "other" || cases.contains(where: { $0.hasPrefix("case \(quoted(label))(") }) { throw place.fail("two alternatives would be named \"\(label)\"") }
                let t = try type(item, name + "\(index + 1)", place["oneOf"][index], &nested)
                cases.append("case \(quoted(label))(\(t))")
                reads.append("    if let v = try? (\(t)).init(from: decoder) { self = .\(quoted(label))(v); return }")
                writes.append("    case .\(quoted(label))(let v): try v.encode(to: encoder)")
            }
            let body = cases + ["/// Something this version of the library does not know.", "case other(Odin.JSONValue)",
                "public init(from decoder: any Swift.Decoder) throws {"] + reads
                + ["    self = .other(try Odin.JSONValue(from: decoder))", "}",
                   "public func encode(to encoder: any Swift.Encoder) throws {", "    switch self {"] + writes
                + ["    case .other(let v): try v.encode(to: encoder)", "    }", "}"] + nested.keys.sorted().flatMap { nested[$0]! }
            lines += ["public enum \(quoted(name)): Odin.RawModel {"] + indented(body) + ["}"]
        case .record(let properties, let extra):
            var fields: [String] = [], keys: [String] = [], arguments: [String] = [], sets: [String] = [], writes: [String] = []
            var reads: [String] = []
            var taken: Set<String> = []
            var explicitNull = false
            for p in properties {
                let field = try checked(camel(p.wire), p.place)
                if !taken.insert(field).inserted { throw p.place.fail("two properties would be named \"\(field)\"") }
                var typeName = capitalised(field)
                if typeName == field || reserved.contains(typeName) { typeName += "Value" }
                var t = try type(p.schema, typeName, p.place, &nested)
                let nullable = isNullable(p.schema)
                let absent = nullable || !p.required
                reads.append("    self.\(quoted(field)) = try c.decode\(absent ? "IfPresent" : "")((\(t)).self, forKey: .\(quoted(field)))")
                if absent { t += "?" }
                // A required value that may be null is sent as null, not left out.
                let always = !(nullable || !p.required) || (nullable && p.required)
                explicitNull = explicitNull || (nullable && p.required)
                writes.append("    try c.\(always ? "encode" : "encodeIfPresent")(\(quoted(field)), forKey: .\(quoted(field)))")
                fields += comment(p.schema.note) + ["public var \(quoted(field)): \(t)"]
                keys.append("    case \(quoted(field)) = \(literal(p.wire))")
                arguments.append("\(quoted(field)) v_\(field): \(t)\(p.required ? "" : " = nil")")
                sets.append("    self.\(quoted(field)) = v_\(field)")
            }
            if let extra {
                if !taken.insert("additional").inserted { throw place.fail("two properties would be named \"additional\"") }
                let t = try use(extra, "AdditionalValue", place["additionalProperties"], &nested)
                fields += ["/// Further fields. One with the name of a field above is not sent.", "public var additional: [Swift.String: \(t)]"]
                arguments.append("additional v_additional: [Swift.String: \(t)] = [:]")
                sets.append("    self.additional = v_additional")
            }
            var body = fields
            body.append("public init(\(arguments.joined(separator: ", "))) {")
            body += sets + ["}"]
            if !keys.isEmpty { body += ["enum CodingKeys: Swift.String, Swift.CodingKey {"] + keys + ["}"] }
            let known = "[\(properties.map { literal($0.wire) }.joined(separator: ", "))]"
            if extra != nil {
                body += ["public init(from decoder: any Swift.Decoder) throws {",
                         "    let c = try decoder.container(keyedBy: CodingKeys.self)"] + reads
                body += ["    self.additional = try Odin.RawFields.read(decoder, besides: \(known))", "}"]
            }
            if explicitNull || extra != nil {
                body.append("public func encode(to encoder: any Swift.Encoder) throws {")
                body.append("    var c = encoder.container(keyedBy: CodingKeys.self)")
                body += writes
                if extra != nil { body.append("    try Odin.RawFields.write(additional, to: encoder, besides: \(known))") }
                body.append("}")
            }
            for key in nested.keys.sorted() {
                if taken.contains(key) { throw place.fail("a type and a property would both be named \"\(key)\"") }
                body += nested[key]!
            }
            lines.append("public struct \(quoted(name)): Odin.RawModel {")
            lines += indented(body) + ["}"]
        default:
            let target = try type(schema, name + "Element", place, &nested)
            lines.append("public typealias \(quoted(name)) = \(target)")
            for key in nested.keys.sorted() { lines += nested[key]! }
        }
        return lines
    }

    /// Refuses a schema that holds itself in a way Swift cannot lay out.
    func refuseCycle(_ start: String, _ place: Place) throws {
        var seen: Set<String> = []
        func refs(_ s: Schema, throughAll: Bool) -> [String] {
            switch s.kind {
            case .ref(let t): return [t]
            case .array(let i), .map(let i): return throughAll ? refs(i, throughAll: true) : []
            case .record(let ps, _): return ps.flatMap { refs($0.schema, throughAll: throughAll) }
            case .union(let choices): return choices.flatMap { refs($0, throughAll: throughAll) }
            default: return []
            }
        }
        func visit(_ name: String) throws {
            guard let schema = components[name] else { return }
            var alias = true
            if case .record = schema.kind { alias = false }
            for next in refs(schema, throughAll: alias) {
                if next == start { throw place.fail("unsupported construct: a schema that holds itself") }
                if seen.insert(next).inserted { try visit(next) }
            }
        }
        try visit(start)
    }
}

// MARK: operations

struct Parameter { let wire: String; let position: String; let required: Bool; let schema: Schema; let note: Any?; let place: Place }

/// One way a body is written. `binary` holds its media type.
enum Content { case json(Schema), binary(String), events, form(Schema), parts(Schema) }

func content(_ value: Any?, _ place: Place) throws -> [(content: Content, place: Place)] {
    guard let value else { return [] }
    let media = try object(value, place)
    // Beside JSON, protobuf is a second form of the same message, for the libraries that speak it.
    return try media.keys.sorted().filter { $0 != "application/x-protobuf" || media["application/json"] == nil }.map { type in
        let at = place[type]["schema"]
        let entry = try object(media[type], place[type], ["schema"])
        switch type {
        case "application/json": return (.json(try parse(entry["schema"] ?? Object(), at)), at)
        case "application/x-www-form-urlencoded": return (.form(try parse(entry["schema"], at)), at)
        case "multipart/form-data":
            // The named properties are the fields; every other part is a file.
            var schema = try object(entry["schema"], at)
            guard let files = schema.removeValue(forKey: "additionalProperties") as? [String: String],
                  files == ["type": "string", "format": "binary"] else { throw at.fail("parts need additionalProperties that are binary") }
            return (.parts(try parse(schema, at)), at)
        default:
            if let schema = entry["schema"] {
                let s = try object(schema, at, ["type", "format", "contentMediaType"])
                guard s["type"] == nil || s["type"] as? String == "string" else { throw at.fail("unsupported construct: \(type) that is not text or bytes") }
            }
            return (type == "text/event-stream" ? .events : .binary(type), at)
        }
    }
}

/// An answer, or the shared one it refers to. `shared` is the name of the latter.
func response(_ value: Any?, _ place: Place, _ answers: Object) throws -> (value: Object, place: Place, shared: String?) {
    let raw = try object(value, place, ["content", "headers", "$ref"])
    guard let ref = raw["$ref"] else { return (raw, place, nil) }
    let prefix = "#/components/responses/"
    guard let ref = ref as? String, ref.hasPrefix(prefix), raw.count == 1 else { throw place["$ref"].fail("only \(prefix) may be referred to, and alone") }
    let name = String(ref.dropFirst(prefix.count)), at = Place(file: place.file)["components"]["responses"][name]
    guard let target = answers[name] else { throw place["$ref"].fail("no answer \"\(name)\"") }
    return (try object(target, at, ["content", "headers"]), at, name)
}

let placeholder = "^[A-Za-z0-9-]+[-.]\\{[a-z]+\\}\\z"

func parameters(_ value: Any?, _ place: Place) throws -> [Parameter] {
    guard let value else { return [] }
    guard let list = value as? [Any] else { throw place.fail("expected a list") }
    return try list.enumerated().map { index, item in
        let at = place[index]
        let p = try object(item, at, ["name", "in", "required", "schema"])
        guard let name = p["name"] as? String,
              name.range(of: "^[A-Za-z0-9_.-]+\\z|" + placeholder, options: .regularExpression) != nil else {
            throw at["name"].fail("expected a name of letters, digits, \"_\", \".\" and \"-\"")
        }
        guard let position = p["in"] as? String, ["path", "query", "header"].contains(position) else {
            throw at["in"].fail("unsupported construct: a parameter that is not in the path, the query or the header")
        }
        let required = try flag(p, at)
        if position == "path" && !required { throw at["required"].fail("a path parameter must be required") }
        let schema = try parse(p["schema"], at["schema"])
        if name.contains("{") {
            guard case .string = schema.kind, !required, position != "path" else {
                throw at.fail("a name with a part to choose must be optional text")
            }
        }
        return Parameter(wire: name, position: position, required: required, schema: schema, note: p["description"], place: at)
    }
}

/// A call of a generated function, for the tests.
struct Call { let id: String; let ending: String; let arguments: [String]; let result: Bool }

func function(_ id: String, _ method: String, _ path: String, _ shared: [Parameter], _ operation: Object, _ place: Place,
              _ writer: Writer, _ answers: Object, _ types: inout [String: [String]], _ calls: inout [Call]) throws -> [String: [String]] {
    let own = try parameters(operation["parameters"], place["parameters"])
    var all = shared.filter { s in !own.contains { $0.wire == s.wire && $0.position == s.position } } + own
    let idempotent = all.contains { $0.position == "header" && $0.wire.lowercased() == "idempotency-key" }
    for p in all where p.position == "header" && ofAKey.contains(p.wire.lowercased()) && p.required {
        throw p.place.fail("unsupported construct: a required header of a key")
    }
    all.removeAll { $0.position == "header" && ofAKey.contains($0.wire.lowercased()) }
    all = all.filter(\.required) + all.filter { !$0.required }
    let prefix = capitalised(id)
    var arguments = ["over http: any Odin.RawHTTP"]
    var samples: [String] = []
    var labels: Set = ["over"]
    var query: [String] = [], headers: [String] = [], values: [String: String] = [:]

    func text(_ schema: Schema, _ variable: String, _ place: Place) throws -> String {
        switch schema.kind {
        case .string: return variable
        case .integer, .number, .boolean: return "Swift.String(\(variable))"
        case .choice: return "\(variable).rawValue"
        case .ref(let target) where writer.components[target] != nil: return try text(writer.components[target]!, variable, place)
        default: throw place.fail("unsupported construct: a parameter of this type")
        }
    }

    var documentation = comment(operation["summary"]) + comment(operation["description"])
    for p in all {
        let fixed = p.wire.contains("{") && p.position != "path" ? String(p.wire.prefix { $0 != "{" }) : nil
        let label = try checked(camel(fixed ?? p.wire), p.place)
        if !labels.insert(label).inserted { throw p.place.fail("two arguments would be named \"\(label)\"") }
        let variable = "p_\(label)"
        samples.append("\(quoted(label)): try s.value(\(literal(p.wire)))")
        if let fixed {
            arguments.append("\(quoted(label)) \(variable): [Swift.String: Swift.String] = [:]")
            documentation += ["/// - \(label): from the end of the name to the value."] + comment(p.note)
            let name = "\(literal(fixed)) + k"
            let add = p.position == "query" ? "query.append(Foundation.URLQueryItem(name: \(name), value: v))" : "headers[\(name)] = v"
            let line = "for (k, v) in \(variable).sorted(by: { $0.key < $1.key }) { \(add) }"
            if p.position == "query" { query.append(line) } else { headers.append(line) }
            continue
        }
        let type = try writer.type(p.schema, prefix + capitalised(label), p.place["schema"], &types)
        let optional = !p.required || writer.isNullable(p.schema)
        if p.position == "path" && optional { throw p.place.fail("a path parameter cannot be null") }
        arguments.append("\(quoted(label)) \(variable): \(type)\(optional ? "?" : "")\(p.required ? "" : " = nil")")
        documentation += comment(p.note).isEmpty ? [] : ["/// - \(label):"] + comment(p.note)

        var item: Schema? = nil
        if case .array(let i) = p.schema.kind { item = i }
        if item != nil && p.position != "query" { throw p.place["schema"].fail("unsupported construct: a list outside the query") }
        let value = try text(item ?? p.schema, item != nil ? "v" : variable, p.place["schema"])
        if p.position == "path" { values[p.wire] = value; continue }
        var line = p.position == "query"
            ? "query.append(Foundation.URLQueryItem(name: \(literal(p.wire)), value: \(value)))"
            : "headers[\(literal(p.wire))] = \(value)"
        if item != nil {
            if writer.isNullable(item!) { throw p.place["schema"].fail("unsupported construct: a list of null in the query") }
            line = "for v in \(variable)\(optional ? " ?? []" : "") { \(line) }"
        } else if optional {
            line = "if let \(variable) { \(line) }"
        }
        if p.position == "query" { query.append(line) } else { headers.append(line) }
    }

    // The path: literal parts as written, each {name} replaced by its encoded value.
    var template = "", rest = Substring(path), used: Set<String> = []
    let safe = "^[A-Za-z0-9._~!$&'()*+,;=:@/-]*\\z"
    while true {
        let open = rest.firstIndex(of: "{")
        let part = String(rest[..<(open ?? rest.endIndex)])
        if part.range(of: safe, options: .regularExpression) == nil { throw place.fail("unsupported character in the path") }
        template += part
        guard let open else { break }
        guard let close = rest[open...].firstIndex(of: "}") else { throw place.fail("\"{\" without \"}\" in the path") }
        let name = String(rest[rest.index(after: open)..<close])
        guard let value = values[name] else { throw place.fail("undeclared path parameter \"\(name)\"") }
        used.insert(name)
        template += "\\(try Odin.PathValue.encode(\(value)))"
        rest = rest[rest.index(after: close)...]
    }
    if !path.hasPrefix("/") { throw place.fail("a path must start with \"/\"") }
    for name in values.keys.sorted() where !used.contains(name) { throw place.fail("path parameter \"\(name)\" is not in the path") }

    var bodyLines: [String] = []
    if let value = operation["requestBody"] {
        let at = place["requestBody"]
        let body = try object(value, at, ["content", "required"])
        let required = try flag(body, at)
        if !labels.insert("body").inserted { throw at.fail("two arguments would be named \"body\"") }
        var type = "Foundation.Data", set: [String] = []
        let found = try content(body["content"], at["content"])
        guard let first = found.first else { throw at["content"].fail("a request body without content") }
        if found.count > 1 { throw at["content"].fail("unsupported construct: more than one media type") }
        samples.append("body: try s.value(\"body\")")

        /// One line for each field of a form or of parts; `line` is given the field's value.
        func fields(_ schema: Schema, _ line: (Property, String) throws -> String) throws -> [String] {
            guard case .record(let properties, _) = schema.kind, !properties.isEmpty else { throw first.place.fail("a form needs an object with properties") }
            if !required { throw at.fail("a form must be required") }
            type = try writer.type(schema, prefix + "Body", first.place, &types)
            return try properties.map { p in
                let field = quoted(camel(p.wire))
                if p.required && !writer.isNullable(p.schema) { return try line(p, "p_body.\(field)") }
                return "if let v = p_body.\(field) { \(try line(p, "v")) }"
            }
        }
        switch first.content {
        case .events: throw first.place.fail("unsupported construct: a request body of events")
        case .json(let schema):
            type = try writer.use(schema, prefix + "Body", first.place, &types)
            set = ["request.body = try Odin.RawBody.json(p_body)"]
        case .binary(let media):
            set = ["request.body = Odin.RawBody.bytes(p_body, as: \(literal(media.contains("*") ? "application/octet-stream" : media)))"]
        case .form(let schema):
            set = ["var form: [Foundation.URLQueryItem] = []"] + (try fields(schema) { p, v in
                "form.append(Foundation.URLQueryItem(name: \(literal(p.wire)), value: \(try text(p.schema, v, p.place))))"
            }) + ["request.body = Odin.RawBody.form(form)"]
        case .parts(let schema):
            set = ["var parts: [Odin.RawPart] = []"] + (try fields(schema) { p, v in
                "parts.append(try Odin.RawPart(name: \(literal(p.wire)), json: \(v)))"
            }) + ["request.body = try Odin.RawBody.parts(parts + p_parts)"]
        }
        let optional = !required
        arguments.append("body p_body: \(type)\(optional ? (type.hasSuffix("?") ? "" : "?") + " = nil" : "")")
        if case .parts = first.content {
            if !labels.insert("parts").inserted { throw at.fail("two arguments would be named \"parts\"") }
            arguments.append("parts p_parts: [Odin.RawPart] = []")
            documentation.append("/// - parts: the files, sent after the fields in this order.")
            samples.append("parts: s.files")
        }
        bodyLines = optional ? ["if let p_body {"] + indented(set) + ["}"] : set
    }

    let responses = try object(operation["responses"], place["responses"])
    var json: (key: String, type: String)? = nil
    var kinds: Set<String> = []
    for status in responses.keys.sorted() where !status.hasPrefix("x-") {
        let at = place["responses"][status]
        if status.range(of: "^([1-5]([0-9][0-9]|XX)|default)\\z", options: .regularExpression) == nil { throw at.fail("not a status") }
        let answer = try response(responses[status], at, answers)
        let found = try content(answer.value["content"], answer.place["content"])
        let good = status.hasPrefix("2")
        if good && found.isEmpty { kinds.insert("none") }
        for one in found {
            guard case .json(let s) = one.content else {
                if case .binary = one.content { if good { kinds.insert("bytes") }; continue }
                guard case .events = one.content else { throw one.place.fail("unsupported construct: an answer that is a form") }
                if good { kinds.insert("events") }
                continue
            }
            var mine: [String: [String]] = [:]
            let type = try writer.use(s, answer.shared.map { capitalised($0) + "Answer" } ?? prefix + "Answer", one.place, &mine)
            // Error answers are read by the HTTP layer; their schemas are only checked.
            if !good { continue }
            kinds.insert("json")
            let key = type + mine.keys.sorted().flatMap { mine[$0]! }.joined()
            if let json, json.key != key { throw at.fail("unsupported construct: successful answers of different types") }
            if json == nil {
                for (k, v) in mine {
                    if let other = types[k], other != v || answer.shared == nil { throw at.fail("two types would be named \"\(k)\"") }
                    types[k] = v
                }
            }
            json = (key, type)
        }
    }
    if kinds.isEmpty { throw place["responses"].fail("no answer of success") }
    if kinds.contains("bytes") && !kinds.isDisjoint(with: ["json", "events"]) { throw place["responses"].fail("a binary answer beside another kind") }

    var body: [String] = []
    body += query.isEmpty ? [] : ["var query: [Foundation.URLQueryItem] = []"] + query
    body += headers.isEmpty ? [] : ["var headers: [Swift.String: Swift.String] = [:]"] + headers
    var request = "method: \(literal(method.uppercased())), path: \"\(template)\""
    if !query.isEmpty { request += ", query: query" }
    if !headers.isEmpty { request += ", headers: headers" }
    if idempotent { request += ", idempotent: true" }
    body.append("\(bodyLines.isEmpty ? "let" : "var") request = Odin.RawRequest(\(request))")
    body += bodyLines

    var made: [String: [String]] = [:]
    func add(_ ending: String, _ result: String, _ last: String) throws {
        let name = try checked(id + ending, place["operationId"])
        made[name] = documentation + ["public static func \(quoted(name))(\(arguments.joined(separator: ", "))) async throws\(result) {"]
            + indented(body + [last]) + ["}"]
        calls.append(Call(id: id, ending: ending, arguments: samples, result: !result.isEmpty))
    }
    if kinds.contains("bytes") {
        try add("", " -> Foundation.Data", "return try await http.send(request).body")
        try add("_stream", " -> Odin.ByteStream", "return try await http.stream(request)")
    } else if let json {
        let empty = kinds.contains("none") && !json.type.hasSuffix("?")
        try add("", " -> \(json.type)\(empty ? "?" : "")", "return try await http.send(request).\(kinds.contains("none") ? "jsonOrNothing" : "json")((\(json.type)).self)")
        if kinds.contains("events") { try add("_stream", " -> Odin.EventStream", "return try await http.events(request)") }
    } else if kinds.contains("events") {
        try add("", " -> Odin.EventStream", "return try await http.events(request)")
    } else {
        try add("", "", "_ = try await http.send(request)")
    }
    return made
}

// MARK: one description

struct Made { let source: String; let calls: [Call]; let leftOut: [String] }

func generate(_ url: URL, _ scope: String, _ table: [String: String]) throws -> Made {
    let file = url.lastPathComponent
    let root = Place(file: file)
    let parsed: Any
    do { parsed = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) }
    catch { throw root.fail("not readable as JSON: \(error.localizedDescription)") }
    let document = try object(parsed, root, ["openapi", "info", "paths", "components", "servers", "security", "tags"])
    guard (document["openapi"] as? String)?.hasPrefix("3.1.") == true else { throw root["openapi"].fail("expected version 3.1") }

    let at = root["components"]["schemas"]
    let container = try document["components"].map { try object($0, root["components"], ["schemas", "responses", "securitySchemes"]) }
    let answers = try container?["responses"].map { try object($0, root["components"]["responses"]) } ?? [:]
    let raw = try container?["schemas"].map { try object($0, at) } ?? [:]
    var components: [String: Schema] = [:]
    for name in raw.keys.sorted() {
        _ = try checked(name, at[name])
        components[name] = try parse(raw[name], at[name])
    }
    let writer = Writer(scope: scope, components: components)
    var types: [String: [String]] = [:]
    for name in components.keys.sorted() {
        try writer.refuseCycle(name, at[name])
        types[name] = try writer.declare(name, components[name]!, at[name])
    }

    let paths = try object(document["paths"], root["paths"])
    var functions: [String: [String]] = [:]
    var calls: [Call] = [], leftOut: [String] = [], described: Set<String> = []
    for path in paths.keys.sorted() where !path.hasPrefix("x-") {
        let pathPlace = root["paths"][path]
        let methods = ["get", "put", "post", "delete", "patch", "head", "options", "trace"]
        let item = try object(paths[path], pathPlace, Set(methods + ["parameters"]))
        let shared = try parameters(item["parameters"], pathPlace["parameters"])
        for method in methods where item[method] != nil {
            let place = pathPlace[method]
            let operation = try object(item[method], place, ["operationId", "tags", "security", "parameters", "requestBody", "responses"])
            let line = "\(method.uppercased()) \(path)"
            described.insert(line)
            let own = operation["operationId"]
            if own != nil && table[line] != nil { throw Failure(message: "names.json: \"\(line)\" has its own operationId now; remove the line") }
            guard let id = own.map({ $0 as? String ?? "" }) ?? table[line] else { throw place.fail("no operationId, and no line in names.json") }
            _ = try checked(id, place["operationId"])
            let statuses = try object(operation["responses"], place["responses"]).keys
            if statuses.contains(where: { $0.hasPrefix("3") }) && !statuses.contains(where: { $0.hasPrefix("2") }) {
                // A page for a browser. The library follows no redirect, so a function would only fail.
                leftOut.append("\(line): it answers with a redirect only")
                continue
            }
            for (name, text) in try function(id, method, path, shared, operation, place, writer, answers, &types, &calls) {
                if functions.updateValue(text, forKey: name) != nil { throw place["operationId"].fail("the name \"\(name)\" is used twice") }
            }
        }
    }
    for line in table.keys.sorted() where !described.contains(line) { throw Failure(message: "names.json: \"\(line)\" is not an operation") }
    for id in functions.keys.sorted() where types[id] != nil { throw root.fail("\"\(id)\" names both an operation and a schema") }

    let body = types.keys.sorted().flatMap { types[$0]! + [""] } + functions.keys.sorted().flatMap { functions[$0]! + [""] }
    let head = ["// Made by Scripts/gen.swift from api/\(file). Do not edit.", "import Foundation", ""]
    let declaration = body.isEmpty ? ["public enum \(scope) {}"] : ["public enum \(scope) {"] + indented(Array(body.dropLast())) + ["}"]
    return Made(source: (head + declaration).joined(separator: "\n") + "\n", calls: calls, leftOut: leftOut)
}

/// The file for the tests: one call of every function, with samples that the tests take from the descriptions.
func callsFile(_ products: [(name: String, calls: [Call])]) -> String {
    var lines = ["// Made by Scripts/gen.swift from api/. Do not edit.", "import Odin", ""]
    for product in products {
        lines.append("let \(product.name)Calls: [RawCall] = [")
        for call in product.calls {
            let function = "\(capitalised(product.name))Raw.\(quoted(call.id + call.ending))"
            let use = "try await \(function)(\((["over: http"] + call.arguments).joined(separator: ", ")))"
            lines.append("    RawCall(\(literal(product.name)), \(literal(call.id)), \(literal(call.ending))) { http, s in \(call.result ? "try await s.see(\(use))" : use) },")
        }
        lines += ["]", ""]
    }
    lines.append("let rawCalls = \(products.map { $0.name + "Calls" }.joined(separator: " + "))")
    return lines.joined(separator: "\n") + "\n"
}

// MARK: command

func run() throws -> Int32 {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    var api = root.appendingPathComponent("api"), out = root.appendingPathComponent("Sources/Odin/Raw")
    var check = false, callsAt: URL? = nil
    var arguments = Array(CommandLine.arguments.dropFirst())
    while !arguments.isEmpty {
        let argument = arguments.removeFirst()
        switch argument {
        case "--check": check = true
        case "--api" where !arguments.isEmpty: api = URL(fileURLWithPath: arguments.removeFirst())
        case "--out" where !arguments.isEmpty: out = URL(fileURLWithPath: arguments.removeFirst())
        case "--calls" where !arguments.isEmpty: callsAt = URL(fileURLWithPath: arguments.removeFirst())
        default: throw Failure(message: "usage: swift Scripts/gen.swift [--check] [--api <folder>] [--out <folder>] [--calls <file>]")
        }
    }
    // The repository's own file belongs to the repository's own functions.
    if out.path == root.appendingPathComponent("Sources/Odin/Raw").path && callsAt == nil {
        callsAt = root.appendingPathComponent("Tests/OdinTests/RawCalls.swift")
    }
    let files = FileManager.default
    let descriptions = try files.contentsOfDirectory(atPath: api.path).filter { $0.hasSuffix(".yaml") }.sorted()
    if descriptions.isEmpty { throw Failure(message: "no descriptions in \(api.path)") }
    let table = api.appendingPathComponent("names.json")
    var names: [String: [String: String]] = [:]
    if files.fileExists(atPath: table.path) {
        guard let read = try JSONSerialization.jsonObject(with: Data(contentsOf: table)) as? [String: [String: String]] else {
            throw Failure(message: "names.json: expected a name for each operation of each product")
        }
        names = read
    }
    for product in names.keys.sorted() where !descriptions.contains(product + ".yaml") {
        throw Failure(message: "names.json: no description of \"\(product)\"")
    }
    var made: [String: String] = [:], products: [(name: String, calls: [Call])] = []
    for name in descriptions {
        let plain = String(name.dropLast(5)), product = capitalised(plain)
        guard isIdentifier(product) else { throw Failure(message: "\(name): not a product's name") }
        let result = try generate(api.appendingPathComponent(name), product + "Raw", names[plain] ?? [:])
        made[product + ".swift"] = result.source
        products.append((plain, result.calls))
        if !check { for line in result.leftOut { print("left out \(plain) \(line)") } }
    }
    let calls = Data(callsFile(products).utf8)

    // Everything is generated before anything is written, so a failure leaves the folder as it was.
    let target = check ? files.temporaryDirectory.appendingPathComponent("odin-gen-\(UUID().uuidString)") : out
    try files.createDirectory(at: target, withIntermediateDirectories: true)
    defer { if check { try? files.removeItem(at: target) } }
    for (name, text) in made { try Data(text.utf8).write(to: target.appendingPathComponent(name)) }

    let present = ((try? files.contentsOfDirectory(atPath: out.path)) ?? []).filter { !$0.hasPrefix(".") }
    if !check {
        for name in present where name.hasSuffix(".swift") && made[name] == nil {
            try files.removeItem(at: out.appendingPathComponent(name))
        }
        if let callsAt { try calls.write(to: callsAt) }
        print("wrote \(made.count) files to \(out.path)")
        return 0
    }
    var differences: [String] = []
    for name in Set(made.keys).union(present).sorted() {
        if made[name] == nil { differences.append("extra: \(name)") }
        else if !present.contains(name) { differences.append("missing: \(name)") }
        else if try Data(contentsOf: out.appendingPathComponent(name)) != Data(contentsOf: target.appendingPathComponent(name)) {
            differences.append("differs: \(name)")
        }
    }
    if let callsAt, (try? Data(contentsOf: callsAt)) != calls { differences.append("differs: \(callsAt.lastPathComponent)") }
    for line in differences { print(line) }
    if differences.isEmpty { print("\(made.count) files are up to date") }
    return differences.isEmpty ? 0 : 1
}

var status: Int32 = 1
do { status = try run() }
catch let failure as Failure { FileHandle.standardError.write(Data("gen: \(failure.message)\n".utf8)) }
catch { FileHandle.standardError.write(Data("gen: \(error)\n".utf8)) }
exit(status)
