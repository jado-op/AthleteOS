import Foundation

/// The Sunday look back (roadmap #25, 2026-12-05): from Sunday 12:00 until the
/// athlete opens or closes it on Monday morning, Home's notices hold one calm
/// card, "Your week". Behind it: what was done (the same counts as Home's
/// "This week" tile and the Workout tab's strip), one highlight picked by a
/// fixed priority from real data (nothing made up, none when nothing stands
/// out), and the week ahead read from the plan of record — never decided again.
/// No score, no percent, no streak.
public enum WeekReview {
    /// Needs this many days with anything recorded before the first review.
    public static let minimumDays = 3

    // MARK: When

    /// Monday of the week to look back on, or nil when it isn't review time:
    /// Sunday from 12:00 (this week), Monday before 12:00 (the week just gone).
    public static func reviewedWeek(now: Date, calendar: Calendar = .current) -> Date? {
        let weekday = calendar.component(.weekday, from: now)
        let hour = calendar.component(.hour, from: now)
        let today = calendar.startOfDay(for: now)
        switch weekday {
        case 1 where hour >= 12: return calendar.date(byAdding: .day, value: -6, to: today)
        case 2 where hour < 12: return calendar.date(byAdding: .day, value: -7, to: today)
        default: return nil
        }
    }

    /// "2026-11-30": the week's id, for "opened or closed this one".
    public static func key(_ monday: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: monday)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// The week the card is for, or nil: not review time, already opened or
    /// closed (`seenKey`), or too new (fewer than 3 days with anything recorded).
    public static func due(now: Date, daysWithData: Int, seenKey: String?, calendar: Calendar = .current) -> Date? {
        guard daysWithData >= minimumDays, let monday = reviewedWeek(now: now, calendar: calendar),
              key(monday, calendar: calendar) != seenKey else { return nil }
        return monday
    }

    // MARK: What was done

    public struct Done: Equatable, Sendable {
        public var workouts: Int
        public var mobility: Int
        public var practices: Int
        public var games: Int
        public var checkIns: Int

        public init(workouts: Int, mobility: Int, practices: Int, games: Int, checkIns: Int) {
            self.workouts = workouts
            self.mobility = mobility
            self.practices = practices
            self.games = games
            self.checkIns = checkIns
        }

        public var isEmpty: Bool { workouts + mobility + practices + games + checkIns == 0 }
    }

    /// Games played in the week, from the training calendar's days (Monday …
    /// Sunday): what the strip shows, counted the same way (a game still to
    /// come today isn't played yet).
    public static func games(in days: [[TrainingCalendar.Item]]) -> Int {
        days.reduce(0) { $0 + $1.filter { $0.kind == .game && $0.state == .done }.count }
    }

    /// "3 workouts · 2 practices · 1 match · 5 check-ins" (only what happened).
    public static func doneLine(_ done: Done, practice: String = "practice", event: String = "game", events: String = "games") -> String {
        func counted(_ n: Int, _ one: String, _ many: String) -> String? { n > 0 ? "\(n) \(n == 1 ? one : many)" : nil }
        let parts = [counted(done.workouts, "workout", "workouts"), counted(done.practices, practice, plural(practice)),
                     counted(done.games, event, events), counted(done.mobility, "mobility session", "mobility sessions"),
                     counted(done.checkIns, "check-in", "check-ins")].compactMap { $0 }
        return parts.isEmpty ? "A quiet week" : parts.joined(separator: " · ")
    }

    static func plural(_ word: String) -> String {
        if word.hasSuffix("training") || word.hasSuffix("land") { return tr("\(word) sessions") }
        return word.hasSuffix("s") || word.hasSuffix("sh") || word.hasSuffix("ch") ? word + "es" : word + "s"
    }

    // MARK: One highlight

    public struct Game: Sendable, Equatable {
        public var date: Date
        public var title: String
        /// The athlete's own 1…5 (nil: not said).
        public var rating: Int?
        public init(date: Date, title: String, rating: Int?) { self.date = date; self.title = title; self.rating = rating }
    }

    public struct LearnedLine: Sendable, Equatable {
        public var text: String
        public var firstSeen: Date
        public init(text: String, firstSeen: Date) { self.text = text; self.firstSeen = firstSeen }
    }

    public struct Inputs: Sendable {
        public var monday: Date
        /// Lifts, tests and the athlete's own performances (`Performances.records`).
        public var records: [PerformanceRecord] = []
        public var games: [Game] = []
        /// Training minutes per session, any week (workouts, and practice when its length is known).
        public var minutes: [(date: Date, minutes: Int)] = []
        /// Twin lines with the day they were first seen (pain lines left out by the caller).
        public var learned: [LearnedLine] = []
        public init(monday: Date) { self.monday = monday }
    }

    public enum Highlight: Equatable, Sendable {
        /// A new best this week: the value and the best before it, in the record's unit.
        case best(name: String, value: Double, before: Double, unit: String)
        /// A game the athlete rated 4 or 5 of 5.
        case game(title: String, day: Date, rating: Int)
        /// The most training of the last five weeks, above the athlete's usual (minutes).
        case bigWeek(minutes: Int, usual: Int)
        /// Something the twin learned this week.
        case learned(text: String)
    }

