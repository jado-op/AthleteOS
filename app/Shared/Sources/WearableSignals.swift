import Foundation

/// Reading what a watch or band wrote to Apple Health (owner, 2026-11-19):
/// each series is the athlete's own, compared only with their own usual.
/// Never a score; recovery is a word with the numbers behind it.

/// Today against the athlete's usual: the latest value from today (or last
/// night) and the median of the days before, from a week of data.
public struct SignalReading: Sendable, Equatable {
    public var today: Double
    public var usual: Double?

    /// today − usual (nil until a week of data).
    public var difference: Double? { usual.map { today - $0 } }
}

public enum WearableRead {
    /// The latest point if it is from today, against the median of the earlier ones.
    public static func reading(_ series: [TwinPoint], now: Date, calendar: Calendar = .current) -> SignalReading? {
        guard let last = series.max(by: { $0.date < $1.date }), calendar.isDate(last.date, inSameDayAs: now) else { return nil }
        let earlier = series.filter { !calendar.isDate($0.date, inSameDayAs: now) && $0.date < last.date }.map(\.value).sorted()
        guard earlier.count >= 7 else { return SignalReading(today: last.value, usual: nil) }
        let middle = earlier.count / 2
        let median = earlier.count % 2 == 0 ? (earlier[middle - 1] + earlier[middle]) / 2 : earlier[middle]
        return SignalReading(today: last.value, usual: median)
    }

    /// How recovered the body looks this morning, in words.
    public enum Recovery: Sendable, Equatable {
        case recovered, slightlyTired, takeItEasy
        /// Less than a week of data: nothing to compare with yet.
        case learning

        public var word: String {
            switch self {
            case .recovered: "Recovered."
            case .slightlyTired: "A bit tired."
            case .takeItEasy: "Take it easy."
            case .learning: "Learning your normal."
            }
        }
    }

    /// The recovery word from the same careful reading as the check-in
    /// (`HeartSignals`, owner 2026-11-27: one voice about the heart): two
    /// signs (resting heart rate raised two days and HRV low) = take it easy;
    /// one sign = a bit tired; neither, with both recent days measured =
    /// recovered. Without 14 days of the athlete's own usual: learning.
    public static func recovery(_ morning: HeartMorning) -> Recovery? {
        let measured = !morning.lastTwo.isEmpty || morning.variabilityRecent != nil
        guard measured else { return nil }
        guard morning.usual != nil || morning.variabilityUsual != nil else { return .learning }
        if morning.signs >= 2 { return .takeItEasy }
        if morning.signs == 1 { return .slightlyTired }
        return morning.lastTwo.count == 2 || morning.variabilityRecent != nil ? .recovered : nil
    }

    /// "52 bpm, 3 below your usual" — the numbers behind the word.
    public static func heartRateLine(_ reading: SignalReading) -> String {
        let name = "Resting heart rate"
        let value = Int(reading.today.rounded())
        guard let diff = reading.difference else { return "\(name) \(value)." }
        let beats = Int(abs(diff).rounded())
        if beats <= 1 { return tr("\(name) \(value), your usual.") }
        return tr("\(name) \(value), \(beats) \(diff > 0 ? "above" : "below") your usual.")
    }

    public static func variabilityLine(_ reading: SignalReading) -> String {
        let value = Int(reading.today.rounded())
        guard let usual = reading.usual, usual > 0 else { return tr("Variability \(value) ms.") }
        let change = (reading.today - usual) / usual
        if abs(change) < 0.1 { return tr("Variability \(value) ms, your usual.") }
        return tr("Variability \(value) ms, \(change > 0 ? "above" : "below") your usual \(Int(usual.rounded())).")
    }

