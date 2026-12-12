import Foundation

/// ATHLE in five steps: PREPARE (morning check-in) → PERFORM (practice
/// and workout) → LEARN (Campus) → REFLECT (evening) → ADAPT (tomorrow's
/// plan). This file is the "adapt" logic that ties them together: today's
/// readiness from the check-in, reported pain and last night's reflection,
/// and the one-sentence reason for today's plan. No scores, no diagnosis.

// MARK: - Pain

public enum PainArea: String, Codable, Sendable, CaseIterable, Identifiable {
    case head, neck, shoulder, chest, arm, back, core, hip, leg, knee, ankle, other
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .head: "Head"
        case .neck: "Neck"
        case .shoulder: "Shoulder"
        case .chest: "Chest"
        case .arm: "Arm / wrist"
        case .back: "Back"
        case .core: "Stomach / sides"
        case .hip: "Hip / groin"
        case .leg: "Thigh / calf"
        case .knee: "Knee"
        case .ankle: "Ankle / foot"
        case .other: "Somewhere else"
        }
    }
}

public enum PainLevel: String, Codable, Sendable, CaseIterable, Identifiable {
    case little, some, lot
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .little: "A little"
        case .some: "Quite a bit"
        case .lot: "A lot"
        }
    }
}

/// Pain or discomfort reported on a day. The app never says what it is —
/// only that training is reduced because of it.
public struct PainReport: Codable, Sendable, Equatable {
    public var day: String
    public var areas: [PainArea]
    public var level: PainLevel

    public init(day: String, areas: [PainArea], level: PainLevel) {
        self.day = day
        self.areas = areas
        self.level = level
    }

    /// A head injury isn't trained through at all.
    public var involvesHead: Bool { areas.contains(.head) }

    /// A new answer joined with what was already said that day: every area,
    /// the higher level (said twice is never said less).
    public static func joining(_ existing: PainReport?, day: String, areas: Set<PainArea>, level: PainLevel) -> PainReport {
        let all = PainArea.allCases.filter { areas.contains($0) || (existing?.areas.contains($0) ?? false) }
        let levels = PainLevel.allCases
        let higher = max(levels.firstIndex(of: level) ?? 0, existing.flatMap { levels.firstIndex(of: $0.level) } ?? 0)
        return PainReport(day: day, areas: all, level: levels[higher])
    }
}

public enum PainStore {
    static let key = "safety.pain"

    public static func all(_ defaults: UserDefaults = .standard) -> [PainReport] {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([PainReport].self, from: $0) } ?? []
    }

    public static func report(on date: Date = .now, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) -> PainReport? {
        let day = DayKey.of(date, calendar: calendar)
        return all(defaults).first { $0.day == day }
    }

    /// Records (or replaces) the day's report; nil clears it. Keeps 60 days.
    public static func set(_ report: PainReport?, on date: Date = .now, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) {
        let day = DayKey.of(date, calendar: calendar)
        var reports = all(defaults).filter { $0.day != day }
        if let report { reports.append(report) }
        reports = Array(reports.sorted { $0.day < $1.day }.suffix(60))
        defaults.set(try? JSONEncoder().encode(reports), forKey: key)
    }
}

/// After reported pain: the time since pain can't say what is safe (Backend
/// Knowledge System §12–13), so training stays lighter until the athlete says
/// in a check-in that the pain is gone ("No" to "Any pain or discomfort?").
/// Only then does the area come back, and over ten days (`PainReturn`), never
/// all at once. A head injury isn't handled here — the concussion steps and a
/// doctor decide.
public enum PainFollowUp {
    static let resolvedKey = "safety.painResolved"

