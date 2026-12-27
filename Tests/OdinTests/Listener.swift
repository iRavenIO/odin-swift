import Foundation
import os

/// One request as it arrived.
struct Received: Sendable {
    let method: String
    /// The path and the query as they were sent.
    let target: String
    /// By name in small letters.
    let headers: [String: String]
    let body: Data
    /// The number of the connection it came on, from 1.
    let connection: Int

    /// The length that the request names for its body.
    var length: Int { Int(headers["content-length"] ?? "0") ?? 0 }
    var path: String { String(target.prefix { $0 != "?" }) }
    var query: [URLQueryItem] { URLComponents(string: target)?.queryItems ?? [] }
    var text: String { String(decoding: body, as: UTF8.self) }
    var json: NSObject? { try? JSONSerialization.jsonObject(with: body, options: .fragmentsAllowed) as? NSObject }
    var form: [String: String] {
        let items = URLComponents(string: "?" + text)?.queryItems ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { "\($0),\($1)" })
    }
}

/// The server's end of one connection. It is used by the thread of the connection alone.
final class Wire {
    let number: Int
    private let socket: Int32
    private var waiting: [UInt8] = []
    private var closed = false

    init(_ socket: Int32, _ number: Int) {
        self.socket = socket
        self.number = number
    }

    private func more() -> Bool {
        if closed { return false }
        var buffer = [UInt8](repeating: 0, count: 65_536)
        let count = recv(socket, &buffer, buffer.count, 0)
        if count > 0 { waiting += buffer[0..<count] }
        return count > 0
    }

    /// The next request, or nil when the client closed the connection.
    func request() -> Received? {
        guard let head = head() else { return nil }
        while waiting.count < head.length { guard more() else { return nil } }
        let body = Data(waiting[0..<head.length])
        waiting.removeSubrange(0..<head.length)
        return Received(method: head.method, target: head.target, headers: head.headers, body: body, connection: number)
    }

    /// The next `most` bytes at most of a body that is read piece by piece, or nil when the client is gone.
    func piece(_ most: Int) -> Data? {
        if waiting.isEmpty { guard more() else { return nil } }
        let piece = Data(waiting.prefix(most))
        waiting.removeFirst(piece.count)
        return piece
    }

    /// The next request without its body, which is still to be read, or nil when the client closed the connection.
    func head() -> Received? {
        let edge = Array("\r\n\r\n".utf8)
        var end = waiting.firstRange(of: edge)
        while end == nil {
            guard more() else { return nil }
            end = waiting.firstRange(of: edge)
        }
        guard let end else { return nil }
        let lines = String(decoding: waiting[0..<end.lowerBound], as: UTF8.self).components(separatedBy: "\r\n")
        waiting.removeSubrange(0..<end.upperBound)
        let first = (lines.first ?? "").split(separator: " ")
        guard first.count == 3 else { return nil }
        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            let parts = line.split(separator: ":", maxSplits: 1)
            guard let name = parts.first else { continue }
            headers[name.lowercased()] = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : ""
        }
        return Received(method: String(first[0]), target: String(first[1]), headers: headers, body: Data(), connection: number)
    }

    /// False when the client is gone.
    @discardableResult func write(_ data: Data) -> Bool {
        var rest = [UInt8](data)[...]
        while !rest.isEmpty {
            let count = rest.withUnsafeBytes { send(socket, $0.baseAddress, $0.count, 0) }
            if count <= 0 { return false }
            rest = rest.dropFirst(count)
        }
        return true
    }

    @discardableResult func write(_ text: String) -> Bool { write(Data(text.utf8)) }

    /// A whole answer with its length.
    @discardableResult func answer(_ status: Int, _ body: String = "", _ headers: [String: String] = [:]) -> Bool {
        var headers = headers
        if !body.isEmpty && headers["Content-Type"] == nil { headers["Content-Type"] = "application/json" }
        if status != 204 { headers["Content-Length"] = "\(body.utf8.count)" }
        return write("HTTP/1.1 \(status) X\r\n" + headers.map { "\($0): \($1)\r\n" }.joined() + "\r\n" + body)
    }

    /// The head of an answer in chunks.
    @discardableResult func begin(_ type: String, _ headers: String = "") -> Bool {
        write("HTTP/1.1 200 OK\r\nContent-Type: \(type)\r\nTransfer-Encoding: chunked\r\n\(headers)\r\n")
    }

    @discardableResult func chunk(_ data: Data) -> Bool {
        write(Data("\(String(data.count, radix: 16))\r\n".utf8) + data + Data("\r\n".utf8))
    }

    @discardableResult func chunk(_ text: String) -> Bool { chunk(Data(text.utf8)) }

    func finish() { write("0\r\n\r\n") }

    /// Returns when the client has closed the connection.
    func untilClosed() { while more() {} }

    /// Works once: by the second time the number may belong to another connection.
    func close() {
        if closed { return }
        closed = true
        shutdown(socket, SHUT_RDWR)
        Darwin.close(socket)
    }
}

