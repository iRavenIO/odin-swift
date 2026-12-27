import Foundation

/// How what an app says of a block becomes a record that the server takes. The server refuses a whole batch for one
/// wrong field, so a value that does not fit is made to fit or left out.
///
/// The values are written down in the moment of the call, on the thread of the app. So no code of the app runs here, no
/// `encode(to:)`, no `description` and no mirror: it could throw, wait for a lock, or give away what it holds. The
/// types that `Recorded` names are read, and of any other only the name is written.
enum Record {
    static let longestName = 200
    static let longestValue = 256
    static let mostPairs = 16
    /// One side of the content: more than the server keeps, so that the server sees each cut and marks it.
    static let mostBytes = 1 << 20
    /// The work on one side has an end, however large the value is.
    static let mostValues = 20_000
    static let deepest = 50
    static let hidden = "[hidden]"

    /// The text of an input or an output: a text as it is, and anything else as JSON.
    static func content(_ value: Any?) -> String? {
        guard let value else { return nil }
        if let text = (value as? any Recorded)?.text(mostBytes) { return text }
        var writer = Writer()
        writer.write(value)
        return writer.text
    }

    /// Tags or meta: the first 16 by name whose name can be sent.
    static func pairs(_ values: [String: String]) -> [String: String] {
        let taken = values.keys.prefix(mostValues).filter { name in
            (1...32).contains(name.utf8.count) && name.utf8.allSatisfy { (0x61...0x7A).contains($0) || (0x30...0x39).contains($0) || $0 == 0x5F }
        }.sorted().prefix(mostPairs)
        var pair = Pair(unread: values.count > mostValues), found: [String: String] = [:]
        for (name, value) in values.prefix(mostValues) { pair.look(name) { value } }
        for name in taken {
            found[name] = isSecret(name) || pair.hides(name, isNumber: false) ? hidden : label(values[name] ?? "", longestValue)
        }
        return found
    }

    /// At most so many characters, as the server counts them.
    static func label(_ text: String, _ most: Int) -> String {
        let scalars = text.unicodeScalars
        guard let end = scalars.index(scalars.startIndex, offsetBy: most, limitedBy: scalars.endIndex), end < scalars.endIndex else { return text }
        return String(text[..<end])
    }

    /// At most so many bytes, ending on a whole character.
    static func cut(_ text: Substring, _ most: Int) -> String {
        let bytes = text.utf8
        guard var end = bytes.index(bytes.startIndex, offsetBy: most, limitedBy: bytes.endIndex), end < bytes.endIndex else { return String(text) }
        while end > bytes.startIndex, bytes[end] & 0xC0 == 0x80 { end = bytes.index(before: end) }
        return String(text[..<end])
    }

    // MARK: names of secrets

    private static let secretWords: Set = ["key", "keys", "token", "tokens", "pass", "pwd", "auth", "authorization", "cookie", "cookies", "bearer",
                                           "jwt", "pin", "otp", "signature"]
    private static let secretParts = ["passw", "secret", "credential", "passphrase", "apikey", "privatekey", "accesskey", "accesstoken", "authtoken",
                                      "refreshtoken", "idtoken"].map { Array($0.utf8) }

    /// Whether a value of this name is taken for a secret: by a word of the name, or by a part of it.
    static func isSecret(_ name: String) -> Bool {
        // A name that is too long to be read whole could be the name of one.
        guard name.utf8.count <= 4 * longestName else { return true }
        // A letter such as the sign of kelvin is an ordinary one in small letters.
        let plain = name.utf8.allSatisfy { $0 < 0x80 } ? name : name.lowercased()
        let bytes = Array(plain.utf8)
        let isUpper = { (byte: UInt8) in (0x41...0x5A).contains(byte) }, isLower = { (byte: UInt8) in (0x61...0x7A).contains(byte) }

        let letters = bytes.filter { isUpper($0) || isLower($0) }.map { $0 | 0x20 }
        if secretParts.contains(where: { part in letters.indices.contains { letters[$0...].starts(with: part) } }) { return true }

        // Read in three ways: all letters together, for `p-i-n`; the parts between other characters, for `db_ToKen`; and
        // these parts cut at the capital that begins a word, for `sessionKey`.
        let isWord = { (letters: [UInt8]) in secretWords.contains(String(decoding: letters, as: UTF8.self)) }
        if isWord(letters) { return true }
        var word: [UInt8] = [], part: [UInt8] = []
        for (index, byte) in bytes.enumerated() {
            let isLetter = isUpper(byte) || isLower(byte)
            let begins = isUpper(byte) && index > 0 && (isLower(bytes[index - 1]) || (index + 1 < bytes.count && isLower(bytes[index + 1])))
            if begins || !isLetter {
                if isWord(word) { return true }
                word = []
            }
            if isLetter {
                word.append(byte | 0x20)
                part.append(byte | 0x20)
            } else {
                if isWord(part) { return true }
                part = []
            }
        }
        return isWord(word) || isWord(part)
    }

