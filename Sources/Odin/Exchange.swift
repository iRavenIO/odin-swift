import Foundation
import os

/// The first part of an answer.
struct Head: Sendable {
    let status: Int
    /// By name in small letters.
    let headers: [String: String]

    init?(_ response: URLResponse) {
        guard let response = response as? HTTPURLResponse else { return nil }
        status = response.statusCode
        var headers: [String: String] = [:]
        for (name, value) in response.allHeaderFields {
            if let name = name as? String, let value = value as? String { headers[name.lowercased()] = value }
        }
        self.headers = headers
    }

    var requestId: String { headers["odin-request-id"] ?? "" }
    var isGzip: Bool { ["application/gzip", "application/x-gzip"].contains(mediaType) }
    var isSuccess: Bool { (200...299).contains(status) }
    var mediaType: String {
        (headers["content-type"] ?? "").prefix { $0 != ";" }.trimmingCharacters(in: .whitespaces).lowercased()
    }
    /// The SHA-256 that the `ETag` of a file is.
    var checksum: String? {
        let tag = headers["etag"] ?? "", text = tag.hasPrefix("W/") ? tag.dropFirst(2) : tag[...], sum = text.dropFirst().dropLast()
        guard text.utf8.count == 66, text.first == "\"", text.last == "\"", sum.utf8.allSatisfy({ (0x30...0x39).contains($0) || (0x61...0x66).contains($0) }) else { return nil }
        return String(sum)
    }
}

/// Holds the head of an answer for a caller that needs its headers.
final class Heard: Sendable {
    private let state = OSAllocatedUnfairLock<Head?>(initialState: nil)
    var head: Head? { state.withLock { $0 } }
    func keep(_ head: Head) { state.withLock { $0 = head } }
}

/// Why an exchange has no whole answer.
struct Broken: Error {
    let reason: OdinError.Reason
    /// Whether the next try would end in the same way: a certificate that is refused stays refused.
    var lasting = false
    /// Whether the answer was so large that it is asked for once more at most.
    var large = false
}

/// One request over the network and its answer, read piece by piece.
///
/// No redirect is followed, and no password or certificate of the device is offered. What the reader has not taken
/// yet stays within a bound. A whole answer has its largest size, and is broken off beyond it. A stream waits for its
/// reader: its queue is held, so that the system hands on nothing more and lets the network wait. To suspend the task
/// is not enough: the system forgets it when it is itself behind, and takes the whole answer.
final class Exchange: NSObject, URLSessionDataDelegate, Sendable {
    /// For whole answers, so that they share their connections.
    private static let network = URLSession(configuration: settings)

    /// Without cookies, cache and stored passwords, and without time limits of its own: `Call` has one.
    private static var settings: URLSessionConfiguration {
        let settings = URLSessionConfiguration.ephemeral
        settings.httpCookieStorage = nil
        settings.httpShouldSetCookies = false
        settings.httpCookieAcceptPolicy = .never
        settings.urlCache = nil
        settings.urlCredentialStorage = nil
        settings.requestCachePolicy = .reloadIgnoringLocalCacheData
        settings.waitsForConnectivity = false
        settings.timeoutIntervalForRequest = 604_800
        settings.timeoutIntervalForResource = 604_800
        return settings
    }

    /// The bytes of a stream that may wait for the reader before the network has to wait.
    static let mostWaiting = 1 << 20

    private enum End { case whole, broken(Broken), cancelled }

    private struct State {
        var task: URLSessionDataTask?
        var head: Head?
        var waiting = Data()
        var most = 0
        var endIsShown = false
        /// Whether a part of the request may have gone out. True until the system says no.
        var sent = true
        var bodySent = 0
        var end: End?
        var readers: [CheckedContinuation<Void, Never>] = []
    }

    private let state = OSAllocatedUnfairLock(initialState: State())
    /// The queue of a stream, on which the system hands on what has come. Nil for a whole answer.
    let queue: OperationQueue?
    private let largest: Int

    /// The most bytes that waited at once, for the tests.
    var mostWaited: Int { state.withLock { $0.most } }

    /// A whole answer of at most `largest` bytes, or a stream when it is nil.
    init(whole largest: Int?) {
        self.largest = largest ?? .max
        queue = largest == nil ? OperationQueue() : nil
        queue?.maxConcurrentOperationCount = 1
    }

    /// Sends the request, with the bytes of `file` when there is one.
    func start(_ request: URLRequest, file: URL? = nil) {
        let own = queue.map { URLSession(configuration: Self.settings, delegate: nil, delegateQueue: $0) }
        let network = own ?? Self.network
        let task: URLSessionDataTask = if let file { network.uploadTask(with: request, fromFile: file) } else { network.dataTask(with: request) }
        task.delegate = self
        let cancelled = state.withLock { state in
            state.task = task
            return state.end != nil
        }
        if cancelled { task.cancel() } else { task.resume() }
        // It goes with its only task.
        own?.finishTasksAndInvalidate()
    }

    /// Ends the request and gives its connection back. Nothing happens after the end.
    func cancel() {
        let task = finish(.cancelled)
        task?.cancel()
    }

    /// The status and the headers, when they are here.
    var come: Head? { state.withLock { $0.head } }

    /// Waits for the status and the headers.
    func head() async throws -> Head {
        while true {
            let (head, end) = state.withLock { ($0.head, $0.end) }
            if let head { return head }
            try check(end)
            await change { $0.head != nil || $0.end != nil }
        }
    }