    /// The latest report (not today, from the last 21 days) the athlete hasn't
    /// yet said is gone, without the head: that's the concussion steps' (a head
    /// report never hides a knee said with it or before it).
    public static func pending(reports: [PainReport], resolvedDays: [String], today: Date, calendar: Calendar = .current) -> PainReport? {
        let todayKey = DayKey.of(today, calendar: calendar)
        let since = DayKey.of(calendar.date(byAdding: .day, value: -21, to: today) ?? today, calendar: calendar)
        let body = reports.filter { $0.day < todayKey && $0.day >= since }.compactMap { report -> PainReport? in
            var report = report
            report.areas.removeAll { $0 == .head }
            return report.areas.isEmpty ? nil : report
        }
        guard let last = body.max(by: { $0.day < $1.day }) else { return nil }
        // Gone means said so on a day after the report.
        return resolvedDays.contains { $0 > last.day } ? nil : last
    }

    public static func resolvedDays(_ defaults: UserDefaults = .standard) -> [String] {
        defaults.stringArray(forKey: resolvedKey) ?? []
    }

    /// The athlete said the pain is gone (no pain in today's check-in).
    public static func markResolved(on date: Date = .now, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) {
        let day = DayKey.of(date, calendar: calendar)
        let days = (resolvedDays(defaults).filter { $0 != day } + [day]).sorted().suffix(30)
        defaults.set(Array(days), forKey: resolvedKey)
    }

    /// Areas easing back in on `date` after the athlete said their pain is gone
    /// (`PainReturn`: ten days, lighter first), with their ramp day.
    public static func returning(on date: Date = .now, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) -> [PainArea: Int] {
        PainReturn.days(reports: PainStore.all(defaults).map { PainReturn.Report(day: $0.day, areas: Set($0.areas)) },
                        resolvedDays: resolvedDays(defaults), today: date, calendar: calendar)
    }

    public static func reason(_ report: PainReport) -> String {
        tr("You reported pain recently (\(report.areas.map(\.title).joined(separator: ", ").lowercased())), so today stays lighter until you tell us in the check-in that it's gone. If it comes back, stop and tell an adult.")
    }
}

// MARK: - The morning answers

/// One answer of the morning check-in and the value it's stored as (the
/// check-in keeps 1–5 scales, so the athlete's own normal still works).
public struct CheckInOption: Hashable, Sendable {
    public let title: String
    public let value: Double

    public init(_ title: String, _ value: Double) {
        self.title = title
        self.value = value
    }

    public var scale: Int { Int(value) }
}

public enum CheckInOptions {
    public static let sleepHours = [
        CheckInOption("Under 6 h", 5.5), CheckInOption("6–7 h", 6.5), CheckInOption("7–8 h", 7.5),
        CheckInOption("8–9 h", 8.5), CheckInOption("9 h or more", 9.5),
        // Unknown is a fine answer (§22); stored as no hours, never guessed.
        CheckInOption("Not sure", 0),
    ]
    public static let sleepQuality = [CheckInOption("Poor", 1), CheckInOption("Okay", 3), CheckInOption("Good", 4), CheckInOption("Great", 5)]
    public static let energy = [CheckInOption("Low", 1), CheckInOption("Okay", 3), CheckInOption("Good", 4), CheckInOption("Great", 5)]
    /// 5 is high soreness.
    public static let soreness = [CheckInOption("None", 1), CheckInOption("Mild", 2), CheckInOption("Moderate", 3), CheckInOption("High", 5)]
    /// Stored as stress: 5 is very stressed.
    public static let mood = [CheckInOption("Calm", 1), CheckInOption("Okay", 2), CheckInOption("Stressed", 4), CheckInOption("Very stressed", 5)]

    /// The answer that shows a stored value (an earlier check-in, or hours
    /// from Apple Health).
    public static func nearest(_ value: Double?, in options: [CheckInOption]) -> CheckInOption? {
        guard let value else { return nil }
        // "Not sure" (0) only ever matches an unknown, never a real number.
        return options.filter { $0.value > 0 || value == 0 }.min { abs($0.value - value) < abs($1.value - value) }
    }
}

// MARK: - Schedule confirmation

/// "Practice today?" answered in the check-in when the plan got it wrong
/// (a cancelled or an extra practice). Only that day changes.
public enum PracticeOverride {
    static let key = "schedule.dayOverrides"

