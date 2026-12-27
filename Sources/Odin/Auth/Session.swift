import Foundation
import os

/// The session of one application at one installation. Every client of the app with the same address, client id and
/// store shares it, because a refresh token works once: two that renew with the same one would end the session.
///
/// The access token lives in memory only. The store holds the refresh token, the id and the name of the user, and the
/// mark of the session.
///
/// Another process may share the store and change what is in it. A session belongs to the one it was begun for, who is
/// held in memory. When the store holds anybody else, or nobody, the session has ended: it takes nothing from there, and
/// changes nothing there. Whoever is in the store is taken once, at the first look after the start of the app.
actor Session: TokenSource {
    /// Renewed this long before the end.
    private static let early = Duration.seconds(30)

    private struct Key: Hashable {
        let base: String, clientId: String, store: ObjectIdentifier
    }
    // They are never let go, so that no second one can appear beside a renewal under way.
    private static let all = OSAllocatedUnfairLock(initialState: [Key: Session]())

    static func shared(base: String, clientId: String, store: any TokenStore, timing: any Timing) -> Session {
        all.withLock { all in
            let key = Key(base: base, clientId: clientId, store: ObjectIdentifier(store))
            if let session = all[key] { return session }
            let session = Session(base: base, clientId: clientId, store: store, timing: timing)
            all[key] = session
            return session
        }
    }

    private struct Access {
        let value: Secret
        let renewAt: Duration
        let expiresAt: Duration
    }

    private let base: String
    let issuer: String
    let clientId: String
    private let store: any TokenStore
    private let name: String
    let timing: any Timing

    private enum Stand { case unread, nobody, user(Owner) }
    private enum Removal { case of(Owner), ofWhoever }

    private var stand = Stand.unread
    private var access: Access?
    /// Grows at every end and every beginning: an answer that was asked for before it is not taken.
    private let count = OSAllocatedUnfairLock(initialState: 0)
    /// Without waiting for the actor, so that a call knows its session from its first moment.
    nonisolated var session: Int { count.withLock { $0 } }
    /// Grows when the app signs the user out. A sign-in that began before it is not taken.
    private(set) var signOuts = 0
    /// The sessions of which the installation confirmed the end of what a renewal brought after them.
    private var lateRevoked: Set<Int> = []
    private var renewing: (session: Int, task: Task<Secret, any Error>)?
    /// A new refresh token that the store did not take. The one in the store is used up.
    private var unsaved: Kept?
    /// What the store did not remove. It counts as gone.
    private var toRemove: Removal?
    /// The installation asked to wait this long before the next renewal.
    private var blocked: (until: Duration, error: OdinError)?
    private var signingIn = false
    private var listeners: [Int: @Sendable (User?) -> Void] = [:]
    private var added = 0

    private let queue = OSAllocatedUnfairLock<TraceQueue?>(initialState: nil)
    /// The traces of every client of this session wait here. Made at the first use.
    nonisolated var traces: TraceQueue {
        queue.withLock { queue in
            if let queue { return queue }
            let new = TraceQueue(session: self)
            queue = new
            return new
        }
    }

    private let shown = OSAllocatedUnfairLock<User?>(initialState: nil)
    nonisolated var user: User? { shown.withLock { $0 } }

    private init(base: String, clientId: String, store: any TokenStore, timing: any Timing) {
        self.base = base
        issuer = base + "/heimdall"
        self.clientId = clientId
        self.store = store
        self.timing = timing
        name = "\(clientId)@\(base)"
    }

    /// Without the credential of a user. `hiding` names what the body of the request holds: no error repeats it.
    nonisolated func http(hiding secrets: [Secret] = []) -> any RawHTTP {
        Sender(base: base, timeout: .seconds(30), timing: timing, hidden: secrets)
    }

    /// For the traces of one session: one try, with the token of that session or not at all.
    nonisolated func sender(of batch: BatchTry) -> any RawHTTP {
        Sender(base: base, timeout: .seconds(10), maxAnswerBytes: 1 << 20, tokens: self, timing: timing, batch: batch)
    }

    // MARK: the user

    func listen(_ listener: @escaping @Sendable (User?) -> Void) -> Int {
        added += 1
        listeners[added] = listener
        return added
    }

    func unlisten(_ number: Int) { listeners[number] = nil }

    private func show(_ user: User?) {
        let changed = shown.withLock { shown in
            defer { shown = user }
            return shown != user
        }
        if changed { for key in listeners.keys.sorted() { listeners[key]?(user) } }
    }

    /// The user that is kept, renewed when the installation answers.
    func ready() async throws -> User? {
        do {
            guard let kept = try stored() else { return user }
            if user == nil { show(User(id: kept.id, name: kept.name, groups: [], attributes: [:])) }
            _ = try await token(of: session)
        } catch let error as OdinError {
            // Without a network the user stays signed in. When the session has ended, there is no user.
            if error.reason == .storeUnavailable { throw error }
        }
        return user
    }

    // MARK: what is kept

    private func read() throws -> Kept? { try store.read(name).flatMap { Kept($0) } }

    /// Removes what is still to be removed, and nothing of anybody else.
    private func remove() throws {
        switch toRemove {
        case .of(let owner): if try read()?.owner == owner { try store.remove(name) }
        case .ofWhoever: try store.remove(name)
        case nil: return
        }
        toRemove = nil
    }

    /// What is kept of this session, or nil when nobody is signed in. Ends the session and throws when the store holds
    /// another one or none. Nothing is written before this is known.
    private func stored() throws -> Kept? {
        try remove()
        switch stand {
        case .nobody: return nil
        case .unread:
            let kept = try read()
            stand = kept.map { .user($0.owner) } ?? .nobody
            return kept
        case .user(let owner):
            guard let kept = try read(), kept.owner == owner else {
                end()
                throw OdinError.ended
            }
            guard let unsaved else { return kept }
            try store.write(try unsaved.secret(), as: name)
            self.unsaved = nil
            return unsaved
        }
    }

    /// Nobody is signed in any more. The listeners hear of it once.
    private func end() {
        count.withLock { $0 += 1 }
        stand = .nobody
        access = nil
        unsaved = nil
        blocked = nil
        queue.withLock { $0 }?.forgetOthers()
        show(nil)
    }

    /// Ends the session and removes it from this device.
    private func forget() throws {
        switch stand {
        case .user(let owner): toRemove = .of(owner)
        case .unread: toRemove = .ofWhoever
        case .nobody: break
        }
        end()
        try remove()
    }

    // MARK: tokens for the calls

    /// Throws when this is not the session any more.
    private func check(_ session: Int) throws {
        guard session == self.session else { throw OdinError.ended }
    }

    func token(of session: Int) async throws -> Secret? {
        try check(session)
        if let access, timing.now < access.renewAt { return access.value }
        let left = { [timing] (access: Access?) in access.flatMap { timing.now < $0.expiresAt ? $0.value : nil } }
        do {
            if renewing?.session != session, try stored() == nil { return left(access) }
            return try await renew(session)
        } catch let error as OdinError {
            // The token that is left still works, unless it is one of the next user.
            guard session == self.session, let still = left(access) else { throw error }
            return still
        }
    }

    func token(of session: Int, after used: Secret) async throws -> Secret? {
        try check(session)
        guard let access else { return nil }
        // Another call may have renewed since this one was sent.
        if !access.value.same(as: used) { return access.value }
        if renewing?.session != session, try stored() == nil { return nil }
        return try await renew(session)
    }

    func refuse(_ used: Secret, of session: Int) async {
        guard session == self.session, let access, access.value.same(as: used) else { return }
        let old = try? stored()
        guard session == self.session else { return }
        try? forget()
        if let old { _ = await revoke(Secret(old.refresh)) }
    }

    /// One renewal of a session at a time, however many calls wait. A caller that is cancelled does not end it for the
    /// others. A renewal of the session before may still be under way: nobody of this one waits for it.
    private func renew(_ session: Int) async throws -> Secret {
        let task: Task<Secret, any Error>
        if let renewing, renewing.session == session {
            task = renewing.task
        } else {
            task = Task { try await self.renewNow(session) }
            renewing = (session, task)
        }
        let token = try await value(of: task)
        try check(session)
        return token
    }

    private func renewNow(_ session: Int) async throws -> Secret {
        defer { if renewing?.session == session { renewing = nil } }
        try check(session)
        if let blocked, timing.now < blocked.until { throw blocked.error }
        blocked = nil
        guard let kept = try stored() else { throw OdinError.ended }
        let tokens: Tokens
        do {
            tokens = try await grant(.init(clientId: clientId, grantType: .refreshToken, refreshToken: kept.refresh))
        } catch let error as OdinError {
            try check(session)
            if error.code == "invalid_grant" {
                try? forget()
                throw OdinError.ended
            }
            if let wait = error.retryAfter { blocked = (timing.now + .seconds(wait), error) }
            throw error
        }
        guard session == self.session else {
            // Signed out, or signed in anew, meanwhile.
            if await revoke(tokens.refresh) { lateRevoked.insert(session) }
            throw OdinError.ended
        }
        do {
            let subject = try tokens.subject(for: clientId)
            guard subject == kept.id else { throw OdinError(reason: .tokenRefused, message: "A token was refused: subject") }
            let user = tokens.user(subject, name: kept.name)
            unsaved = Kept(refresh: tokens.refresh, user: user, mark: kept.mark)
            // The store may be locked by now: the new token is written at the next chance. Or it holds somebody else by
            // now: then the session has ended.
            _ = try? stored()
            try check(session)
            take(tokens, user)
            return tokens.access
        } catch {
            // The old refresh token is used up, and the new one is not ours to keep.
            if session == self.session { try? forget() }
            _ = await revoke(tokens.refresh)
            throw error
        }
    }

    private func take(_ tokens: Tokens, _ user: User) {
        let now = timing.now
        access = Access(value: tokens.access, renewAt: now + tokens.life - min(Self.early, tokens.life / 2), expiresAt: now + tokens.life)
        show(user)
    }

    func grant(_ body: HeimdallRaw.PostTokenBody) async throws -> Tokens {
        let secrets = [body.refreshToken, body.code, body.codeVerifier].compactMap { $0.map { Secret($0) } }
        return try await usable(try await HeimdallRaw.postToken(over: http(hiding: secrets), body: body))
    }

    /// The tokens of an answer. When one of them cannot be used, the session behind them is ended.
    func usable(_ answer: HeimdallRaw.Tokens) async throws -> Tokens {
        do {
            return try Tokens(answer)
        } catch {
            if isPlain(answer.refreshToken) { _ = await revoke(Secret(answer.refreshToken)) }
            throw error
        }
    }

    private struct Fixed: TokenSource {
        let value: Secret
        var session: Int { 0 }
        func token(of session: Int) -> Secret? { value }
        func token(of session: Int, after used: Secret) -> Secret? { nil }
        func refuse(_ used: Secret, of session: Int) {}
    }

    /// Calls with this access token, which is not taken yet.
    nonisolated func http(with access: Secret) -> any RawHTTP {
        Sender(base: base, timeout: .seconds(30), tokens: Fixed(value: access), timing: timing)
    }

    /// Whether the installation confirmed the end of the session.
    func revoke(_ refresh: Secret) async -> Bool {
        do {
            try await HeimdallRaw.revokeToken(over: http(hiding: [refresh]), body: .init(clientId: clientId, token: refresh.reveal()))
            return true
        } catch {
            return false
        }
    }

    // MARK: beginning and end

    /// Marks the time between the opening of the sheet and its end, which only one sign-in may have.
    func beginSignIn() throws -> Int {
        if signingIn { throw OdinError(reason: .invalidUse, message: "A sign-in is already open") }
        signingIn = true
        return signOuts
    }

    func endSignIn() { signingIn = false }

    /// Takes the tokens of a sign-in that began after `signOuts` sign-outs. `check` gives the name for the subject of
    /// the access token, or throws. When anything is wrong nothing is kept, the new session is revoked and nobody new
    /// is signed in.
    func adopt(_ tokens: Tokens, after signOuts: Int, _ check: @Sendable (_ subject: String) async throws -> String) async throws -> User {
        do {
            let subject = try tokens.subject(for: clientId)
            let user = tokens.user(subject, name: try await check(subject))
            guard signOuts == self.signOuts else {
                throw OdinError(reason: .signInRefused, message: "The user was signed out while the sign-in was open")
            }
            try remove()
            // Whoever is there gives way: this sign-in is the wish of the app.
            let old = [try read(), unsaved].compactMap { $0?.refresh }
            let new = Kept(refresh: tokens.refresh, user: user, mark: try randomBytes(16).base64url)
            try store.write(try new.secret(), as: name)
            count.withLock { $0 += 1 }
            queue.withLock { $0 }?.forgetOthers()
            stand = .user(new.owner)
            unsaved = nil
            blocked = nil
            take(tokens, user)
            // The session before this one would live on for weeks.
            for refresh in old { _ = await revoke(Secret(refresh)) }
            return user
        } catch {
            _ = await revoke(tokens.refresh)
            throw error
        }
    }

    /// Forgets the session and then revokes it. True when the installation confirmed that it has ended.
    func signOut() async throws -> Bool {
        let ending = session
        let running = renewing?.session == ending ? renewing?.task : nil
        let held = Result { try stored() }
        let old = unsaved ?? (try? held.get())
        signOuts += 1
        let removed = Result { try forget() }
        // Not a part of the caller's task: a caller that is cancelled does not keep the session alive.
        let end = Task<Bool, any Error> {
            // A renewal under way brings the token that has to be revoked, and revokes it itself.
            _ = await running?.result
            var confirmed = running == nil || self.lateRevoked.contains(ending)
            if let old {
                confirmed = await self.revoke(Secret(old.refresh)) && confirmed
            } else if case .failure = held {
                confirmed = false
            }
            return confirmed
        }
        let confirmed = try await value(of: end)
        try removed.get()
        return confirmed
    }

    /// Deletes the account of the user of this session, and then forgets the session. True when the store removed it.
    func deleteAccount() async throws -> Bool {
        try Task.checkCancellation()
        // Nobody's account is deleted whom the app has not seen signed in, or who has left the store since.
        guard user != nil, let person = try stored()?.id else {
            throw OdinError(reason: .invalidUse, message: "Nobody is signed in")
        }
        // The session of now: a user who signs in meanwhile keeps their account and their session. One try: after a
        // deletion whose answer was lost, the installation answers a second one as if the app had no right to ask.
        let ending = session
        let http = Sender(base: base, timeout: .seconds(30), tokens: self, timing: timing, session: ending, once: true)
        // Not a part of the caller's task: a caller that is cancelled leaves no session of a deleted account behind.
        return try await Task {
            do {
                try await HeimdallRaw.deleteMe(over: http)
            } catch let error as OdinError {
                if Self.asksForSignIn(error) {
                    throw OdinError(code: error.code, status: error.status, reason: .signInAgain, message: error.message,
                                    requestId: error.requestId, details: error.details, retryAfter: error.retryAfter)
                }
                if Self.isOpen(error) { await self.askWhetherEnded(ending) }
                throw self.user == nil ? OdinError.ended : error
            }
            return self.forgetDeleted(person, ending)
        }.value
    }

    private static func asksForSignIn(_ error: OdinError) -> Bool {
        error.status == 403 && error.code == "forbidden" && error.details["reason"]?.string == "sign_in_again"
    }

    /// Whether the account may be deleted in spite of this error. A 403 without a reason is the answer to an app that is
    /// not marked, and also to a session that has ended while its access token is still taken.
    private static func isOpen(_ error: OdinError) -> Bool {
        switch error.status {
        case 0: error.reason != .notConnected
        case 403: error.details["reason"] == nil
        default: error.status < 300 || error.status >= 500
        }
    }

    /// Asks with the refresh token. When it is refused, the session has ended and the renewal forgets it. Any other
    /// answer, or none, leaves everything as it was.
    private func askWhetherEnded(_ session: Int) async {
        // One that began before the deletion proves nothing.
        if let renewing, renewing.session == session { _ = await renewing.task.result }
        guard session == self.session else { return }
        _ = try? await renew(session)
    }

    /// The installation has ended every session of the account, so there is nothing to revoke. A renewal under way sees
    /// that its session is over. The same person may have signed in once more meanwhile: that session is dead too.
    private func forgetDeleted(_ person: String, _ ending: Int) -> Bool {
        guard ending == session || user?.id == person else { return true }
        signOuts += 1
        do { try forget() } catch { return false }
        return true
    }
}
