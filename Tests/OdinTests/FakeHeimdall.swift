import Foundation
import os
@testable import Odin

/// What the fake installation puts into its next tokens, and how it behaves.
struct Behaviour: Sendable {
    var audience: JSONValue = .array([.string("odin"), .string("cli_app")])
    var subject = "usr_1"
    /// Fields of the identity token that differ from the right ones. Null leaves one out.
    var identity: [String: JSONValue] = [:]
    var withIdentity = true
    var life = 600
    /// The `sub` of userinfo.
    var userinfo = "usr_1"
    /// Answers of the token route that come before the good ones: a status, a body and a Retry-After.
    var failures: [(status: Int, body: String, after: String?)] = []
    /// The passkey options.
    var party = "127.0.0.1"
    /// A renewal waits for it before it answers.
    var hold: Signal?
    /// A renewal is done, and its answer waits for this.
    var holdAnswer: Signal?
    /// The revoke route closes the connection without an answer.
    var revokeFails = false
    /// The access token in place of a good one.
    var access: String?
    /// The product route waits for it before it looks at the token.
    var slow: Signal?
    /// Answers of the product route that come before the good ones.
    var productFailures: [Int] = []
    /// The state of a direct sign-in after the second factor.
    var afterSecondFactor = "verify_email"
    /// Answers to a new password that come before the good ones: a status, a code and the details.
    var newPasswordFailures: [(status: Int, code: String, details: String)] = []
    /// The end of a direct sign-in waits for it before it answers.
    var finishHold: Signal?
    /// Answers of the end of a direct sign-in that come before the good ones: a status, or 0 for a broken connection, a
    /// code and a Retry-After.
    var finishFailures: [(status: Int, code: String, after: String?)] = []
    /// Answers of the routes for spans and scores that come before the good ones: a status, or 0 for a broken
    /// connection, a body and a Retry-After.
    var saga: [(status: Int, body: String, after: String?)] = []
    /// The routes for spans and scores wait for it before they answer.
    var sagaHold: Signal?
    /// The status of an answer to a score.
    var scored = 202
    /// Answers of the deletion of the account that come before the good one: a status, or 0 for a connection that breaks
    /// after the account was deleted, and the reason of a refusal.
    var deleteFailures: [(status: Int, reason: String)] = []
    /// The deletion is done, and its answer waits for this.
    var deleteHold: Signal?
}

