import Foundation
import Testing
@testable import Odin

/// The list of the collections. One is damaged, and two have names that look the same and are not.
let collections = #"{"collections":[{"path":"broken","damaged":true,"segments":1,"bytes":1},"#
    + [("col_1", "docs"), ("col_2", "caf\u{E9}"), ("col_3", "cafe\u{301}")].map { info($0, $1) }.joined(separator: ",") + "]}"

private func info(_ id: String, _ path: String) -> String {
    #"{"id":"\#(id)","path":"\#(path)","dimension":2,"distance":"cosine","embed":false,"segments":0,"bytes":0}"#
}

private func object(_ text: String) -> NSObject? { try? JSONSerialization.jsonObject(with: Data(text.utf8)) as? NSObject }

/// Tables and collections of a space.
@Suite(.timeLimit(.minutes(5))) struct DataTests {
    // MARK: tables

    @Test func valuesGoAsParameters() async throws {
        let server = try Listener { _, wire, _ in
            wire.answer(200, #"{"columns":["a","b"],"rows":[[1,null],[2.5,"x"],["9223372036854775807",{"$blob":"AP8="}],[-3,"Infinity"]],"truncated":true,"version":4}"#)
        }
        let table = space(server).table("a b.db")
        let rows = try await table.query("select ? -- '", [.null, 9_007_199_254_740_993, 2.5, "'; drop table t; --", .blob(Data([0, 255])), true], version: 2)
        #expect(rows.columns == ["a", "b"] && rows.truncated && rows.version == 4)
        #expect(rows.rows == [[1, .null], [2.5, "x"], ["9223372036854775807", .blob(Data([0, 255]))], [-3, "Infinity"]])
        #expect(rows.rows[0][0].int == 1 && rows.rows[0][0].double == 1 && rows.rows[1][0].int == nil && rows.rows[1][0].double == 2.5)
        #expect(rows.rows[1][1].text == "x" && rows.rows[2][1].data == Data([0, 255]))
        let request = try #require(server.requests.first)
        #expect(request.method == "POST" && request.path == "/muninn/v1/spaces/me/sql/query")
        #expect(request.json == object(#"{"file":"path:a b.db","sql":"select ? -- '","version":2,"params":[null,9007199254740993,2.5,"'; drop table t; --",{"$blob":"AP8="},1]}"#))
        #expect(request.text.contains("9007199254740993"))
    }

    @Test func statementsRunInOneRequest() async throws {
        let server = try Listener { request, wire, index in
            if index == 0 { return wire.reply(503) }
            if request.path.hasSuffix("/schema") { return wire.reply(200, #"{"tables":[],"user_version":0}"#) }
            wire.answer(200, request.path.hasSuffix("/create") ? written : #"{"version":5,"commit":9,"changed":2}"#)
        }
        let table = space(server).table("t.db")
        #expect(try await table.exec(base: 4, ["delete from t", SQLStatement("insert into t values (?)", [1])]).version == 5)
        #expect(try await table.create(["create table t (a)"]).commit == 9)
        _ = try await table.create()
        #expect(try await table.schema(version: 3).tables.isEmpty)
        let requests = server.requests
        #expect(requests.count == 5 && requests[0].headers["idempotency-key"] == requests[1].headers["idempotency-key"])
        #expect(requests[1].json == object(#"{"file":"path:t.db","base":4,"statements":[{"sql":"delete from t"},{"sql":"insert into t values (?)","params":[1]}]}"#))
        #expect(requests[2].json == object(#"{"path":"t.db","statements":[{"sql":"create table t (a)"}]}"#))
        #expect(requests[3].json == object(#"{"path":"t.db"}"#))
        #expect(requests[4].query.contains(URLQueryItem(name: "file", value: "path:t.db")) && requests[4].query.contains(URLQueryItem(name: "version", value: "3")))
    }

    @Test func aQuestionIsAskedOnce() async throws {
        let server = try Listener { _, wire, _ in wire.answer(503) }
        #expect(await failure { try await space(server).table("t.db").query("select 1") }?.status == 503)
        #expect(server.requests.count == 1)
    }

    @Test func whatATableCannotTakeIsNotSent() async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, "{}") }
        let table = space(server).table("t.db"), long = String(repeating: "x", count: 102_401)
        let calls: [() async throws -> Void] = [
            { _ = try await table.query("select ?", [.number(.nan)]) }, { _ = try await table.query("select ?", [.number(.infinity)]) },
            { _ = try await table.query("select 1", Array(repeating: 1, count: 1001)) }, { _ = try await table.query(long) },
            { _ = try await table.exec(base: 1, []) }, { _ = try await table.exec(base: 1, Array(repeating: "x", count: 101)) },
            { _ = try await table.exec(base: 1, [SQLStatement(long)]) }, { _ = try await table.create([SQLStatement("x", [.number(-.infinity)])]) },
        ]
        for (index, call) in calls.enumerated() { #expect(await failure(call)?.reason == .invalidUse, "call \(index)") }
        #expect(server.requests.isEmpty)
    }

    /// A row of another width, a value that is none, and a nesting that could use up the stack.
    @Test(arguments: ["[[1]]", "[[1,2,3]]", "[[1,{\"$blob\":\"%\"}]]", "[[1,{\"a\":1}]]", "[[1,true]]",
                      "[[1,\(String(repeating: "[", count: 5000))\(String(repeating: "]", count: 5000))]]", "[\(Array(repeating: "[1,2]", count: 10_001).joined(separator: ","))]"])
    func rowsThatAreNoneAreRefused(_ rows: String) async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, #"{"columns":["a","b"],"rows":\#(rows),"truncated":false,"version":1}"#) }
        #expect(await failure { try await space(server).table("t.db").query("select 1") }?.reason == .unexpectedAnswer)
    }

    // MARK: collections

    @Test func aCollectionIsFoundByItsPath() async throws {
        let server = try Listener { request, wire, _ in wire.answer(200, request.path.hasSuffix("/collections") ? collections : info("x", "y")) }
        let space = space(server), docs = space.collection("docs")
        #expect(try await docs.info().id == "x")
        _ = try await docs.info()
        // By its bytes: the two look the same.
        _ = try await space.collection("cafe\u{301}").info()
        _ = try await space.collection("caf\u{E9}").info()
        let base = "/muninn/v1/spaces/me/collections"
        #expect(server.requests.map(\.path) == [base, base + "/col_1", base + "/col_1", base, base + "/col_3", base, base + "/col_2"])
        for path in ["none", "broken"] {
            let found = await failure { try await space.collection(path).info() }
            #expect(found?.code == "file_not_found" && found?.status == 404)
        }
    }

    @Test func aCollectionThatWasMadeAgainIsFoundAgain() async throws {
        let server = try Listener { request, wire, index in
            if request.path.hasSuffix("/collections") { return wire.reply(200, collections) }
            if index == 1 { wire.answer(404, error("file_not_found")) } else { wire.answer(200, info("x", "y")) }
        }
        let docs = space(server).collection("docs")
        #expect(await failure { try await docs.info() }?.status == 404)
        _ = try await docs.info()
        #expect(server.requests.count == 4)
    }

    /// The id that one user's space gave is not used for the next user.
    @Test func theIdOfOneUserIsNotTheNextOnes() async throws {
        let users = Users()
        let server = try Listener { request, wire, _ in wire.answer(200, request.path.hasSuffix("/collections") ? collections : info("x", "y")) }
        let docs = space(server, users).collection("docs")
        _ = try await docs.info()
        users.next()
        _ = try await docs.info()
        #expect(server.requests.map { $0.headers["authorization"] } == ["Bearer user-1", "Bearer user-1", "Bearer user-2", "Bearer user-2"])
        #expect(server.requests[2].path.hasSuffix("/collections"))
    }

    @Test func itemsGoInAndAreFound() async throws {
        let server = try Listener { request, wire, _ in
            switch (request.method, request.path.split(separator: "/").last) {
            case ("GET", _): wire.answer(200, collections)
            case ("POST", "collections"): wire.answer(201, info("col_9", "docs"))
            case ("POST", "items"): wire.answer(200, #"{"commit":3,"items":1}"#)
            case ("POST", _): wire.answer(200, #"{"commit":3,"items":[{"id":"a","distance":0.5,"text":null,"tags":{"n":1,"s":"x","b":true}}]}"#)
            default: wire.answer(200, #"{"commit":4,"deleted":1}"#)
            }
        }
        let docs = space(server).collection("docs")
        #expect(try await docs.create(dimension: 2, distance: .l2).id == "col_9")
        #expect(try await docs.upsert([CollectionItem(id: "a", vector: [0.5, 1], text: "t", tags: ["n": 1, "s": "x", "b": true]), CollectionItem(id: "b", vector: [1, 2])]).items == 1)
        let hits = try await docs.query([1, 2], k: 5, filter: ["s": "x"])
        #expect(hits.map(\.id) == ["a"] && hits[0].distance == 0.5 && hits[0].text == nil && hits[0].tags == ["n": 1, "s": "x", "b": true])
        #expect(try await docs.deleteItems(ids: ["a"]).deleted == 1)
        _ = try await docs.deleteItems(filter: ["s": "x"])
        #expect(try await docs.delete() == 4)
        let requests = server.requests
        #expect(requests.map(\.method) == ["POST", "POST", "POST", "DELETE", "DELETE", "DELETE"])
        #expect(requests[0].json == object(#"{"path":"docs","dimension":2,"distance":"l2"}"#))
        #expect(requests[1].path == "/muninn/v1/spaces/me/collections/col_9/items")
        #expect(requests[1].json == object(#"{"items":[{"id":"a","vector":[0.5,1],"text":"t","tags":{"n":1,"s":"x","b":true}},{"id":"b","vector":[1,2]}]}"#))
        #expect(requests[2].json == object(#"{"vector":[1,2],"k":5,"filter":{"s":"x"}}"#))
        #expect(requests[3].json == object(#"{"ids":["a"]}"#) && requests[4].json == object(#"{"filter":{"s":"x"}}"#))
        #expect(requests[5].path == "/muninn/v1/spaces/me/collections/path%3Adocs")
    }

    @Test func whatACollectionCannotTakeIsNotSent() async throws {
        let server = try Listener { _, wire, _ in wire.answer(200, collections) }
        let docs = space(server).collection("docs"), item = CollectionItem(id: "a", vector: [1])
        let calls: [() async throws -> Void] = [
            { _ = try await docs.query([]) }, { _ = try await docs.query(Array(repeating: 1, count: 4097)) }, { _ = try await docs.query([.nan]) },
            { _ = try await docs.query([1e39]) }, { _ = try await docs.query([1], k: 0) }, { _ = try await docs.query([1], k: 101) },
            { _ = try await docs.query([1], filter: ["a": .null]) }, { _ = try await docs.query([1], filter: ["a": .number(.nan)]) },
            { _ = try await docs.query([1], filter: Dictionary(uniqueKeysWithValues: (0..<17).map { ("\($0)", 1) })) },
            { _ = try await docs.upsert([]) }, { _ = try await docs.upsert(Array(repeating: item, count: 501)) },
            { _ = try await docs.upsert([CollectionItem(id: "", vector: [1])]) }, { _ = try await docs.upsert([CollectionItem(id: "a", vector: [.infinity])]) },
            { _ = try await docs.upsert([CollectionItem(id: "a", vector: [1], tags: ["a": .array([])])]) },
            { _ = try await docs.deleteItems(ids: []) }, { _ = try await docs.deleteItems(ids: Array(repeating: "a", count: 501)) },
            // Every item has all of no tags.
            { _ = try await docs.deleteItems(filter: [:]) },
            { _ = try await docs.create(dimension: 0) }, { _ = try await docs.create(dimension: 4097) },
        ]
        for (index, call) in calls.enumerated() { #expect(await failure(call)?.reason == .invalidUse, "call \(index)") }
        #expect(server.requests.isEmpty)
    }

    @Test func moreItemsThanWereAskedForAreRefused() async throws {
        let server = try Listener { request, wire, _ in
            if request.method == "GET" { return wire.reply(200, collections) }
            wire.answer(200, #"{"commit":3,"items":[\#(["a", "b"].map { #"{"id":"\#($0)","distance":1,"text":null,"tags":{}}"# }.joined(separator: ","))]}"#)
        }
        #expect(await failure { try await space(server).collection("docs").query([1], k: 1) }?.reason == .unexpectedAnswer)
    }
}
