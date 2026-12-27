import Foundation

/// Which version of a file came. `number` is the `base` of a write that builds on it.
public struct FileVersion: Sendable, Hashable, Hidden {
    /// The id of the file, `fil_...`. It stays when the file moves.
    public let fileId: String
    /// The number of the version, from 1.
    public let number: Int
    /// The checksum of the bytes, which the library has checked.
    public let sha256: String

    /// Reads the head of an answer that must hold a whole file. Nothing here asks for a part, so an answer with one
    /// (206) is not the file.
    init(_ head: Head?) throws {
        guard let head, head.status == 200, let number = wholeNumber(head.headers["odin-version"]), let sha256 = head.checksum else {
            throw OdinError(status: head?.status ?? 0, reason: .unexpectedAnswer, message: "The answer is not a whole file with its version and its checksum")
        }
        fileId = head.headers["odin-file-id"] ?? ""
        self.number = number
        self.sha256 = sha256
    }
}

/// A file that was read. A print of it does not show the content.
public struct FileContent: Sendable, Hidden {
    /// Which version it is.
    public let version: FileVersion
    /// The bytes.
    public let data: Data
    /// The content as text. Throws an `OdinError` with the reason `invalidUse` when it is not UTF-8.
    public var text: String {
        get throws {
            // This form keeps a byte order mark, and puts another sign for what is not UTF-8.
            let text = String(decoding: data, as: UTF8.self)
            guard text.utf8.elementsEqual(data) else { throw OdinError(reason: .invalidUse, message: "The file is not a text in UTF-8") }
            return text
        }
    }
}

/// Digits alone, without a sign.
func wholeNumber(_ text: String?) -> Int? {
    guard let text, !text.isEmpty, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
    return Int(text)
}

/// The path, when it can be sent. The server refuses the others as well; a proxy on the way could read `..` as a step
/// to another address before the server sees it.
func checked(_ path: String) throws -> String {
    let parts = path.utf8.split(separator: 0x2F, omittingEmptySubsequences: false)
    let steps = path.utf8.split(omittingEmptySubsequences: false) { $0 == 0x2F || $0 == 0x5C }.map { String($0) ?? "" }
    guard path.utf8.count <= 1024, parts.allSatisfy({ !$0.isEmpty }), !steps.contains("."), !steps.contains(".."),
          path.utf8.allSatisfy({ $0 >= 0x20 && $0 != 0x7F }) else {
        throw OdinError(reason: .invalidUse, message: "Not a path of a file")
    }
    return path
}

/// How a request names a file by its path. The raw layer encodes it whole, so that no part of it is a part of the address.
func named(_ path: String) throws -> String { "path:" + (try checked(path)) }

/// `space.files`: read, write and change files by their path.
public struct SpaceFiles: Sendable, Hidden {
    /// How often an update begins again after a conflict.
    private static let again = 5

    let sender: Sender
    let space: String

    /// Reads a file into memory, the newest version unless another is named. For a large one see `download`.
    public func read(_ path: String, version: Int? = nil) async throws -> FileContent {
        try await read(over: sender, path, version)
    }

    private func read(over sender: Sender, _ path: String, _ version: Int?) async throws -> FileContent {
        var http = sender
        let heard = Heard()
        http.heard = heard
        // The media type is that of whoever wrote the file. Only the checksum shows whether it is all.
        http.checksummed = true
        let data = try await MuninnRaw.getSpaceFile(over: http, space: space, file: named(path), version: version)
        return FileContent(version: try FileVersion(heard.head), data: data)
    }

    /// Writes a text. `base` is the version it builds on, and 0 for a new file. When the file has another version by now,
    /// the error has the code `version_conflict` and nothing is written.
    @discardableResult public func write(_ path: String, _ text: String, base: Int, mediaType: String? = nil) async throws -> MuninnRaw.FileWritten {
        try await write(path, Data(text.utf8), base: base, mediaType: mediaType)
    }

    /// Writes bytes, as `write` writes a text.
    @discardableResult public func write(_ path: String, _ data: Data, base: Int, mediaType: String? = nil) async throws -> MuninnRaw.FileWritten {
        try await MuninnRaw.putSpaceFile(over: sender, space: space, file: named(path), odinBase: base, contentType: mediaType, body: data)
    }

