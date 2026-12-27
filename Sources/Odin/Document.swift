import CryptoKit
import Foundation

/// What the installation holds under the name of a document, such as the rules that a company sets for an app.
public enum InstallationDocument: Sendable, Equatable, Hidden {
    /// The bytes as they were written, checked against the SHA-384 of the answer.
    case content(Data, type: String, version: Int64)
    /// There is no content. Version 0 was never written.
    case empty(version: Int64)
    /// It is still the version that the call named.
    case unchanged(version: Int64)
    /// The installation names no such document.
    case unknown
}

extension OdinClient {
    /// Reads a document of the installation as the signed-in user. Every signed-in user may, and in an app that is not
    /// the platform's own, the owner has to mark the app's client as own.
    ///
    /// Only `.empty` and `.unknown` say that there is nothing to follow. A thrown error says nothing about the document:
    /// keep what was read before. A version never falls, so refuse a lower one than you have.
    ///
    /// - Parameters:
    ///   - name: The name that the deployment gave it, such as `example.policy`.
    ///   - version: The version that the app has. When it is still the present one, no content is sent.
    public func document(_ name: String, since version: Int64? = nil) async throws -> InstallationDocument {
        let path = "/odin/v1/documents/" + PathValue.escape(name)
        let request = RawRequest(method: "GET", path: path, headers: version.map { ["If-None-Match": "\"\($0)\""] } ?? [:])
        let answer: RawAnswer
        do {
            answer = try await http.send(request)
        } catch let error as OdinError where error.status == 304 {
            guard let version else { throw error }
            return .unchanged(version: version)
        } catch let error as OdinError where error.status == 404 && error.code == "document_unknown" {
            return .unknown
        }
        func wrong(_ message: String) -> OdinError {
            OdinError(status: answer.status, reason: .unexpectedAnswer, message: message, requestId: answer.requestId)
        }
        guard let present = Self.version(of: answer.headers["etag"]) else { throw wrong("The document came without its version") }
        if answer.status == 204 { return .empty(version: present) }
        let sum = Data(SHA384.hash(data: answer.body)).base64EncodedString()
        guard answer.status == 200, answer.headers["repr-digest"] == "sha-384=:\(sum):" else {
            throw wrong("The document is not the one that the installation sent")
        }
        return .content(answer.body, type: answer.headers["content-type"] ?? "", version: present)
    }

    /// What lies between may mark the tag as weak when it packs the answer.
    private static func version(of tag: String?) -> Int64? {
        guard var text = tag?[...] else { return nil }
        if text.hasPrefix("W/") { text = text.dropFirst(2) }
        guard text.count > 2, text.hasPrefix("\""), text.hasSuffix("\"") else { return nil }
        let number = text.dropFirst().dropLast()
        return number.utf8.allSatisfy { (0x30...0x39).contains($0) } ? Int64(number) : nil
    }
}
