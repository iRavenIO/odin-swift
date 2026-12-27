import CryptoKit
import Foundation

/// Where the token of a signed-in user comes from.
///
/// A call belongs to the session it began in: it asks for the number once, at its start, and gets no token of another
/// session. Otherwise what one user wrote could go out as the next user.
protocol TokenSource: Sendable {
    /// The number of the session now. It changes when a session begins and when one ends.
    var session: Int { get }
    /// The token to send, or nil when nobody is signed in. Throws when the session is over.
    func token(of session: Int) async throws -> Secret?
    /// Another token than `used`, which was refused, or nil when there is none. Throws when the session is over.
    func token(of session: Int, after used: Secret) async throws -> Secret?
    /// The new token was refused as well.
    func refuse(_ used: Secret, of session: Int) async
}

/// One try to send a batch of traces. It belongs to a session that began earlier and is not sent without a user. The
/// queue waits between the tries, and a refusal is no reason to sign the user out.
struct BatchTry: Sendable {
    let session: Int
    /// How many tries came before it, of `most` that may follow the first.
    let tried: Int
    static let most = 2
    /// Gets the head of each answer.
    let heard: @Sendable (Head) -> Void
    /// Gets the wait before the next try when there may be one.
    let again: @Sendable (Duration) -> Void
}

/// How a call is sent: the credential, the idempotency key, the tries, the time limit, the bounds and the errors.
struct Sender: RawHTTP {
    /// What came of a try that gave no good answer.
    enum Failed {
        case status(Int)
        /// Without a whole answer. Whether anything was sent, and whether another try would end the same way.
        case broken(sent: Bool, lasting: Bool)
    }

    private static let waits: [Duration] = [.milliseconds(500), .seconds(1), .seconds(2)]
    private static let longestRetryAfter: TimeInterval = 10

    /// The wait before the next try, or nil when there is none: one table for the calls of the app and for the
    /// traces. `asked` is the time that the server named, and `repeatable` whether doing it twice
    /// leaves what doing it once leaves.
    static func wait(after failed: Failed, asked: TimeInterval?, repeatable: Bool, tried: Int, most: Int = waits.count, chance: Double) -> Duration? {
        // Nothing is sent before the time that the server named, and a longer one is not waited for.
        guard tried < min(most, waits.count), (asked ?? 0) <= longestRetryAfter else { return nil }
        let own = waits[tried] * (1 + 0.25 * chance)
        switch failed {
        case .status(429): return asked.map { .seconds($0) }
        case .status(502), .status(503), .status(504): return repeatable ? max(own, .seconds(asked ?? 0)) : nil
        case .status: return nil
        case .broken(let sent, let lasting): return !lasting && (repeatable || !sent) ? own : nil
        }
    }

    /// An answer above this many bytes that breaks off is asked for once more, not three times.
    private static let largeAnswer = 1 << 20
    /// A request of at most this many bytes is sent before anybody can answer it.
    private static let smallRequest = 1 << 16
    /// How long the system may take to say that a request was sent, once its good answer is here.
    private static let rest: Duration = .seconds(5)
    private static let reads: Set = ["GET", "HEAD", "OPTIONS"]
    /// Doing one of these twice leaves what doing it once leaves.
    private static let repeatable = reads.union(["PUT", "DELETE"])
    /// Codes of a 401 that say nothing about the token of the call.
    private static let otherRefusals: Set = ["invalid_credentials", "invalid_grant", "invalid_key", "second_factor_required"]

    /// The address of the installation, without a slash at the end.
    let base: String
    var timeout: Duration = .seconds(60)
    var maxAnswerBytes = 100_000_000
    var maxEventBytes = 10_000_000
    var tokens: (any TokenSource)?
    var timing: any Timing = SystemTiming()
    /// Credentials in the bodies of the requests. No error repeats them.
    var hidden: [Secret] = []
    /// Set for the traces alone: then a call has one try.
    var batch: BatchTry?
    /// Whether the client has asked for facts alone.
    var facts = false
    /// The session of an operation that takes several calls. Without it a call takes the session of its first moment.
    var session: Int?
    /// Gets the head of the good answer.
    var heard: Heard?
    /// Sent in place of the body.
    var upload: LocalFile?
    /// Whether the checksum in the `ETag` of a whole answer has to agree.
    var checksummed = false
    /// Whether a call has one try, because the caller waits by itself.
    var once = false

    /// The number of the session that a call would belong to.
    var current: Int { batch?.session ?? session ?? tokens?.session ?? 0 }

    /// The same, for calls that belong together: all of them stay with the session of now.
    func pinned() -> Sender {
        var other = self
        other.session = current
        return other
    }

