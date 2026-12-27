import Foundation

/// Refuses what the installation would refuse, before anything is sent. The words hold no value.
func require(_ fits: Bool, _ words: String) throws {
    if !fits { throw OdinError(reason: .invalidUse, message: words) }
}

/// A value of a table.
///
/// The way there and back is JSON, which does not tell 5 from 5.0. A number without a fraction therefore arrives as a
/// whole number, in both directions: write `cast(? as real)` where SQL has to divide it. In an answer a whole number
/// beyond 2^53 is a text, and an endless number is the text `Infinity` or `-Infinity`.
public enum SQLValue: Sendable, Hashable, Hidden {
    /// `null`
    case null
    /// A whole number
    case integer(Int)
    /// Any other number
    case number(Double)
    /// A text
    case text(String)
    /// Bytes
    case blob(Data)

    /// The whole number, or nil when it is something else.
    public var int: Int? { if case .integer(let v) = self { v } else { nil } }
    /// The number, whole or not, or nil when it is something else.
    public var double: Double? {
        switch self {
        case .integer(let v): Double(v)
        case .number(let v): v
        default: nil
        }
    }
    /// The text, or nil when it is something else.
    public var text: String? { if case .text(let v) = self { v } else { nil } }
    /// The bytes, or nil when it is something else.
    public var data: Data? { if case .blob(let v) = self { v } else { nil } }

    /// A number that is endless or none is refused where the body is written, because JSON has none.
    fileprivate var sent: MuninnRaw.SqlValue? {
        switch self {
        case .null: nil
        case .integer(let v): .other(.integer(v))
        case .number(let v): .number(v)
        case .text(let v): .string(v)
        case .blob(let v): .option3(.init(blob: v.base64EncodedString()))
        }
    }

    /// Nil for what is no value of a table.
    fileprivate init?(_ raw: MuninnRaw.SqlValue?) {
        switch raw {
        case nil: self = .null
        case .number(let v): self = v == v.rounded() && abs(v) <= 9_007_199_254_740_992 ? .integer(Int(v)) : .number(v)
        case .string(let v): self = .text(v)
        case .option3(let v):
            guard let bytes = Data(base64Encoded: v.blob) else { return nil }
            self = .blob(bytes)
        case .other: return nil
        }
    }
}

extension SQLValue: ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral, ExpressibleByStringLiteral, ExpressibleByBooleanLiteral {
    /// A whole number.
    public init(integerLiteral value: Int) { self = .integer(value) }
    /// A number.
    public init(floatLiteral value: Double) { self = .number(value) }
    /// A text.
    public init(stringLiteral value: String) { self = .text(value) }
    /// 1 for true and 0 for false: SQLite has no other.
    public init(booleanLiteral value: Bool) { self = .integer(value ? 1 : 0) }
}

/// One statement and the values for its question marks. A text without values can stand for it.
public struct SQLStatement: Sendable, Hidden, ExpressibleByStringLiteral {
    /// The statement.
    public let sql: String
    /// One value for each question mark.
    public let params: [SQLValue]

    /// A statement. Give values as `params`, never as a part of the SQL.
    public init(_ sql: String, _ params: [SQLValue] = []) { (self.sql, self.params) = (sql, params) }
    /// A statement without values.
    public init(stringLiteral value: String) { self.init(value) }

    fileprivate func sent() throws -> MuninnRaw.SqlStatement {
        try require(sql.unicodeScalars.count <= 102_400, "A statement has at most 102,400 characters")
        try require(params.count <= 1000, "A statement takes at most 1000 values")
        return .init(params: params.isEmpty ? nil : params.map(\.sent), sql: sql)
    }
}

/// The answer to a question.
public struct SQLRows: Sendable, Hidden {
    /// The names of the columns.
    public let columns: [String]
    /// The rows, each with one value for each column.
    public let rows: [[SQLValue]]
    /// Whether there were more rows than an answer takes: 10,000, or 8 MB.
    public let truncated: Bool
    /// The version of the file that was asked. It is the `base` of a change that builds on it.
    public let version: Int
}

/// `space.table`: a file with rows and columns, asked and changed in SQL. Give values as `params`, never as a part of
/// the SQL.
public struct SpaceTable: Sendable, Hidden {
    let sender: Sender
    let space: String
    let path: String

    /// Asks in SQL: `table.query("select a from t where b = ?", [5])`. `version` asks an older version. A question that
    /// got no answer is not sent again by itself.
    public func query(_ sql: String, _ params: [SQLValue] = [], version: Int? = nil) async throws -> SQLRows {
        let one = try SQLStatement(sql, params).sent()
        let answer = try await MuninnRaw.querySpaceSql(over: sender, space: space, body: .init(file: named(path), params: one.params, sql: one.sql, version: version))
        let rows = answer.rows.map { $0.compactMap { SQLValue($0) } }
        guard rows.count <= 10_000, rows.allSatisfy({ $0.count == answer.columns.count }), answer.rows.allSatisfy({ $0.count == answer.columns.count }) else {
            throw OdinError(status: 200, reason: .unexpectedAnswer, message: "The answer is not a list of rows")
        }
        return SQLRows(columns: answer.columns, rows: rows, truncated: answer.truncated, version: answer.version)
    }

    /// Changes the table: all of the statements or none. `base` is the version that was read before. When the table has
    /// another version by now, the error has the code `version_conflict`.
    @discardableResult public func exec(base: Int, _ statements: [SQLStatement]) async throws -> MuninnRaw.SqlChanged {
        try require(!statements.isEmpty, "There is no statement")
        return try await MuninnRaw.execSpaceSql(over: sender, space: space, body: .init(base: base, file: named(path), statements: sent(statements)))
    }

    /// Makes the file, and runs the statements in it, such as `create table`.
    @discardableResult public func create(_ statements: [SQLStatement] = []) async throws -> MuninnRaw.FileWritten {
        try await MuninnRaw.createSpaceSql(over: sender, space: space, body: .init(path: checked(path), statements: statements.isEmpty ? nil : sent(statements)))
    }

    /// The tables of the file with their columns and indexes.
    public func schema(version: Int? = nil) async throws -> MuninnRaw.SqlSchema {
        try await MuninnRaw.getSpaceSqlSchema(over: sender, space: space, file: named(path), version: version)
    }

    private func sent(_ statements: [SQLStatement]) throws -> [MuninnRaw.SqlStatement] {
        try require(statements.count <= 100, "A change has at most 100 statements")
        return try statements.map { try $0.sent() }
    }
}
