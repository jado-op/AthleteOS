import Foundation

/// The twin steering training on its own (owner, 2026-12-08: "Agent on Twin ecosystem in cooperation with workout,
/// Bodyhealth" — the twin decides by itself, no chat). Each morning it reads what the twin knows about the athlete
/// and their body — its insights, their sleep against their own usual, the body signs together with their own
/// answers — and decides what changes training today. The planner reads the result like any signal
/// (`TrainingDay.twin`), and every change comes with one plain line, so the workout says what the twin changed.
///
/// Rules (the product's own, `CLAUDE.md`): it only ever adds rest or makes a session easier, never harder; the
/// athlete is compared with their own usual, never a population value; the heart alone never moves the plan (the
/// body steer needs the athlete's own flatter answers too); no score, no diagnosis. Foundation only (harness).
public enum TwinAgent {
    public struct Input: Sendable {
        /// What the twin's analysis found (`TwinAnalysis.report(...).insights`).
        public var insights: [TwinInsight]
        /// Mornings with last night's sleep (check-in or watch), oldest first is not required.
        public var nights: [(date: Date, hours: Double)]
        /// Two or more body signs and the athlete's own flatter energy (`HeartSignals.flat`).
        public var bodyFlat: Bool
        public var now: Date

        public init(insights: [TwinInsight], nights: [(date: Date, hours: Double)], bodyFlat: Bool, now: Date) {
            self.insights = insights
            self.nights = nights
            self.bodyFlat = bodyFlat
            self.now = now
        }
    }

    /// One thing the twin changes, with the line that says why in the athlete's own numbers.
    public struct Decision: Sendable, Equatable {
        public var steer: TwinSteer
        public var line: String
    }

    /// Everything the twin changes today, the most protective first.
    public static func decide(_ input: Input, calendar: Calendar = .current) -> [Decision] {
        var out: [Decision] = []
        if input.bodyFlat {
            out.append(Decision(steer: .flatDays,
                                line: "You've felt flatter than usual for a few mornings, and your body signs agree. An easier day: no hard conditioning, nothing all-out."))
        }
        if let sleep = shortSleep(input.nights, now: input.now, calendar: calendar) {
            out.append(Decision(steer: .shortSleepRun,
                                line: tr("\(sleep.short) of your last 3 nights were an hour or more under your usual \(hours(sleep.usual)). Today is a bit shorter, with nothing all-out.")))
        }
        let steers = TwinSteer.from(input.insights)
        if steers.contains(.loadSpike) {
            out.append(Decision(steer: .loadSpike, line: "This week is bigger than your usual. A little less volume and no hard conditioning until it settles."))
        }
        if steers.contains(.slowGameRecovery) {
            out.append(Decision(steer: .slowGameRecovery, line: "You usually still feel a game two days later, so that day stays light on the legs."))
        }
        if steers.contains(.strengthNotSpeed) {
            out.append(Decision(steer: .strengthNotSpeed, line: "Your strength is rising faster than your speed, so power and acceleration come first."))
        }
        return out
    }

    /// The steers alone, for `TrainingDay.twin`.
    public static func steers(_ decisions: [Decision]) -> Set<TwinSteer> { Set(decisions.map(\.steer)) }

    /// The lines behind today's reasons: only what really changed today's session.
    public static func lines(_ decisions: [Decision], reasons: Set<PlanReason>) -> [String] {
        decisions.filter { decision in
            switch decision.steer {
            case .flatDays: reasons.contains(.twinFlatDays)
            case .shortSleepRun: reasons.contains(.twinShortSleep)
            case .loadSpike: reasons.contains(.twinLoadSpike)
            case .slowGameRecovery: reasons.contains(.twinSlowGameRecovery)
            case .strengthNotSpeed: reasons.contains(.twinSpeedFocus)
            }
        }.map(\.line)
    }

    // MARK: Sleep against the athlete's own usual

    /// Short nights in a row: of the last three nights (last night included, all three known), two or more an hour
    /// or more under the athlete's usual — the median of the 28 nights before them, which needs 14. Never a fixed
    /// hour count (twin priors): a teen who usually sleeps 6½ h is not short every night.
    static func shortSleep(_ nights: [(date: Date, hours: Double)], now: Date, calendar: Calendar) -> (short: Int, usual: Double)? {
        let today = calendar.startOfDay(for: now)
        var byDay: [Date: Double] = [:]
        for night in nights where night.hours > 0 { byDay[calendar.startOfDay(for: night.date)] = night.hours }
        let recentDays = (0..<3).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        let recent = recentDays.compactMap { byDay[$0] }
        guard recent.count == 3, let firstRecent = recentDays.last else { return nil }
        let before = byDay.filter { $0.key < firstRecent && $0.key >= (calendar.date(byAdding: .day, value: -31, to: firstRecent) ?? firstRecent) }
            .values.sorted()
        guard before.count >= 14 else { return nil }
        let mid = before.count / 2
        let usual = before.count.isMultiple(of: 2) ? (before[mid - 1] + before[mid]) / 2 : before[mid]
        let short = recent.filter { $0 <= usual - 1 }.count
        // Last night must be one of them: a short night that's already behind them doesn't change today.
        guard short >= 2, let lastNight = byDay[today], lastNight <= usual - 1 else { return nil }
        return (short, usual)
    }

    /// "8 h 5 min", "7 h".
    static func hours(_ value: Double) -> String {
        let minutes = Int((value * 60).rounded())
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60) h" : tr("\(minutes / 60) h \(rest) min")
    }
}
