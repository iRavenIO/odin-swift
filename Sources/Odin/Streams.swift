import Foundation

/// One server-sent event. A print of it does not show the data.
public struct ServerEvent: Sendable, Hashable, Hidden {
    /// The name of the event, `message` when the server gave none.
    public let event: String
    /// The data, its lines joined with a line break.
    public let data: String
    /// The last id that the server gave, or empty.
    public let id: String
}

/// What a stream makes of the bytes.
protocol Decoding<Item>: Sendable {
    associatedtype Item: Sendable
    mutating func feed(_ data: Data) -> [Item]
    /// Whether one item is larger than it may be.
    var tooLarge: Bool { get }
    /// Whether the bytes so far may be all, when the network shows that the answer has ended.
    var mayEnd: Bool { get }
    /// Whether the bytes so far show by themselves that they are all.
    var provesEnd: Bool { get }
    /// Whether nothing in such an answer could ever show its end, and nothing in this one says that it broke off.
    var cannotTell: Bool { get }
}

struct Pieces: Decoding {
    private let check: Gzip?

    /// The check is made only where the network may not show the end.
    init(_ head: Head) { check = head.isGzip && head.headers["content-length"] == nil ? Gzip() : nil }

    func feed(_ data: Data) -> [Data] {
        check?.feed(data)
        return data.isEmpty ? [] : [data]
    }
    var tooLarge: Bool { false }
    var mayEnd: Bool { true }
    var provesEnd: Bool { check?.stand == .whole }
    var cannotTell: Bool { check == nil }
}

/// The event stream format of the HTML standard, but an event that is cut off is not dropped.
struct Events: Decoding {
    /// Whether a stream has an event that says that it is the last.
    enum Last {
        /// An answer of a model: without the last event it is not whole.
        case required
        /// A provider's own stream: it may have one.
        case possible
        /// The live view of Saga: it has none.
        case none

        init(path: String) {
            if ["/huginn/v1/chat/completions", "/huginn/v1/messages", "/huginn/v1/responses"].contains(path) {
                self = .required
            } else {
                self = path.hasPrefix("/saga/") ? .none : .possible
            }
        }
    }

    /// Names, or values of `type`, of a last event. An error of the gateway or of the model ends an answer too.
    private static let lastNames: Set = ["message_stop", "response.completed", "response.incomplete", "response.failed", "error"]

    private let last: Last
    private var latest: ServerEvent?
    private let largest: Int
    private var line: [UInt8] = []
    private var afterReturn = false
    private var first = true
    private var size = 0  // of the lines of the event that has begun
    private var event = "", id = "", data: [String] = []
    private var begun = false
    private(set) var tooLarge = false

    init(largest: Int, last: Last) {
        self.largest = largest
        self.last = last
    }

    private var betweenEvents: Bool { !begun && line.isEmpty }
    var mayEnd: Bool { last == .required ? provesEnd : betweenEvents }
    var provesEnd: Bool { last != .none && betweenEvents && latest.map(Self.isLast) == true }
    var cannotTell: Bool { last != .required && betweenEvents }

    private static func isLast(_ event: ServerEvent) -> Bool {
        if event.data == "[DONE]" || lastNames.contains(event.event) { return true }
        guard let fields = try? decoded([String: JSONValue].self, from: Data(event.data.utf8)) else { return false }
        if let type = fields["type"]?.string, lastNames.contains(type) { return true }
        return (fields["error"] ?? .null) != .null
    }

    mutating func feed(_ bytes: Data) -> [ServerEvent] {
        var found: [ServerEvent] = []
        for byte in bytes {
            let second = afterReturn && byte == 0x0A
            afterReturn = byte == 0x0D
            if second { continue }
            if byte == 0x0A || byte == 0x0D {
                end(&found)
                line.removeAll(keepingCapacity: true)
            } else {
                line.append(byte)
            }
            if size + line.count > largest {
                tooLarge = true
                break
            }
        }
        if let newest = found.last { latest = newest }
        return found
    }

    private mutating func end(_ found: inout [ServerEvent]) {
        if first, line.starts(with: [0xEF, 0xBB, 0xBF]) { line.removeFirst(3) }
        first = false
        if line.isEmpty {
            if !data.isEmpty { found.append(ServerEvent(event: event.isEmpty ? "message" : event, data: data.joined(separator: "\n"), id: id)) }
            (event, data, begun, size) = ("", [], false, 0)
            return
        }
        if line.first == 0x3A { return }  // a comment
        size += line.count + 1
        let parts = line.split(separator: 0x3A, maxSplits: 1, omittingEmptySubsequences: false)
        var rest = parts.count > 1 ? parts[1] : []
        if rest.first == 0x20 { rest = rest.dropFirst() }
        let value = String(decoding: rest, as: UTF8.self)
        switch String(decoding: parts.first ?? [], as: UTF8.self) {
        case "event": event = value
        case "data": data.append(value)
        case "id" where !rest.contains(0): id = value
        default: return  // `retry`, or a field the format does not know
        }
        begun = true
    }
}