/// A server on the loopback address, with a thread for each connection.
final class Listener: Sendable {
    let port: UInt16
    private let socket: Int32
    private let seen = OSAllocatedUnfairLock(initialState: [Received]())

    /// Every request so far, in the order of arrival.
    var requests: [Received] { seen.withLock { $0 } }
    var url: URL { URL(string: "http://127.0.0.1:\(port)")! }

    /// `handle` has the whole of a connection; it is closed when `handle` returns.
    init(connection handle: @escaping @Sendable (Wire, Listener) -> Void) throws {
        let (socket, port) = try Self.open()
        self.port = port
        self.socket = socket
        guard listen(socket, 64) == 0 else { throw POSIXError(.EIO) }
        Thread.detachNewThread { [self] in
            var number = 0
            while true {
                let client = accept(socket, nil, nil)
                if client < 0 { return }
                number += 1
                var on: Int32 = 1
                setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &on, socklen_t(MemoryLayout<Int32>.size))
                let current = number
                Thread.detachNewThread {
                    let wire = Wire(client, current)
                    handle(wire, self)
                    wire.close()
                }
            }
        }
    }

    /// `answer` answers each request; `index` counts them from 0.
    convenience init(_ answer: @escaping @Sendable (_ request: Received, _ wire: Wire, _ index: Int) -> Void) throws {
        try self.init(connection: { wire, listener in
            while let request = wire.request() { answer(request, wire, listener.note(request)) }
        })
    }

    @discardableResult func note(_ request: Received) -> Int {
        seen.withLock {
            $0.append(request)
            return $0.count - 1
        }
    }

    func stop() {
        shutdown(socket, SHUT_RDWR)
        Darwin.close(socket)
    }

    private static func open() throws -> (Int32, UInt16) {
        let socket = Darwin.socket(AF_INET, SOCK_STREAM, 0)
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        var size = socklen_t(MemoryLayout<sockaddr_in>.size)
        let bound = withUnsafeMutablePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(socket, $0, size) == 0 && getsockname(socket, $0, &size) == 0 }
        }
        guard socket >= 0, bound else { throw POSIXError(.EIO) }
        return (socket, UInt16(bigEndian: address.sin_port))
    }

    /// A port that was free a moment ago, for another program.
    static func freePort() throws -> UInt16 {
        let (socket, port) = try open()
        Darwin.close(socket)
        return port
    }

    /// An address where nothing listens: only the system's own administrator could open this port.
    static let nobody = URL(string: "http://127.0.0.1:1")!
}

/// Something that happened once, for a thread of a server and for a test to wait for.
final class Signal: Sendable {
    private let semaphore = DispatchSemaphore(value: 0)
    private let state = OSAllocatedUnfairLock(initialState: (fired: false, waiters: [CheckedContinuation<Void, Never>]()))

    func fire() {
        let waiters = state.withLock { state in
            state.fired = true
            defer { state.waiters = [] }
            return state.waiters
        }
        for waiter in waiters { waiter.resume() }
        semaphore.signal()
    }

    /// For a thread of the server. A test that waits for itself would never fire it: after four minutes the server goes
    /// on, so that such a test fails by what it expects, within its limit of five, and does not hang.
    func block() {
        _ = semaphore.wait(timeout: .now() + 240)
        semaphore.signal()
    }

    /// For a test. Its time limit ends the wait too.
    func wait() async {
        await withTaskCancellationHandler {
            await withCheckedContinuation { waiter in
                let fired = state.withLock { state in
                    if !state.fired { state.waiters.append(waiter) }
                    return state.fired
                }
                if fired { waiter.resume() }
            }
        } onCancel: {
            fire()
        }
    }
}
