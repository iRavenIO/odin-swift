import Foundation
import Testing
import Odin

/// The app's own screens against a real Heimdall. The test `TestAppWithoutOrigin_TheSwiftLibrary` of `heimdall` starts one and
/// gives its address and a person; without them nothing runs here.
private let live = ProcessInfo.processInfo.environment

@Suite(.enabled(if: live["ODIN_LIVE_URL"] != nil), .timeLimit(.minutes(2))) struct LiveTests {
    @Test func aDirectSignInAtARealHeimdall() async throws {
        let base = try #require(live["ODIN_LIVE_URL"].flatMap { URL(string: $0) }), client = try #require(live["ODIN_LIVE_CLIENT"])
        let email = try #require(live["ODIN_LIVE_EMAIL"]), password = try #require(live["ODIN_LIVE_PASSWORD"])
        let odin = try OdinClient(baseURL: base, clientId: client, tokenStore: MemoryStore())

        let wrong = try await odin.auth.signInDirectly()
        await #expect(throws: OdinError.self) { try await wrong.password("not the password", email: email) }
        #expect(odin.auth.user == nil)

        let signIn = try await odin.auth.signInDirectly()
        #expect(try await signIn.password(password, email: email) == .ready)
        let user = try await signIn.finish()
        #expect(user.id == live["ODIN_LIVE_USER"])
        #expect(odin.auth.user == user)
        print("signed in to a real Heimdall as \(user.id)")

        // The whole way of an app: what it was given is taken, and the account goes.
        #expect(try await odin.auth.deleteAccount())
        #expect(odin.auth.user == nil)
    }
}
