import Foundation

/// What waits, chance, time and the word that the app ends come from. The tests replace it.
protocol Timing: Sendable {
    /// Where the system tells that the app leaves the screen or ends.
    var center: NotificationCenter { get }
    /// Time that never goes back. It goes on while the device sleeps.
    var now: Duration { get }
    /// The time of day.
    var date: Date { get }
    /// From 0 up to 1.
    func random() -> Double
    /// The wait between two tries.
    func pause(_ time: Duration) async throws
    /// Returns when `now` has reached `end`.
    func limit(until end: Duration) async throws
}

struct SystemTiming: Timing {
    private static let start = ContinuousClock.now

    var center: NotificationCenter { .default }
    var now: Duration { Self.start.duration(to: .now) }
    var date: Date { Date() }
    func random() -> Double { Double.random(in: 0..<1) }
    func pause(_ time: Duration) async throws { try await Task.sleep(for: time, clock: .continuous) }
    func limit(until end: Duration) async throws { try await Task.sleep(until: Self.start + end, clock: .continuous) }
}

struct LimitPassed: Error {}

extension Timing {
    /// Runs `work` until `end` at the latest, then cancels it and throws `LimitPassed`.
    func within<T: Sendable>(_ end: Duration, _ work: @escaping @Sendable () async throws -> T) async throws -> T {
        try await withThrowingTaskGroup(of: T?.self) { group in
            defer { group.cancelAll() }
            group.addTask { try await work() }
            group.addTask {
                try await limit(until: end)
                return nil
            }
            guard let first = try await group.next(), let value = first else { throw LimitPassed() }
            return value
        }
    }
}

/// The result of a task that others wait for too: a caller that is cancelled stops waiting, and the task goes on.
func value<T: Sendable>(of task: Task<T, any Error>) async throws -> T {
    let (results, sender) = AsyncThrowingStream<T, any Error>.makeStream()
    Task {
        do {
            sender.yield(try await task.value)
            sender.finish()
        } catch {
            sender.finish(throwing: error)
        }
    }
    for try await result in results { return result }
    throw CancellationError()
}

/// The seconds that a `Retry-After` asks for: a number, or a date. Nil for none and for one that cannot be read.
func retryAfter(_ value: String?, now: Date) -> TimeInterval? {
    guard let value = value?.trimmingCharacters(in: .whitespaces), !value.isEmpty else { return nil }
    if value.utf8.allSatisfy({ (0x30...0x39).contains($0) }) {
        // A larger number is a longer wait than any that is kept here.
        return min(Double(value) ?? .infinity, 999_999_999_999)
    }
    let form = DateFormatter()
    form.locale = Locale(identifier: "en_US_POSIX")
    form.timeZone = TimeZone(secondsFromGMT: 0)
    form.isLenient = false
    form.dateFormat = "EEE, dd MMM yyyy HH:mm:ss 'GMT'"
    return form.date(from: value).map { max(0, $0.timeIntervalSince(now)) }
}
