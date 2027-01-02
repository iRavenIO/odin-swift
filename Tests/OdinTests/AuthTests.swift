import CryptoKit
import Foundation
import os
import Testing
@testable import Odin

/// The sign-in, the renewal and the sign-out, against a fake Heimdall on the loopback address.
@Suite(.timeLimit(.minutes(5))) struct AuthTests {
    // MARK: the code flow

    @Test func theCodeFlowSignsIn() async throws {
        let heimdall = try FakeHeimdall()
        let visited = Box<URL>()
        let browser = heimdall.browser()
        let odin = try heimdall.client(web: FakeWeb { address, callback in
            visited.add(address)
            #expect(callback.absoluteString == "com.example.app:/callback")
            return try await browser.open(address, callback: callback)
        }, scopes: ["huginn.call", "openid"])
        let told = Box<User?>()
        await odin.auth.onChange { told.add($0) }
        #expect(odin.auth.user == nil)

        let user = try await odin.auth.signIn()
        #expect(user == User(id: "usr_1", name: "Ada", groups: ["grp_1"], attributes: ["team": .string("a")]))
        #expect(odin.auth.user == user)
        #expect(told.values == [user])
        #expect(try await odin.http.send(get).status == 200)

        let address = try #require(visited.values.first)
        #expect(address.path() == "/heimdall/authorize")
        let ask = Dictionary(uniqueKeysWithValues: (URLComponents(url: address, resolvingAgainstBaseURL: false)?.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        let form = try #require(heimdall.requests("/heimdall/token").first?.form)
        #expect(ask["client_id"] == "cli_app" && ask["redirect_uri"] == "com.example.app:/callback" && ask["response_type"] == "code")
        #expect(ask["scope"] == "openid profile email offline_access huginn.call")
        #expect(ask["code_challenge_method"] == "S256")
        #expect(ask["code_challenge"] == Data(SHA256.hash(data: Data((form["code_verifier"] ?? "").utf8))).base64url)
        #expect(ask["state"]?.count == 43 && ask["nonce"]?.count == 43)
        #expect(form["redirect_uri"] == "com.example.app:/callback" && form["client_id"] == "cli_app")
        #expect(!address.absoluteString.contains(form["code_verifier"] ?? "none"))
        // Only the refresh token, the id and the name are kept.
        #expect(heimdall.kept?.refresh == heimdall.refresh && heimdall.kept?.id == "usr_1")

        // A second sign-in uses nothing of the first, and ends the session before it.
        let old = try #require(heimdall.refresh)
        _ = try await odin.auth.signIn()
        #expect(heimdall.revoked == [old])
        let again = Dictionary(uniqueKeysWithValues: (URLComponents(url: visited.values[1], resolvingAgainstBaseURL: false)?.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        for name in ["state", "nonce", "code_challenge"] { #expect(ask[name] != again[name]) }
    }

    @Test(arguments: [
        "com.example.app:/callback?code=C&state=wrong", "com.example.app:/callback?code=C", "com.example.app:/callback?code=C&state=",
        "com.example.app:/callback?code=C&state=S&state=S", "com.example.app:/callback?code=C&code=C&state=S", "com.example.app:/callback?state=S",
        "com.example.app:/other?code=C&state=S", "com.example.app:/callback/?code=C&state=S", "com.example.other:/callback?code=C&state=S",
        "com.example.app://callback?code=C&state=S", "com.example.app:/callback?code=C&state=S#a", "https://example.com/callback?code=C&state=S",
        "com.example.app:/callback?code=C%0A&state=S",
    ]) func anAnswerOfTheBrowserThatIsNotOursIsRefused(_ back: String) async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client(web: heimdall.browser { code, state in
            back.replacingOccurrences(of: "code=C", with: "code=" + code).replacingOccurrences(of: "state=S", with: "state=" + state)
        })
        let error = await failure { try await odin.auth.signIn() }
        #expect(error?.reason == .signInRefused)
        #expect(heimdall.requests("/heimdall/token").isEmpty)
        #expect(odin.auth.user == nil && heimdall.kept == nil)
    }

    @Test func aSignInMayNameTheProvider() async throws {
        let heimdall = try FakeHeimdall()
        let visited = Box<URL>()
        let browser = heimdall.browser()
        let odin = try heimdall.client(web: FakeWeb { address, callback in
            visited.add(address)
            return try await browser.open(address, callback: callback)
        })
        #expect(try await odin.auth.signIn(provider: .init(id: "prv_1", name: "Apple", kind: "apple")).id == "usr_1")
        _ = try await odin.auth.signIn()
        let asked = visited.values.map { (URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems ?? []).filter { ["provider", "prompt"].contains($0.name) } }
        #expect(asked == [[URLQueryItem(name: "provider", value: "prv_1"), URLQueryItem(name: "prompt", value: "login")], []])

        let off = try heimdall.client(web: heimdall.browser { "com.example.app:/callback?error=provider_not_enabled&state=\($1)" })
        #expect(await failure { try await off.auth.signIn(provider: .init(id: "prv_2", name: "", kind: "oidc")) }?.code == "provider_not_enabled")
    }

    @Test func aRefusalOfThePagesIsTold() async throws {
        let heimdall = try FakeHeimdall()
        for (word, code) in [("access_denied", "access_denied"), ("the%20user", "")] {
            let odin = try heimdall.client(web: heimdall.browser { "com.example.app:/callback?error=\(word)&code=\($0)&state=\($1)" })
            let error = await failure { try await odin.auth.signIn() }
            #expect(error?.reason == .signInRefused && error?.code == code)
        }
        #expect(heimdall.requests("/heimdall/token").isEmpty)
        // An error with the state of somebody else says nothing about this sign-in.
        let odin = try heimdall.client(web: heimdall.browser { _, _ in "com.example.app:/callback?error=access_denied&state=x" })
        #expect(await failure { try await odin.auth.signIn() }?.code == "")
    }

    @Test func anHTTPSCallbackIsComparedWithItsHost() throws {
        let redirect = try Redirect(URL(string: "https://app.example.com/back")!)
        #expect(try redirect.code(in: URL(string: "https://APP.example.com/back?code=c&state=s")!, state: "s") == "c")
        for wrong in ["https://app.example.com:444/back", "http://app.example.com/back", "https://a@app.example.com/back", "https://app.example.com.evil.com/back"] {
            #expect(throws: OdinError.self) { try redirect.code(in: URL(string: wrong + "?code=c&state=s")!, state: "s") }
        }
    }

    @Test func aClosedBrowserLeavesEverythingAsItWas() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client(web: noWeb)
        #expect(await failure { try await odin.auth.signIn() }?.reason == .signInCancelled)
        // The next one can begin.
        #expect(await failure { try await odin.auth.signIn() }?.reason == .signInCancelled)
        #expect(await failure { try await OdinClient(baseURL: heimdall.url, clientId: "a", tokenStore: MemoryStore()).auth.signIn() }?.reason == .invalidUse)
    }

    @Test func oneSignInAtATime() async throws {
        let heimdall = try FakeHeimdall()
        let open = Signal(), go = Signal()
        let browser = heimdall.browser()
        let odin = try heimdall.client(web: FakeWeb { address, callback in
            open.fire()
            await go.wait()
            return try await browser.open(address, callback: callback)
        })
        async let first = odin.auth.signIn()
        await open.wait()
        #expect(await failure { try await odin.auth.signIn() }?.reason == .invalidUse)
        go.fire()
        #expect(try await first.id == "usr_1")
    }

    // MARK: which tokens are taken

    @Test(arguments: [JSONValue.string("odin"), .string("cli_app"), .array([.string("odin")]), .array([.string("cli_app")]),
                      .array([.string("odin"), .string("cli_other")]), .array([.string("odin"), .string("cli_app"), .integer(1)]), .array([]), .null])
    func anAccessTokenForAnotherAudienceIsRefused(_ audience: JSONValue) async throws {
        let heimdall = try FakeHeimdall { $0.audience = audience }
        let odin = try heimdall.client()
        let told = Box<User?>()
        await odin.auth.onChange { told.add($0) }
        #expect(await failure { try await odin.auth.signIn() }?.reason == .tokenRefused)
        #expect(heimdall.revoked == ["refresh2"])
        #expect(odin.auth.user == nil && heimdall.kept == nil && told.values.isEmpty)
        // Nothing is sent as the user.
        _ = await failure { try await odin.http.send(get) }
        #expect(heimdall.requests("/x").allSatisfy { $0.headers["authorization"] == nil })

        // The same at a renewal: the user is signed out, once.
        heimdall.change { $0.audience = .array([.string("cli_app"), .string("odin")]) }
        _ = try await odin.auth.signIn()
        let user = odin.auth.user
        heimdall.change { $0.audience = audience }
        heimdall.expire()
        #expect(await failure { try await odin.http.send(get) }?.reason == .tokenRefused)
        #expect(heimdall.revoked.count == 2 && heimdall.revoked.last == "refresh\(4 + 1)")
        #expect(odin.auth.user == nil && heimdall.kept == nil && told.values == [user, nil])
    }

    @Test(arguments: [
        ["iss": .string("https://example.com/heimdall")], ["aud": .string("cli_other")], ["aud": .array([.string("cli_app"), .string("odin")])],
        ["azp": .string("cli_other")], ["exp": .integer(1_799_999_940)], ["exp": .null], ["exp": .string("1800009999")], ["nonce": .string("other")],
        ["nonce": .null], ["sub": .string("usr_2")], ["sub": .null],
    ] as [[String: JSONValue]]) func anIdentityTokenThatIsNotOursIsRefused(_ wrong: [String: JSONValue]) async throws {
        let heimdall = try FakeHeimdall { $0.identity = wrong }
        let odin = try heimdall.client()
        #expect(await failure { try await odin.auth.signIn() }?.reason == .tokenRefused)
        #expect(heimdall.revoked == ["refresh2"])
        #expect(odin.auth.user == nil && heimdall.kept == nil)
    }

    @Test func aSignInWithoutAnIdentityTokenOrWithoutUsableTokensIsRefused() async throws {
        let changes: [(@Sendable (inout Behaviour) -> Void, OdinError.Reason)] = [
            ({ $0.withIdentity = false }, .tokenRefused), ({ $0.subject = "" }, .tokenRefused), ({ $0.life = 0 }, .unexpectedAnswer),
            ({ $0.life = -5 }, .unexpectedAnswer), ({ $0.access = "" }, .unexpectedAnswer), ({ $0.access = "a\r\nb" }, .unexpectedAnswer),
            ({ $0.access = "a.b" }, .tokenRefused), ({ $0.access = "a.!.c" }, .tokenRefused),
        ]
        for (change, reason) in changes {
            let heimdall = try FakeHeimdall(change)
            let odin = try heimdall.client()
            #expect(await failure { try await odin.auth.signIn() }?.reason == reason)
            #expect(heimdall.revoked == ["refresh2"])
            #expect(odin.auth.user == nil && heimdall.kept == nil)
        }
    }

    // MARK: renewal

    @Test func aTokenIsRenewedOnceForManyCalls() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        // Half a minute before its end.
        heimdall.time.advance(.seconds(569))
        _ = try await odin.http.send(get)
        #expect(heimdall.renewals.isEmpty)

        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.time.advance(.seconds(1))
        // Another client of the app shares the session.
        let other = try heimdall.client()
        try await withThrowingTaskGroup(of: Int.self) { group in
            for index in 0..<20 { group.addTask { try await (index % 2 == 0 ? odin : other).http.send(get).status } }
            hold.fire()
            for try await status in group { #expect(status == 200) }
        }
        #expect(heimdall.renewals.count == 1)
        #expect(heimdall.kept?.refresh == heimdall.refresh && heimdall.kept?.name == "Ada")
    }

    @Test func aRefusedTokenIsRenewedAndTheCallGoesOutAgain() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        heimdall.expire()
        // A write as well: it was turned away at the door.
        #expect(try await odin.http.send(post).status == 200)
        let seen = heimdall.requests("/x")
        #expect(seen.count == 2 && heimdall.renewals.count == 1)
        #expect(seen[0].headers["authorization"] != seen[1].headers["authorization"])
        #expect(seen[0].headers["idempotency-key"] == seen[1].headers["idempotency-key"])
    }

    @Test func aCallerThatIsCancelledDoesNotEndTheRenewalOfTheOthers() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.time.advance(.seconds(580))
        let first = Task { try await odin.http.send(get) }
        await heimdall.time.untilLimited()
        first.cancel()
        await #expect(throws: CancellationError.self) { try await first.value }
        async let second = odin.http.send(get)
        hold.fire()
        #expect(try await second.status == 200)
        #expect(heimdall.renewals.count == 1)
        #expect(odin.auth.user != nil)
    }

    @Test func aRefusedRenewalSignsOutAndTellsTheAppOnce() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        let told = Box<User?>()
        let listening = await odin.auth.onChange { told.add($0) }
        let user = try await odin.auth.signIn()
        heimdall.change { $0.failures = [(400, #"{"error":"invalid_grant"}"#, nil)] }
        heimdall.time.advance(.seconds(601))
        await withTaskGroup(of: OdinError?.self) { group in
            for _ in 0..<10 { group.addTask { await failure { try await odin.http.send(get) } } }
            for await error in group { #expect(error?.status == 401) }
        }
        #expect(told.values == [user, nil])
        #expect(odin.auth.user == nil && heimdall.kept == nil && heimdall.renewals.count == 1)
        await listening.stop()
        _ = try await odin.auth.signIn()
        #expect(told.values.count == 2)
    }

    @Test func aRenewalThatFailsKeepsTheSession() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let kept = heimdall.kept?.refresh
        heimdall.change { $0.failures = [(500, "", nil), (503, "", nil)] }
        // The token that is left still works.
        heimdall.time.advance(.seconds(580))
        #expect(try await odin.http.send(get).status == 200)
        // Now it is past its end.
        heimdall.time.advance(.seconds(30))
        #expect(await failure { try await odin.http.send(get) }?.status == 503)
        #expect(odin.auth.user != nil && heimdall.kept?.refresh == kept)
        #expect(heimdall.renewals.count == 2)
        #expect(try await odin.http.send(get).status == 200)
    }

    @Test func noRenewalIsSentBeforeItsRetryAfterEnds() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        heimdall.change { $0.failures = [(503, "", "60")] }
        heimdall.time.advance(.seconds(601))
        for _ in 0..<3 { #expect(await failure { try await odin.http.send(get) }?.retryAfter == 60) }
        #expect(heimdall.renewals.count == 1)
        heimdall.time.advance(.seconds(60))
        #expect(try await odin.http.send(get).status == 200)
    }

    @Test func theRetryAfterOfA401ComesBeforeTheRenewal() async throws {
        for (value, sent) in [("5", true), ("11", false)] {
            let time = FakeTime(), tokens = FixedTokens()
            let server = try Listener { _, wire, index in
                if index == 0 { wire.answer(401, error("invalid_token"), ["Retry-After": value]) } else { wire.answer(200, "{}") }
            }
            time.beforePause { #expect(tokens.renewed.values.isEmpty) }
            let sender = Sender(base: server.url.absoluteString, tokens: tokens, timing: time)
            if sent {
                #expect(try await sender.send(post).status == 200)
                #expect(time.pauses == [.seconds(5)] && tokens.renewed.values.count == 1)
            } else {
                #expect(await failure { try await sender.send(post) }?.retryAfter == 11)
                #expect(server.requests.count == 1 && tokens.renewed.values.isEmpty)
            }
        }
    }

    @Test func aSecond401EndsTheSessionOnlyWhenItIsAboutTheToken() async throws {
        for (code, ends, renewals) in [("invalid_token", true, 1), ("", false, 1), ("invalid_credentials", false, 0), ("second_factor_required", false, 0)] {
            let tokens = FixedTokens()
            let server = try Listener { _, wire, _ in wire.answer(401, error(code)) }
            let sender = Sender(base: server.url.absoluteString, tokens: tokens, timing: FakeTime())
            #expect(await failure { try await sender.send(get) }?.status == 401)
            #expect(tokens.refused.values.count == (ends ? 1 : 0) && tokens.renewed.values.count == renewals)
            #expect(server.requests.count == 1 + renewals)
        }
        // The same with the real session: it is revoked too.
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let session = odin.auth.session, number = session.session
        let token = try #require(try await session.token(of: number))
        await session.refuse(token, of: number - 1)
        #expect(odin.auth.user != nil && heimdall.revoked.isEmpty)
        await session.refuse(token, of: number)
        #expect(odin.auth.user == nil && heimdall.kept == nil && heimdall.revoked == ["refresh2"])
    }

    @Test func aRenewalForSomebodyElseIsRefused() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        heimdall.change { $0.subject = "usr_2" }
        heimdall.expire()
        #expect(await failure { try await odin.http.send(get) }?.reason == .tokenRefused)
        #expect(odin.auth.user == nil && heimdall.kept == nil && heimdall.revoked == ["refresh3"])
    }

    // MARK: the start of the app

    @Test func theSessionIsReadAtTheStart() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        #expect(try await odin.auth.ready() == nil)
        _ = try await odin.auth.signIn()

        // A new start of the app: another store object with the same content.
        let store = MemoryStore()
        store.write(try #require(heimdall.store.read("cli_app@\(heimdall.url.absoluteString)")), as: "cli_app@\(heimdall.url.absoluteString)")
        let next = try heimdall.client(store: store)
        #expect(next.auth.user == nil)
        let user = try await next.auth.ready()
        #expect(user?.id == "usr_1" && user?.name == "Ada" && user?.groups == ["grp_1"])
        #expect(heimdall.renewals.count == 1)
    }

    @Test func withoutANetworkTheUserIsStillKnown() async throws {
        let url = Listener.nobody
        let store = MemoryStore()
        store.write(Secret(#"{"refresh":"r","id":"usr_1","name":"Ada"}"#), as: "cli_app@\(url.absoluteString)")
        let odin = try client(url, store: store)
        #expect(try await odin.auth.ready() == User(id: "usr_1", name: "Ada", groups: [], attributes: [:]))
        #expect(await failure { try await odin.http.send(get) }?.reason == .notConnected)

        let strange = MemoryStore()
        strange.write(Secret("no JSON"), as: "cli_app@\(url.absoluteString)")
        #expect(try await client(url, store: strange).auth.ready() == nil)
    }

    @Test func aLockedStoreIsNoSignOut() async throws {
        let heimdall = try FakeHeimdall()
        let store = LockedStore(heimdall.store)
        let odin = try heimdall.client(store: store)
        _ = try await odin.auth.signIn()
        store.lock(reads: true, writes: true)
        heimdall.time.advance(.seconds(601))
        #expect(await failure { try await odin.http.send(get) }?.reason == .storeUnavailable)
        #expect(await failure { try await odin.auth.ready() }?.reason == .storeUnavailable)
        #expect(odin.auth.user != nil && heimdall.renewals.isEmpty)

        // Locked in the middle of a renewal: the new token is kept in memory, and written at the next chance.
        store.lock(reads: false, writes: true)
        #expect(try await odin.http.send(get).status == 200)
        #expect(heimdall.kept?.refresh != heimdall.refresh)
        store.lock(reads: false, writes: false)
        heimdall.time.advance(.seconds(601))
        #expect(try await odin.http.send(get).status == 200)
        #expect(heimdall.renewals.count == 2 && heimdall.kept?.refresh == heimdall.refresh)
    }

    @Test func aSignInThatCannotBeKeptIsRefused() async throws {
        let heimdall = try FakeHeimdall()
        let store = LockedStore(heimdall.store)
        store.lock(reads: false, writes: true)
        let odin = try heimdall.client(store: store)
        #expect(await failure { try await odin.auth.signIn() }?.reason == .storeUnavailable)
        #expect(odin.auth.user == nil && heimdall.revoked == ["refresh2"])
    }

    // MARK: sign-out

    @Test func aSignOutRevokesAndRemovesEverything() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        let told = Box<User?>()
        await odin.auth.onChange { told.add($0) }
        _ = try await odin.auth.signIn()
        #expect(try await odin.auth.signOut())
        #expect(heimdall.revoked == ["refresh2"] && heimdall.kept == nil && odin.auth.user == nil)
        #expect(told.values.count == 2 && told.values.last == .some(nil))
        #expect(await failure { try await odin.http.send(get) }?.code == "missing_credentials")
        #expect(heimdall.requests("/x").last?.headers["authorization"] == nil)
    }

    @Test func aSignOutWithoutANetworkRemovesEverythingToo() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        heimdall.change { $0.revokeFails = true }
        #expect(try await odin.auth.signOut() == false)
        #expect(heimdall.kept == nil && odin.auth.user == nil)
        #expect(try await odin.auth.ready() == nil)
    }

    @Test func aSignOutDuringARenewalRevokesWhatTheRenewalBrings() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.time.advance(.seconds(601))
        async let call = failure { try await odin.http.send(get) }
        try await until { !heimdall.renewals.isEmpty }
        async let out = odin.auth.signOut()
        // Both go while the renewal is still held: the user first, and the store right after.
        try await until { odin.auth.user == nil && heimdall.kept == nil }
        hold.fire()
        #expect(try await out)
        #expect(await call?.status == 401)
        #expect(heimdall.revoked == ["refresh3", "refresh2"])
        #expect(heimdall.kept == nil && odin.auth.user == nil)
    }

    @Test func aSignOutWhileTheSheetIsOpenWins() async throws {
        let heimdall = try FakeHeimdall()
        let first = try heimdall.client()
        let browser = heimdall.browser()
        let odin = try heimdall.client(web: FakeWeb { address, callback in
            _ = try await first.auth.signOut()
            return try await browser.open(address, callback: callback)
        })
        #expect(await failure { try await odin.auth.signIn() }?.reason == .signInRefused)
        #expect(odin.auth.user == nil && heimdall.kept == nil && heimdall.revoked == ["refresh2"])
    }

    @Test func whatTheStoreDidNotRemoveCountsAsGone() async throws {
        let heimdall = try FakeHeimdall()
        let store = LockedStore(heimdall.store)
        let odin = try heimdall.client(store: store)
        _ = try await odin.auth.signIn()
        store.lock(reads: false, writes: true)
        #expect(await failure { try await odin.auth.signOut() }?.reason == .storeUnavailable)
        #expect(odin.auth.user == nil && heimdall.revoked == ["refresh2"])
        #expect(await failure { try await odin.http.send(get) }?.reason == .storeUnavailable)
        store.lock(reads: false, writes: false)
        #expect(try await odin.auth.ready() == nil)
        #expect(heimdall.kept == nil)
    }

    // MARK: the app's own screens

    @Test func aDirectSignInGoesStepByStep() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        let signIn = try await odin.auth.signInDirectly()
        #expect(await signIn.step == .firstFactor)
        #expect(signIn.ways == .init(password: true, emailCode: true, passkey: true,
                                        providers: [.init(id: "idp_1", name: "Apple", kind: "apple")]))
        #expect(try await signIn.password("the password", email: "a@example.com") == .secondFactor)
        #expect(try await signIn.secondFactor("123456") == .verifyEmail)
        #expect(try await signIn.refresh() == .ready)
        let user = try await signIn.finish()
        #expect(user.id == "usr_1" && user.name == "Ada" && odin.auth.user == user && heimdall.kept?.id == "usr_1")
        #expect(await failure { try await signIn.finish() }?.reason == .invalidUse)
        #expect(heimdall.requests("/heimdall/v1/signin/finish").count == 1)
        // The secret of the sign-in is in no address.
        #expect(heimdall.listener.requests.allSatisfy { !$0.target.contains("the-secret") })

        let other = try await odin.auth.signInDirectly()
        try await other.sendCode(to: "a@example.com")
        #expect(try await other.code("12345678") == .ready)
    }

    @Test func aPasswordSetBySomebodyElseIsReplacedOnTheWay() async throws {
        let heimdall = try FakeHeimdall {
            $0.afterSecondFactor = "new_password"
            $0.newPasswordFailures = [(400, "invalid_request", #"{"field":"password","reason":"password_rules","min":10,"max":200}"#),
                                      (400, "invalid_request", #"{"field":"password","reason":"same_password"}"#)]
        }
        let odin = try heimdall.client()
        let signIn = try await odin.auth.signInDirectly()
        try await signIn.password("the given one", email: "a@example.com")
        #expect(try await signIn.secondFactor("123456") == .newPassword)
        let short = await failure { try await signIn.newPassword("short") }
        #expect(short?.status == 400 && short?.details["reason"]?.string == "password_rules" && short?.details["min"] == 10)
        let same = await failure { try await signIn.newPassword("the given one") }
        #expect(same?.status == 400 && same?.details["reason"]?.string == "same_password")
        // A refused password leaves the sign-in where it was.
        #expect(await signIn.step == .newPassword)
        #expect(try await signIn.newPassword("my very own one") == .verifyEmail)
        #expect(try await signIn.refresh() == .ready)
        #expect(try await signIn.finish().id == "usr_1")
        let sent = try heimdall.requests("/heimdall/v1/signin/new-password").map { try JSONDecoder().decode([String: String].self, from: $0.body) }
        #expect(sent.map { $0["password"] } == ["short", "the given one", "my very own one"])
        #expect(sent.allSatisfy { $0["transaction_secret"] == "the-secret" && $0["transaction"]?.isEmpty == false })
    }

    @Test func aNewPasswordThatComesTooLateSaysSo() async throws {
        let heimdall = try FakeHeimdall {
            $0.afterSecondFactor = "new_password"
            $0.newPasswordFailures = [(410, "transaction_expired", "{}")]
        }
        let signIn = try await heimdall.client().auth.signInDirectly()
        try await signIn.secondFactor("123456")
        let late = await failure { try await signIn.newPassword("my very own one") }
        #expect(late?.status == 410 && late?.code == "transaction_expired")
    }

    @Test func aStepThatIsNotKnownKeepsItsName() async throws {
        let heimdall = try FakeHeimdall { $0.afterSecondFactor = "a_step_of_later" }
        let signIn = try await heimdall.client().auth.signInDirectly()
        #expect(try await signIn.secondFactor("123456") == .other("a_step_of_later"))
    }

    @Test func aPasskeyIsAskedForTheHostOfTheInstallationAlone() async throws {
        let heimdall = try FakeHeimdall()
        let asked = Box<String>()
        let sheet = FakeSheet { challenge, host in
            asked.add(host)
            #expect(challenge == Data(repeating: 9, count: 32))
            return PasskeyProof(credential: Data([1]), clientData: Data([2]), authenticatorData: Data([3]), signature: Data([4]), user: Data([5]))
        }
        let odin = try heimdall.client(sheet: sheet)
        #expect(try await odin.auth.signInDirectly().passkey() == .ready)
        let sent = heimdall.requests("/heimdall/v1/signin/passkey/verify").first?.json as? [String: Any]
        let credential = sent?["credential"] as? NSDictionary
        #expect(credential == ["id": "AQ", "rawId": "AQ", "type": "public-key", "clientExtensionResults": [String: Any](), "response": [
            "clientDataJSON": "Ag", "authenticatorData": "Aw", "signature": "BA", "userHandle": "BQ"]] as NSDictionary)
        heimdall.change { $0.party = "example.com" }
        #expect(await failure { try await odin.auth.signInDirectly().passkey() }?.reason == .signInRefused)
        #expect(asked.values == ["127.0.0.1"])
    }

    @Test func aDirectSignInChecksItsTokensToo() async throws {
        let changes: [@Sendable (inout Behaviour) -> Void] = [{ $0.audience = .array([.string("odin")]) }, { $0.userinfo = "usr_2" }]
        for change in changes {
            let heimdall = try FakeHeimdall(change)
            let odin = try heimdall.client()
            let signIn = try await odin.auth.signInDirectly()
            #expect(await failure { try await signIn.finish() }?.reason == .tokenRefused)
            #expect(heimdall.revoked == ["refresh1"] && odin.auth.user == nil && heimdall.kept == nil)
            // The installation gave its tokens, so there is nothing left to finish.
            #expect(await failure { try await signIn.finish() }?.reason == .invalidUse)
            #expect(heimdall.requests("/heimdall/v1/signin/finish").count == 1)
        }
    }

    @Test func aDirectSignInCanBeFinishedAfterAFailureThatPasses() async throws {
        // Too early, too often, a service that is away, and an answer that was lost.
        let failures: [(status: Int, code: String, after: String?)] = [(409, "conflict", nil), (429, "rate_limited", "60"), (503, "store_unavailable", nil), (0, "", nil)]
        let heimdall = try FakeHeimdall { $0.finishFailures = failures }
        let odin = try heimdall.client()
        let signIn = try await odin.auth.signInDirectly()
        for failed in failures {
            let error = await failure { try await signIn.finish() }
            #expect(error?.status == failed.status && error?.code == failed.code && error?.reason == (failed.status == 0 ? .incomplete : nil))
            #expect(odin.auth.user == nil)
        }
        #expect(try await signIn.finish().id == "usr_1")
        #expect(odin.auth.user?.id == "usr_1" && heimdall.revoked.isEmpty)
        #expect(await failure { try await signIn.finish() }?.reason == .invalidUse)
        #expect(heimdall.requests("/heimdall/v1/signin/finish").count == 5)
    }

    @Test func aDirectSignInIsFinishedOnceAtATime() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.finishHold = hold }
        let odin = try heimdall.client()
        let signIn = try await odin.auth.signInDirectly()
        async let first = signIn.finish()
        try await until { !heimdall.requests("/heimdall/v1/signin/finish").isEmpty }
        async let second = failure { try await signIn.finish() }
        // Time for a second request to arrive, if one is sent.
        let other = try Listener { _, wire, _ in wire.answer(200, "{}") }
        for _ in 0..<200 where heimdall.requests("/heimdall/v1/signin/finish").count < 2 { _ = try await client(other.url).http.send(get) }
        hold.fire()
        #expect(await second?.reason == .invalidUse)
        #expect(try await first.id == "usr_1")
        #expect(heimdall.requests("/heimdall/v1/signin/finish").count == 1)
    }

    /// After ten minutes the installation is not asked any more.
    @Test func aDirectSignInEndsWithItsLife() async throws {
        let heimdall = try FakeHeimdall { $0.finishFailures = [(409, "conflict", nil), (410, "transaction_expired", nil)] }
        let signIn = try await heimdall.client().auth.signInDirectly()
        #expect(await failure { try await signIn.finish() }?.status == 409)
        heimdall.time.advance(.seconds(599))
        #expect(await failure { try await signIn.finish() }?.status == 410)
        heimdall.time.advance(.seconds(1))
        #expect(await failure { try await signIn.finish() }?.code == "transaction_expired")
        #expect(heimdall.requests("/heimdall/v1/signin/finish").count == 2)
    }

    // MARK: a call stays with the session it began in

    private static let ways = ["send", "stream", "events"]

    /// A write of the user who is signed in, and its error.
    private func write(_ odin: OdinClient, _ way: String) async -> OdinError? {
        let request = RawRequest(method: "PUT", path: "/x", body: .bytes(Data("of the first user".utf8), as: "text/plain"))
        return await failure {
            switch way {
            case "send": _ = try await odin.http.send(request)
            case "stream": _ = try await odin.http.stream(request)
            default: _ = try await odin.http.events(request)
            }
        }
    }

    /// The first user leaves and, when `next`, a second one comes.
    private func leave(_ heimdall: FakeHeimdall, _ odin: OdinClient, next: Bool) async throws {
        _ = try await odin.auth.signOut()
        heimdall.expire()
        if next {
            heimdall.change { $0.subject = "usr_2" }
            #expect(try await odin.auth.signIn().id == "usr_2")
        }
    }

    @Test(arguments: ways, [true, false]) func aCallOfOneUserIsNotSentAgainAsAnother(_ way: String, _ next: Bool) async throws {
        for status in [401, 503] {
            let heimdall = try FakeHeimdall()
            let odin = try heimdall.client()
            _ = try await odin.auth.signIn()
            let slow = Signal()
            heimdall.change { $0.slow = slow; $0.productFailures = status == 401 ? [] : [status] }
            async let call = write(odin, way)
            try await until { !heimdall.requests("/x").isEmpty }
            try await leave(heimdall, odin, next: next)
            slow.fire()
            let error = await call
            #expect(error?.status == 401 && error?.code == "invalid_grant", "\(status)")
            #expect(heimdall.requests("/x").count == 1, "\(status)")
            // The second user is not touched by it.
            #expect(odin.auth.user?.id == (next ? "usr_2" : nil) && heimdall.revoked == ["refresh2"])
        }
    }

    @Test(arguments: ways, [true, false]) func aCallThatWaitsForARenewalIsNotSentAsAnother(_ way: String, _ next: Bool) async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.time.advance(.seconds(601))
        async let call = write(odin, way)
        try await until { !heimdall.renewals.isEmpty }
        // The sign-out waits for the renewal, but the device forgets the session at once.
        async let out = odin.auth.signOut()
        try await until { odin.auth.user == nil }
        if next {
            heimdall.change { $0.subject = "usr_2"; $0.hold = nil }
            _ = try await odin.auth.signIn()
        }
        hold.fire()
        let error = await call
        #expect(error?.status == 401 && error?.code == "invalid_grant")
        #expect(heimdall.requests("/x").isEmpty)
        _ = try await out
        #expect(odin.auth.user?.id == (next ? "usr_2" : nil))
    }

    @Test func aCallThatWaitsForTheRenewalAfterA401IsNotSentAsAnother() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.expire()
        async let call = write(odin, "send")
        try await until { !heimdall.renewals.isEmpty }
        async let out = odin.auth.signOut()
        try await until { odin.auth.user == nil }
        heimdall.change { $0.subject = "usr_2"; $0.hold = nil }
        _ = try await odin.auth.signIn()
        hold.fire()
        #expect(await call?.code == "invalid_grant")
        #expect(heimdall.requests("/x").count == 1)
        _ = try await out
    }

    @Test func theNextUserDoesNotWaitForTheRenewalOfTheOneBefore() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await odin.auth.signIn()
        let hold = Signal()
        heimdall.change { $0.hold = hold }
        heimdall.time.advance(.seconds(601))
        async let old = write(odin, "send")
        try await until { !heimdall.renewals.isEmpty }
        async let out = odin.auth.signOut()
        try await until { odin.auth.user == nil }
        heimdall.change { $0.subject = "usr_2"; $0.hold = nil }
        _ = try await odin.auth.signIn()
        heimdall.expire()
        async let status = odin.http.send(get).status
        // The renewal of the first user is held until the second one has had time to join it, or has its own.
        let other = try Listener { _, wire, _ in wire.answer(200, "{}") }
        for _ in 0..<500 where heimdall.renewals.count < 2 { _ = try await client(other.url).http.send(get) }
        hold.fire()
        #expect(try await status == 200)
        #expect(await old?.code == "invalid_grant")
        _ = try await out
        #expect(odin.auth.user?.id == "usr_2" && heimdall.kept?.refresh == heimdall.refresh)
    }
}

