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

    /// Push-ups done in a workout count too (owner, 2026-12-01: "when you do push-ups in a workout they
    /// automatically go into the counter"): real push-up variations with reps. Not the push-up plus (a
    /// shoulder-blade drill), a hold, or a sprint start from the push-up position.
    public static let workoutSlugs: Set<String> = ["push-up", "incline-push-up", "pike-push-up", "plyo-push-up",
                                                   "push-up-eccentric", "push-up-explosive", "tempo-push-up"]

    /// The push-ups a logged workout set adds to the counter (nil: it isn't one).
    public static func workoutReps(slug: String, reps: Int?, setIndex: Int) -> Int? {
        guard workoutSlugs.contains(slug), setIndex >= 0, let reps, reps > 0 else { return nil }
        return min(reps, 200)
    }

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

    static let workoutKey = "progress.pushUpWorkoutSets"

    /// Workout sets already in the counter: set clientId → "day|reps", so Undo or a discarded workout takes
    /// exactly those back, and the week's set count (`GymHistoryBuilder`) counts them once.
    public static func workoutSets(_ defaults: UserDefaults = .standard) -> [String: String] {
        defaults.dictionary(forKey: workoutKey) as? [String: String] ?? [:]
    }

    /// An edited workout set (the edit pencil): the counter follows its new count, on the day it was first counted. A
    /// set the counter never counted, or no longer tracks, is left alone, so nothing is counted twice.
    public static func changeWorkoutSet(id: String, slug: String, reps: Int?, setIndex: Int, _ defaults: UserDefaults = .standard) {
        var sets = workoutSets(defaults)
        guard let entry = sets[id] else { return }
        let parts = entry.split(separator: "|")
        guard parts.count == 2, let old = Int(parts[1]) else { return }
        let day = String(parts[0])
        var log = load(defaults)
        log.remove(old, on: day)
        if let count = PushUpLog.workoutReps(slug: slug, reps: reps, setIndex: setIndex) {
            log.add(count, on: day)
            sets[id] = "\(day)|\(count)"
        } else {
            sets[id] = nil
        }
        save(log, defaults)
        defaults.set(sets, forKey: workoutKey)
    }

    static let watchKey = "progress.pushUpWatchTaps"

    /// How many of the Watch's "+10" taps for `day` the phone has already counted.
    public static func watchTaps(on day: String, _ defaults: UserDefaults = .standard) -> Int {
        (defaults.dictionary(forKey: watchKey) as? [String: Int])?[day] ?? 0
    }

    /// The Watch sends its running total for a day (taps and take-backs): the phone counts only the difference, so a
    /// message that arrives twice or late never counts push-ups twice.
    public static func applyWatch(total: Int, on day: String, _ defaults: UserDefaults = .standard) {
        var taps = defaults.dictionary(forKey: watchKey) as? [String: Int] ?? [:]
        let delta = max(0, total) - (taps[day] ?? 0)
        guard delta != 0 else { return }
        var log = load(defaults)
        if delta > 0 { log.add(delta, on: day) } else { log.remove(-delta, on: day) }
        save(log, defaults)
        taps[day] = max(0, total)
        if taps.count > 40 { taps = Dictionary(uniqueKeysWithValues: taps.sorted { $0.key > $1.key }.prefix(30).map { ($0.key, $0.value) }) }
        defaults.set(taps, forKey: watchKey)
    }

    /// A push-up set logged in a workout: into the counter, on the workout's day.
    public static func addWorkoutSet(id: String, slug: String, reps: Int?, setIndex: Int, date: Date,
                                     _ defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        guard let count = PushUpLog.workoutReps(slug: slug, reps: reps, setIndex: setIndex) else { return }
        var sets = workoutSets(defaults)
        guard sets[id] == nil else { return }
        let day = PushUpLog.key(date, calendar: calendar)
        var log = load(defaults)
        log.add(count, on: day)
        save(log, defaults)
        sets[id] = "\(day)|\(count)"
        // Two months is plenty for an undo or a discard; the counter keeps the push-ups either way.
        if sets.count > 400 { sets = Dictionary(uniqueKeysWithValues: sets.sorted { $0.value > $1.value }.prefix(300).map { ($0.key, $0.value) }) }
        defaults.set(sets, forKey: workoutKey)
    }

    /// The set was undone, or its workout discarded: its push-ups leave the counter.
    public static func removeWorkoutSet(id: String, _ defaults: UserDefaults = .standard) {
        var sets = workoutSets(defaults)
        guard let entry = sets.removeValue(forKey: id) else { return }
        let parts = entry.split(separator: "|")
        if parts.count == 2, let count = Int(parts[1]) {
            var log = load(defaults)
            log.remove(count, on: String(parts[0]))
            save(log, defaults)
        }
        defaults.set(sets, forKey: workoutKey)
    }
}