    /// All that has come of the body since the last call, or nil after the end.
    func next() async throws -> Data? {
        while true {
            let (piece, end) = state.withLock { state -> (Data?, End?) in
                guard !state.waiting.isEmpty else { return (nil, state.end) }
                let piece = state.waiting
                state.waiting = Data()
                // Inside the lock, so that a pause and its end cannot change places.
                queue?.isSuspended = false
                return (piece, nil)
            }
            if let piece { return piece }
            if case .whole = end { return nil }
            try check(end)
            await change { !$0.waiting.isEmpty || $0.end != nil }
        }
    }

    /// Whether the system would have reported a break of this answer. Known when the answer has ended.
    ///
    /// True for HTTP/2, for an answer with a length and for one without a body. False for HTTP/1.1 in chunks, because
    /// the system does not tell a last chunk from a connection that is closed between two chunks, and for an answer
    /// that ends with its connection. There the bytes themselves have to show their end.
    var endIsShown: Bool { state.withLock { $0.endIsShown } }

    /// The bytes of the request's body that went out. Known when the answer has ended.
    var bodySent: Int { state.withLock { $0.bodySent } }

    private func check(_ end: End?) throws {
        switch end {
        case .cancelled: throw CancellationError()
        case .broken(let broken): throw broken
        case .whole: throw Broken(reason: .incomplete)
        case nil: return
        }
    }

    private func change(_ happened: @escaping @Sendable (State) -> Bool) async {
        await withTaskCancellationHandler {
            await withCheckedContinuation { reader in
                let now = state.withLock { state in
                    if happened(state) { return true }
                    state.readers.append(reader)
                    return false
                }
                if now { reader.resume() }
            }
        } onCancel: {
            cancel()
        }
    }

    private func update(_ change: @escaping @Sendable (inout State) -> Void) {
        let readers = state.withLock { state in
            change(&state)
            defer { state.readers = [] }
            return state.readers
        }
        for reader in readers { reader.resume() }
    }

    @discardableResult private func finish(_ end: End) -> URLSessionTask? {
        let queue = queue
        update { state in
            if state.end == nil { state.end = end }
            if case .cancelled = state.end { state.waiting = Data() }
            // The system has to say its last word, or it keeps the task and the session.
            queue?.isSuspended = false
        }
        return state.withLock { $0.task }
    }

    // MARK: what the network says

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
        guard let head = Head(response) else { return completionHandler(.cancel) }
        update { $0.head = head }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        let queue = queue, largest = largest
        update { state in
            guard state.end == nil else { return }
            state.waiting.append(data)
            state.most = max(state.most, state.waiting.count)
            if state.waiting.count > Self.mostWaiting { queue?.isSuspended = true }
            if state.waiting.count > largest {
                state.waiting = Data()
                state.end = .broken(Broken(reason: .answerTooLarge, lasting: true))
                dataTask.cancel()
            }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        completionHandler(nil)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust { return completionHandler(.performDefaultHandling, nil) }
        // A client certificate is asked for without an answer, and the exchange goes on without one.
        guard let head = challenge.failureResponse.flatMap(Head.init) else { return completionHandler(.rejectProtectionSpace, nil) }
        // Any other choice makes the system send the request a second time.
        update { state in
            guard state.end == nil else { return }
            state.head = head
            state.endIsShown = true
            state.end = .whole
        }
        completionHandler(.cancelAuthenticationChallenge, nil)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
        // The system calls this before it reports the end.
        let shown = !(metrics.transactionMetrics.last?.networkProtocolName ?? "http/1.1").hasPrefix("http/1")
        let sent = metrics.transactionMetrics.contains { $0.requestStartDate != nil }
        let last = metrics.transactionMetrics.last
        let bodySent = Self.bodySent(over: last?.networkProtocolName, counted: Int(last?.countOfRequestBodyBytesSent ?? 0),
                                     byTask: Int(task.countOfBytesSent))
        update { state in
            if shown { state.endIsShown = true }
            state.bodySent = bodySent
            state.sent = sent
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        if let error {
            finish(.broken(Self.broken(error, sent: state.withLock { $0.sent })))
        } else {
            update { state in
                let headers = state.head?.headers ?? [:]
                // Chunks win over a length (RFC 9112 6.3).
                if headers["transfer-encoding"] == nil, state.head?.status == 204 || headers["content-length"] != nil { state.endIsShown = true }
                if state.end == nil { state.end = .whole }
            }
        }
        update { $0.task = nil }
    }

    /// The bytes of the body that went out in the last try. Over HTTP/3 the system leaves its own count at 0, also for a
    /// body that went out whole, and only the task knows them.
    static func bodySent(over name: String?, counted: Int, byTask: Int) -> Int {
        name?.hasPrefix("h3") == true ? max(counted, byTask) : counted
    }

    /// The reason of a failure. The error itself goes no further: it holds the address.
    private static func broken(_ error: any Error, sent: Bool) -> Broken {
        // The code says little about it: the same one is given before and after the request went out.
        let code = (error as? URLError)?.code
        if sent { return Broken(reason: code == .timedOut ? .timeout : .incomplete) }
        let refused: Set<URLError.Code> = [.serverCertificateUntrusted, .serverCertificateHasBadDate, .serverCertificateNotYetValid,
                                           .serverCertificateHasUnknownRoot, .appTransportSecurityRequiresSecureConnection]
        return Broken(reason: .notConnected, lasting: code.map(refused.contains) ?? false)
    }
}
