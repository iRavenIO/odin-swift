/// A value that cannot be put in a path: empty, "." or "..".
public struct PathValueError: Error, Equatable, Sendable {
    /// The value.
    public let value: String
}

enum PathValue {
    private static let unreserved = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~".utf8)

    /// Encodes one path value so that it stays one segment of the path.
    /// "." and ".." are refused: servers also read their encoded forms as steps in the path.
    static func encode(_ value: String) throws -> String {
        if value.isEmpty || value == "." || value == ".." { throw PathValueError(value: value) }
        return escape(value)
    }

    /// Percent-encodes every byte that has a meaning in an address.
    static func escape(_ value: String) -> String {
        var result = ""
        for byte in value.utf8 {
            if unreserved.contains(byte) {
                result.unicodeScalars.append(Unicode.Scalar(byte))
            } else {
                let hex = String(byte, radix: 16, uppercase: true)
                result += (byte < 16 ? "%0" : "%") + hex
            }
        }
        return result
    }
}
