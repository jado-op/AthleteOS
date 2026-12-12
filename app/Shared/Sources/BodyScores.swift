import Foundation

/// The three scores on the twin's body (owner's notebook, 2026-12-08: "Recovery score like WHOOP, Fitbit Air",
/// "Daily strain: how much did you train today", "muscles have a score 1–4 based on how recovered they are and their
/// training load" — the old "never a score" rule was dropped by the owner the same day).
///
/// Every score is read against the athlete's **own** usual, never a population norm, and only from data that exists:
/// no watch and no check-in = no recovery score. The scores describe; the plan still comes from the one brain
/// (`TodayEngine.todaysPick`), so a number never decides a workout on its own. Foundation only (harness).
public enum BodyScores {

    // MARK: Recovery 1–100 %

    public struct RecoveryInput: Sendable, Equatable {
        /// Heart rate variability: the recent value and the athlete's usual (ms, one device).
        public var hrvRecent: Double?
        public var hrvUsual: Double?
        /// Resting heart rate: this morning's (or the latest) and the usual (bpm, one device).
        public var restingLatest: Double?
        public var restingUsual: Double?
        /// Last night's sleep and the athlete's usual (hours).
        public var sleepLast: Double?
        public var sleepUsual: Double?
        /// The morning check-in against the athlete's own answers (`ReadinessEngine` z; nil: not checked in or still learning).
        public var checkInZ: Double?
        public var breathingRaised = false
        public var temperatureRaised = false

        public init() {}
    }

    public struct Recovery: Sendable, Equatable {
        /// 1–99 (never 0 or 100: a body is never empty or perfect).
        public var percent: Int
        public var band: Band
        /// What it was read from, biggest pull first: "HRV 52 ms · usual 61".
        public var parts: [Part]

        public enum Band: String, Sendable, Equatable {
            case high, medium, low
            /// WHOOP's well-known split: 67+ ready, 34–66 moderate, 33 and under low.
            static func of(_ percent: Int) -> Band { percent >= 67 ? .high : percent >= 34 ? .medium : .low }
            public var word: String {
                switch self {
                case .high: "Recovered"
                case .medium: "Moderate"
                case .low: "Low"
                }
            }
        }
    }

    public struct Part: Sendable, Equatable, Hashable {
        public var name: String
        public var value: String
        /// −1 … +1: how far this part pulled the score down or up.
        public var pull: Double
    }

    /// Each part as a standard step against the athlete's own usual, using the same lines the twin already reads:
    /// HRV 10 % under the usual = one step (the "HRV low" sign), resting heart max(3 bpm, 5 %) over = one step (the
    /// "raised" sign), one hour of sleep under the usual = one step (the twin's "short for you"), the check-in's own z.
    /// Weighted HRV 0.35 · resting heart 0.2 · sleep 0.2 · check-in 0.25 over the parts that exist, then a logistic
    /// curve: a usual day reads about 66 %, two signs at their line about 40 %, a clearly better day 80 %+.
    public static func recovery(_ input: RecoveryInput) -> Recovery? {
        var terms: [(weight: Double, z: Double, part: Part)] = []
        if let recent = input.hrvRecent, let usual = input.hrvUsual, recent > 0, usual > 0 {
            let z = clamp(log(recent / usual) / 0.10)
            terms.append((0.35, z, Part(name: "Heart rate variability", value: tr("\(Int(recent.rounded())) ms · usual \(Int(usual.rounded()))"), pull: z / 2.5)))
        }
        if let latest = input.restingLatest, let usual = input.restingUsual, usual > 0 {
            let z = clamp(-(latest - usual) / max(3, usual * 0.05))
            terms.append((0.2, z, Part(name: "Resting heart", value: tr("\(Int(latest.rounded())) bpm · usual \(Int(usual.rounded()))"), pull: z / 2.5)))
        }
        if let last = input.sleepLast, let usual = input.sleepUsual {
            let z = clamp(last - usual)
            terms.append((0.2, z, Part(name: "Sleep", value: tr("\(hours(last)) · usual \(hours(usual))"), pull: z / 2.5)))
        }
        if let checkIn = input.checkInZ {
            let z = clamp(checkIn)
            terms.append((0.25, z, Part(name: "Your check-in", value: checkIn >= 0.3 ? "better than usual" : checkIn <= -0.3 ? "worse than usual" : "like usual",
                                        pull: z / 2.5)))
        }
        // Sleep alone isn't a recovery read: it needs the body (watch) or the athlete's own answer.
        guard terms.contains(where: { $0.part.name != "Sleep" }) else { return nil }
        let weight = terms.reduce(0) { $0 + $1.weight }
        var z = terms.reduce(0) { $0 + $1.weight * $1.z } / weight
        // Breathing and temperature only ever take away, and only a little each.
        if input.breathingRaised { z -= 0.3 }
        if input.temperatureRaised { z -= 0.3 }
        let percent = min(99, max(1, Int((100 / (1 + exp(-(1.6 * z + 0.66)))).rounded())))
        var parts = terms.map(\.part)
        if input.breathingRaised { parts.append(Part(name: "Breathing in your sleep", value: "above your usual", pull: -0.12)) }
        if input.temperatureRaised { parts.append(Part(name: "Wrist temperature", value: "above your usual", pull: -0.12)) }
        parts.sort { abs($0.pull) > abs($1.pull) }
        return Recovery(percent: percent, band: .of(percent), parts: parts)
    }

    // MARK: Strain 0–10