/// Push-ups in the gym planner's load (owner, 2026-12-01: "put the push-ups you do into the workout load").
/// Evidence (research note, 2026-12-01): a push-up puts ~64% of body weight through the hands and trains chest,
/// triceps and front shoulder like a light bench press at matched effort (Calatayud 2015; Kikuchi & Nakazato 2017);
/// recovery follows closeness to failure, not the exercise (Morán-Navarro 2017), so tens spread through the day are
/// mostly practice. A big day — or a jump well above the athlete's own usual — is a real upper-body session, and
/// sudden spikes are what hurt adolescents (Shikino 2017; Lin 2005). Push-ups never count in minutes × effort: there
/// is no rating, so any effort would be made up.
///
/// Rules: under 100 in a day changes nothing (pulling work must not be starved by push-ups); 100+ that is also
/// 1.5× the athlete's usual (or with no usual yet), or 200+ on any day, is a hard upper-body day: the upper body gets
/// its 48 h like after a gym session. It only ever adds rest; the usual is never shown.
public enum PushUpLoad {
    public static let hardDay = 100
    public static let alwaysHard = 200

    public struct Exposure: Sendable, Equatable {
        public let daysAgo: Int
        public let count: Int
        /// Days the upper body wants after it (the same 48 h as a gym session).
        public var recoveryDays: Int { GymRegion.upper.recoveryDays }
    }

    /// The athlete's usual day: the median of days with push-ups in the 28 before `day`, once there are 14.
    public static func usual(_ log: PushUpLog, before day: Date, calendar: Calendar = .current) -> Int? {
        let end = calendar.startOfDay(for: day)
        guard let start = calendar.date(byAdding: .day, value: -28, to: end) else { return nil }
        let counts = log.days.compactMap { key, count -> Int? in
            guard let date = PushUpLog.date(key, calendar: calendar), date >= start, date < end else { return nil }
            return count
        }.sorted()
        guard counts.count >= 14 else { return nil }
        let middle = counts.count / 2
        return counts.count.isMultiple(of: 2) ? (counts[middle - 1] + counts[middle]) / 2 : counts[middle]
    }

    public static func isHard(count: Int, usual: Int?) -> Bool {
        if count >= alwaysHard { return true }
        guard count >= hardDay else { return false }
        guard let usual else { return true }
        return Double(count) >= 1.5 * Double(usual)
    }

    /// The newest hard push-up day in the last `window` days (today included).
    public static func exposure(_ log: PushUpLog, today: Date, window: Int = 3, calendar: Calendar = .current) -> Exposure? {
        for back in 0..<max(1, window) {
            guard let day = calendar.date(byAdding: .day, value: -back, to: calendar.startOfDay(for: today)) else { continue }
            let count = log.count(on: PushUpLog.key(day, calendar: calendar))
            if isHard(count: count, usual: usual(log, before: day, calendar: calendar)) {
                return Exposure(daysAgo: back, count: count)
            }
        }
        return nil
    }

    /// The upper body's recency with a push-up day folded in: the newer of the two, and the later ready day —
    /// never sooner than without the push-ups.
    public static func merge(daysSince: Int?, recovery: Int, with push: Exposure) -> (daysSince: Int, recovery: Int) {
        guard let days = daysSince else { return (push.daysAgo, push.recoveryDays) }
        let newest = min(days, push.daysAgo)
        let left = max(recovery - days, push.recoveryDays - push.daysAgo)
        return (newest, left + newest)
    }
}
