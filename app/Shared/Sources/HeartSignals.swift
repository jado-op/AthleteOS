import Foundation

/// What the athlete's heart says, read the careful way (owner, 2026-11-27:
/// "heart data is important information"; docs/TWIN-RESEARCH.md §3, T2, T3,
/// T8, T12, T14):
/// - "Usual" is the athlete's own: the middle value of the 28 nights before,
///   and only once there are at least 14 of them (T1, T2). Never a population norm.
/// - One night is noise. A resting heart rate above usual by at least
///   max(3 bpm, 5%) on the last **two** nights is a sign (T3); HRV at least
///   10% below usual over three days is a second sign.
/// - Since 2026-12-02 (research D–F): breathing rate and wrist temperature during
///   sleep (two nights over the usual) and a 7-day rolling HRV are signs too;
///   any two give the note, temperature never counts alone.
/// - It never diagnoses (T8): "your body is working harder than usual" —
///   hard training, short sleep, stress or a cold starting. It shows only in
///   the morning check-in, never as a push, and the plan changes only
///   through what the athlete answers there (T12: their words come first).
/// - No HRV number is ever "good" or "bad" on its own (T14).
public struct HeartNight: Sendable, Equatable {
    public var date: Date
    public var value: Double
    /// The device that measured it (a bundle id); nil when unknown.
    public var source: String?
    public init(date: Date, value: Double, source: String? = nil) { self.date = date; self.value = value; self.source = source }
}

public struct HeartMorning: Sendable, Equatable {
    /// The athlete's usual resting heart rate (nil: fewer than 14 nights yet).
    public var usual: Double?
    /// The last two nights, newest last.
    public var lastTwo: [Double]
    /// Both of the last two nights above usual by max(3 bpm, 5%).
    public var raised: Bool
    /// HRV's three-day average at least 10% under its own usual.
    public var variabilityLow: Bool
    /// The three complete days' HRV average and its usual (nil: not enough data).
    public var variabilityRecent: Double? = nil
    public var variabilityUsual: Double? = nil
    /// Breathing rate during sleep above the athlete's usual on the last two nights (research D, 2026-12-02).
    public var breathingRaised: Bool = false
    /// Wrist temperature during sleep at least 0.5 °C over the usual on the last two nights. Never a sign on
    /// its own (a cycle, a warm room) — it only counts next to another one.
    public var temperatureRaised: Bool = false

    /// HRV was low by the 7-day rolling rule (not the 3-day one): said "this week".
    public var variabilityLowWeek: Bool = false

    /// How many body signs agree this morning (resting heart rate, HRV, breathing, temperature). Temperature counts
    /// only next to another sign — a warm room or a cycle phase alone changes nothing.
    public var signs: Int {
        let core = [raised, variabilityLow, breathingRaised].filter { $0 }.count
        return core + (temperatureRaised && core > 0 ? 1 : 0)
    }

    /// The plain lines behind the signs that aren't resting heart rate (for the recovery card).
    public var otherSignLines: [String] {
        var lines: [String] = []
        if variabilityLowWeek { lines.append("Heart rate variability lower than your usual this week.") }
        if breathingRaised { lines.append("Breathing rate in your sleep above your usual two nights.") }
        if temperatureRaised, signs > 0 { lines.append("Wrist temperature above your usual two nights.") }
        return lines
    }

    /// The check-in's note, calm, with the numbers — only when two signs
    /// agree (T8). One sign alone stays quiet; it only stops the app
    /// guessing "normal". Never an alert, never an illness word.
    public var note: String? {
        guard signs >= 2 else { return nil }
        let ending = "That often comes with hard training, short sleep, stress or a cold starting. How do you feel?"
        if raised, let usual, let latest = lastTwo.last {
            return tr("Your resting heart rate has been higher than your usual for two nights (\(Int(latest.rounded())), usually \(Int(usual.rounded()))). ")
                + ending
        }
        var parts: [String] = []
        if variabilityLow { parts.append("heart rate variability lower") }
        if breathingRaised { parts.append("breathing rate higher") }
        if temperatureRaised { parts.append("wrist temperature higher") }
        let list = parts.count == 2 ? tr("\(parts[0]) and \(parts[1])") : parts.dropLast().joined(separator: ", ") + " and " + (parts.last ?? "")
        return tr("Your watch saw your \(list) than your usual over the last few days. ") + ending
    }
}

public enum HeartSignals {
    public static let baselineNights = 28
    public static let minimumNights = 14

    /// A resting heart rate at or above this is "raised" for this usual: usual + max(3 bpm, 5 %). One rule, read by
    /// the morning signs and the twin's chart band.
    public static func raisedLine(usual: Double) -> Double { usual + max(3, usual * 0.05) }

    /// The usual (median) of the nights in the 28 days before `day`, if 14+.
    public static func usual(_ nights: [HeartNight], before day: Date, calendar: Calendar = .current) -> (value: Double, count: Int)? {
        let start = calendar.startOfDay(for: day)
        guard let from = calendar.date(byAdding: .day, value: -baselineNights, to: start) else { return nil }
        let values = nights.filter { $0.date >= from && $0.date < start }.map(\.value).sorted()
        guard values.count >= minimumNights else { return nil }
        let mid = values.count / 2
        return (values.count % 2 == 0 ? (values[mid - 1] + values[mid]) / 2 : values[mid], values.count)
    }