final class FixedTokens: TokenSource {
    let renewed = Box<Bool>(), refused = Box<Bool>()
    var session: Int { 7 }
    func token(of session: Int) -> Secret? { session == 7 ? Secret("one") : nil }
    func token(of session: Int, after used: Secret) -> Secret? {
        renewed.add(true)
        return Secret("two")
    }
    func refuse(_ used: Secret, of session: Int) { refused.add(used.reveal() == "two") }
}

/// A store that can be locked, as the Keychain is with the device.
final class LockedStore: TokenStore {
    private let inner: MemoryStore
    private let state = OSAllocatedUnfairLock(initialState: (reads: false, writes: false))
    init(_ inner: MemoryStore) { self.inner = inner }
    func lock(reads: Bool, writes: Bool) { state.withLock { $0 = (reads, writes) } }
    private func check(_ locked: Bool) throws { if locked { throw OdinError(reason: .storeUnavailable, message: "locked") } }
    func read(_ name: String) throws -> Secret? {
        try check(state.withLock { $0.reads })
        return inner.read(name)
    }
    func write(_ value: Secret, as name: String) throws {
        try check(state.withLock { $0.writes })
        inner.write(value, as: name)
    }
    func remove(_ name: String) throws {
        try check(state.withLock { $0.writes })
        inner.remove(name)
    }
}