/// Reads one answer for one reader, and gives the connection back at the end, at a failure and when it is let go.
actor Reading<D: Decoding> {
    private enum Stand { case open, done, broken(OdinError), closed }

    private let exchange: Exchange
    private let timing: any Timing
    private let silence: Duration
    private var decoder: D
    private var ready: ArraySlice<D.Item> = []
    private var stand = Stand.open
    private var busy = false
    /// The blocks of traces that end with this stream.
    let watch: Watch

    init(_ exchange: Exchange, _ decoder: D, timing: any Timing, silence: Duration) {
        self.exchange = exchange
        self.decoder = decoder
        self.timing = timing
        self.silence = silence
        watch = Watch(timing: timing)
    }

    deinit {
        exchange.cancel()
        watch.end(.done)
    }

    func next() async throws -> D.Item? {
        if busy { throw OdinError(reason: .invalidUse, message: "A stream has one reader at a time") }
        busy = true
        watch.use(true)
        defer {
            busy = false
            watch.use(false)
        }
        do {
            let item = try await item()
            if item == nil { watch.end(.done) }
            return item
        } catch {
            watch.end(Span.Ending(error))
            throw error
        }
    }

    private func item() async throws -> D.Item? {
        while true {
            if let item = ready.popFirst() { return item }
            switch stand {
            case .done: return nil
            case .closed: throw OdinError(reason: .invalidUse, message: "The stream is closed")
            case .broken(let error): throw error
            case .open: try await read()
            }
        }
    }

    private func read() async throws {
        do {
            let exchange = exchange
            let piece = try await timing.within(timing.now + silence) { try await exchange.next() }
            if case .closed = stand { return }
            guard let piece else {
                if exchange.endIsShown ? decoder.mayEnd : decoder.provesEnd {
                    stand = .done
                } else {
                    stand = .broken(unanswered(!exchange.endIsShown && decoder.cannotTell ? .endUnknown : .incomplete))
                }
                return
            }
            ready.append(contentsOf: decoder.feed(piece))
            if decoder.tooLarge { fail(.eventTooLarge) }
        } catch is LimitPassed {
            fail(.timeout)
        } catch let error as Broken {
            fail(error.reason == .notConnected ? .incomplete : error.reason)
        } catch {
            // The reader's task was cancelled.
            if case .closed = stand { return }
            watch.end(.cancelled)
            close()
            throw CancellationError()
        }
    }

    private func fail(_ reason: OdinError.Reason) {
        stand = .broken(unanswered(reason))
        exchange.cancel()
    }

    func close() {
        watch.end(.done)
        exchange.cancel()
        if case .open = stand { stand = .closed } else if !ready.isEmpty { stand = .closed }
        ready = []
    }
}

/// The error of a call without a whole answer.
func unanswered(_ reason: OdinError.Reason) -> OdinError {
    let message = switch reason {
    case .notConnected: "No connection to the installation was made"
    case .timeout: "The installation did not answer in time"
    case .answerTooLarge: "The answer is larger than maxAnswerBytes allows"
    case .eventTooLarge: "An event is larger than maxEventBytes allows"
    case .endUnknown: "The answer ended, but nothing shows whether it was all"
    case .unexpectedAnswer: OdinError.tooDeep().message
    default: "The answer of the installation broke off"
    }
    return OdinError(reason: reason, message: message)
}

/// Server-sent events, for one reader. The end is given only when it is known; otherwise the stream throws an
/// `OdinError` after its last event.
///
/// - The answer of a model has a last event (`[DONE]`, `message_stop`, `response.completed`, an error). Without it the
///   stream broke off: the reason is `incomplete`.
/// - Any other stream ends where the network shows an end. HTTP/2 does. HTTP/1.1 in chunks does not: there a break
///   between two events looks like the end. Such a stream, for example the live view of Saga, ends with the reason
///   `endUnknown`, and with `incomplete` when a break was seen.
///
/// The stream has a connection of its own. It is closed when the stream ends, when `close` is called, when the reading
/// task is cancelled, and when nothing holds the stream any more.
public struct EventStream: AsyncSequence, Sendable, Hidden {
    /// What an iteration gives.
    public typealias Element = ServerEvent
    let reading: Reading<Events>

    /// Reads on from where the stream is.
    public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(reading: reading) }
    /// Ends the stream and closes its connection. What was not read is lost.
    public func close() async { await reading.close() }

    /// Reads the events.
    public struct AsyncIterator: AsyncIteratorProtocol, Hidden {
        fileprivate let reading: Reading<Events>
        /// The next event, or nil at the end.
        public func next() async throws -> ServerEvent? { try await reading.next() }
    }
}

/// The bytes of an answer in pieces, for one reader. The end is given only when it is known: by the length of the
/// answer, by HTTP/2, or by the checksum and the size at the end of a gzip file, such as the export of a space.
/// Otherwise the stream throws an `OdinError` after its last piece: `incomplete` when it broke off, and `endUnknown`
/// when nothing can show whether it was all.
///
/// It has a connection of its own, as an `EventStream` has. The network waits while the reader does not read.
public struct ByteStream: AsyncSequence, Sendable, Hidden {
    /// What an iteration gives.
    public typealias Element = Data
    let reading: Reading<Pieces>

    /// Reads on from where the stream is.
    public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(reading: reading) }
    /// Ends the stream and closes its connection. What was not read is lost.
    public func close() async { await reading.close() }

    /// Reads the pieces.
    public struct AsyncIterator: AsyncIteratorProtocol, Hidden {
        fileprivate let reading: Reading<Pieces>
        /// The next piece, or nil at the end.
        public func next() async throws -> Data? { try await reading.next() }
    }
}