func jwt(_ claims: [String: JSONValue]) -> String {
    let data = (try? JSONEncoder().encode(claims.filter { $0.value != .null })) ?? Data()
    return Data(#"{"alg":"ES256"}"#.utf8).base64url + "." + data.base64url + ".c2ln"
}

/// A server on the loopback address with the routes of Heimdall that a sign-in uses, and one product route, `/x`.
final class FakeHeimdall: Sendable {
    private struct State {
        var behaviour = Behaviour()
        var number = 0
        var pending: [String: String] = [:]
        var valid: Set<String> = []
        var revoked: [String] = []
        var refresh: String?
        /// Access tokens of a deleted account. Heimdall takes them for some seconds more, but finds no session for them.
        var ended: Set<String> = []
    }
    private let state: OSAllocatedUnfairLock<State>
    let listener: Listener
    let time = FakeTime()
    let store = MemoryStore()
    var url: URL { listener.url }

    init(_ change: (inout Behaviour) -> Void = { _ in }) throws {
        var first = State()
        change(&first.behaviour)
        let state = OSAllocatedUnfairLock(initialState: first)
        self.state = state
        listener = try Listener { request, wire, _ in Self.answer(state, request, wire) }
    }

    func change(_ change: @Sendable (inout Behaviour) -> Void) { state.withLock { change(&$0.behaviour) } }
    /// The refresh tokens that were revoked.
    var revoked: [String] { state.withLock { $0.revoked } }
    /// The refresh token that was given last.
    var refresh: String? { state.withLock { $0.refresh } }
    /// The product route refuses every token it knows.
    func expire() { state.withLock { $0.valid = [] } }
    func requests(_ path: String) -> [Received] { listener.requests.filter { $0.path == path } }
    /// The requests for a renewal.
    var renewals: [Received] { requests("/heimdall/token").filter { $0.form["grant_type"] == "refresh_token" } }
    /// What the app keeps, or nil.
    var kept: Kept? { store.read("cli_app@\(url.absoluteString)").flatMap { Kept($0) } }

    func client(web: (any WebSignIn)? = nil, sheet: any PasskeySheet = FakeSheet { _, _ in throw CancellationError() },
                store: (any TokenStore)? = nil, scopes: [String] = []) throws -> OdinClient {
        try OdinTests.client(url, time: time, store: store ?? self.store, web: web ?? browser(), sheet: sheet, scopes: scopes)
    }

    /// A browser that signs in and comes back.
    func browser(_ back: @escaping @Sendable (_ code: String, _ state: String) -> String = { "com.example.app:/callback?code=\($0)&state=\($1)" }) -> FakeWeb {
        FakeWeb { [state] address, _ in
            let items = URLComponents(url: address, resolvingAgainstBaseURL: false)?.queryItems ?? []
            let ask = Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { "\($0),\($1)" })
            let code = state.withLock { state in
                state.number += 1
                state.pending["code\(state.number)"] = ask["nonce"]
                return "code\(state.number)"
            }
            return URL(string: back(code, ask["state"] ?? ""))!
        }
    }

    private static func tokens(_ state: inout State, _ issuer: String, nonce: String?) -> String {
        state.number += 1
        let b = state.behaviour, now = FakeTime.start.timeIntervalSince1970
        let access = b.access ?? jwt(["aud": b.audience, "sub": .string(b.subject), "groups": .array([.string("grp_1")]),
                                      "attrs": .object(["team": .string("a")]), "n": .integer(state.number)])
        let refresh = "refresh\(state.number)"
        state.valid.insert(access)
        state.refresh = refresh
        var fields: [String: JSONValue] = ["access_token": .string(access), "token_type": .string("Bearer"), "expires_in": .integer(b.life),
                                           "refresh_token": .string(refresh)]
        if let nonce, b.withIdentity {
            let right: [String: JSONValue] = ["iss": .string(issuer), "aud": .string("cli_app"), "sub": .string(b.subject), "nonce": .string(nonce),
                                              "exp": .integer(Int(now) + 600), "name": .string("Ada")]
            fields["id_token"] = .string(jwt(right.merging(b.identity) { $1 }))
        }
        return String(decoding: (try? JSONEncoder().encode(fields)) ?? Data(), as: UTF8.self)
    }

    private static func transaction(_ step: String, secret: Bool = false) -> String {
        #"{"transaction":"txn_1","mode":"direct","state":"\#(step)",\#(secret ? #""transaction_secret":"the-secret","# : "")"ways":{"password":true,"email_code":true,"passkey":true,"providers":[{"id":"idp_1","name":"Apple","kind":"apple"}]},"client":{"id":"cli_app","name":"App"},"registration":"closed","scopes":[]}"#
    }

    private static func answer(_ state: OSAllocatedUnfairLock<State>, _ request: Received, _ wire: Wire) {
        let form = request.form
        let issuer = "http://\(request.headers["host"] ?? "")/heimdall"
        let bearer = request.headers["authorization"]?.replacingOccurrences(of: "Bearer ", with: "")
        let secret = (try? JSONDecoder().decode([String: JSONValue].self, from: request.body))?["transaction_secret"]?.string
        if request.path.hasPrefix("/heimdall/v1/signin/"), !request.path.hasSuffix("/start"), secret != "the-secret" {
            wire.answer(410, error("transaction_expired"))
            return
        }
        switch request.path {
        case "/heimdall/token":
            if form["grant_type"] == "refresh_token" { state.withLock { $0.behaviour.hold }?.block() }
            let failed = state.withLock { $0.behaviour.failures.isEmpty ? nil : $0.behaviour.failures.removeFirst() }
            if let failed {
                wire.answer(failed.status, failed.body, failed.after.map { ["Retry-After": $0] } ?? [:])
                return
            }
            let body: String? = state.withLock { state in
                if form["grant_type"] == "authorization_code" {
                    guard let nonce = state.pending.removeValue(forKey: form["code"] ?? ""), (form["code_verifier"] ?? "").count == 43 else { return nil }
                    return tokens(&state, issuer, nonce: nonce)
                }
                // Each refresh token works once.
                guard form["refresh_token"] == state.refresh else { return nil }
                return tokens(&state, issuer, nonce: nil)
            }
            if form["grant_type"] == "refresh_token" { state.withLock { $0.behaviour.holdAnswer }?.block() }
            if let body { wire.answer(200, body) } else { wire.answer(400, #"{"error":"invalid_grant","error_description":"x"}"#) }
        case "/heimdall/revoke":
            state.withLock { state in
                state.revoked.append(form["token"] ?? "")
                if form["token"] == state.refresh { state.refresh = nil }
            }
            if state.withLock({ $0.behaviour.revokeFails }) { wire.close() } else { wire.answer(200) }
        case "/heimdall/userinfo": wire.answer(200, #"{"sub":"\#(state.withLock { $0.behaviour.userinfo })","name":"Ada"}"#)
        case "/heimdall/v1/signin/start": wire.answer(200, transaction("first_factor", secret: true))
        case "/heimdall/v1/signin/password": wire.answer(200, transaction("second_factor"))
        case "/heimdall/v1/signin/totp": wire.answer(200, transaction(state.withLock { $0.behaviour.afterSecondFactor }))
        case "/heimdall/v1/signin/new-password":
            if let failed = state.withLock({ $0.behaviour.newPasswordFailures.isEmpty ? nil : $0.behaviour.newPasswordFailures.removeFirst() }) {
                wire.answer(failed.status, #"{"error":{"code":"\#(failed.code)","message":"no","request_id":"req_1","details":\#(failed.details)}}"#)
                return
            }
            wire.answer(200, transaction("verify_email"))
        case "/heimdall/v1/signin/transaction", "/heimdall/v1/signin/passkey/verify", "/heimdall/v1/signin/email-code/verify":
            wire.answer(200, transaction("ready"))
        case "/heimdall/v1/signin/email-code/send": wire.answer(204)
        case "/heimdall/v1/signin/passkey/options":
            let party = state.withLock { $0.behaviour.party }
            wire.answer(200, #"{"publicKey":{"challenge":"\#(Data(repeating: 9, count: 32).base64url)","rpId":"\#(party)","userVerification":"required"}}"#)
        case "/heimdall/v1/signin/finish":
            state.withLock { $0.behaviour.finishHold }?.block()
            if let failed = state.withLock({ $0.behaviour.finishFailures.isEmpty ? nil : $0.behaviour.finishFailures.removeFirst() }) {
                if failed.status == 0 { wire.close() } else { wire.answer(failed.status, error(failed.code), failed.after.map { ["Retry-After": $0] } ?? [:]) }
                return
            }
            wire.answer(200, state.withLock { tokens(&$0, issuer, nonce: nil) })
        case "/heimdall/v1/me" where request.method == "DELETE":
            if let bearer, state.withLock({ $0.ended.contains(bearer) }) {
                wire.answer(403, error("forbidden"))
                return
            }
            guard let bearer, state.withLock({ $0.valid.contains(bearer) }) else {
                wire.answer(401, error("invalid_token"))
                return
            }
            let failed = state.withLock { $0.behaviour.deleteFailures.isEmpty ? nil : $0.behaviour.deleteFailures.removeFirst() }
            if let failed, failed.status != 0 {
                let details = failed.reason.isEmpty ? "{}" : #"{"reason":"\#(failed.reason)"}"#
                wire.answer(failed.status, #"{"error":{"code":"forbidden","message":"no","request_id":"req_1","details":\#(details)}}"#)
                return
            }
            // Every session of the account ends with it.
            state.withLock { state in
                state.ended = state.valid
                state.valid = []
                state.refresh = nil
            }
            state.withLock { $0.behaviour.deleteHold }?.block()
            if failed != nil { wire.close() } else { wire.answer(204) }
        case "/x":
            state.withLock { $0.behaviour.slow }?.block()
            if let failed = state.withLock({ $0.behaviour.productFailures.isEmpty ? nil : $0.behaviour.productFailures.removeFirst() }) {
                wire.answer(failed)
            } else if let bearer, state.withLock({ $0.valid.contains(bearer) }) { wire.answer(200, "{}") } else {
                wire.answer(401, error(bearer == nil ? "missing_credentials" : "invalid_token", "refused \(bearer ?? "")"))
            }
        case "/saga/v1/spans", "/saga/v1/scores":
            state.withLock { $0.behaviour.sagaHold }?.block()
            let what = request.path == "/saga/v1/spans" ? "spans" : "scores"
            let count = (try? JSONDecoder().decode([String: JSONValue].self, from: request.body))?[what]?.array?.count ?? 0
            if let failed = state.withLock({ $0.behaviour.saga.isEmpty ? nil : $0.behaviour.saga.removeFirst() }) {
                if failed.status == 0 { wire.close() } else { wire.answer(failed.status, failed.body, failed.after.map { ["Retry-After": $0] } ?? [:]) }
            } else if bearer == nil || !state.withLock({ $0.valid.contains(bearer ?? "") }) {
                wire.answer(401, error("invalid_token"))
            } else if what == "spans" { wire.answer(202, #"{"accepted":\#(count)}"#) } else {
                wire.answer(state.withLock { $0.behaviour.scored }, #"{"ids":["scr_1"]}"#)
            }
        case _ where request.path.hasPrefix("/huginn/"):
            if request.headers["accept"] == "text/event-stream" {
                wire.begin("text/event-stream")
                wire.chunk("data: one\n\n")
                wire.chunk("data: [DONE]\n\n")
                wire.finish()
            } else { wire.answer(200, "{}") }
        default: wire.answer(404, error("not_found"))
        }
    }
}