    /// nil: no override, the schedule decides.
    public static func hasPractice(on day: String, _ defaults: UserDefaults = .standard) -> Bool? {
        let entries = defaults.stringArray(forKey: key) ?? []
        guard let entry = entries.last(where: { $0.hasPrefix(day + "=") }) else { return nil }
        return entry.hasSuffix("=1")
    }

    public static func set(_ hasPractice: Bool?, on day: String, _ defaults: UserDefaults = .standard) {
        var entries = (defaults.stringArray(forKey: key) ?? []).filter { !$0.hasPrefix(day + "=") }
        if let hasPractice { entries.append("\(day)=\(hasPractice ? 1 : 0)") }
        defaults.set(Array(entries.sorted().suffix(60)), forKey: key)
    }
}

// MARK: - The day, done

/// PREPARE → PERFORM → LEARN → REFLECT: what's done today.
public struct DayCompletion: Sendable, Equatable {
    public var checkedIn: Bool
    public var trained: Bool
    public var learned: Bool
    public var reflected: Bool

    public init(checkedIn: Bool, trained: Bool, learned: Bool, reflected: Bool) {
        self.checkedIn = checkedIn
        self.trained = trained
        self.learned = learned
        self.reflected = reflected
    }

    public enum Kind: String, Sendable, Hashable {
        case checkIn, training, lesson, reflection
    }

    public struct Item: Sendable, Hashable, Identifiable {
        public let kind: Kind
        public let title: String
        public let done: Bool
        public var id: String { kind.rawValue }
    }

    public var items: [Item] {
        [Item(kind: .checkIn, title: "Morning check-in", done: checkedIn), Item(kind: .training, title: "Training", done: trained),
         Item(kind: .lesson, title: "Read or learn", done: learned), Item(kind: .reflection, title: "Evening reflection", done: reflected)]
    }

    /// The first thing still to do today (nil: all done).
    public var nextToDo: Kind? { items.first { !$0.done }?.kind }

    public var doneCount: Int { items.filter(\.done).count }
}

// MARK: - Readiness

/// Today's readiness in words — never a precise score.
public enum TodayReadiness: Int, Comparable, Sendable {
    case normal = 0, reduced = 1, recovery = 2

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    public var title: String {
        switch self {
        case .normal: "Normal"
        case .reduced: "Reduced"
        case .recovery: "Recovery Focus"
        }
    }

    /// The training adjustment it maps to (ReadinessApplier).
    public var band: ReadinessBand {
        switch self {
        case .normal: .green
        case .reduced: .amber
        case .recovery: .red
        }
    }

    init(_ band: ReadinessBand) {
        switch band {
        case .green: self = .normal
        case .amber: self = .reduced
        case .red: self = .recovery
        }
    }
}

/// The morning answers in plain terms (the check-in stores 1–5 scales).
public struct MorningAnswers: Sendable, Equatable {
    /// 1 poor … 5 great.
    public var sleepQuality: Int
    public var sleepHours: Double?
    /// 1 drained … 5 great.
    public var energy: Int
    /// 1 none … 5 high.
    public var soreness: Int
    /// 1 calm … 5 stressed.
    public var stress: Int

    public init(sleepQuality: Int, sleepHours: Double?, energy: Int, soreness: Int, stress: Int) {
        self.sleepQuality = sleepQuality
        self.sleepHours = sleepHours
        self.energy = energy
        self.soreness = soreness
        self.stress = stress
    }
}

/// Sleep a watch (or Health) measured: last night and the last three nights.
public struct MeasuredSleep: Sendable, Equatable {
    public var lastNight: Double?
    /// Average of the last three measured nights (nil: fewer than two).
    public var average: Double?

    public init(lastNight: Double?, average: Double?) {
        self.lastNight = lastNight
        self.average = average
    }
}

