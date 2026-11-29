import Foundation

/// Push-ups by day (owner, 2026-11-29: "always add ten push-ups and then you see a chart since tracking… no
/// streak"). Only counts: no goal, no streak, no target. Foundation only, so the harness tests it.
public struct PushUpLog: Codable, Equatable, Sendable {
    /// "yyyy-MM-dd" → push-ups that day.
    public var days: [String: Int]

    public init(days: [String: Int] = [:]) {
        self.days = days.filter { $0.value > 0 }
    }

    public static let step = 10

    public func count(on day: String) -> Int { days[day] ?? 0 }

    public var total: Int { days.values.reduce(0, +) }

    /// The first day anything was counted.
    public var firstDay: String? { days.keys.min() }

    public mutating func add(_ amount: Int = PushUpLog.step, on day: String) {
        days[day] = min(100_000, count(on: day) + max(0, amount))
    }

    /// Takes back a mistaken tap; never below zero, an empty day disappears.
    public mutating func remove(_ amount: Int = PushUpLog.step, on day: String) {
        let left = count(on: day) - max(0, amount)
        days[day] = left > 0 ? left : nil
    }

    public struct Bar: Equatable, Sendable {
        /// The first day of the bar (a day, or the Monday of a week).
        public let start: Date
        public let count: Int
    }

    /// Every day from the first counted day to today, zero days included, so the chart shows the real
    /// rhythm. Past 10 weeks it switches to one bar per week (Monday first) so the bars stay readable.
    public func bars(today: Date, calendar: Calendar = .current) -> (bars: [Bar], weekly: Bool) {
        guard let first = firstDay, let start = Self.date(first, calendar: calendar) else { return ([], false) }
        let end = calendar.startOfDay(for: today)
        let from = min(calendar.startOfDay(for: start), end)
        let span = calendar.dateComponents([.day], from: from, to: end).day ?? 0
        var dayBars: [Bar] = []
        for offset in 0..<(min(span, 5000) + 1) {
            guard let date = calendar.date(byAdding: .day, value: offset, to: from) else { continue }
            dayBars.append(Bar(start: date, count: count(on: Self.key(date, calendar: calendar))))
        }
        guard dayBars.count > 70 else { return (dayBars, false) }
        var monday = calendar
        monday.firstWeekday = 2
        var weeks: [Date: Int] = [:]
        for bar in dayBars {
            let week = monday.dateInterval(of: .weekOfYear, for: bar.start)?.start ?? bar.start
            weeks[week, default: 0] += bar.count
        }
        return (weeks.keys.sorted().map { Bar(start: $0, count: weeks[$0] ?? 0) }, true)
    }

    static func key(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func date(_ key: String, calendar: Calendar) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

/// Kept under `progress.` so it's backed up with the athlete's settings.
public enum PushUpStore {
    static let key = "progress.pushUps"

    public static func load(_ defaults: UserDefaults = .standard) -> PushUpLog {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(PushUpLog.self, from: $0) } ?? PushUpLog()
    }

    public static func save(_ log: PushUpLog, _ defaults: UserDefaults = .standard) {
        defaults.set(try? JSONEncoder().encode(log), forKey: key)
    }

    public static func today(_ date: Date = .now, calendar: Calendar = .current) -> String {
        PushUpLog.key(date, calendar: calendar)
    }
}
