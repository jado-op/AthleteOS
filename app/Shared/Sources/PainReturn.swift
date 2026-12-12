import Foundation

/// Easing a body area back in after reported pain has cleared (roadmap #21).
///
/// While pain is open its area stays out of every workout (`PainFilter`,
/// `PainFollowUp`). The day the athlete says in the check-in that it's gone,
/// the full plan would come straight back; instead the area returns over ten
/// days: days 1–3 light (nothing heavy, all-out, jumping or sprinting on it,
/// two sets at most, 4+ reps left), days 4–7 moderate (its normal exercises
/// one set lighter, nothing all-out), days 8–10 normal work with no new bests
/// for it. Then nothing. It only ever takes load away, never adds any.
///
/// Never a diagnosis and never a clearance: the time since pain says nothing
/// about what is safe, so the ramp starts only from the athlete's own "it's
/// gone", and any new pain in that area goes back to the pain path (stop and
/// get checked). The head is never ramped here — a head knock follows the
/// concussion steps and a doctor; "somewhere else" has no muscles to ease.
public enum PainReturn {
    /// How long the ramp lasts, counting the day the pain was said gone as day 1.
    public static let days = 10

    public enum Stage: String, Sendable, Comparable, CaseIterable {
        /// Days 1–3: light work only for the area.
        case light
        /// Days 4–7: its usual exercises, one set fewer, nothing all-out.
        case moderate
        /// Days 8–10: normal work, no new bests for it yet.
        case steady

        var rank: Int {
            switch self {
            case .light: 0
            case .moderate: 1
            case .steady: 2
            }
        }

        /// Lighter first: `.light < .moderate < .steady`.
        public static func < (lhs: Stage, rhs: Stage) -> Bool { lhs.rank < rhs.rank }
    }

    /// The stage of a ramp day (1…10), nil outside the ramp.
    public static func stage(_ day: Int) -> Stage? {
        switch day {
        case 1...3: .light
        case 4...7: .moderate
        case 8...days: .steady
        default: nil
        }
    }

    /// Whether an area is eased back in here at all.
    public static func ramps(_ area: PainArea) -> Bool { area != .head && area != .other }

    /// One pain report, as the ramp needs it (the app's `PainReport`: its day key and areas).
    public struct Report: Sendable, Equatable {
        public var day: String
        public var areas: Set<PainArea>

        public init(day: String, areas: Set<PainArea>) {
            self.day = day
            self.areas = areas
        }
    }

    /// Each area being eased back in today and its ramp day (1…10).
    ///
    /// `resolvedDays` are the days the athlete said in the check-in that the
    /// pain is gone (`PainFollowUp`). A report is open on such a day when it is
    /// from the 21 days before and no earlier "gone" came after it — the same
    /// window `PainFollowUp.pending` keeps an area out for. Every area of every
    /// open report starts its ramp that day (a knee and a later shoulder both).
    /// A report of that area on or after the day it was said gone ends the ramp:
    /// the pain path has it again, and the next "gone" starts a new ramp.
    public static func days(reports: [Report], resolvedDays: [String], today: Date,
                            calendar: Calendar = .current) -> [PainArea: Int] {
        let todayKey = key(today, calendar)
        let resolved = Array(Set(resolvedDays.filter { $0 <= todayKey })).sorted()
        var result: [PainArea: Int] = [:]
        for gone in resolved {
            guard let goneDate = date(gone, calendar),
                  let since = calendar.dateComponents([.day], from: goneDate, to: calendar.startOfDay(for: today)).day else { continue }
            let rampDay = since + 1
            guard rampDay >= 1, rampDay <= days else { continue }
            let windowStart = key(calendar.date(byAdding: .day, value: -21, to: goneDate) ?? goneDate, calendar)
            let open = reports.filter { report in
                report.day < gone && report.day >= windowStart
                    && !resolved.contains { $0 > report.day && $0 < gone }
            }
            for report in open {
                for area in report.areas where ramps(area) {
                    // Pain again in that area since: the pain path, not the ramp.
                    if reports.contains(where: { $0.day >= gone && $0.day <= todayKey && $0.areas.contains(area) }) { continue }
                    // The latest "gone" counts (the lowest day: the most careful).
                    result[area] = min(result[area] ?? Int.max, rampDay)
                }
            }
        }
        return result
    }

