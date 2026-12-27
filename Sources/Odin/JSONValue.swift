import Foundation

/// Any JSON value: what a description's empty schema becomes. A print of it shows its kind and not its content.
///
/// At most 64 objects and lists may stand inside each other in what is read. Reading goes down one call for each, so
/// a server that sends more could use up the stack and end the app.
public enum JSONValue: Codable, Sendable, Hashable, Hidden {
    /// `null`
    case null
    /// `true` or `false`
    case bool(Bool)
    /// A whole number that `Int` holds
    case integer(Int)
    /// Any other number
    case number(Double)
    /// A text
    case string(String)
    /// A list
    case array([JSONValue])
    /// An object
    case object([String: JSONValue])

    /// Reads any value. Throws an `OdinError` with the reason `unexpectedAnswer` when it is nested too deeply.
    public init(from decoder: any Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() {
            self = .null
        } else if let v = try? c.decode(Bool.self) {
            self = .bool(v)
        } else if let v = try? c.decode(Int.self) {
            self = .integer(v)
        } else if let v = try? c.decode(Double.self) {
            self = .number(v)
        } else if let v = try? c.decode(String.self) {
            self = .string(v)
        } else {
            // The library looks at the bytes first. This is for an app that reads with a decoder of its own.
            guard decoder.codingPath.count < JSONShape.mostNested else { throw OdinError.tooDeep() }
            do {
                self = .array(try c.decode([JSONValue].self))
            } catch DecodingError.typeMismatch {
                self = .object(try c.decode([String: JSONValue].self))
            }
        }
    }

    /// Writes the value.
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .bool(let v): try c.encode(v)
        case .integer(let v): try c.encode(v)
        case .number(let v): try c.encode(v)
        case .string(let v): try c.encode(v)
        case .array(let v): try c.encode(v)
        case .object(let v): try c.encode(v)
        }
    }

    /// The kind of the value.
    public var description: String {
        switch self {
        case .null: "[null]"
        case .bool: "[bool]"
        case .integer: "[integer]"
        case .number: "[number]"
        case .string: "[string]"
        case .array: "[array]"
        case .object: "[object]"
        }
    }

    /// The text, or nil when it is something else.
    public var string: String? { if case .string(let v) = self { v } else { nil } }
    /// The items, or nil when it is something else.
    public var array: [JSONValue]? { if case .array(let v) = self { v } else { nil } }
    /// The fields, or nil when it is something else.
    public var object: [String: JSONValue]? { if case .object(let v) = self { v } else { nil } }
    /// The number, whole or not, or nil when it is something else.
    public var number: Double? {
        switch self {
        case .integer(let v): Double(v)
        case .number(let v): v
        default: nil
        }
    }
}

extension JSONValue: ExpressibleByStringLiteral, ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral, ExpressibleByBooleanLiteral {
    /// A text.
    public init(stringLiteral value: String) { self = .string(value) }
    /// A whole number.
    public init(integerLiteral value: Int) { self = .integer(value) }
    /// A number.
    public init(floatLiteral value: Double) { self = .number(value) }
    /// `true` or `false`.
    public init(booleanLiteral value: Bool) { self = .bool(value) }
}

/// What the bytes of a JSON text show before anything reads them.
enum JSONShape {
    /// Every object, list and text that began has ended. Whether it is JSON is not known.
    case closed
    /// Something is still open, or there is nothing.
    case open
    /// It is nested too deeply, or it is not UTF-8.
    case refused

    static let mostNested = 64

    init(_ data: Data) {
        var depth = 0, inText = false, escaped = false, empty = true
        for byte in data {
            // JSON in UTF-16 and UTF-32 always has such a byte, and JSON in UTF-8 never. The system reads all three.
            if byte == 0 {
                self = .refused
                return
            }
            if inText {
                if escaped { escaped = false } else if byte == 0x5C { escaped = true } else if byte == 0x22 { inText = false }
                continue
            }
            switch byte {
            case 0x22: inText = true
            case 0x5B, 0x7B:
                depth += 1
                if depth > Self.mostNested {
                    self = .refused
                    return
                }
            case 0x5D, 0x7D: depth -= 1
            case 0x20, 0x09, 0x0A, 0x0D: continue
            default: break
            }
            empty = false
        }
        self = inText || depth > 0 || empty ? .open : .closed
    }
}

/// Reads JSON from outside. Everything that the library decodes goes through here.
func decoded<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
    if case .refused = JSONShape(data) { throw OdinError.tooDeep() }
    return try JSONDecoder().decode(type, from: data)
}