    /// One sentence about the last two weeks of nights, against the athlete's own nights only (no population
    /// value is shown — owner, 2026-11-27). Shown on the Health sleep card.
    public static func ownSleepLine(_ nights: [TwinPoint]) -> String? {
        guard !nights.isEmpty else { return nil }
        let average = nights.map(\.value).reduce(0, +) / Double(nights.count)
        let longest = nights.map(\.value).max() ?? average
        let night = nights.count == 1 ? "night" : "nights"
        return tr("\(nights.count) \(night), \(SleepMath.label(average)) on average, longest \(SleepMath.label(longest)).")
    }

    /// One sentence about the last two weeks of nights (older wording with a population value; not shown).
    public static func sleepLine(_ nights: [TwinPoint]) -> String? {
        guard !nights.isEmpty else { return nil }
        let average = nights.map(\.value).reduce(0, +) / Double(nights.count)
        let enough = nights.filter { $0.value >= 8 }.count
        if average >= 8 { return tr("\(enough) of \(nights.count) nights at 8 hours or more. Right where your body builds.") }
        return tr("Average \(SleepMath.label(average)) a night. Teens need 8–10: an earlier night is the easiest extra strength.")
    }
}

/// Which brand recorded something, from the name of the app that wrote it to
/// Apple Health — only to name it in a sentence ("Your Garmin saw a hard run").
/// Nothing depends on it: every source is read the same way, and no brand gets
/// its own rule (owner, 2026-11-19: Suunto and Fitbit/Google alike).
public enum WearableBrand {
    public static let known = ["Suunto", "Garmin", "Polar", "Coros", "WHOOP", "Oura", "Fitbit", "Pixel Watch", "Wahoo"]

    /// "Suunto", "Garmin"…; nil when the source isn't a known brand (an Apple Watch, the iPhone, another app).
    public static func name(fromSource source: String?) -> String? {
        let name = (source ?? "").lowercased()
        guard !name.isEmpty else { return nil }
        return known.first { name.contains($0.lowercased()) }
    }
}

/// Last night's sleep by stage, in minutes. Apple Health holds the stages a
/// watch, band or app wrote.
public struct SleepStages: Sendable, Equatable {
    public var deep: Double
    public var rem: Double
    public var core: Double
    public var awake: Double

    public init(deep: Double = 0, rem: Double = 0, core: Double = 0, awake: Double = 0) {
        self.deep = deep
        self.rem = rem
        self.core = core
        self.awake = awake
    }

    public enum Stage: String, Sendable, CaseIterable { case awake, rem, core, deep, unspecified }

    public struct Sample: Sendable {
        public var start: Date
        public var end: Date
        public var stage: Stage
        public var source: String

        public init(start: Date, end: Date, stage: Stage, source: String) {
            self.start = start
            self.end = end
            self.stage = stage
            self.source = source
        }
    }

    public var asleep: Double { deep + rem + core }

    /// One device's view of the night: the source that recorded the most
    /// staged sleep (two devices on one night would otherwise add up), each
    /// stage's intervals merged so overlaps count once. nil without stages
    /// (a night with only "asleep" from the iPhone has nothing to split).
    public static func from(_ samples: [Sample]) -> SleepStages? {
        let staged = samples.filter { $0.end > $0.start && $0.stage != .unspecified }
        var bySource: [String: Double] = [:]
        for sample in staged where sample.stage != .awake {
            bySource[sample.source, default: 0] += sample.end.timeIntervalSince(sample.start)
        }
        guard let source = bySource.max(by: { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value })?.key else { return nil }
        let mine = staged.filter { $0.source == source }
        func minutes(_ stage: Stage) -> Double {
            SleepMath.asleepHours(mine.filter { $0.stage == stage }.map { ($0.start, $0.end) }) * 60
        }
        let stages = SleepStages(deep: minutes(.deep), rem: minutes(.rem), core: minutes(.core), awake: minutes(.awake))
        return stages.asleep >= 60 ? stages : nil
    }

    /// "Deep 1h 24m · REM 1h 52m": the two stages athletes ask about.
    public var line: String {
        tr("Deep \(SleepMath.label(deep / 60)) · REM \(SleepMath.label(rem / 60))")
    }
}