    func send(_ request: RawRequest) async throws -> RawAnswer {
        let answer = try await call(request, .whole)
        return RawAnswer(status: answer.head.status, requestId: answer.requestId, body: answer.body, headers: answer.head.headers)
    }

    func stream(_ request: RawRequest) async throws -> ByteStream {
        let answer = try await call(request, .bytes)
        return ByteStream(reading: Reading(answer.exchange, Pieces(answer.head), timing: timing, silence: timeout))
    }

    func events(_ request: RawRequest) async throws -> EventStream {
        let answer = try await call(request, .events)
        let decoder = Events(largest: maxEventBytes, last: .init(path: request.path))
        return EventStream(reading: Reading(answer.exchange, decoder, timing: timing, silence: timeout))
    }

    // MARK: one call

    private enum Reads { case whole, bytes, events }

    /// What one try gave: an answer, whole unless it is a stream, or nothing.
    private enum Outcome {
        case answered(Exchange, Head, Data)
        case broken(Broken)
    }

    /// A successful answer. The id of the request holds no credential.
    private struct Answer {
        let exchange: Exchange, head: Head, body: Data, requestId: String
    }

    private func call(_ request: RawRequest, _ reads: Reads) async throws -> Answer {
        // Before anything is waited for: this is the user whose call it is.
        let session = current
        let end = timing.now + timeout
        var prepared = try prepare(request, reads)
        join(&prepared, request.path, session)
        let repeatable = request.idempotent || Self.repeatable.contains(request.method)
        var token = try await within(end) { try await tokens?.token(of: session) }
        if batch != nil && token == nil { throw OdinError.ended }
        var sent = SentCredentials(hidden)
        var tried = batch?.tried ?? 0, renewed = false, largeBroke = false
        var last: OdinError?
        while true {
            try Task.checkCancellation()
            if let token {
                // Nothing goes out for a user who has left.
                guard tokens?.session == session else { throw OdinError.ended }
                prepared.setValue("Bearer " + token.reveal(), forHTTPHeaderField: "Authorization")
                sent.add(token)
            }
            // The system would send a file that is gone as an empty one. Other bytes under the same version and key would be
            // another write: then the refusal of the first ones is the answer.
            do { try upload?.look() } catch { throw last ?? error }
            let outcome = try await once(prepared, reads, end)

            let failed: Failed
            let failure: OdinError
            switch outcome {
            case .broken(let broken):
                failure = unanswered(broken.reason)
                failed = .broken(sent: broken.reason != .notConnected, lasting: broken.lasting || (broken.large && largeBroke))
                largeBroke = largeBroke || broken.large
            case .answered(let exchange, let head, let body):
                if head.isSuccess {
                    let requestId = sent.clean(head.requestId)
                    guard reads != .events || head.mediaType == "text/event-stream" else {
                        exchange.cancel()
                        throw OdinError(status: head.status, reason: .unexpectedAnswer, message: "The answer is not a stream of events",
                                        requestId: requestId)
                    }
                    heard?.keep(head)
                    return Answer(exchange: exchange, head: head, body: body, requestId: requestId)
                }
                failure = refusal(head, body, sent)
                failed = .status(head.status)
                last = failure
                if head.status == 401, let used = token, !Self.otherRefusals.contains(failure.code) {
                    let asked = failure.retryAfter ?? 0
                    guard asked <= Self.longestRetryAfter else { throw failure }
                    if renewed {
                        // Saga's word on a trace is about the trace alone.
                        if batch == nil, failure.code == "invalid_token" { try? await within(end) { await tokens?.refuse(used, of: session) } }
                        throw failure
                    }
                    let pause = Duration.seconds(asked)
                    guard timing.now + pause < end else { throw failure }
                    if pause > .zero { try await timing.pause(pause) }
                    guard let next = try await within(end, { try await tokens?.token(of: session, after: used) }) else { throw failure }
                    token = next
                    renewed = true
                    continue  // the renewal is not one of the tries
                }
            }
            let most = once ? 0 : batch == nil ? Self.waits.count : BatchTry.most
            guard let wait = Self.wait(after: failed, asked: failure.retryAfter, repeatable: repeatable, tried: tried, most: most, chance: timing.random()) else {
                throw failure
            }
            batch?.again(wait)
            // A wait that would pass the limit is not begun.
            guard batch == nil, timing.now + wait < end else { throw failure }
            try await timing.pause(wait)
            last = failure
            tried += 1
        }
    }

    /// Runs `work` until `end`, the end of this call.
    private func within<T: Sendable>(_ end: Duration, _ work: @escaping @Sendable () async throws -> T) async throws -> T {
        do {
            return try await timing.within(end, work)
        } catch is LimitPassed {
            throw unanswered(.timeout)
        }
    }