/// Last night's reflection, as far as tomorrow's plan cares.
public struct EveningSignal: Sendable, Equatable {
    /// 1 easy … 4 very hard.
    public var hardness: Int?
    /// 1 good, 2 tired, 3 very tired, 4 something hurt.
    public var body: Int?

    public init(hardness: Int?, body: Int?) {
        self.hardness = hardness
        self.body = body
    }
}

public enum DailyLoop {
    /// Today's readiness and the one reason that decided it. The most careful
    /// of: the check-in against the athlete's own normal (after a week), the
    /// answers themselves (from day one), reported pain, and how hard
    /// yesterday was.
    public static func readiness(
        answers: MorningAnswers?, personalBand: ReadinessBand?, pain: PainReport?, yesterday: EveningSignal?,
        painFollowUp: PainReport? = nil, wearable: String? = nil, measuredSleep: MeasuredSleep? = nil
    ) -> (level: TodayReadiness, reason: String)? {
        var candidates: [(TodayReadiness, String)] = []
        if let pain {
            let level: TodayReadiness = pain.involvesHead || pain.level != .little ? .recovery : .reduced
            candidates.append((level, "Because you reported pain, your training is reduced today."))
        }
        if let painFollowUp {
            candidates.append((.reduced, PainFollowUp.reason(painFollowUp)))
        }
        if let wearable {
            candidates.append((.reduced, wearable))
        }
        // Sleep a watch measured counts for more than a guess (owner, 2026-11-19):
        // a really short night lightens the day on its own, and several short
        // nights in a row count as one more signal.
        if let measuredSleep, let hours = measuredSleep.lastNight, hours < 5 {
            candidates.append((.reduced, tr("Your watch measured \(SleepMath.label(hours)) of sleep, so today is a bit lighter.")))
        }
        if let answers {
            var named: [String] = []
            let hours = measuredSleep?.lastNight ?? answers.sleepHours
            // A long but restless night is poor sleep, not short sleep.
            if (hours ?? 8) < 6 { named.append("short sleep") } else if answers.sleepQuality <= 1 { named.append("poor sleep") }
            let shortNights = (measuredSleep?.average ?? 9) < 6.5
            if answers.energy <= 1 { named.append("low energy") }
            if answers.soreness >= 5 { named.append("heavy soreness") }
            if answers.stress >= 5 { named.append("a lot of stress") }
            let flags = named.count
            if flags >= 2 {
                // Named by what actually showed up today.
                let list = named.count == 2 ? named.joined(separator: " and ")
                    : named.dropLast().joined(separator: ", ") + " and " + (named.last ?? "")
                candidates.append((.recovery, list.prefix(1).uppercased() + list.dropFirst() + " together: a recovery day helps you bounce back."))
            } else if flags == 1 || answers.soreness >= 4 || answers.energy <= 2 || shortNights {
                let reason = answers.soreness >= 4 ? "You're more sore than usual, so today is a bit lighter."
                    : (answers.energy <= 2 ? "Your energy is low, so today is a bit lighter."
                       : ((hours ?? 8) < 6 ? "Short sleep, so today is a bit lighter."
                          : shortNights ? "Your watch shows several short nights, so today is a bit lighter."
                          : "You're feeling the load, so today is a bit lighter."))
                candidates.append((.reduced, reason))
            } else {
                candidates.append((.normal, "You're feeling good — train as planned."))
            }
        }
        if let personalBand {
            let level = TodayReadiness(personalBand)
            if level > .normal {
                candidates.append((level, "Below your usual for this time of the season, so today is lighter."))
            }
        }
        if let yesterday, (yesterday.hardness ?? 0) >= 4 || (yesterday.body ?? 0) >= 3 {
            candidates.append((.reduced, "Yesterday was very hard, so today is a bit lighter."))
        }
        guard !candidates.isEmpty else { return nil }
        // The most careful wins; among equals, the first reason (pain first).
        let top = candidates.map(\.0).max() ?? .normal
        return candidates.first { $0.0 == top }.map { ($0.0, $0.1) }
    }