    /// One device compared with itself: the source with the most days in
    /// the last week (a new watch starts its own usual; two devices worn
    /// together never mix). Nights without a source count as one device.
    public static func oneSource(_ nights: [HeartNight], now: Date, calendar: Calendar = .current) -> [HeartNight] {
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: calendar.startOfDay(for: now)) ?? now
        var days: [String: Int] = [:]
        for night in nights where night.date >= weekAgo { days[night.source ?? "", default: 0] += 1 }
        // Nothing this week (a watch in a drawer): the newest device, so the
        // twin keeps its usual instead of forgetting it.
        guard let current = days.max(by: { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value })?.key
                ?? nights.max(by: { $0.date < $1.date }).map({ $0.source ?? "" }) else { return [] }
        return nights.filter { ($0.source ?? "") == current }
    }

    /// This morning: is the resting heart rate raised two nights running, and
    /// is variability low? The baseline ends before those two nights so they
    /// don't hide themselves.
    public static func morning(restingHeartRate allResting: [HeartNight], variability allVariability: [HeartNight],
                               breathing allBreathing: [HeartNight] = [], temperature allTemperature: [HeartNight] = [], now: Date,
                               calendar: Calendar = .current) -> HeartMorning {
        let rhr = oneSource(allResting, now: now, calendar: calendar)
        let hrv = oneSource(allVariability, now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        func value(_ series: [HeartNight], on day: Date) -> Double? {
            series.last { calendar.isDate($0.date, inSameDayAs: day) }?.value
        }
        // Apple writes resting heart rate through the day: early in the
        // morning today may have no value yet, so the two latest days are
        // today and yesterday when today has one, else the two days before.
        let dayBefore = calendar.date(byAdding: .day, value: -1, to: yesterday) ?? yesterday
        let pair = value(rhr, on: today) != nil ? (yesterday, today) : (dayBefore, yesterday)
        let lastTwo = [value(rhr, on: pair.0), value(rhr, on: pair.1)].compactMap { $0 }
        let base = usual(rhr, before: pair.0, calendar: calendar)
        var raised = false
        if let base, lastTwo.count == 2 {
            let threshold = raisedLine(usual: base.value)
            raised = lastTwo.allSatisfy { $0 >= threshold }
        }
        // Variability: the three complete days up to yesterday (today's is a
        // partial daytime reading), all three needed, against the usual of
        // the 28 days before them — the same strictness as the heart rate.
        var low = false
        var hrvRecent: Double?
        let hrvDays = (1...3).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        let hrvBase = hrvDays.last.flatMap { usual(hrv, before: $0, calendar: calendar) }
        let recent = hrvDays.compactMap { value(hrv, on: $0) }
        if recent.count == 3 {
            let average = recent.reduce(0, +) / 3
            hrvRecent = average
            if let hrvBase { low = average <= hrvBase.value * 0.9 }
        }
        // Or the sturdier way (Plews): the 7-day rolling HRV under the usual by more than half the athlete's own
        // day-to-day spread. Only ever an extra way to the same sign.
        let week = !low && rollingVariabilityLow(hrv, now: now, calendar: calendar)
        var morning = HeartMorning(usual: base?.value, lastTwo: lastTwo, raised: raised, variabilityLow: low || week,
                                   variabilityRecent: hrvRecent, variabilityUsual: hrvBase?.value)
        morning.variabilityLowWeek = week
        let breaths = oneSource(allBreathing, now: now, calendar: calendar)
        // A fixed floor, never widened by the athlete's own spread (a noisy history must not make it fire less).
        morning.breathingRaised = nightsAbove(breaths, now: now, floor: 1.0, spreadTimes: 0, calendar: calendar)
        let wrist = oneSource(allTemperature, now: now, calendar: calendar)
        morning.temperatureRaised = nightsAbove(wrist, now: now, floor: 0.5, spreadTimes: 0, calendar: calendar)
        return morning
    }

    /// Last night and the one before both above the usual (median of the 28 nights before them, 14+ needed) by at
    /// least max(`floor`, `spreadTimes` × the athlete's own standard deviation). Nights are dated by their morning.
    static func nightsAbove(_ series: [HeartNight], now: Date, floor: Double, spreadTimes: Double, calendar: Calendar) -> Bool {
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              let lastNight = series.last(where: { calendar.isDate($0.date, inSameDayAs: today) })?.value,
              let nightBefore = series.last(where: { calendar.isDate($0.date, inSameDayAs: yesterday) })?.value,
              let base = usual(series, before: yesterday, calendar: calendar),
              let from = calendar.date(byAdding: .day, value: -baselineNights, to: yesterday) else { return false }
        let values = series.filter { $0.date >= from && $0.date < yesterday }.map(\.value)
        let mean = values.reduce(0, +) / Double(values.count)
        let spread = (values.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(max(1, values.count - 1))).squareRoot()
        let threshold = base.value + max(floor, spreadTimes * spread)
        return lastNight >= threshold && nightBefore >= threshold
    }

    /// The 7 days to yesterday (at least 4 with a reading) average ln(HRV) under the 28 days before them by more
    /// than half their own standard deviation (Plews 2012: rolling means, the athlete's own band).
    static func rollingVariabilityLow(_ series: [HeartNight], now: Date, calendar: Calendar) -> Bool {
        let today = calendar.startOfDay(for: now)
        guard let weekStart = calendar.date(byAdding: .day, value: -7, to: today),
              let baseStart = calendar.date(byAdding: .day, value: -baselineNights, to: weekStart) else { return false }
        let week = series.filter { $0.date >= weekStart && $0.date < today && $0.value > 0 }.map { log($0.value) }
        let base = series.filter { $0.date >= baseStart && $0.date < weekStart && $0.value > 0 }.map { log($0.value) }
        guard week.count >= 4, base.count >= minimumNights else { return false }
        let baseMean = base.reduce(0, +) / Double(base.count)
        let spread = (base.map { ($0 - baseMean) * ($0 - baseMean) }.reduce(0, +) / Double(base.count - 1)).squareRoot()
        let weekMean = week.reduce(0, +) / Double(week.count)
        // At least 5 % lower too: a watch whose readings barely move would otherwise fire on noise.
        return weekMean < baseMean - max(0.5 * spread, 0.05)
    }

    /// Several flat mornings and the body agreeing (research F, owner OK 2026-12-02): two or more body signs this
    /// morning, and the athlete's own energy under their usual on 3 of their last 5 answered check-ins. The usual
    /// is the median of the answered check-ins before those five (needs 7). Only ever suggests easier days.
    public static func flat(_ morning: HeartMorning, energies: [(date: Date, value: Int)], now: Date, calendar: Calendar = .current) -> Bool {
        guard morning.signs >= 2 else { return false }
        let ordered = energies.filter { $0.date <= now && $0.value > 0 }.sorted { $0.date < $1.date }
        guard let from = calendar.date(byAdding: .day, value: -35, to: now) else { return false }
        let recent = ordered.suffix(5)
        guard recent.count == 5, let first = recent.first, first.date >= calendar.date(byAdding: .day, value: -8, to: now) ?? now else { return false }
        let before = ordered.dropLast(5).filter { $0.date >= from }.map(\.value).sorted()
        guard before.count >= 7 else { return false }
        let usual = Double(before[before.count / 2] + before[(before.count - 1) / 2]) / 2
        return recent.filter { Double($0.value) <= usual - 1 }.count >= 3
    }

    /// The twin's HRV line: the usual on this watch and how it moved over two months (a change of 10 % or more,
    /// 14+ days at both ends). No value is called good or bad (T14).
    public static func variabilityKnowledge(_ all: [HeartNight], now: Date, calendar: Calendar = .current) -> (usual: Double?, was: Double?, days: Int) {
        let hrv = oneSource(all, now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let nowUsual = usual(hrv, before: today, calendar: calendar)
        let then = calendar.date(byAdding: .day, value: -56, to: today).flatMap { usual(hrv, before: $0, calendar: calendar) }
        let days = hrv.filter { $0.date < today && $0.date >= (calendar.date(byAdding: .day, value: -baselineNights, to: today) ?? today) }.count
        guard let nowUsual else { return (nil, nil, days) }
        guard let then, abs(then.value - nowUsual.value) >= 0.1 * then.value else { return (nowUsual.value, nil, days) }
        return (nowUsual.value, then.value, days)
    }

    /// The check-in's energy guess from the heart: nothing without a usual
    /// (T1) or when the heart is raised (then the athlete is asked, T12);
    /// otherwise "good", which the athlete confirms or changes.
    public static func energyPrefill(_ morning: HeartMorning) -> Int? {
        // A usual and both recent days measured — no reading, no guess (T1, T3).
        guard morning.usual != nil, morning.lastTwo.count == 2, morning.signs == 0 else { return nil }
        return 4
    }

    /// The twin's lines: the usual, and how it moved over two months (only a
    /// change of 3 bpm or more, with 14+ nights at both ends).
    public static func knowledge(_ allResting: [HeartNight], now: Date, calendar: Calendar = .current) -> (usual: Double?, was: Double?, nights: Int) {
        // One device only: a change of watch never reads as a change of heart.
        let rhr = oneSource(allResting, now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let nowUsual = usual(rhr, before: today, calendar: calendar)
        let then = calendar.date(byAdding: .day, value: -56, to: today).flatMap { usual(rhr, before: $0, calendar: calendar) }
        let nights = rhr.filter { $0.date < today && $0.date >= (calendar.date(byAdding: .day, value: -baselineNights, to: today) ?? today) }.count
        guard let nowUsual else { return (nil, nil, nights) }
        guard let then, abs(then.value - nowUsual.value) >= 3 else { return (nowUsual.value, nil, nights) }
        return (nowUsual.value, then.value, nights)
    }
}