    /// Fixed priority: a new best → a game rated well → more training than
    /// the athlete's usual week → a twin line learned this week. Nil: nothing stands out.
    public static func highlight(_ input: Inputs, calendar: Calendar = .current) -> Highlight? {
        let start = calendar.startOfDay(for: input.monday)
        guard let end = calendar.date(byAdding: .day, value: 7, to: start) else { return nil }
        let inWeek = { (date: Date) in date >= start && date < end }

        // 1. A new best: this week's best beats everything before the week (and there was something before).
        var bests: [(name: String, value: Double, before: Double, unit: String, gain: Double)] = []
        for record in input.records {
            let before = record.history.filter { $0.date < start }.map(\.value)
            let week = record.history.filter { inWeek($0.date) }.map(\.value)
            guard let old = record.higherIsBetter ? before.max() : before.min(),
                  let now = record.higherIsBetter ? week.max() : week.min(), old != 0 else { continue }
            let better = record.higherIsBetter ? now > old : now < old
            guard better else { continue }
            bests.append((record.name, now, old, record.unit, abs(now - old) / abs(old)))
        }
        if let top = bests.max(by: { $0.gain < $1.gain }) {
            return .best(name: top.name, value: top.value, before: top.before, unit: top.unit)
        }

        // 2. A game the athlete rated well (their own rating, never the result).
        if let game = input.games.filter({ inWeek($0.date) && ($0.rating ?? 0) >= 4 })
            .max(by: { ($0.rating ?? 0, $0.date) < ($1.rating ?? 0, $1.date) }), let rating = game.rating {
            return .game(title: game.title, day: game.date, rating: rating)
        }

        // 3. More training than their usual week: the most of the last five weeks,
        //    and above the median of the four before (three of them with training).
        func total(_ weekStart: Date) -> Int {
            guard let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else { return 0 }
            return input.minutes.filter { $0.date >= weekStart && $0.date < weekEnd }.reduce(0) { $0 + $1.minutes }
        }
        let this = total(start)
        let before = (1...4).compactMap { calendar.date(byAdding: .day, value: -7 * $0, to: start) }.map(total)
        let active = before.filter { $0 > 0 }.sorted()
        if active.count >= 3, this > (before.max() ?? 0) {
            let usual = active.count % 2 == 1 ? active[active.count / 2] : (active[active.count / 2 - 1] + active[active.count / 2]) / 2
            if this >= usual + 30 { return .bigWeek(minutes: this, usual: usual) }
        }

        // 4. Something the twin learned this week.
        if let line = input.learned.filter({ inWeek($0.firstSeen) }).max(by: { $0.firstSeen < $1.firstSeen }) {
            return .learned(text: line.text)
        }
        return nil
    }

    /// The highlight in words; `amount` formats a best in the athlete's units ("100 kg" / "220 lb").
    public static func line(_ highlight: Highlight, event: String = "game", calendar: Calendar = .current,
                            amount: (Double, String) -> String = { "\(Performances.number($0, unit: $1)) \($1)" }) -> String {
        switch highlight {
        case let .best(name, value, before, unit):
            return tr("New best: \(name) \(amount(value, unit)), up from \(amount(before, unit)).")
        case let .game(title, day, rating):
            // The app's copy is English; the weekday follows it (not the phone's locale).
            let weekday = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][(calendar.component(.weekday, from: day) + 6) % 7]
            return tr("Your \(title.lowercased() == event.lowercased() ? event : title.lowercased()) on \(weekday): you rated it \(rating) of 5.")
        case let .bigWeek(minutes, usual):
            return tr("Your most training in five weeks: about \(TwinKnowledgeEngine.hours(Double(minutes) / 60)), against a usual week of about \(TwinKnowledgeEngine.hours(Double(usual) / 60)).")
        case let .learned(text):
            return text
        }
    }

    // MARK: The week ahead

    public struct Ahead: Equatable, Sendable {
        /// Monday … Sunday that the plan of record covers.
        public var days: [PlannedDay]
        public var games: Int
        public var workouts: Int
        public var daysOff: Int
    }

    /// The coming Monday-to-Sunday from the plan of record (read, never
    /// worked out again). On Sunday that's next week; on Monday, this week.
    /// Nil when the record doesn't reach it.
    public static func ahead(_ planned: [PlannedDay], now: Date, calendar: Calendar = .current) -> Ahead? {
        guard let reviewed = reviewedWeek(now: now, calendar: calendar),
              let start = calendar.date(byAdding: .day, value: 7, to: reviewed),
              let end = calendar.date(byAdding: .day, value: 7, to: start) else { return nil }
        let today = calendar.startOfDay(for: now)
        let days = planned.filter { $0.date >= max(start, today) && $0.date < end }.sorted { $0.date < $1.date }
        guard !days.isEmpty else { return nil }
        return Ahead(days: days,
                     games: days.reduce(0) { $0 + $1.items.filter { $0.kind == .game }.count },
                     workouts: days.filter { day in day.items.contains { $0.kind == .workout && $0.state == .planned } }.count,
                     daysOff: days.filter { $0.main?.kind == .off }.count)
    }

    /// "3 workouts · 1 match · 1 day off".
    public static func aheadLine(_ ahead: Ahead, event: String = "game", events: String = "games") -> String {
        var parts: [String] = []
        if ahead.workouts > 0 { parts.append("\(ahead.workouts) \(ahead.workouts == 1 ? "workout" : "workouts")") }
        if ahead.games > 0 { parts.append("\(ahead.games) \(ahead.games == 1 ? event : events)") }
        if ahead.daysOff > 0 { parts.append(tr("\(ahead.daysOff) \(ahead.daysOff == 1 ? "day" : "days") off")) }
        return parts.isEmpty ? "A light week so far" : parts.joined(separator: " · ")
    }
}
