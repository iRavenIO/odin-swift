import Foundation

extension OdinClient {
    /// The space of the signed-in user: files, tables and collections. It is encrypted for this user on the server.
    public func space() -> Space { Space(sender, "me") }

    /// Another space that the signed-in user may open: `spc_...` for one that several share, or `usr_...`.
    public func space(_ id: String) throws -> Space {
        guard (1...128).contains(id.utf8.count), id.utf8.allSatisfy({ isLetterOrDigit($0) || $0 == 0x5F || $0 == 0x2D }) else {
            throw OdinError(reason: .invalidUse, message: "Not the id of a space")
        }
        return Space(sender, id)
    }
}

/// The data of one user, or a space that several share.
///
/// ```swift
/// let space = odin.space()
/// let note = try await space.files.read("notes/today.md")
/// try await space.files.write("notes/today.md", note.text + "\n- milk", base: note.version.number)
/// let rows = try await space.table("health/records.db").query("select * from meds where active = ?", [1])
/// ```
///
/// Each call, and each operation of several calls such as `files.update`, stays with the user who was signed in when it
/// began. A path that cannot be one is refused before anything is sent.
public struct Space: Sendable, Hidden {
    private let sender: Sender
    private let id: String

    init(_ sender: Sender, _ id: String) { (self.sender, self.id) = (sender, id) }

    /// Read, write and change files.
    public var files: SpaceFiles { SpaceFiles(sender: sender, space: id) }

    /// A file with rows and columns, by its path.
    public func table(_ path: String) -> SpaceTable { SpaceTable(sender: sender, space: id, path: path) }

    /// A collection of items with vectors, by its path.
    public func collection(_ path: String) -> SpaceCollection { SpaceCollection(sender: sender, space: id, path: path) }

    /// The commits after a number, as they come. Follow them to keep a copy in step.
    public func changes(after number: Int) -> SpaceChanges { SpaceChanges(sender: sender.pinned(), space: id, after: number) }

    /// Writes the whole space to the disk as one `.tar.gz`, by the rules of `SpaceFiles.download`. Gives the number of the
    /// commit that it stands at. The archive is not unpacked.
    @discardableResult public func export(to file: URL) async throws -> Int {
        let target = try LocalTarget(file)
        var http = sender
        let heard = Heard()
        http.heard = heard
        // Without a length, its own checksum shows whether it is all.
        let stream = try await MuninnRaw.getSpaceExport_stream(over: http, space: id)
        guard let head = heard.head, head.status == 200, head.isGzip, let number = wholeNumber(head.headers["odin-head"]) else {
            throw OdinError(status: heard.head?.status ?? 0, reason: .unexpectedAnswer, message: "The answer is not an export with its number")
        }
        try target.begin()
        for try await piece in stream { try target.write(piece) }
        try target.keep()
        return number
    }
}