    private func once(_ request: URLRequest, _ reads: Reads, _ end: Duration) async throws -> Outcome {
        let exchange = Exchange(whole: reads == .whole ? maxAnswerBytes : nil)
        let size = upload?.size ?? request.httpBody?.count ?? 0
        do {
            return try await timing.within(end) {
                exchange.start(request, file: upload?.url)
                let head = try await exchange.head()
                batch?.heard(head)
                if head.isSuccess && reads != .whole { return .answered(exchange, head, Data()) }
                do {
                    let body = try await whole(exchange, head, sending: size)
                    return .answered(exchange, head, body)
                } catch let broken as Broken where !head.isSuccess {
                    _ = broken  // the status says enough
                    return .answered(exchange, head, Data())
                }
            }
        } catch is LimitPassed {
            exchange.cancel()
            // The status of a refusal says enough, whether or not the rest of it came.
            if let head = exchange.come, !head.isSuccess { return .answered(exchange, head, Data()) }
            return .broken(Broken(reason: .timeout))
        } catch var broken as Broken {
            exchange.cancel()
            // A large request is sent once more at most, as a large answer is asked for.
            if size > Self.largeAnswer { broken.large = true }
            return .broken(broken)
        } catch {
            exchange.cancel()
            throw error
        }
    }

    /// The whole body, refused as soon as it is larger than it may be. `sending` is the length of the request's body.
    ///
    /// A server may answer before it has read the request. The system gives such an answer at once, but its end only when
    /// the rest is sent, which may never be. A refusal is the answer all the same. A good answer to a part is none.
    private func whole(_ exchange: Exchange, _ head: Head, sending: Int) async throws -> Data {
        var body = Data()
        // What fits into the buffers of the system is sent, whoever reads it.
        let early = sending > Self.smallRequest, limit = timing.now + Self.rest
        do {
            while true {
                if early && isAll(body, head) {
                    if !head.isSuccess {
                        exchange.cancel()
                        return body
                    }
                    do {
                        try await timing.within(timing.now + Self.rest) { while try await exchange.next() != nil {} }
                    } catch is LimitPassed {
                        throw Broken(reason: .incomplete)
                    }
                    break
                }
                let next: Data?
                if early && !head.isSuccess {
                    // Not every form of an answer shows that it is whole. What came in this time is the refusal.
                    do { next = try await timing.within(limit) { try await exchange.next() } } catch is LimitPassed { return body }
                } else {
                    next = try await exchange.next()
                }
                guard let piece = next else { break }
                guard body.count + piece.count <= maxAnswerBytes else {
                    exchange.cancel()
                    throw Broken(reason: .answerTooLarge, lasting: true)
                }
                body.append(piece)
            }
            if head.isSuccess && exchange.bodySent < sending { throw Broken(reason: .incomplete, lasting: true) }
            if checksummed, head.status == 200, let sum = head.checksum {
                guard hex(SHA256.hash(data: body)) == sum else { throw Broken(reason: .incomplete, lasting: exchange.endIsShown) }
            } else if !exchange.endIsShown {
                try checkEnd(body, head)
            }
        } catch var broken as Broken {
            // The server said that it was done with a part.
            if head.isSuccess && sending > 0 && exchange.bodySent < sending { broken.lasting = true }
            broken.large = max(body.count, head.headers["content-length"].flatMap { Int($0) } ?? 0) > Self.largeAnswer
            throw broken
        }
        return body
    }

    /// Whether these bytes are the whole answer, before the system says so. The length counts only for bytes that came as
    /// they are: that of a packed answer is the length of the packed bytes. Otherwise JSON shows it by its last bracket.
    private func isAll(_ body: Data, _ head: Head) -> Bool {
        if head.headers["transfer-encoding"] == nil, head.headers["content-encoding"] == nil, let length = head.headers["content-length"].flatMap({ Int($0) }) {
            return body.count >= length
        }
        guard head.mediaType == "application/json", body.count <= Self.largeAnswer, body.last(where: { $0 > 0x20 }) == 0x7D else { return false }
        return (try? checkEnd(body, head)) != nil
    }

    /// Throws unless the bytes show by themselves that they are all. A part of them is asked for again, because the
    /// break may be gone by then; what will not change is not.
    private func checkEnd(_ body: Data, _ head: Head) throws {
        if head.isGzip {
            let check = Gzip()
            check.feed(body)
            if check.stand != .whole { throw Broken(reason: .incomplete, lasting: check.stand == .wrong) }
        } else if head.mediaType == "application/json" {
            // Half an object is no JSON.
            switch JSONShape(body) {
            case .refused: throw Broken(reason: .unexpectedAnswer, lasting: true)
            case .open: throw Broken(reason: .incomplete)
            case .closed:
                if (try? JSONSerialization.jsonObject(with: body)) == nil { throw Broken(reason: .incomplete, lasting: true) }
            }
        } else {
            throw Broken(reason: .endUnknown, lasting: true)
        }
    }

