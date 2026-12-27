import Foundation
import os
import Testing
@testable import Odin

/// A type of an app whose own code must never run while the library writes a value down.
private struct Loud: Encodable, CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, Hashable {
    static let calls = OSAllocatedUnfairLock(initialState: 0)
    let password = "sEcReT-value"
    private func call() { Self.calls.withLock { $0 += 1 } }
    var description: String { call(); return password }
    var debugDescription: String { call(); return password }
    var customMirror: Mirror { call(); return Mirror(self, children: ["password": password]) }
    func encode(to encoder: any Encoder) throws {
        call()
        throw CancellationError()
    }
}

private final class Node {
    var next: Node?
    let password = "sEcReT-value"
}

private enum Field: String, Hashable { case password }

/// A list in a list and so on, 200 levels deep, that counts how many of them are visited.
private struct Level: Recorded {
    let number: Int
    let seen: OSAllocatedUnfairLock<Int>
    func write(to writer: inout Writer) {
        seen.withLock { $0 += 1 }
        if number < 200 { writer.list(CollectionOfOne(Level(number: number + 1, seen: seen))) } else { writer.put("bottom") }
    }
}

/// How the values that an app gives become text.
@Suite(.timeLimit(.minutes(5))) struct RecordTests {
    private func json(_ value: Any?) throws -> NSObject {
        let text = try #require(Record.content(value))
        return try #require(try JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed) as? NSObject)
    }

    @Test func aTextStaysATextAndAnythingElseIsJSON() throws {
        #expect(Record.content(nil) == nil)
        #expect(Record.content("Hé \"there\"\n") == "Hé \"there\"\n")
        #expect(Record.content("abc".dropFirst()) == "bc")
        #expect(Record.content(JSONValue.string("a")) == "a")
        #expect(Record.content(NSString(string: "a")) == "a")
        #expect(Record.content(7) == "7")
        #expect(Record.content(true) == "true")
        #expect(Record.content([1, 2]) == "[1,2]")
        #expect(Record.content(["a": "Hé \"there\"\n\u{1}\\ 🎈"]) == #"{"a":"Hé \"there\"\u000a\u0001\\ 🎈"}"#)
        let nested: [String: Any] = ["list": [1.5, "x", false, UInt8(9)] as [Any], "none": Int?.none as Any, "some": Int?.some(3) as Any, "map": ["a": Float(0.5)],
                                     "date": Date(timeIntervalSince1970: 0), "json": JSONValue.object(["a": .array([.null, .integer(1), .number(2.5), .bool(true)])])]
        #expect(try json(nested) == ["list": [1.5, "x", false, 9] as [Any], "none": NSNull(), "some": 3, "map": ["a": 0.5], "date": "1970-01-01T00:00:00.000Z",
                                     "json": ["a": [NSNull(), 1, 2.5, true] as [Any]]] as NSDictionary)
        #expect(try json([Double.nan, .infinity, -.infinity]) == ["nan", "inf", "-inf"] as NSArray)
        #expect(try json([Int?.none, 1]) == [NSNull(), 1] as NSArray)
        #expect(try json(Set([1])) == [1] as NSArray)
        #expect(try json([1: "a"]) == ["1": "a"] as NSDictionary)
        #expect(try json([AnyHashable("a"): AnyHashable(1)]) == ["a": 1] as NSDictionary)
        #expect(try json(["a": 1, "b": 2] as KeyValuePairs) == ["a": 1, "b": 2] as NSDictionary)
    }

    /// What `JSONSerialization` gives an app.
    @Test func theTypesOfFoundationAreReadToo() throws {
        let text = #"{"a":[1,2.5,true,null,"x"],"password":"p","b":{"c":"d"}}"#
        let value = try JSONSerialization.jsonObject(with: Data(text.utf8))
        #expect(try json(value) == ["a": [1, 2.5, true, NSNull(), "x"] as [Any], "password": "[hidden]", "b": ["c": "d"]] as NSDictionary)
        #expect(try Record.content(JSONSerialization.jsonObject(with: Data("[true,1,0]".utf8))) == "[true,1,0]")
    }

    /// An object of the app could throw, block, or give away what it holds. Only the name of its type is written.
    @Test func noCodeOfTheAppRuns() throws {
        #expect(Record.content(Loud()) == #""[Loud]""#)
        #expect(try json(["a": Loud(), "b": [Loud()]] as [String: Any]) == ["a": "[Loud]", "b": ["[Loud]"]] as NSDictionary)
        #expect(try json([Loud(): 1]) == ["[Loud]": "[hidden]"] as NSDictionary)
        #expect(Loud.calls.withLock { $0 } == 0)
        #expect(Record.content(Data("sEcReT-value".utf8)) == #""[Data]""#)
        #expect(Record.content(URL(string: "https://example.com/?token=sEcReT-value")!) == #""[URL]""#)
        #expect(Record.content(Secret("sEcReT-value")) == #""[Secret]""#)
        #expect(Record.content(OdinError(status: 400, message: "sEcReT-value")) == #""[OdinError]""#)
        #expect(Record.content(("password", "sEcReT-value"))?.contains("sEcReT") == false)
        #expect(Record.content({ "sEcReT-value" })?.contains("sEcReT") == false)
    }

    @Test func aCircleAndADeepValueEnd() async throws {
        let round = Box<String>()
        // Such a value never stands inside `#expect`: the test library would follow the circle when it fails.
        let node = Node()
        node.next = node
        let one = Record.content([node])
        node.next = nil
        #expect(one == #"["[Node]"]"#)

        // On a stack that holds as many levels as a side may have values. Without its bound on the depth the walk ends there,
        // and the test fails instead of the run.
        let wide = Thread {
            let circle = NSMutableArray()
            circle.add(circle)
            round.add(Record.content(circle) ?? "")
            circle.removeAllObjects()
        }
        wide.stackSize = 1 << 29
        wide.start()
        try await until { !round.values.isEmpty }
        let text = round.values[0], size = text.utf8.count
        let ends = text.hasSuffix(String(repeating: "]", count: 50)) && text.contains("[more]")
        #expect(ends && size < 200)
    }

    /// Counted where the walk goes, and at far fewer levels than a stack holds.
    @Test func theWalkEndsAtFiftyLevels() throws {
        let seen = OSAllocatedUnfairLock(initialState: 0)
        let counted = Record.content(Level(number: 1, seen: seen)) ?? "", levels = seen.withLock { $0 }
        #expect(levels == 51 && counted.contains("[more]") && !counted.contains("bottom"))

        var deep: Any = "bottom"
        for _ in 0..<200 { deep = [deep] }
        let text = Record.content(deep) ?? ""
        #expect(text.contains("[more]") && !text.contains("bottom") && text.utf8.count < 200)
        #expect((try? JSONSerialization.jsonObject(with: Data(text.utf8))) is NSArray)
    }

    /// Each has a bound in bytes and in values, and what is cut is still JSON.
    @Test func aHugeValueIsCut() throws {
        let long = String(repeating: "é", count: 3 << 20)
        // Only numbers stand inside `#expect`, so that a failure prints nothing large.
        let cut = Record.content(long) ?? ""
        let size = cut.utf8.count, same = cut.allSatisfy { $0 == "é" }
        #expect(size <= Record.mostBytes && size > Record.mostBytes - 4 && same)
        for value in [[long, long], ["a": long], [String(repeating: "\u{1}", count: 3 << 20)], Array(repeating: String(repeating: "x", count: 1000), count: 100_000)] as [Any] {
            let data = Data((Record.content(value) ?? "").utf8)
            // The server must see that it is cut: it keeps 16 KiB less than 1 MiB.
            let size = data.count, whole = (try? JSONSerialization.jsonObject(with: data)) != nil
            #expect(size <= Record.mostBytes && size > Record.mostBytes - 10_000 && whole)
        }
        func read(_ value: Any) -> Any? { try? JSONSerialization.jsonObject(with: Data((Record.content(value) ?? "").utf8)) }
        let many = read(Array(repeating: 1, count: 50_000_000)) as? [Any] ?? []
        let count = many.count, last = many.last as? String
        #expect(count > Record.mostValues - 10 && count <= Record.mostValues && last == "[more]")
        let wide = read(Dictionary(uniqueKeysWithValues: (0..<100_000).map { ($0, $0) })) as? [String: Any] ?? [:]
        let fields = wide.count, mark = wide["[more]"] as? String
        #expect(fields > 1000 && fields <= Record.mostValues && mark == "[more]")
    }

    /// The walk takes only what it writes: a list that is never made whole is not made whole here either.
    @Test func onlyWhatIsWrittenIsAskedFor() {
        let taken = OSAllocatedUnfairLock(initialState: 0)
        var writer = Writer()
        writer.list((0..<1_000_000_000).lazy.map { number in
            taken.withLock { $0 += 1 }
            return number
        })
        let asked = taken.withLock { $0 }
        #expect(asked > 1000 && asked <= Record.mostValues)
    }

    @Test(arguments: ["authorization", "Authorization", "PROXY-AUTHORIZATION", "api_key", "apiKey", "API-KEY", "apikey", "x-api-key", "password", "passwd", "Pass_Word",
                      "userPassword", "token", "access_token", "accessToken", "ACCESS_TOKEN", "idtoken", "refreshToken", "cookie", "Set-Cookie", "cookies", "client_secret",
                      "clientSecret", "credentials", "privateKey", "jwt", "bearer", "pin", "otp", "signature", "auth", "to\u{212A}en", "key", "KEY1", "XAuth"])
    func theNameOfASecretIsKnown(_ name: String) throws {
        #expect(Record.isSecret(name))
        #expect(try json([name: "sEcReT"]) == [name: "[hidden]"] as NSDictionary)
        #expect(try json(["a": [[name: ["b": "sEcReT"]]]]) == ["a": [[name: "[hidden]"]]] as NSDictionary)
    }

    @Test(arguments: ["author", "keyboard", "monkey", "spinner", "authority", "name", "input_text", "compass", "option", "", "é"])
    func otherNamesAreNotSecret(_ name: String) throws {
        #expect(!Record.isSecret(name))
        #expect(try json([name: "x"]) == [name: "x"] as NSDictionary)
    }

    @Test func pairsAndListsOfNamesAndValuesAreHidden() throws {
        #expect(try json([["name": "Authorization", "value": "sEcReT"], ["key": "api_key", "Value": "sEcReT"], ["header": "cookie", "values": "sEcReT"], ["name": "a", "value": "b"]])
            == [["name": "Authorization", "value": "[hidden]"], ["key": "[hidden]", "Value": "[hidden]"], ["header": "cookie", "values": "[hidden]"],
                ["name": "a", "value": "b"]] as NSArray)
        #expect(try json(["a", "authorization", "sEcReT", "b", "--password", "sEcReT", "Cookie:", "sEcReT", "c"])
            == ["a", "authorization", "[hidden]", "b", "--password", "[hidden]", "Cookie:", "[hidden]", "c"] as NSArray)
        #expect(try json([["token", "sEcReT"], ["a", "b"]]) == [["token", "[hidden]"], ["a", "b"]] as NSArray)
        #expect(try json(["token", ["deep": "sEcReT"]] as [Any]) == ["token", "[hidden]"] as NSArray)
        #expect(try json(JSONValue.object(["name": .string("token"), "value": .string("sEcReT"), "list": .array([.string("pin"), .integer(1234)])]))
            == ["name": "token", "value": "[hidden]", "list": ["pin", "[hidden]"]] as NSDictionary)
        #expect(try json(["name": "token", "value": "sEcReT"] as NSDictionary) == ["name": "token", "value": "[hidden]"] as NSDictionary)
        #expect(try json(["name": "token", "value": "sEcReT"] as KeyValuePairs) == ["name": "token", "value": "[hidden]"] as NSDictionary)
        // The count of tokens is no secret. A name that cannot be read whole, or not at all, could be the name of one.
        #expect(try json(["max_tokens": 5, "tokens": "sEcReT"] as [String: Any]) == ["max_tokens": 5, "tokens": "[hidden]"] as NSDictionary)
        #expect(try !#require(Record.content([String(repeating: "a", count: 201) + "password": "sEcReT"])).contains("sEcReT"))
        #expect(try json([Field.password: "sEcReT"]) == ["[Field]": "[hidden]"] as NSDictionary)
        #expect(try json([AnyHashable("password"): "sEcReT"]) == ["password": "[hidden]"] as NSDictionary)
    }

    /// The cases of `test_a_secret_beside_its_name_is_hidden` in odin-python, so that the libraries hide the same things.
    /// Bytes are `Data` here, and a tuple is a list.
    @Test func aSecretBesideItsNameIsHidden() throws {
        let s = "sEcReT", hidden = "[hidden]"
        func check(_ value: Any, _ seen: NSObject, _ at: SourceLocation = #_sourceLocation) throws { #expect(try json(value) == seen, sourceLocation: at) }
        // One header, variable or field as a pair with names for its two halves, in any order.
        try check(["name": "authorization", "value": s], ["name": "authorization", "value": hidden] as NSDictionary)
        try check(["value": s, "name": "DB_PASSWORD"], ["value": hidden, "name": "DB_PASSWORD"] as NSDictionary)
        try check(["Key": "x-api-key", "Value": s], ["Key": hidden, "Value": hidden] as NSDictionary)
        try check(["key": "session-token", "value": s], ["key": hidden, "value": hidden] as NSDictionary)
        try check(["header": "Cookie", "values": [s]] as [String: Any], ["header": "Cookie", "values": hidden] as NSDictionary)
        let long = String(repeating: "k", count: 300)
        try check(["name": long, "value": s], ["name": long, "value": hidden] as NSDictionary)
        try check(["name": "city", "value": "Oslo"], ["name": "city", "value": "Oslo"] as NSDictionary)
        try check(["name": "max_tokens", "value": 5] as [String: Any], ["name": "max_tokens", "value": 5] as NSDictionary)
        try check(["name": "max_tokens", "value": s], ["name": "max_tokens", "value": hidden] as NSDictionary)
        try check(["name": 5, "value": "Oslo"] as [String: Any], ["name": 5, "value": "Oslo"] as NSDictionary)
        // A list where names and values take turns.
        try check(["Authorization", s], ["Authorization", hidden] as NSArray)
        try check([["Accept", "json"], ["X-Api-Key", s]], [["Accept", "json"], ["X-Api-Key", hidden]] as NSArray)
        try check([["cookie", [s, s]], ["a", "b"]] as [[Any]], [["cookie", hidden], ["a", "b"]] as NSArray)
        try check(["Host", "h", "Authorization", s, "Accept", "b"], ["Host", "h", "Authorization", hidden, "Accept", "b"] as NSArray)
        // What was hidden is not the name of the next one, and a sentence is no name.
        try check(["token", "password", "b"], ["token", hidden, "b"] as NSArray)
        try check(["give me the key", "Oslo"], ["give me the key", "Oslo"] as NSArray)
        // Names in other letters, as bytes, or with the colon of a header.
        try check(["Header": "Authorization", "Value": s], ["Header": "Authorization", "Value": hidden] as NSDictionary)
        try check(["NAME": "Cookie", "VALUES": [s]] as [String: Any], ["NAME": "Cookie", "VALUES": hidden] as NSDictionary)
        try check([Data("password".utf8): s], ["[Data]": hidden] as NSDictionary)
        try check([Data("value".utf8): s], ["[Data]": hidden] as NSDictionary)
        try check(["name": Data("authorization".utf8), "value": s] as [String: Any], ["name": "[Data]", "value": hidden] as NSDictionary)
        try check([Data("Authorization".utf8), s] as [Any], ["[Data]", hidden] as NSArray)
        for name in ["Authorization:", "Cookie : ", "--api-key=", "x-installation-of-the-customer-access-token", "key-" + String(repeating: "x", count: 60)] {
            try check([name, s], [name, hidden] as NSArray)
        }
        try check(["env": [["name": "HOME", "value": "/"], ["name": "API_KEY", "value": s]]],
                  ["env": [["name": "HOME", "value": "/"], ["name": "API_KEY", "value": hidden]]] as NSDictionary)
    }

    /// The names of a pair and of a secret, in whatever letters and with whatever marks they are written.
    @Test func thePartsOfAPairAreKnownInEveryWriting() throws {
        for (name, value) in [("name", "value"), ("NAME", "VALUE"), ("Key", "VALUES"), ("KEY", "value"), ("HEADER", "Value"), ("k", "v"), ("K", "V"), (" name ", "value\t"),
                              ("-name", "_value"), ("na-me", "va_lue")] {
            for secret in ["API_KEY", "Authorization", " password ", "pass-word", "PASS_WORD", "to-ken", "ToKen", "p_i_n", "db_ToKen", "ToKen_db"] {
                let seen = try #require(try json([name: secret, value: "sEcReT"]) as? [String: Any])
                #expect(seen[value] as? String == "[hidden]", "\(name) \(value) \(secret)")
            }
            #expect(try json([name: "city", value: "Oslo"]) as? NSDictionary == [name: Record.isSecret(name) ? "[hidden]" : "city", value: "Oslo"] as NSDictionary)
        }
        #expect(Record.pairs(["k": "api_key", "v": "sEcReT"]) == ["k": "api_key", "v": "[hidden]"])
    }

    @Test func aNameInAListHidesWhatStandsBesideIt() throws {
        func check(_ list: [String], _ seen: [String], _ at: SourceLocation = #_sourceLocation) throws {
            #expect(try json(list) == seen as NSArray, sourceLocation: at)
            #expect(try json(list.map { $0[...] }) == seen as NSArray, sourceLocation: at)
            #expect(try json(JSONValue.array(list.map { .string($0) })) == seen as NSArray, sourceLocation: at)
            #expect(try json(list as NSArray) == seen as NSArray, sourceLocation: at)
        }
        for name in ["Authorization: ", "--password=", " password", "password ", "-p-i-n", "API_KEY =", "\tcookie:\n", "--PASSWORD"] {
            try check(["a", name, "sEcReT", "b"], ["a", name, "[hidden]", "b"])
        }
        // The name and the value in one text.
        for (name, value) in [("--password=", "sEcReT"), ("Authorization: ", "Bearer sEcReT"), ("API_KEY=", "a=b:c"), (" cookie : ", "a=b; c=d"), ("--header=Authorization: ", "sEcReT"),
                              ("-HAuthorization:", "sEcReT")] {
            try check(["-e", name + value, "b"], ["-e", name + "[hidden]", "b"])
        }
        // It hides its own value, and not the next one.
        try check(["--password=sEcReT", "Oslo"], ["--password=[hidden]", "Oslo"])
        for text in ["city=Oslo", "Accept: json", "The key: it is under the mat", "https://example.com/a?b=c", "max: 5", "=", ":", "= x"] { try check([text, "b"], [text, "b"]) }
        // A text that is no part of a list is not looked into.
        #expect(Record.content("--password=x") == "--password=x")
    }

    /// Every kind of text that can be the name of an entry.
    @Test func everyKindOfKeyIsRead() throws {
        let s = "sEcReT", seen = ["name": "token", "value": "[hidden]"] as NSDictionary
        #expect(try json(["name"[...]: "token", "value"[...]: s] as [Substring: String]) == seen)
        #expect(try json([JSONValue.string("name"): "token", .string("value"): s]) == seen)
        #expect(try json([NSString("name"): "token", NSString("value"): s]) == seen)
        #expect(try json([AnyHashable("name"): "token"[...], AnyHashable("value"[...]): s] as [AnyHashable: Any]) == seen)
        #expect(try json([Optional("name"): "token", Optional("value"): s]) == seen)
        #expect(try json([AnyHashable(JSONValue.string("name")): JSONValue.string("token"), AnyHashable("value"): JSONValue.string(s)]) == seen)
        #expect(try json(["value"[...]: s, "NAME"[...]: "token"] as KeyValuePairs<Substring, String>) == ["value": "[hidden]", "NAME": "token"] as NSDictionary)
        #expect(try json(["password"[...]: s]) == ["password": "[hidden]"] as NSDictionary)
        #expect(try json(["NAME": "token", "VALUE": s] as NSDictionary) == ["NAME": "token", "VALUE": "[hidden]"] as NSDictionary)
    }

    /// The name may stand behind the last entry that is read.
    @Test func aPairThatIsNotReadWholeHidesItsValue() {
        let many = [("value", "sEcReT")] + (0..<Record.mostValues + 5).map { ("a\($0)", "x") } + [("name", "authorization")]
        var writer = Writer()
        writer.object(many.lazy.map { ($0.0 as Any, $0.1 as Any) })
        let shows = writer.text.contains("sEcReT")
        #expect(!shows)
    }

    @Test func tagsAndMetaAreMadeToFit() {
        let made = Record.pairs(["ok": "1", "Bad": "x", "a-b": "x", "": "x", String(repeating: "a", count: 33): "x", "long": String(repeating: "é", count: 300), "api_key": "sEcReT"])
        #expect(made == ["ok": "1", "long": String(repeating: "é", count: 256), "api_key": "[hidden]"])
        #expect(Record.pairs(["name": "authorization", "value": "sEcReT"]) == ["name": "authorization", "value": "[hidden]"])
        let many = Dictionary(uniqueKeysWithValues: (10..<100).map { ("n\($0)", "x") })
        #expect(Record.pairs(many).keys.sorted() == (10..<26).map { "n\($0)" })
        #expect(Record.label(String(repeating: "🎈", count: 300), 200).unicodeScalars.count == 200)
    }
}
