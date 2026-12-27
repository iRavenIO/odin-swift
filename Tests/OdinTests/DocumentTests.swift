import CryptoKit
import Foundation
import Testing
@testable import Odin

/// A document of the installation, from a server on the loopback address.
@Suite(.timeLimit(.minutes(1))) struct DocumentTests {
    private static func sum(_ text: String) -> String { "sha-384=:\(Data(SHA384.hash(data: Data(text.utf8))).base64EncodedString()):" }

    @Test func theAppLearnsWhatThereIs() async throws {
        let server = try Listener { request, wire, _ in
            switch request.path {
            case "/odin/v1/documents/example.policy":
                if request.headers["if-none-match"] == "\"7\"" { wire.answer(304, "", ["ETag": "W/\"7\""]); return }
                wire.answer(200, "the rules", ["ETag": "W/\"7\"", "Repr-Digest": Self.sum("the rules"), "Content-Type": "text/plain"])
            case "/odin/v1/documents/example.empty": wire.answer(204, "", ["ETag": "\"3\""])
            case "/odin/v1/documents/example.none": wire.answer(404, error("document_unknown"))
            default: wire.answer(404, error("not_found"))
            }
        }
        let odin = try client(server.url)
        #expect(try await odin.document("example.policy") == .content(Data("the rules".utf8), type: "text/plain", version: 7))
        #expect(try await odin.document("example.policy", since: 7) == .unchanged(version: 7))
        #expect(try await odin.document("example.policy", since: 6) == .content(Data("the rules".utf8), type: "text/plain", version: 7))
        #expect(try await odin.document("example.empty") == .empty(version: 3))
        #expect(try await odin.document("example.none") == .unknown)
        // Another 404, for example of an older installation or of a proxy, is no word on the rules.
        #expect(await failure { try await odin.document("example.other") }?.code == "not_found")
    }

    @Test(arguments: [
        ["ETag": "\"7\"", "Repr-Digest": sum("other rules")], ["ETag": "\"7\""], ["Repr-Digest": sum("the rules")],
        ["ETag": "\"-7\"", "Repr-Digest": sum("the rules")], ["ETag": "7", "Repr-Digest": sum("the rules")],
    ]) func bytesThatDoNotAgreeAreRefused(_ headers: [String: String]) async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, "the rules", headers) }
        let odin = try client(server.url)
        #expect(await failure { try await odin.document("example.policy") }?.reason == .unexpectedAnswer)
    }
}
