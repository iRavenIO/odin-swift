import Foundation
import Testing
@testable import Odin

/// Two running copies of an app, or an app and its extension, that keep their session in one place. Each has a store
/// object of its own over the same content, so nothing but the store connects them.
@Suite(.timeLimit(.minutes(5))) struct TwoProcessTests {
    /// The one that will lose its session, and the one that changes the user.
    private struct Pair {
        let heimdall: FakeHeimdall, loser: OdinClient, other: OdinClient
        /// The store of the loser.
        let store: LockedStore
        let told = Box<User?>()

        /// The first user is signed in in both. The loser signed them in, or found them when it started.
        init(loserBegan: Bool) async throws {
            heimdall = try FakeHeimdall()
            store = LockedStore(heimdall.store)
            loser = try heimdall.client(store: store)
            other = try heimdall.client(store: LockedStore(heimdall.store))
            _ = try await (loserBegan ? loser : other).auth.signIn()
            #expect(try await (loserBegan ? other : loser).auth.ready()?.id == "usr_1")
            await loser.auth.onChange { [told] in told.add($0) }
        }

        /// The other one signs the first user out and somebody in.
        func change(to user: String = "usr_2") async throws {
            _ = try await other.auth.signOut()
            heimdall.expire()
            heimdall.change { $0.subject = user; $0.hold = nil; $0.holdAnswer = nil }
            #expect(try await other.auth.signIn().id == user)
        }

        /// The loser has nobody, stays so, and the session of the other one is as it was.
        func expectLost(_ user: String = "usr_2") async throws {
            #expect(loser.auth.user == nil && told.values == [nil])
            let kept = heimdall.kept
            #expect(kept?.id == user && kept?.refresh == heimdall.refresh)
            #expect(!heimdall.revoked.contains(kept?.refresh ?? ""))
            // Nothing makes the loser the other user: not a call, not `ready`, and a sign-out takes nothing away.
            #expect(await failure { try await loser.http.send(get) }?.code == "missing_credentials")
            #expect(try await loser.auth.ready() == nil)
            _ = try await loser.auth.signOut()
            #expect(heimdall.kept?.refresh == kept?.refresh && loser.auth.user == nil)
            #expect(try await other.http.send(get).status == 200)
            #expect(other.auth.user?.id == user)
            // Only a new start of the app takes whoever is there.
            #expect(try await heimdall.client(store: LockedStore(heimdall.store)).auth.ready()?.id == user)
        }
    }

    private static let ways = ["send", "stream", "events"]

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

    @Test(arguments: ways, [true, false]) func aCallAfterTheChangeEndsTheSession(_ way: String, _ loserBegan: Bool) async throws {
        let pair = try await Pair(loserBegan: loserBegan)
        try await pair.change()
        let error = await write(pair.loser, way)
        #expect(error?.status == 401 && error?.code == "invalid_grant")
        #expect(pair.heimdall.requests("/x").count == 1)
        try await pair.expectLost()
    }

    @Test(arguments: ways, [true, false]) func aCallDuringTheChangeEndsTheSession(_ way: String, _ loserBegan: Bool) async throws {
        let pair = try await Pair(loserBegan: loserBegan)
        let slow = Signal()
        pair.heimdall.change { $0.slow = slow }
        async let call = write(pair.loser, way)
        try await until { !pair.heimdall.requests("/x").isEmpty }
        try await pair.change()
        pair.heimdall.change { $0.slow = nil }
        slow.fire()
        let error = await call
        #expect(error?.status == 401 && error?.code == "invalid_grant")
        #expect(pair.heimdall.requests("/x").count == 1)
        try await pair.expectLost()
    }

    /// The token has ended by itself, so nothing goes out before the renewal.
    @Test(arguments: ways, [true, false]) func aRenewalAfterTheChangeEndsTheSession(_ way: String, _ loserBegan: Bool) async throws {
        let pair = try await Pair(loserBegan: loserBegan)
        pair.heimdall.time.advance(.seconds(601))
        try await pair.change()
        #expect(await write(pair.loser, way)?.code == "invalid_grant")
        #expect(pair.heimdall.requests("/x").isEmpty)
        try await pair.expectLost()
    }

    /// The renewal is refused, because the session ended first, or it is done and its answer comes too late.
    @Test(arguments: ways, [(true, true), (true, false), (false, true), (false, false)])
    func aRenewalUnderWayDuringTheChangeEndsTheSession(_ way: String, _ order: (loserBegan: Bool, done: Bool)) async throws {
        let (loserBegan, done) = order
        let pair = try await Pair(loserBegan: loserBegan), heimdall = pair.heimdall
        let hold = Signal(), before = heimdall.renewals.count, first = heimdall.refresh
        heimdall.change { if done { $0.holdAnswer = hold } else { $0.hold = hold } }
        heimdall.time.advance(.seconds(601))
        async let call = write(pair.loser, way)
        try await until { heimdall.renewals.count > before && (!done || heimdall.refresh != first) }
        let late = heimdall.refresh
        try await pair.change()
        hold.fire()
        #expect(await call?.code == "invalid_grant")
        #expect(heimdall.requests("/x").isEmpty)
        // What came too late belongs to nobody.
        if done { #expect(heimdall.revoked.contains(late ?? "none")) }
        try await pair.expectLost()
    }

    @Test(arguments: [true, false]) func anotherSessionOfTheSameUserIsAnotherSession(_ loserBegan: Bool) async throws {
        let pair = try await Pair(loserBegan: loserBegan)
        try await pair.change(to: "usr_1")
        #expect(await write(pair.loser, "send")?.code == "invalid_grant")
        #expect(pair.heimdall.requests("/x").count == 1)
        try await pair.expectLost("usr_1")
    }

    @Test func aSignOutInOneIsASignOutInTheOther() async throws {
        let pair = try await Pair(loserBegan: true)
        _ = try await pair.other.auth.signOut()
        pair.heimdall.expire()
        #expect(await write(pair.loser, "send")?.code == "invalid_grant")
        #expect(pair.loser.auth.user == nil && pair.told.values == [nil] && pair.heimdall.requests("/x").count == 1)
    }

    @Test func readyFindsTheChangeToo() async throws {
        let pair = try await Pair(loserBegan: true)
        try await pair.change()
        #expect(try await pair.loser.auth.ready() == nil)
        try await pair.expectLost()
    }

    /// The first user cannot be confirmed as signed out, because their token is not there any more.
    @Test func aSignOutAfterTheChangeTakesNothingAway() async throws {
        let pair = try await Pair(loserBegan: true)
        try await pair.change()
        #expect(try await pair.loser.auth.signOut() == false)
        try await pair.expectLost()
    }

    /// The store was locked at a renewal. What waits to be written is of the first user.
    @Test func aTokenThatWaitsForTheStoreIsNotWrittenOverTheNextUser() async throws {
        let pair = try await Pair(loserBegan: true)
        pair.store.lock(reads: false, writes: true)
        pair.heimdall.time.advance(.seconds(601))
        #expect(try await pair.loser.http.send(get).status == 200)
        try await pair.change()
        pair.store.lock(reads: false, writes: false)
        #expect(await write(pair.loser, "send")?.code == "invalid_grant")
        try await pair.expectLost()
    }

    /// The store was locked at a sign-out. What waits to be removed is of the first user.
    @Test func aRemovalThatWaitsForTheStoreLeavesTheNextUser() async throws {
        let pair = try await Pair(loserBegan: true)
        pair.store.lock(reads: false, writes: true)
        #expect(await failure { try await pair.loser.auth.signOut() }?.reason == .storeUnavailable)
        try await pair.change()
        pair.store.lock(reads: false, writes: false)
        try await pair.expectLost()
    }

    /// One after the other renews the same session, each with the token that the one before brought.
    @Test func theSameSessionIsRenewedInBothByTurns() async throws {
        let pair = try await Pair(loserBegan: true), heimdall = pair.heimdall
        for _ in 0..<2 {
            heimdall.time.advance(.seconds(601))
            #expect(try await pair.loser.http.send(get).status == 200)
            #expect(try await pair.other.http.send(get).status == 200)
        }
        #expect(pair.loser.auth.user?.id == "usr_1" && pair.other.auth.user?.id == "usr_1" && pair.told.values.isEmpty)
        #expect(heimdall.kept?.refresh == heimdall.refresh && heimdall.revoked.isEmpty)
    }

    /// A sign-in in this app is the app's own wish, whoever is there.
    @Test func theLoserCanSignIn() async throws {
        let pair = try await Pair(loserBegan: true)
        try await pair.change()
        #expect(await write(pair.loser, "send")?.code == "invalid_grant")
        pair.heimdall.change { $0.subject = "usr_3" }
        #expect(try await pair.loser.auth.signIn().id == "usr_3")
        #expect(try await pair.loser.http.send(get).status == 200)
        pair.heimdall.expire()
        #expect(await write(pair.other, "send")?.code == "invalid_grant")
        #expect(pair.other.auth.user == nil && pair.heimdall.kept?.id == "usr_3")
    }
}
