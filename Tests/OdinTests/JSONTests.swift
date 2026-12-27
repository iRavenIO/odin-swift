import Foundation
import Testing
@testable import Odin

/// `depth` lists, or objects, inside each other.
private func nested(_ depth: Int, objects: Bool = false) -> String {
    objects ? String(repeating: #"{"a":"#, count: depth) + "1" + String(repeating: "}", count: depth)
        : String(repeating: "[", count: depth) + String(repeating: "]", count: depth)
}

private func read(_ text: String) -> Result<JSONValue, any Error> {
    Result { try RawAnswer(status: 200, requestId: "req_1", body: Data(text.utf8)).json(JSONValue.self) }
}

private func refused(_ text: String) -> Bool {
    guard case .failure(let error as OdinError) = read(text) else { return false }
    return error.reason == .unexpectedAnswer && error.requestId == "req_1"
}

/// Chance that is the same in every run (SplitMix64).
private struct Chance: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// A value as JSON, and how deep it is nested. The texts hold what could confuse a count of brackets.
private func value(_ chance: inout Chance, _ left: Int) -> (text: String, depth: Int) {
    let words = [#""""#, #""[[[""#, #""}\"]{""#, #""\\""#, #""\\\"[""#, #""\u005b\u0022""#, "\"\u{2200}\u{5B00}\"", #""é""#]
    switch left > 0 ? Int.random(in: 0..<80, using: &chance) : 0 {
    case 0: return (words.randomElement(using: &chance) ?? "0", 0)
    case 1: return (["0", "-1.5e3", "true", "false", "null"].randomElement(using: &chance) ?? "0", 0)
    case 2..<40:
        let inner = value(&chance, left - 1), more = value(&chance, 0)
        return ("[" + more.text + " ,\n" + inner.text + "]", inner.depth + 1)
    default:
        let inner = value(&chance, left - 1), key = words.randomElement(using: &chance) ?? "\"\""
        return ("{" + key + ":" + inner.text + "}", inner.depth + 1)
    }
}

/// JSON from outside that is nested deeply. Each test runs in a process of its own, because the failure is its end.
@Suite(.timeLimit(.minutes(5))) struct JSONTests {
    @Test func theBoundIsSixtyFourLevels() async {
        await #expect(processExitsWith: .success) {
            for objects in [false, true] {
                #expect(!refused(nested(64, objects: objects)))
                for depth in [65, 300, 512, 513, 100_000] { #expect(refused(nested(depth, objects: objects)), "\(depth)") }
            }
            // Without an end.
            #expect(refused(String(repeating: "[", count: 100_000)))
            // Beside each other is not inside each other, and a bracket in a text is none.
            #expect(!refused("[" + Array(repeating: nested(60), count: 200).joined(separator: ",") + "]"))
            #expect(!refused("[\"" + String(repeating: #"[{\"\\"#, count: 1000) + "\"]"))
            #expect(refused(#"["\\\"",""# + "x\"," + nested(64) + "]"))
        }
    }

    /// The system reads JSON in UTF-16 too, where the bytes of a letter look like brackets and quotes.
    @Test func anotherEncodingIsRefused() async {
        await #expect(processExitsWith: .success) {
            for encoding in [String.Encoding.utf16LittleEndian, .utf16BigEndian, .utf16, .utf32LittleEndian, .utf32BigEndian] {
                for text in [#"{"a":1}"#, "[\"\u{2200}\"," + nested(300) + "]"] {
                    let body = try #require(text.data(using: encoding))
                    #expect(throws: OdinError.self) { try RawAnswer(status: 200, body: body).json(JSONValue.self) }
                }
            }
        }
    }

    @Test func aTypeOfTheRawLayerIsRefusedToo() async {
        await #expect(processExitsWith: .success) {
            for depth in [65, 300, 100_000] {
                let body = Data(#"{"model":"m","messages":\#(nested(depth))}"#.utf8)
                let error = #expect(throws: OdinError.self) { try RawAnswer(status: 200, body: body).json(HuginnRaw.CreateChatCompletionBody.self) }
                #expect(error?.reason == .unexpectedAnswer)
            }
        }
    }

    @Test func aTokenAndAnEventCannotEndTheApp() async {
        await #expect(processExitsWith: .success) {
            for depth in [64, 300, 100_000] {
                let payload = Data(#"{"aud":["odin","cli_app"],"sub":"usr_1","attrs":\#(nested(depth, objects: true))}"#.utf8).base64url
                let answer = try JSONDecoder().decode(HeimdallRaw.Tokens.self, from: Data(
                    #"{"access_token":"a.\#(payload).c","token_type":"Bearer","expires_in":60,"refresh_token":"r"}"#.utf8))
                let error = #expect(throws: OdinError.self) { try Tokens(answer).subject(for: "cli_app") }
                // The longest one is refused as a header already.
                #expect(error?.reason == (depth > 1000 ? .unexpectedAnswer : .tokenRefused))
                #expect(Claims(Secret("a.\(payload).c")).text("sub") == "")
                // What an app reads by itself, with the decoder of the system.
                for objects in [false, true] where depth > 64 {
                    #expect(throws: (any Error).self) { try JSONDecoder().decode(JSONValue.self, from: Data(nested(depth, objects: objects).utf8)) }
                }
            }
        }
    }

    @Test func anErrorAndAnAnswerOfTheServerCannotEndTheApp() async {
        await #expect(processExitsWith: .success) {
            for depth in [65, 300, 100_000] {
                let server = try Listener { request, wire, _ in
                    let deep = nested(depth, objects: true)
                    switch request.path {
                    case "/error": wire.answer(400, #"{"error":{"code":"invalid_request","message":"m","details":\#(deep)}}"#)
                    default:
                        wire.begin("application/json")
                        wire.chunk(deep)
                        wire.finish()
                    }
                }
                let odin = try client(server.url)
                let error = await failure { try await odin.http.send(RawRequest(method: "GET", path: "/error")) }
                #expect(error?.status == 400 && error?.details == [:] && error?.message == "HTTP 400")
                let answer = await failure { try await odin.http.send(get).json(JSONValue.self) }
                #expect(answer?.reason == .unexpectedAnswer)
                // It will not be another one the next time.
                #expect(server.requests.count == 2)
            }
        }
    }

    @Test func generatedBodiesAreReadOrRefused() async {
        await #expect(processExitsWith: .success) {
            var chance = Chance(state: 11)
            var taken = 0, deep = 0
            for _ in 0..<4000 {
                let (text, depth) = value(&chance, Int.random(in: 0..<140, using: &chance))
                if depth > 64 { deep += 1 } else { taken += 1 }
                #expect(refused(text) == (depth > 64), "\(text)")
                // The same with some bytes changed: a value or a refusal, and no other end.
                var bytes = Array(text.utf8)
                for _ in 0..<Int.random(in: 1...4, using: &chance) where !bytes.isEmpty {
                    let place = Int.random(in: 0..<bytes.count, using: &chance)
                    let other = Array("[]{}\"\\,:0 \u{0}n".utf8).randomElement(using: &chance) ?? 0
                    switch Int.random(in: 0..<3, using: &chance) {
                    case 0: bytes[place] = other
                    case 1: bytes.insert(other, at: place)
                    default: bytes.remove(at: place)
                    }
                }
                do {
                    _ = try RawAnswer(status: 200, body: Data(bytes)).json(JSONValue.self)
                } catch {
                    #expect((error as? OdinError)?.reason == .unexpectedAnswer)
                }
            }
            #expect(taken > 1000 && deep > 100, "\(taken) \(deep)")
        }
    }
}
