import Foundation

/// The morning reminder follows the athlete (roadmap #25 batch, 2026-12-05):
/// with smart timing on and at least 7 check-ins in the last 21 days, the
/// reminder for weekdays and for weekends comes 10 minutes before the time they
/// usually really check in (the median of that kind of day), kept between 05:30
/// and 10:30 and never more than 90 minutes from the time they set. Fewer
/// check-ins: the set time as before (later at weekends).
public enum ReminderTiming {
    /// When the athlete checked in, per morning: minutes after midnight.
    public struct Moment: Codable, Equatable, Sendable {
        public var date: Date
        public var minute: Int
        public init(date: Date, minute: Int) { self.date = date; self.minute = minute }
    }

    /// The reminder minute for weekdays and weekends (nil: keep the usual rule for that kind of day).
    public struct Usual: Equatable, Sendable {
        public var weekday: Int?
        public var weekend: Int?
        public init(weekday: Int?, weekend: Int?) { self.weekday = weekday; self.weekend = weekend }

        public func minute(weekend isWeekend: Bool) -> Int? { isWeekend ? weekend : weekday }
    }

    public static let needed = 7
    public static let windowDays = 21
    /// A kind of day needs this many of its own mornings before it moves.
    public static let neededPerKind = 3
    public static let lead = 10
    public static let earliest = 5 * 60 + 30
    public static let latest = 10 * 60 + 30
    public static let maxShift = 90

    /// The adapted reminder minutes, or nil when there's too little to go on.
    /// `setMinute`: the time the athlete set (Me → Reminders).
    public static func usual(_ moments: [Moment], setMinute: Int, now: Date, calendar: Calendar = .current) -> Usual? {
        let today = calendar.startOfDay(for: now)
        guard let since = calendar.date(byAdding: .day, value: -windowDays, to: today) else { return nil }
        // One per morning (the first), within the last three weeks.
        var byDay: [Date: Moment] = [:]
        for moment in moments where moment.date >= since && moment.date <= now {
            let day = calendar.startOfDay(for: moment.date)
            if let known = byDay[day], known.date <= moment.date { continue }
            byDay[day] = moment
        }
        guard byDay.count >= needed else { return nil }
        func time(_ weekend: Bool) -> Int? {
            let minutes = byDay.filter { isWeekend($0.key, calendar: calendar) == weekend }.map(\.value.minute)
            guard minutes.count >= neededPerKind else { return nil }
            let wanted = min(latest, max(earliest, median(minutes) - lead))
            // Never more than 90 minutes from the athlete's own setting.
            return min(setMinute + maxShift, max(setMinute - maxShift, wanted))
        }
        let usual = Usual(weekday: time(false), weekend: time(true))
        return usual.weekday == nil && usual.weekend == nil ? nil : usual
    }

    public static func isWeekend(_ day: Date, calendar: Calendar = .current) -> Bool {
        let weekday = calendar.component(.weekday, from: day)
        return weekday == 1 || weekday == 7
    }

    /// The middle value; the lower middle for an even count (a minute earlier, never later).
    static func median(_ values: [Int]) -> Int {
        let sorted = values.sorted()
        return sorted.count % 2 == 1 ? sorted[sorted.count / 2] : (sorted[sorted.count / 2 - 1] + sorted[sorted.count / 2]) / 2
    }

    // MARK: Storage (phone only, never backed up: a time of day is all it is)

    static let storageKey = "reminders.checkInMoments"

    public static func moments(_ defaults: UserDefaults = .standard) -> [Moment] {
        defaults.data(forKey: storageKey).flatMap { try? JSONDecoder().decode([Moment].self, from: $0) } ?? []
    }

    /// Notes when today's check-in was done: the first of the day only (an edit later on isn't the habit),
    /// the last 60 days kept.
    public static func record(_ now: Date = .now, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) {
        var all = moments(defaults)
        guard !all.contains(where: { calendar.isDate($0.date, inSameDayAs: now) }) else { return }
        let parts = calendar.dateComponents([.hour, .minute], from: now)
        all.append(Moment(date: now, minute: (parts.hour ?? 0) * 60 + (parts.minute ?? 0)))
        if let cutoff = calendar.date(byAdding: .day, value: -60, to: now) { all.removeAll { $0.date < cutoff } }
        defaults.set(try? JSONEncoder().encode(all), forKey: storageKey)
    }
}