    /// Whether the value of this name is left out. The count of tokens is no secret.
    fileprivate static func hides(_ name: String, isNumber: Bool) -> Bool {
        name.unicodeScalars.count > longestName || (isSecret(name) && !(isNumber && name.lowercased().hasSuffix("tokens")))
    }

    /// One header, variable or field that an object writes as a name and a value.
    fileprivate struct Pair {
        private static let names: Set = ["name", "key", "header", "k"], values: Set = ["value", "values", "v"]
        /// Whether the name beside it hides a text, and whether it hides a number.
        private var text: Bool, number: Bool

        /// The name of a secret could stand among the entries that are not read.
        init(unread: Bool) { (text, number) = (unread, unread) }

        /// In small letters, without spaces, dashes and underscores.
        private static func plain(_ name: String) -> String {
            String(decoding: name.utf8.filter { ![0x20, 0x09, 0x0A, 0x0D, 0x2D, 0x5F].contains($0) }, as: UTF8.self).lowercased()
        }

        mutating func look(_ name: String, _ value: () -> String?) {
            guard Self.names.contains(Self.plain(name)), let value = value() else { return }
            text = text || Record.hides(value, isNumber: false)
            number = number || Record.hides(value, isNumber: true)
        }

        func hides(_ name: String, isNumber: Bool) -> Bool { (isNumber ? number : text) && Self.values.contains(Self.plain(name)) }
    }

    /// So much of a text is read to see whether it is a name.
    fileprivate static let mostOfAName = 4 * longestName + 1

    /// The text of what may be a name: a text, or its bytes, as servers give the headers of a request.
    fileprivate static func name(of value: Any) -> String? {
        (value as? any Recorded)?.text(mostOfAName) ?? (value as? Data).map { String(decoding: $0.prefix(mostOfAName), as: UTF8.self) }
    }

    /// What can be a name in a list: a sentence is none.
    private static func isSecretInList(_ text: Substring) -> Bool {
        let name = trimmed(text)
        return (1...64).contains(name.utf8.count) && name.utf8.allSatisfy { isLetterOrDigit($0) || $0 == 0x5F || $0 == 0x2E || $0 == 0x2D } && isSecret(String(name))
    }

    private static func trimmed(_ text: Substring) -> Substring {
        var text = text.drop(while: \.isWhitespace)
        while text.last?.isWhitespace == true { text.removeLast() }
        return text
    }

    /// Whether the item after this one in a list is the value of a secret: `["--password", "..."]`, `["Cookie: ", "..."]`.
    fileprivate static func namesTheNext(_ text: String) -> Bool {
        let name = trimmed(text[...])
        return isSecretInList(name.last == ":" || name.last == "=" ? name.dropLast() : name)
    }

    /// `--password=` of `--password=...`: all before the value of a secret, or nil when the text holds no such value.
    fileprivate static func beforeSecret(_ text: String) -> String? {
        var start = text.startIndex
        while let mark = text[start...].firstIndex(where: { $0 == ":" || $0 == "=" }) {
            let after = text.index(after: mark)
            if isSecretInList(text[start..<mark]) {
                let value = text[after...].drop(while: \.isWhitespace)
                return value.isEmpty ? nil : String(text[..<value.startIndex])
            }
            // `--header=Authorization: ...`: the name may come later.
            start = after
        }
        return nil
    }
}

/// Writes values as JSON. It stops when it has written as much as is kept, so a large value costs no more.
struct Writer {
    // What the brackets and marks may add after the room is used up.
    private static let spare = 2000
    private static let more = "\"[more]\""

    private var bytes: [UInt8] = []
    private var left = Record.mostValues
    private var depth = 0

