import Foundation

/// What the generated functions call. `OdinClient.http` is one.
public protocol RawHTTP: Sendable {
    /// The whole of a successful answer. Throws for any other.
    func send(_ request: RawRequest) async throws -> RawAnswer
    /// A successful answer, its bytes piece by piece.
    func stream(_ request: RawRequest) async throws -> ByteStream
    /// A successful answer that is a stream of events.
    func events(_ request: RawRequest) async throws -> EventStream
}

/// One request made by a generated function.
public struct RawRequest: Sendable, Hidden {
    /// The method, in capitals.
    public var method: String
    /// Starts with "/". Path values in it are already percent-encoded: do not encode it again.
    public var path: String
    /// Names and values as they are, not yet encoded.
    public var query: [URLQueryItem]
    /// Headers by name.
    public var headers: [String: String]
    /// What is sent.
    public var body: RawBody?
    /// The server keeps to the header Idempotency-Key here, so this write may be sent again.
    public var idempotent: Bool

    /// Makes a request.
    public init(method: String, path: String, query: [URLQueryItem] = [], headers: [String: String] = [:],
                idempotent: Bool = false, body: RawBody? = nil) {
        self.method = method
        self.path = path
        self.query = query
        self.headers = headers
        self.idempotent = idempotent
        self.body = body
    }
}

/// The bytes of a request and their media type.
public struct RawBody: Sendable, Hidden {
    /// The bytes.
    public let data: Data
    /// The media type.
    public let type: String

    /// Bytes as they are.
    public static func bytes(_ data: Data, as type: String) -> RawBody { RawBody(data: data, type: type) }

    /// A value as JSON.
    public static func json(_ value: some Encodable) throws -> RawBody {
        RawBody(data: try encoded(value), type: "application/json")
    }

    /// Fields as a form.
    public static func form(_ fields: [URLQueryItem]) -> RawBody {
        RawBody(data: Data(encoded(fields).utf8), type: "application/x-www-form-urlencoded")
    }

    /// Parts as `multipart/form-data`, in this order.
    public static func parts(_ parts: [RawPart]) throws -> RawBody {
        let edge = try randomBytes(16).base64url
        var data = Data()
        for part in parts {
            data.append(Data("--\(edge)\r\nContent-Disposition: form-data; name=\"\(part.name)\"\r\nContent-Type: \(part.type)\r\n\r\n".utf8))
            data.append(part.data)
            data.append(Data("\r\n".utf8))
        }
        data.append(Data("--\(edge)--\r\n".utf8))
        return RawBody(data: data, type: "multipart/form-data; boundary=\(edge)")
    }
}

/// One part of a `multipart/form-data` body.
public struct RawPart: Sendable, Hidden {
    let name: String
    let type: String
    let data: Data

    /// A file by its name.
    public init(name: String, data: Data) throws {
        try self.init(name: name, type: "application/octet-stream", data: data)
    }

    /// A field, written as JSON.
    public init(name: String, json value: some Encodable) throws {
        try self.init(name: name, type: "application/json", data: try encoded(value))
    }

    private init(name: String, type: String, data: Data) throws {
        // Printable ASCII without the quote and the backslash, which would end the name early.
        guard !name.isEmpty, name.utf8.allSatisfy({ (0x20...0x7E).contains($0) && $0 != 0x22 && $0 != 0x5C }) else {
            throw OdinError(reason: .invalidUse, message: "Not the name of a part")
        }
        self.name = name
        self.type = type
        self.data = data
    }
}

/// The whole of a successful answer.
public struct RawAnswer: Sendable, Hidden {
    /// The status, from 200 to 299.
    public let status: Int
    /// The id under which the installation knows the request, or empty.
    public let requestId: String
    /// The bytes. Empty when there are none.
    public let body: Data
    /// The headers, by name in small letters, such as `etag`.
    public let headers: [String: String]

    /// Makes an answer, for a `RawHTTP` of your own in a test.
    public init(status: Int, requestId: String = "", body: Data = Data(), headers: [String: String] = [:]) {
        self.status = status
        self.requestId = requestId
        self.body = body
        self.headers = headers
    }

    /// Reads the body as JSON. One that is nested more than 64 levels deep is refused.
    public func json<T: Decodable>(_ type: T.Type) throws -> T {
        do {
            return try decoded(type, from: body)
        } catch is OdinError {
            throw OdinError.tooDeep(status: status, requestId: requestId)
        } catch {
            // The error of the decoder may quote the body.
            throw OdinError(status: status, reason: .unexpectedAnswer, message: "The answer has not the form of its description",
                            requestId: requestId)
        }
    }

    /// Reads the body as JSON, or gives nil when there is none.
    public func jsonOrNothing<T: Decodable>(_ type: T.Type) throws -> T? {
        body.isEmpty ? nil : try json(type)
    }
}

/// A type of the generated layer. Any of them may hold a token or a user's content, so a print shows its name only.
public protocol RawModel: Codable, Sendable, Hidden {}

private func encoded(_ value: some Encodable) throws -> Data {
    do {
        return try JSONEncoder().encode(value)
    } catch {
        // The error of the encoder holds the value.
        throw OdinError(reason: .invalidUse, message: "The body holds a value that JSON does not have")
    }
}

func encoded(_ fields: [URLQueryItem]) -> String {
    fields.map { PathValue.escape($0.name) + "=" + PathValue.escape($0.value ?? "") }.joined(separator: "&")
}

/// The fields of an object that its description lets come beside the named ones.
public enum RawFields {
    private struct Key: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }

    /// Reads every field that is not named in `known`.
    public static func read<T: Decodable>(_ decoder: any Decoder, besides known: Set<String>) throws -> [String: T] {
        let fields = try decoder.container(keyedBy: Key.self)
        var result: [String: T] = [:]
        for key in fields.allKeys where !known.contains(key.stringValue) { result[key.stringValue] = try fields.decode(T.self, forKey: key) }
        return result
    }

    /// Writes the fields, but none that is named in `known`.
    public static func write(_ values: [String: some Encodable], to encoder: any Encoder, besides known: Set<String>) throws {
        var fields = encoder.container(keyedBy: Key.self)
        for (name, value) in values where !known.contains(name) { try fields.encode(value, forKey: Key(stringValue: name)) }
    }
}