    /// Why today's plan looks the way it does, in one sentence.
    public static func whyThisPlan(
        status: DayStatus, mode: WorkoutMode?, practiceToday: Bool, gameToday: Bool, daysToNextGame: Int?,
        readiness: (level: TodayReadiness, reason: String)?, eventWord: String = "Game"
    ) -> String {
        switch status {
        case .sick: return "You're resting today, so there's no training."
        case .concussion: return "Training is paused until a doctor clears you."
        case .travel: return "A short workout you can do anywhere — only if you feel like it."
        case .holiday: return "Your plan is paused. A light workout is optional."
        case .active: break
        }
        if gameToday { return tr("\(eventWord) day: no workout — save your energy for the \(eventWord.lowercased()).") }
        if let readiness, readiness.level > .normal { return readiness.reason }
        if let days = daysToNextGame, days <= 2, mode == .gymDay || mode == .afterPractice {
            return tr("\(eventWord) in \(days == 1 ? "1 day" : "\(days) days"), so today stays short and sharp.")
        }
        switch mode {
        case .afterPractice?: return "You have practice today, so the gym work is short and complements it."
        case .gymDay?: return "No team practice today, so this is your main strength session."
        case .mobility?: return "A rest day: a few minutes of movement keeps you fresh."
        case .travel?: return "A short workout you can do anywhere."
        case nil: return practiceToday ? "Practice is today's training." : "A rest day — recovery is part of the plan."
        }
    }
}

/// Days checked in with one tap ("Feeling normal, no pain"): saved as the
/// athlete's usual answers, so the readiness spread and the twin's patterns
/// leave them out. Answering the check-in that day clears the mark.
public enum OneTapCheckIns {
    /// Under `safety.`: backed up sealed with the athlete's other check-in
    /// context, so a restored phone still knows which days were one tap.
    static let key = "safety.oneTapDays"

    public static var days: [String] { UserDefaults.standard.stringArray(forKey: key) ?? [] }

    /// "Something's different" saves the questions the athlete didn't open as
    /// their usual — per item (sleepQuality, energy, soreness, mood).
    static let itemsKey = "safety.assumedItems"
    public static let itemNames = ["sleepQuality", "energy", "soreness", "mood"]

    /// The whole check-in was one tap ("Feeling normal").
    public static func isWholeDay(_ date: Date, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) -> Bool {
        (defaults.stringArray(forKey: key) ?? []).contains(DayKey.of(date, calendar: calendar))
    }

    /// The items saved as the usual on that day (empty: all answered, or a whole one-tap day).
    public static func items(on date: Date, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) -> Set<String> {
        let all = defaults.dictionary(forKey: itemsKey) as? [String: [String]] ?? [:]
        return Set(all[DayKey.of(date, calendar: calendar)] ?? [])
    }

    public static func setItems(_ items: Set<String>, on date: Date, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) {
        var all = defaults.dictionary(forKey: itemsKey) as? [String: [String]] ?? [:]
        let day = DayKey.of(date, calendar: calendar)
        all[day] = items.isEmpty ? nil : items.sorted()
        for old in all.keys.sorted().dropLast(120) { all.removeValue(forKey: old) }
        defaults.set(all, forKey: itemsKey)
    }

    /// Anything on that day assumed (a one-tap day or any item): the
    /// conservative test — readiness history, the usual, low energy and the mind
    /// trend leave the whole day out.
    public static func contains(_ date: Date, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) -> Bool {
        isWholeDay(date, calendar: calendar, defaults) || !items(on: date, calendar: calendar, defaults).isEmpty
    }

    public static func set(_ oneTap: Bool, on date: Date, calendar: Calendar = .current, _ defaults: UserDefaults = .standard) {
        let day = DayKey.of(date, calendar: calendar)
        var days = (defaults.stringArray(forKey: key) ?? []).filter { $0 != day }
        if oneTap { days.append(day) }
        defaults.set(Array(days.sorted().suffix(120)), forKey: key)
    }
}