    var text: String { String(decoding: bytes, as: UTF8.self) }
    private var full: Bool { left <= 1 || bytes.count >= Record.mostBytes - Self.spare }

    mutating func write(_ value: Any) {
        if let value = value as? any Recorded { value.write(to: &self) } else { put("[" + String(describing: type(of: value)) + "]") }
    }

    /// A text that is JSON already.
    mutating func plain(_ text: String) {
        left -= 1
        bytes += text.utf8
    }

    /// Any text, as far as there is room.
    mutating func put(_ text: some StringProtocol) {
        left -= 1
        bytes.append(0x22)
        for byte in text.utf8 {
            // Only before a whole character.
            if byte & 0xC0 != 0x80, bytes.count >= Record.mostBytes - Self.spare { break }
            switch byte {
            case 0x22, 0x5C: bytes += [0x5C, byte]
            case 0..<0x20: bytes += ((byte < 0x10 ? "\\u000" : "\\u00") + String(byte, radix: 16)).utf8
            default: bytes.append(byte)
            }
        }
        bytes.append(0x22)
    }

    mutating func list(_ items: some Sequence) {
        guard enter("[") else { return }
        var first = true, named = false
        for item in items {
            if !first { bytes.append(0x2C) }
            first = false
            if full {
                plain(Self.more)
                break
            }
            if named {
                // ["authorization", "..."]: the way headers and arguments are written as a list.
                put(Record.hidden)
                named = false
            } else if let text = (item as? any Recorded)?.text(Record.mostOfAName), let name = Record.beforeSecret(text) {
                // ["--password=..."]: both in one text.
                put(name + Record.hidden)
            } else {
                write(item)
                named = Record.name(of: item).map(Record.namesTheNext) ?? false
            }
        }
        leave("]")
    }

    /// The entries of an object.
    mutating func object(_ items: some Sequence<(Any, Any)>) {
        guard enter("{") else { return }
        // No more of them than can be written.
        let read = Array(items.prefix(max(0, left) + 1))
        var pair = Record.Pair(unread: read.count > left)
        for (key, value) in read { if let name = Record.name(of: key) { pair.look(name) { Record.name(of: value) } } }
        var first = true
        for (key, value) in read {
            if !first { bytes.append(0x2C) }
            first = false
            if full {
                plain(Self.more + ":" + Self.more)
                break
            }
            // A name that cannot be read could be the name of a secret, as one that is too long.
            let name = (key as? any Recorded)?.word(Record.mostOfAName)
            put(name.map { Record.label($0, Record.longestName) } ?? "[" + String(describing: type(of: key)) + "]")
            bytes.append(0x3A)
            let isNumber = (value as? any Recorded)?.isNumber ?? false
            let hides = name.map { Record.hides($0, isNumber: isNumber) || pair.hides($0, isNumber: isNumber) } ?? true
            if hides { put(Record.hidden) } else { write(value) }
        }
        leave("}")
    }

    private mutating func enter(_ bracket: String) -> Bool {
        if depth >= Record.deepest {
            plain(Self.more)
            return false
        }
        depth += 1
        plain(bracket)
        return true
    }

    private mutating func leave(_ bracket: String) {
        depth -= 1
        bytes += bracket.utf8
    }
}

/// A type whose values are written down. All are types of the system or of this library, so no code of the app runs.
protocol Recorded {
    func write(to writer: inout Writer)
    /// At most so many bytes of it, when it is a text.
    func text(_ most: Int) -> String?
    /// The same, when it is a text, a number or a truth.
    func word(_ most: Int) -> String?
    var isNumber: Bool { get }
}

extension Recorded {
    func text(_ most: Int) -> String? { nil }
    func word(_ most: Int) -> String? { text(most) }
    var isNumber: Bool { false }
}

extension String: Recorded {
    func write(to writer: inout Writer) { writer.put(self) }
    func text(_ most: Int) -> String? { Record.cut(self[...], most) }
}
extension Substring: Recorded {
    func write(to writer: inout Writer) { writer.put(self) }
    func text(_ most: Int) -> String? { Record.cut(self, most) }
}