    /// Reads a text, lets `change` make the new one, and writes it. When somebody else wrote meanwhile, it begins again
    /// with the newest version, at most 5 times. `change` may therefore run more than once.
    @discardableResult public func update(_ path: String, _ change: @Sendable (String) async throws -> String) async throws -> MuninnRaw.FileWritten {
        // What one user's file held is not written for the next user.
        let sender = sender.pinned()
        var tried = 0
        while true {
            let old = try await read(over: sender, path, nil)
            let new = try await change(old.text)
            do {
                return try await MuninnRaw.putSpaceFile(over: sender, space: space, file: named(path), odinBase: old.version.number, body: Data(new.utf8))
            } catch let error as OdinError where error.status == 409 && error.code == "version_conflict" && tried < Self.again {
                tried += 1
            }
        }
    }

    /// Sends a file of the device, piece by piece. `base` is as for `write`. The time limit of the client holds for the
    /// whole of it: give a large file a longer one with `withTimeout`.
    ///
    /// A file that changes meanwhile is not sent again. When it changed while it was sent, the error has the reason
    /// `incomplete`: what the installation has may be a mix of both.
    @discardableResult public func upload(_ path: String, from file: URL, base: Int, mediaType: String? = nil) async throws -> MuninnRaw.FileWritten {
        let file = try LocalFile(file)
        var http = sender
        http.upload = file
        let written = try await MuninnRaw.putSpaceFile(over: http, space: space, file: named(path), odinBase: base, contentType: mediaType, body: Data())
        guard file.isSame else { throw OdinError(reason: .incomplete, message: "The file changed while it was sent") }
        return written
    }

    /// Writes a file of the space to the disk, piece by piece. The place is a file in a folder that exists. It is replaced
    /// only when all has come and agrees with the checksum; until then, and after any failure, it is as it was. A failure
    /// of the disk is a `POSIXError`.
    ///
    /// Only this app's user may read the new file. A place with a folder, a link, a device or a pipe is refused.
    @discardableResult public func download(_ path: String, to file: URL, version: Int? = nil) async throws -> FileVersion {
        let name = try named(path), target = try LocalTarget(file)
        var http = sender
        let heard = Heard()
        http.heard = heard
        let stream = try await MuninnRaw.getSpaceFile_stream(over: http, space: space, file: name, version: version)
        let found = try FileVersion(heard.head)
        try target.begin()
        var broken: OdinError?
        do {
            for try await piece in stream { try target.write(piece) }
        } catch let error as OdinError where error.reason == .endUnknown || error.reason == .incomplete {
            // Without a length the stream cannot know its end. The checksum does.
            broken = error
        }
        guard target.checksum == found.sha256 else { throw broken ?? unanswered(.incomplete) }
        try target.keep()
        return found
    }

    /// The files by path, page after page. With `trash` those in the trash.
    public func list(prefix: String? = nil, kind: MuninnRaw.ListSpaceFilesKind? = nil, trash: Bool = false) -> Paginated<MuninnRaw.File> {
        let sender = sender.pinned(), space = space
        return Paginated { after in
            let page = try await MuninnRaw.listSpaceFiles(over: sender, space: space, prefix: prefix, kind: kind, trash: trash ? .v1 : nil, after: after)
            return (page.files, page.nextAfter)
        }
    }

    /// The versions of a file that are kept.
    public func versions(_ path: String) async throws -> [MuninnRaw.VersionList.VersionsItem] {
        try await MuninnRaw.listSpaceFileVersions(over: sender, space: space, file: named(path)).versions
    }

    /// Gives a file another path. `base` is its newest version, as for `write`.
    @discardableResult public func move(_ path: String, to: String, base: Int) async throws -> MuninnRaw.FileWritten {
        try await MuninnRaw.moveSpaceFile(over: sender, space: space, file: named(path), body: .init(base: base, path: checked(to)))
    }

    /// Takes a file out of the trash, or makes an older `version` the newest.
    @discardableResult public func restore(_ path: String, base: Int, version: Int? = nil) async throws -> MuninnRaw.FileWritten {
        try await MuninnRaw.restoreSpaceFile(over: sender, space: space, file: named(path), body: .init(base: base, version: version))
    }

    /// Puts a file into the trash. With `purge` it is gone for good, with every version. Gives the number of the commit.
    @discardableResult public func delete(_ path: String, base: Int, purge: Bool = false) async throws -> Int {
        try await MuninnRaw.deleteSpaceFile(over: sender, space: space, file: named(path), odinBase: base, purge: purge ? .`true` : nil).commit
    }
}
