import Foundation
import os
import zlib

/// Checks bytes in gzip as they come, up to the checksum and the size at their end, and keeps none of them.
///
/// The system does not say whether an answer in chunks of HTTP/1.1 broke off, but a file in gzip proves its own end.
final class Gzip: Sendable {
    enum Stand {
        /// More has to come.
        case open
        /// One whole file, and nothing after it.
        case whole
        /// It is not gzip, the checksum or the size is wrong, or something comes after the end.
        case wrong
    }

    private struct State {
        /// In a place of its own, because zlib keeps its address.
        let stream: UnsafeMutablePointer<z_stream>
        let room: UnsafeMutableBufferPointer<UInt8>
        var stand: Stand
    }

    private let state: OSAllocatedUnfairLock<State>

    init() {
        let stream = UnsafeMutablePointer<z_stream>.allocate(capacity: 1)
        stream.initialize(to: z_stream())
        // 15 is the largest window, and 16 more asks for gzip with its checksum and size.
        let begun = inflateInit2_(stream, 15 + 16, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) == Z_OK
        state = OSAllocatedUnfairLock(uncheckedState: State(stream: stream, room: .allocate(capacity: 65_536), stand: begun ? .open : .wrong))
    }

    deinit {
        state.withLockUnchecked { state in
            inflateEnd(state.stream)
            state.stream.deallocate()
            state.room.deallocate()
        }
    }

    var stand: Stand { state.withLock { $0.stand } }

    func feed(_ data: Data) {
        data.withUnsafeBytes { bytes in
            let most = 1 << 30  // zlib counts in 32 bits
            for start in stride(from: 0, to: bytes.count, by: most) {
                let part = UnsafeRawBufferPointer(rebasing: bytes[start..<min(start + most, bytes.count)])
                state.withLockUnchecked { Self.feed(&$0, part) }
            }
        }
    }

    private static func feed(_ state: inout State, _ part: UnsafeRawBufferPointer) {
        if case .whole = state.stand { state.stand = .wrong }
        guard case .open = state.stand else { return }
        // zlib only reads from here, although its type does not say so.
        state.stream.pointee.next_in = UnsafeMutablePointer(mutating: part.bindMemory(to: UInt8.self).baseAddress)
        state.stream.pointee.avail_in = UInt32(part.count)
        repeat {
            state.stream.pointee.next_out = state.room.baseAddress
            state.stream.pointee.avail_out = UInt32(state.room.count)
            let result = inflate(state.stream, Z_NO_FLUSH)
            if result == Z_STREAM_END {
                state.stand = state.stream.pointee.avail_in == 0 ? .whole : .wrong
                return
            }
            if result == Z_BUF_ERROR { return }  // all is read
            if result != Z_OK {
                state.stand = .wrong
                return
            }
        } while state.stream.pointee.avail_in > 0 || state.stream.pointee.avail_out == 0
    }
}
