import CryptoKit
import Foundation

/// The error that the system gave last. It names no path.
private func systemError() -> POSIXError { POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }

private func localPath(_ file: URL) throws -> String {
    let path = file.isFileURL && ["", "localhost"].contains(file.host() ?? "") ? file.path(percentEncoded: false) : ""
    guard path.hasPrefix("/"), !path.utf8.contains(0) else { throw OdinError(reason: .invalidUse, message: "Not the address of a file on this device") }
    return path
}

private let notRegular = OdinError(reason: .invalidUse, message: "Not a regular file")

func hex(_ digest: SHA256.Digest) -> String { digest.map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined() }

/// A file of the device that is sent from the disk. Nothing holds all of it.
struct LocalFile: Sendable {
    /// What tells that it is the same file with the same content.
    private struct Stamp: Equatable { let device: dev_t, number: ino_t, size: off_t, seconds: Int, nanoseconds: Int }

    var url: URL
    let size: Int
    private let path: String
    private let stamp: Stamp

    init(_ file: URL) throws {
        path = try localPath(file)
        stamp = try Self.look(path)
        url = URL(filePath: path, directoryHint: .notDirectory)
        size = Int(stamp.size)
    }

    /// Whether the bytes are still those of the beginning.
    var isSame: Bool { (try? look()) != nil }

    /// Throws when the file is gone, cannot be read, or is another one by now.
    func look() throws {
        guard try Self.look(path) == stamp else { throw OdinError(reason: .invalidUse, message: "The file changed before it was sent") }
    }

    private static func look(_ path: String) throws -> Stamp {
        // Opened, because the system would wait without a word for a file that may not be read. Not held by a pipe without a writer.
        let file = open(path, O_RDONLY | O_NONBLOCK | O_CLOEXEC)
        guard file >= 0 else { throw systemError() }
        defer { Darwin.close(file) }
        var found = stat()
        guard fstat(file, &found) == 0 else { throw systemError() }
        // A device or a pipe may have no end.
        guard found.st_mode & S_IFMT == S_IFREG else { throw notRegular }
        return Stamp(device: found.st_dev, number: found.st_ino, size: found.st_size, seconds: found.st_mtimespec.tv_sec, nanoseconds: found.st_mtimespec.tv_nsec)
    }
}

/// The place that the app named for a file. What comes is written into a new file beside it, which takes the place only
/// when it is whole. Nothing that a server says has a part in the name.
final class LocalTarget {
    private let folder: Int32
    private let name: String
    private let beside: String
    private var file: Int32 = -1
    private var hash = SHA256()

    init(_ place: URL) throws {
        let path = try localPath(place)
        let edge = path.utf8.lastIndex(of: 0x2F) ?? path.startIndex
        name = String(path[path.utf8.index(after: edge)...])
        beside = ".odin-" + (try randomBytes(12).base64url)
        guard !["", ".", ".."].contains(name) else { throw notRegular }
        // The folder may lie behind links: the app named it. All that follows is done in this folder, whatever its path means later.
        folder = open(String(path[...edge]), O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        guard folder >= 0 else { throw systemError() }
        try look()
    }

    /// Only a regular file is replaced. A link is refused too, so that nothing behind it seems to be written.
    private func look() throws {
        var found = stat()
        if fstatat(folder, name, &found, AT_SYMLINK_NOFOLLOW) == 0 {
            guard found.st_mode & S_IFMT == S_IFREG else { throw notRegular }
        } else if errno != ENOENT {
            throw systemError()
        }
    }

    /// Makes the file. Only the user of this app may read it.
    func begin() throws {
        file = openat(folder, beside, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard file >= 0 else { throw systemError() }
        #if os(iOS)
        try protect()
        #endif
    }

    #if os(iOS)
    /// Before there is any content: at least "until the first unlock", and what the file in this place has.
    private func protect() throws {
        var path = [CChar](repeating: 0, count: Int(MAXPATHLEN))
        guard fcntl(folder, F_GETPATH, &path) == 0 else { throw systemError() }
        let folder = path.withUnsafeBufferPointer { $0.baseAddress.map { String(cString: $0) } ?? "" }
        func protection(_ name: String) -> FileProtectionType? {
            let found = (try? FileManager.default.attributesOfItem(atPath: folder + "/" + name))?[.protectionKey] as? FileProtectionType
            return found == FileProtectionType.none ? nil : found
        }
        let wanted = protection(name) ?? protection(beside) ?? .completeUntilFirstUserAuthentication
        do { try FileManager.default.setAttributes([.protectionKey: wanted], ofItemAtPath: folder + "/" + beside) } catch { throw POSIXError(.EPERM) }
    }
    #endif

    func write(_ piece: Data) throws {
        hash.update(data: piece)
        try piece.withUnsafeBytes { bytes in
            var rest = bytes[...]
            while !rest.isEmpty {
                let count = Darwin.write(file, UnsafeRawBufferPointer(rebasing: rest).baseAddress, rest.count)
                if count < 0 {
                    if errno == EINTR { continue }
                    throw systemError()
                }
                rest = rest.dropFirst(count)
            }
        }
    }

    /// The SHA-256 of what was written.
    var checksum: String { hex(hash.finalize()) }

    /// All has come: the file takes its place.
    func keep() throws {
        guard fsync(file) == 0 else { throw systemError() }
        // Again: the transfer may have taken an hour.
        try look()
        guard renameat(folder, beside, folder, name) == 0 else { throw systemError() }
        Darwin.close(file)
        file = -1
    }

    /// Takes away what was not kept.
    deinit {
        if file >= 0 {
            Darwin.close(file)
            unlinkat(folder, beside, 0)
        }
        if folder >= 0 { Darwin.close(folder) }
    }
}