private protocol RecordedNumber: Recorded, LosslessStringConvertible {}
extension RecordedNumber {
    func write(to writer: inout Writer) { writer.plain(description) }
    func word(_ most: Int) -> String? { description }
    var isNumber: Bool { true }
}
extension Int: RecordedNumber {}
extension Int8: RecordedNumber {}
extension Int16: RecordedNumber {}
extension Int32: RecordedNumber {}
extension Int64: RecordedNumber {}
extension UInt: RecordedNumber {}
extension UInt8: RecordedNumber {}
extension UInt16: RecordedNumber {}
extension UInt32: RecordedNumber {}
extension UInt64: RecordedNumber {}

private protocol RecordedFraction: RecordedNumber, BinaryFloatingPoint {}
extension RecordedFraction {
    func write(to writer: inout Writer) { if isFinite { writer.plain(description) } else { writer.put(description) } }
}
extension Double: RecordedFraction {}
extension Float: RecordedFraction {}

extension Bool: Recorded {
    func write(to writer: inout Writer) { writer.plain(description) }
    func word(_ most: Int) -> String? { description }
}

extension Date: Recorded {
    func write(to writer: inout Writer) { writer.put(isoText(self)) }
}

/// A time as the server takes it.
func isoText(_ date: Date) -> String { date.formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true)) }

extension Optional: Recorded {
    func write(to writer: inout Writer) {
        if let self { writer.write(self) } else { writer.plain("null") }
    }
    func text(_ most: Int) -> String? { flatMap { ($0 as? any Recorded)?.text(most) } }
    func word(_ most: Int) -> String? { flatMap { ($0 as? any Recorded)?.word(most) } }
    var isNumber: Bool { map { ($0 as? any Recorded)?.isNumber ?? false } ?? false }
}

extension Array: Recorded { func write(to writer: inout Writer) { writer.list(self) } }
extension ArraySlice: Recorded { func write(to writer: inout Writer) { writer.list(self) } }
extension Set: Recorded { func write(to writer: inout Writer) { writer.list(self) } }

extension Dictionary: Recorded {
    func write(to writer: inout Writer) { writer.object(lazy.map { ($0.key as Any, $0.value as Any) }) }
}

extension KeyValuePairs: Recorded {
    func write(to writer: inout Writer) { writer.object(lazy.map { ($0.key as Any, $0.value as Any) }) }
}

extension AnyHashable: Recorded {
    func write(to writer: inout Writer) { writer.write(base) }
    func text(_ most: Int) -> String? { (base as? any Recorded)?.text(most) }
    func word(_ most: Int) -> String? { (base as? any Recorded)?.word(most) }
    var isNumber: Bool { (base as? any Recorded)?.isNumber ?? false }
}

extension JSONValue: Recorded {
    /// The value inside, which is of a type above.
    private var inside: any Recorded {
        switch self {
        case .null: Int?.none
        case .bool(let v): v
        case .integer(let v): v
        case .number(let v): v
        case .string(let v): v
        case .array(let v): v
        case .object(let v): v
        }
    }
    func write(to writer: inout Writer) { inside.write(to: &writer) }
    func text(_ most: Int) -> String? { inside.text(most) }
    func word(_ most: Int) -> String? { inside.word(most) }
    var isNumber: Bool { inside.isNumber }
}

// What `JSONSerialization` gives an app.

extension NSNull: Recorded { func write(to writer: inout Writer) { writer.plain("null") } }

extension NSString: Recorded {
    /// The whole of it is not copied: a character has at least one byte.
    private func start(_ most: Int) -> String { substring(to: min(length, most)) }
    func write(to writer: inout Writer) { writer.put(start(Record.mostBytes)) }
    func text(_ most: Int) -> String? { Record.cut(start(most)[...], most) }
}

extension NSNumber: Recorded {
    private var isTruth: Bool { CFGetTypeID(self) == CFBooleanGetTypeID() }
    func write(to writer: inout Writer) {
        if isTruth { boolValue.write(to: &writer) } else if doubleValue.isFinite { writer.plain(stringValue) } else { writer.put(stringValue) }
    }
    func word(_ most: Int) -> String? { isTruth ? boolValue.description : stringValue }
    var isNumber: Bool { !isTruth }
}

extension NSArray: Recorded {
    func write(to writer: inout Writer) { writer.list((0..<count).lazy.map { self.object(at: $0) }) }
}

extension NSDictionary: Recorded {
    func write(to writer: inout Writer) {
        let keys = keyEnumerator()
        writer.object(AnyIterator { keys.nextObject().map { ($0, self.object(forKey: $0) ?? NSNull()) } })
    }
}