    // MARK: What it changes in a session

    /// The most careful stage among the eased areas this item loads, and that area.
    public static func stage(for item: CatalogueItem, ramp: [PainArea: Int]) -> (area: PainArea, day: Int, stage: Stage)? {
        var best: (area: PainArea, day: Int, stage: Stage)?
        for (area, day) in ramp.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
            guard ramps(area), let stage = stage(day), PainFilter.loads(item, areas: [area]) else { continue }
            if best == nil || day < (best?.day ?? Int.max) { best = (area, day, stage) }
        }
        return best
    }

    /// Too much for an area at this stage of easing back in: days 1–3 nothing
    /// heavy, all-out, jumping or sprinting; days 4–7 nothing all-out (max
    /// sprints, the hardest jumps, a maximal lift); days 8–10 no max sprints.
    public static func tooHard(_ item: CatalogueItem, stage: Stage) -> Bool {
        let p = item.planProfile
        let allOut = p.group == "sprint-maxv" || p.trains == .maxVelocity
        switch stage {
        case .light:
            return allOut || p.fatigue >= 4 || p.impact >= 2 || item.defaultDose.kind == plyometricDoseKind
                || p.group.hasPrefix("sprint") || p.group.hasPrefix("jump") || p.pattern == "jump" || p.pattern == "sprint"
                || [.maxStrength, .strengthSpeed, .reactive, .acceleration, .changeOfDirection].contains(p.trains)
        case .moderate:
            return allOut || p.impact >= 3 || p.fatigue >= 5
        case .steady:
            return allOut
        }
    }

    /// The set cap and how the sets should feel, for an item loading an eased area.
    public static func dose(sets: Int, stage: Stage) -> Int {
        switch stage {
        case .light: min(sets, 2)
        case .moderate: max(1, sets - 1)
        case .steady: sets
        }
    }

    public static func effort(area: PainArea, stage: Stage) -> String {
        let name = area.title.lowercased()
        switch stage {
        case .light: return tr("Easing your \(name) back in: stop each set with 4 or more reps left.")
        case .moderate: return tr("Easing your \(name) back in: stop each set with 3–4 reps left, nothing all-out.")
        case .steady: return tr("Your \(name) is nearly back to normal: weights you know, no new bests for it yet.")
        }
    }

    /// One calm line per eased area, for "Why this plan?". Never a diagnosis.
    public static func line(area: PainArea, day: Int) -> String? {
        guard let stage = stage(day) else { return nil }
        let what: String
        switch stage {
        case .light: what = "light work for it, nothing heavy, no jumps or sprints on it"
        case .moderate: what = "its usual exercises with one set fewer, nothing all-out"
        case .steady: what = "normal work for it, just no new bests yet"
        }
        return tr("\(area.title): day \(day) of \(days) easing back in after the pain cleared — \(what). If it hurts again, stop and say so in the check-in.")
    }

    /// The first of these areas on its light days (1–3), for the gym advisor: that half of
    /// the body isn't the session's focus yet.
    public static func firstLight(_ day: TrainingDay, among areas: [PainArea]) -> PainArea? {
        let light = day.easing(.light)
        return areas.first { light.contains($0) }
    }

    // MARK: Day keys (YYYY-MM-DD, the app's `DayKey`)

    static func key(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func date(_ key: String, _ calendar: Calendar) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

public extension TrainingDay {
    /// The areas being eased back in today, without any that hurt today (those
    /// stay out entirely), with their ramp day.
    var easing: [PainArea: Int] {
        painReturn.filter { !painAreas.contains($0.key) && PainReturn.ramps($0.key) && PainReturn.stage($0.value) != nil }
    }

    /// Eased areas at this stage.
    func easing(_ stage: PainReturn.Stage) -> Set<PainArea> {
        Set(easing.filter { PainReturn.stage($0.value) == stage }.keys)
    }
}
