import Foundation

/// What went wrong: an answer of the installation that is an error, or a call without a whole answer.
///
/// A print of it shows the status, the code, the reason and the id of the request. `message` and `details` are the
/// server's words; they are not printed, because a server may quote the call in them.
public struct OdinError: Error, Sendable {
    /// Why there is no usable answer.
    public struct Reason: RawRepresentable, Sendable, Hashable {
        /// The word for it, the same in every library of Odin.
        public let rawValue: String
        /// A reason by its word.
        public init(rawValue: String) { self.rawValue = rawValue }

        /// No connection was made. Nothing was sent.
        public static let notConnected = Reason(rawValue: "not_connected")
        /// The time limit passed.
        public static let timeout = Reason(rawValue: "timeout")
        /// The answer broke off.
        public static let incomplete = Reason(rawValue: "incomplete")
        /// No break of the answer was seen, but nothing can show that it was all.
        public static let endUnknown = Reason(rawValue: "end_unknown")
        /// The answer is larger than `maxAnswerBytes`.
        public static let answerTooLarge = Reason(rawValue: "answer_too_large")
        /// One event of a stream is larger than `maxEventBytes`.
        public static let eventTooLarge = Reason(rawValue: "event_too_large")
        /// A list gave the same cursor twice.
        public static let repeatedCursor = Reason(rawValue: "repeated_cursor")
        /// The answer has not the form that the description gives it.
        public static let unexpectedAnswer = Reason(rawValue: "unexpected_answer")
        /// The library was called in a way that cannot work. The message says which.
        public static let invalidUse = Reason(rawValue: "invalid_use")
        /// The user closed the sign-in.
        public static let signInCancelled = Reason(rawValue: "sign_in_cancelled")
        /// The sign-in did not end with a user who is signed in.
        public static let signInRefused = Reason(rawValue: "sign_in_refused")
        /// A token of the installation is not for this application, or not for this user. It was not kept.
        public static let tokenRefused = Reason(rawValue: "token_refused")
        /// The place where the tokens are kept could not be read or written, for example while the device is locked.
        public static let storeUnavailable = Reason(rawValue: "store_unavailable")
        /// The installation deletes an account only soon after a sign-in. Nothing was deleted: sign the user in again,
        /// then ask once more.
        public static let signInAgain = Reason(rawValue: "sign_in_again")
    }

    /// The code of the installation's list of errors, or empty.
    public let code: String
    /// The status of the answer, or 0 without a whole answer.
    public let status: Int
    /// Plain words, from the server when it gave some.
    public let message: String
    /// The id under which the installation knows the request, or empty.
    public let requestId: String
    /// What the server says beside the message.
    public let details: [String: JSONValue]
    /// Set when the error is not one that the installation answered with, and for `signInAgain`.
    public let reason: Reason?
    /// The seconds the server asked to wait, however long.
    public let retryAfter: TimeInterval?

    init(code: String = "", status: Int = 0, reason: Reason? = nil, message: String, requestId: String = "",
         details: [String: JSONValue] = [:], retryAfter: TimeInterval? = nil) {
        // Both are printed, so nothing but a code and an id gets in.
        self.code = isWord(code, atMost: 64) ? code : ""
        self.requestId = isWord(requestId, atMost: 128) ? requestId : ""
        self.status = status
        self.reason = reason
        self.message = message
        self.details = details
        self.retryAfter = retryAfter
    }

    static let ended = OdinError(code: "invalid_grant", status: 401, message: "The session has ended.")

    static func tooDeep(status: Int = 0, requestId: String = "") -> OdinError {
        OdinError(status: status, reason: .unexpectedAnswer, message:
            "The JSON is not UTF-8, or more than \(JSONShape.mostNested) objects and lists stand inside each other", requestId: requestId)
    }
}

/// Letters, digits and `_ . : -`.
private func isWord(_ text: String, atMost length: Int) -> Bool {
    text.utf8.count <= length && text.utf8.allSatisfy { isLetterOrDigit($0) || [0x5F, 0x2E, 0x3A, 0x2D].contains($0) }
}

extension OdinError: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, LocalizedError {
    /// The status, the code, the reason and the id of the request.
    public var description: String {
        var parts = status == 0 ? [] : ["status \(status)"]
        if !code.isEmpty { parts.append("code \(code)") }
        if let reason { parts.append("reason \(reason.rawValue)") }
        if !requestId.isEmpty { parts.append("request \(requestId)") }
        return "OdinError(\(parts.joined(separator: ", ")))"
    }
    /// The same as `description`.
    public var debugDescription: String { description }
    /// The same as `description`, because it often goes into a log.
    public var errorDescription: String? { description }
    /// A mirror without children.
    public var customMirror: Mirror { Mirror(self, children: [:]) }
}
