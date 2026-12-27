import Foundation
import Testing
@testable import Odin

/// The deletion of the account, against a fake Heimdall on the loopback address.
@Suite(.timeLimit(.minutes(5))) struct AccountTests {
    private static let me = "/heimdall/v1/me"

    /// The sign-in with a code by mail.
    private func signIn(_ odin: OdinClient) async throws -> User {
        let signIn = try await odin.auth.signInDirectly()
        try await signIn.sendCode(to: "a@example.com")
        #expect(try await signIn.code("123456") == .ready)
        return try await signIn.finish()
    }

    @Test func aDeletedAccountLeavesNothingOnTheDevice() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        let told = Box<User?>()
        await odin.auth.onChange { told.add($0) }
        _ = try await signIn(odin)
        #expect(try await odin.http.send(get).status == 200)
        let token = try #require(heimdall.requests("/x").last?.headers["authorization"])

        #expect(try await odin.auth.deleteAccount())
        let asked = heimdall.requests(Self.me)
        #expect(asked.count == 1 && asked.first?.method == "DELETE" && asked.first?.headers["authorization"] == token && asked.first?.body.isEmpty == true)
        #expect(odin.auth.user == nil && heimdall.kept == nil)
        #expect(told.values.count == 2 && told.values.last == .some(nil))
        #expect(await failure { try await odin.http.send(get) }?.status == 401)
        #expect(heimdall.requests("/x").last?.headers["authorization"] == nil)
        #expect(try await odin.auth.ready() == nil)
    }

    @Test func anOldSignInIsAskedForAgainAndThenDeletes() async throws {
        let heimdall = try FakeHeimdall { $0.deleteFailures = [(403, "sign_in_again")] }
        let odin = try heimdall.client()
        let user = try await signIn(odin)
        let error = await failure { try await odin.auth.deleteAccount() }
        #expect(error?.reason == .signInAgain && error?.code == "forbidden" && error?.status == 403 && error?.requestId == "req_1")
        #expect(odin.auth.user == user && heimdall.kept != nil)
        #expect(try await odin.http.send(get).status == 200)

        #expect(try await signIn(odin).id == user.id)
        #expect(try await odin.auth.deleteAccount())
        #expect(odin.auth.user == nil && heimdall.kept == nil)
    }

    @Test(arguments: [(403, "owner"), (403, ""), (400, "sign_in_again")]) func anyOtherRefusalKeepsTheSession(_ status: Int, _ reason: String) async throws {
        let heimdall = try FakeHeimdall { $0.deleteFailures = [(status, reason)] }
        let odin = try heimdall.client()
        let user = try await signIn(odin)
        let error = await failure { try await odin.auth.deleteAccount() }
        #expect(error?.status == status && error?.reason == nil)
        #expect(odin.auth.user == user && heimdall.kept != nil && heimdall.requests(Self.me).count == 1)
    }

    @Test func aLostAnswerIsClearedUpWithTheRefreshToken() async throws {
        let heimdall = try FakeHeimdall { $0.deleteFailures = [(0, "")] }
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        #expect(await failure { try await odin.auth.deleteAccount() }?.code == "invalid_grant")
        #expect(odin.auth.user == nil && heimdall.kept == nil)
        #expect(heimdall.requests(Self.me).count == 1 && heimdall.renewals.count == 1)
    }

    @Test func aLostAnswerThatCannotBeClearedUpForgetsNothing() async throws {
        let heimdall = try FakeHeimdall { $0.deleteFailures = [(0, "")] }
        let odin = try heimdall.client()
        let user = try await signIn(odin)
        heimdall.change { $0.failures = Array(repeating: (500, "{}", nil), count: 1) }
        let error = await failure { try await odin.auth.deleteAccount() }
        #expect(error?.status == 0 && error?.reason != nil)
        #expect(odin.auth.user == user && heimdall.kept != nil)
        // The access token is still taken, and the installation finds no session for it: a 403 without a reason.
        #expect(await failure { try await odin.auth.deleteAccount() }?.code == "invalid_grant")
        #expect(odin.auth.user == nil && heimdall.kept == nil && heimdall.requests(Self.me).count == 2)
    }

    @Test func aFaultOfTheServerIsNotTriedAgain() async throws {
        let heimdall = try FakeHeimdall { $0.deleteFailures = [(503, "")] }
        let odin = try heimdall.client()
        let user = try await signIn(odin)
        #expect(await failure { try await odin.auth.deleteAccount() }?.status == 503)
        #expect(heimdall.requests(Self.me).count == 1 && odin.auth.user == user && heimdall.kept?.refresh == heimdall.refresh)
    }

    @Test func anExpiredTokenIsRenewedForTheDeletion() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        heimdall.expire()
        #expect(try await odin.auth.deleteAccount())
        #expect(heimdall.requests(Self.me).count == 2 && heimdall.renewals.count == 1 && heimdall.kept == nil)
    }

    @Test func theOldTokensAreRefused() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        _ = try await odin.http.send(get)
        let bearer = try #require(heimdall.requests("/x").last?.headers["authorization"])
        let refresh = try #require(heimdall.kept?.refresh)
        #expect(try await odin.auth.deleteAccount())

        let session = odin.auth.session, access = Secret(String(bearer.dropFirst("Bearer ".count)))
        #expect(await failure { try await session.http(with: access).send(get) }?.code == "invalid_token")
        #expect(heimdall.requests("/x").last?.headers["authorization"] == bearer)
        #expect(await failure { try await session.grant(.init(clientId: "cli_app", grantType: .refreshToken, refreshToken: refresh)) }?.code == "invalid_grant")
    }

    @Test func theSamePersonWhoSignsInMeanwhileIsForgottenToo() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.deleteHold = hold }
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        async let gone = odin.auth.deleteAccount()
        try await until { !heimdall.requests(Self.me).isEmpty }
        _ = try await signIn(odin)
        hold.fire()
        #expect(try await gone)
        #expect(odin.auth.user == nil && heimdall.kept == nil)
    }

    @Test func withoutAUserNothingIsSent() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        // Somebody is kept, but the app has not looked yet.
        let kept = Kept(refresh: Secret("r"), user: User(id: "usr_1", name: "Ada", groups: [], attributes: [:]), mark: "m")
        heimdall.store.write(try kept.secret(), as: "cli_app@\(heimdall.url.absoluteString)")
        #expect(await failure { try await odin.auth.deleteAccount() }?.reason == .invalidUse)
        #expect(heimdall.listener.requests.isEmpty && heimdall.kept != nil)
    }

    @Test func somebodyElseInTheStoreIsNotDeleted() async throws {
        let heimdall = try FakeHeimdall()
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        let other = Kept(refresh: Secret("r"), user: User(id: "usr_2", name: "Bo", groups: [], attributes: [:]), mark: "m")
        heimdall.store.write(try other.secret(), as: "cli_app@\(heimdall.url.absoluteString)")
        #expect(await failure { try await odin.auth.deleteAccount() }?.code == "invalid_grant")
        #expect(heimdall.requests(Self.me).isEmpty && heimdall.kept?.id == "usr_2" && odin.auth.user == nil)
    }

    @Test func whoSignsInMeanwhileStays() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.deleteHold = hold }
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        async let gone = odin.auth.deleteAccount()
        try await until { !heimdall.requests(Self.me).isEmpty }
        heimdall.change { $0.subject = "usr_2"; $0.userinfo = "usr_2" }
        let next = try await signIn(odin)
        hold.fire()
        #expect(try await gone)
        #expect(next.id == "usr_2" && odin.auth.user == next && heimdall.kept?.id == "usr_2")
        #expect(heimdall.requests(Self.me).count == 1)
    }

    @Test func aCallerThatIsCancelledLeavesNoSessionBehind() async throws {
        let hold = Signal()
        let heimdall = try FakeHeimdall { $0.deleteHold = hold }
        let odin = try heimdall.client()
        _ = try await signIn(odin)
        let gone = Task { try await odin.auth.deleteAccount() }
        try await until { !heimdall.requests(Self.me).isEmpty }
        gone.cancel()
        hold.fire()
        #expect(try await gone.value)
        #expect(odin.auth.user == nil && heimdall.kept == nil)
    }

    @Test func whatTheStoreDidNotRemoveIsToldAndCountsAsGone() async throws {
        let heimdall = try FakeHeimdall()
        let store = LockedStore(heimdall.store)
        let odin = try heimdall.client(store: store)
        _ = try await signIn(odin)
        store.lock(reads: false, writes: true)
        #expect(try await odin.auth.deleteAccount() == false)
        #expect(odin.auth.user == nil && heimdall.kept != nil)
        store.lock(reads: false, writes: false)
        #expect(try await odin.auth.ready() == nil)
        #expect(heimdall.kept == nil)
    }
}