    // MARK: the request and the error

    private func prepare(_ request: RawRequest, _ reads: Reads) throws -> URLRequest {
        // Without the slash, a path such as "@host" would name another server.
        let safe = request.path.hasPrefix("/") && request.path.utf8.allSatisfy { isLetterOrDigit($0) || "%-._~!$&'()*+,;=:@/".utf8.contains($0) }
        let question = request.query.isEmpty ? "" : "?" + encoded(request.query)
        guard safe, let url = URL(string: base + request.path + question, encodingInvalidCharacters: false) else {
            throw OdinError(reason: .invalidUse, message: "Not a path of the installation")
        }
        var result = URLRequest(url: url)
        result.httpMethod = request.method
        result.httpShouldHandleCookies = false
        result.setValue(reads == .events ? "text/event-stream" : "*/*", forHTTPHeaderField: "Accept")
        result.setValue("odin-swift", forHTTPHeaderField: "User-Agent")
        if let body = request.body {
            if upload == nil { result.httpBody = body.data }
            // This type says nothing, and Muninn would store it over the one that the file has. A caller may still name it.
            if body.type != "application/octet-stream" {
                result.setValue(body.type, forHTTPHeaderField: "Content-Type")
            } else if upload != nil {
                // Empty is the same as none for Muninn. Without it the system puts this type in by itself for a file.
                result.setValue("", forHTTPHeaderField: "Content-Type")
            }
        }
        for (name, value) in request.headers {
            let lower = name.lowercased()
            let named = !name.isEmpty && name.utf8.allSatisfy { isLetterOrDigit($0) || "!#$%&'*+.^_`|~-".utf8.contains($0) }
            // The credential of a call is the token of the signed-in user, and no other.
            guard named, !["authorization", "x-api-key", "host", "content-length", "cookie"].contains(lower),
                  value.utf8.allSatisfy({ (0x20...0x7E).contains($0) || $0 == 0x09 }) else {
                throw OdinError(reason: .invalidUse, message: "Not a header that can be sent")
            }
            result.setValue(value, forHTTPHeaderField: name)
        }
        // One key for every try of this write.
        if !Self.reads.contains(request.method), (result.value(forHTTPHeaderField: "Idempotency-Key") ?? "").isEmpty {
            result.setValue(try randomBytes(16).base64url, forHTTPHeaderField: "Idempotency-Key")
        }
        return result
    }

    /// Joins a model call to the block that runs, and asks for facts alone where the app has asked for them.
    private func join(_ request: inout URLRequest, _ path: String, _ session: Int) {
        let frame = Present.frame
        // For every route: one that does not know the header loses nothing by it. `off` asks for even less.
        if facts || frame?.facts == true, request.value(forHTTPHeaderField: "Odin-Trace") != "off" {
            request.setValue("facts", forHTTPHeaderField: "Odin-Trace")
        }
        // Another installation learns nothing of the trace.
        guard let frame, frame.isOpen, frame.number == session, let own = tokens as? Session, own === frame.session, Frame.isModelCall(path),
              request.value(forHTTPHeaderField: "Odin-Trace-Id") == nil, request.value(forHTTPHeaderField: "Odin-Parent-Id") == nil else { return }
        for (name, value) in frame.headers(facts: false) where request.value(forHTTPHeaderField: name) == nil {
            request.setValue(value, forHTTPHeaderField: name)
        }
    }

    private func refusal(_ head: Head, _ body: Data, _ sent: SentCredentials) -> OdinError {
        let fields = (try? decoded([String: JSONValue].self, from: body)) ?? [:]
        let error = fields["error"]?.object ?? [:]
        let given = error["request_id"]?.string ?? head.requestId
        // The OpenID Connect routes answer {"error": "<code>"}. Of an answer in another form nothing goes into the error.
        let code = error["code"]?.string ?? fields["error"]?.string ?? ""
        return OdinError(
            code: sent.cleanCode(code), status: head.status,
            message: error["message"]?.string.map { sent.clean($0) } ?? "HTTP \(head.status)", requestId: sent.clean(given),
            details: error["details"].map { sent.clean($0) }?.object ?? [:],
            retryAfter: retryAfter(head.headers["retry-after"], now: timing.date))
    }
}