    public struct Effort: Sendable, Equatable {
        public var minutes: Int
        /// 0–10 (session RPE); nil: not rated.
        public var rpe: Int?
        public var name: String

        public init(minutes: Int, rpe: Int?, name: String) {
            self.minutes = minutes
            self.rpe = rpe
            self.name = name
        }
    }

    public struct Strain: Sendable, Equatable {
        /// 0.0–10.0, one decimal.
        public var value: Double
        /// minutes × effort, summed.
        public var load: Int
        public var minutes: Int
        public var parts: [Effort]
        /// Minutes counted as moderate because nobody rated them.
        public var unratedMinutes: Int

        public var word: String {
            switch value {
            case ..<0.1: "Rest"
            case ..<3: "Light"
            case ..<6: "Moderate"
            case ..<8: "Hard"
            default: "Very hard"
            }
        }

        public var text: String { String(format: "%.1f", value) }
    }

    /// The effort assumed for minutes nobody rated: moderate (Foster's session RPE 4–5). Said in the detail.
    public static let unratedEffort = 4
    /// Load where the curve reaches about 63 % of the scale: a 90-minute practice at 5 of 10.
    static let strainScale = 450.0

    /// Today's training as one 0–10 number: session RPE × minutes (Foster), summed over workouts, practice and games,
    /// on a saturating curve (so every extra hour counts less, like a body): 30 min easy ≈ 2, a 90-min practice at 7
    /// ≈ 7.5, two hard sessions ≈ 9+. Never a target: a rest day is a good 0.
    public static func strain(_ efforts: [Effort]) -> Strain {
        let counted = efforts.filter { $0.minutes > 0 }
        let load = counted.reduce(0) { $0 + $1.minutes * ($1.rpe ?? unratedEffort) }
        let value = 10 * (1 - exp(-Double(load) / strainScale))
        return Strain(value: (value * 10).rounded() / 10, load: load, minutes: counted.reduce(0) { $0 + $1.minutes },
                      parts: counted, unratedMinutes: counted.filter { $0.rpe == nil }.reduce(0) { $0 + $1.minutes })
    }

    // MARK: Muscle readiness 1–4

    public struct Muscle: Sendable, Equatable, Identifiable {
        public var region: GymRegion
        /// 1 = ready for hard work … 4 = just trained hard (owner, 2026-12-08: "1 = ready, 4 = most tired").
        public var score: Int
        public var reason: String
        public var id: String { region.rawValue }

        public var label: String {
            switch region {
            case .lower: "Legs"
            case .core: "Core"
            case .upper: "Upper body"
            }
        }

        public var word: String {
            switch score {
            case 1: "Ready"
            case 2: "Almost"
            case 3: "Recovering"
            default: "Tired"
            }
        }
    }

    /// Each region from how much of its rest has passed since its last hard session (the gym planner's own days:
    /// legs 72 h, upper 48 h, a rated Health workout's own days, a hard run or game on the legs), then its load:
    /// a region full for the week (`WeekBalance.fullRegions`) or still reported tired is at least 2 / 3.
    /// Core recovers within the day: trained today = 2, else 1. The owner's scale: 1 = ready … 4 = most tired.
    public static func muscles(_ history: GymHistory, full: Set<GymRegion> = [], tired: Set<GymRegion> = []) -> [Muscle] {
        [GymRegion.lower, .core, .upper].map { region in
            var score = 1
            var reason = "Rested"
            let rest = history.recoveryDays(region)
            if let since = history.daysSince[region] {
                if rest <= 0 {
                    if since == 0 { score = 2; reason = "Trained today" }
                } else if since < rest {
                    score = tiredness(done: Double(since) / Double(rest))
                    let left = rest - since
                    reason = left == 1 ? "Ready tomorrow" : tr("Ready in \(left) days")
                } else {
                    reason = since == 0 ? "Trained today" : since == 1 ? "Trained yesterday" : tr("Trained \(since) days ago")
                }
            }
            if region == .lower, let cardio = history.legCardio, cardio.holdsLegs {
                let cardioScore = tiredness(done: Double(cardio.daysAgo) / Double(max(cardio.recoveryDays, 1)))
                if cardioScore > score {
                    score = cardioScore
                    let left = cardio.recoveryDays - cardio.daysAgo
                    reason = tr("\(cardio.activity) · ready \(left == 1 ? "tomorrow" : "in \(left) days")")
                }
            }
            if full.contains(region), score < 2 { score = 2; reason = "A full week of sets" }
            if tired.contains(region), score < 3 { score = 3; reason = "You said they're tired" }
            return Muscle(region: region, score: score, reason: reason)
        }
    }

    /// Share of the region's rest gone → 4 (just trained), 3, 2.
    static func tiredness(done: Double) -> Int { done < 0.34 ? 4 : done < 0.67 ? 3 : 2 }

    // MARK: Helpers

    static func clamp(_ z: Double) -> Double { min(max(z, -2.5), 2.5) }

    /// "7 h 40 min", "45 min".
    public static func hours(_ value: Double) -> String {
        let minutes = Int((value * 60).rounded())
        return minutes >= 60 ? "\(minutes / 60) h" + (minutes % 60 == 0 ? "" : tr(" \(minutes % 60) min")) : tr("\(minutes) min")
    }

    /// Lit dots of `count` for a 0…1 share (the owner's dotted bar: each dot one step).
    public static func dots(_ share: Double, of count: Int = 10) -> Int {
        min(count, max(0, Int((share * Double(count)).rounded())))
    }
}
