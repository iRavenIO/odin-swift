import Foundation
import Security

/// A type that no print, log line, debugger or `dump` shows the content of. Only its name is shown.
public protocol Hidden: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {}

extension Hidden {
    /// The name of the type, in brackets.
    public var description: String { "[\(Self.self)]" }
    /// The same as `description`.
    public var debugDescription: String { description }
    /// A mirror without children.
    public var customMirror: Mirror { Mirror(self, children: [:]) }
}

/// A value that must not be seen, such as a token.
public struct Secret: Sendable, Hidden {
    private let value: String

    /// Holds a value.
    public init(_ value: String) { self.value = value }

    /// The value itself. Whoever calls this answers for where it goes.
    public func reveal() -> String { value }

    /// Always the same words.
    public var description: String { "[credential]" }

    /// Compares in a time that does not depend on where the two differ.
    func same(as other: Secret) -> Bool { equalInConstantTime(value, other.value) }
}

/// The credentials that a call sent. They are taken out of what comes back, because a server or a proxy may repeat a
/// request in its answer.
struct SentCredentials: Sendable, Hidden {
    private static let mark = "[credential]"
    /// The longest first, so that a value is not hidden behind a part of it.
    private var words: [String] = []

    init(_ values: [Secret] = []) { for value in values { add(value) } }

    /// Each value as it is, as it stands in JSON and as it stands in a form.
    mutating func add(_ value: Secret) {
        let value = value.reveal()
        let json = (try? JSONEncoder().encode(value)).map { String(decoding: $0.dropFirst().dropLast(), as: UTF8.self) }
        for word in [value, json ?? value, PathValue.escape(value)] where !word.isEmpty && !words.contains(word) { words.append(word) }
        words.sort { $0.utf8.count > $1.utf8.count }
    }

    func clean(_ text: String) -> String {
        words.reduce(text) { $0.replacingOccurrences(of: $1, with: Self.mark, options: .literal) }
    }

    /// The code of an error is kept when a short password only happens to be a part of it: an app has to tell
    /// `invalid_credentials` from other codes, whatever the user typed.
    func cleanCode(_ code: String) -> String {
        guard code.utf8.allSatisfy({ (0x61...0x7A).contains($0) || $0 == 0x5F }) else { return clean(code) }
        return words.contains { $0 == code || ($0.utf8.count >= 16 && code.contains($0)) } ? "" : code
    }

    func clean(_ json: JSONValue) -> JSONValue {
        switch json {
        case .string(let text): .string(clean(text))
        case .integer(let number): words.contains(String(number)) ? .string(Self.mark) : json
        case .array(let items): .array(items.map(clean))
        case .object(let fields):
            .object(Dictionary(fields.map { (clean($0.key), clean($0.value)) }, uniquingKeysWith: { first, _ in first }))
        default: json
        }
    }
}

func equalInConstantTime(_ a: String, _ b: String) -> Bool {
    let a = Array(a.utf8), b = Array(b.utf8)
    guard a.count == b.count else { return false }
    return zip(a, b).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
}

/// Bytes from the system's source of randomness.
func randomBytes(_ count: Int) throws -> Data {
    var bytes = [UInt8](repeating: 0, count: count)
    guard SecRandomCopyBytes(kSecRandomDefault, count, &bytes) == errSecSuccess else {
        throw OdinError(reason: .invalidUse, message: "The system gave no random bytes")
    }
    return Data(bytes)
}

extension Data {
    /// base64url without padding.
    var base64url: String {
        base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    init?(base64url text: String) {
        guard text.utf8.allSatisfy({ isLetterOrDigit($0) || $0 == 0x2D || $0 == 0x5F }) else { return nil }
        let plain = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        self.init(base64Encoded: plain + String(repeating: "=", count: (4 - plain.utf8.count % 4) % 4))
    }
}

func isLetterOrDigit(_ byte: UInt8) -> Bool {
    (0x30...0x39).contains(byte) || (0x41...0x5A).contains(byte) || (0x61...0x7A).contains(byte)
}

/// Visible ASCII without spaces: what a header takes unchanged.
func isPlain(_ text: String, atMost length: Int = 8192) -> Bool {
    !text.isEmpty && text.utf8.count <= length && text.utf8.allSatisfy { (0x21...0x7E).contains($0) }
}
