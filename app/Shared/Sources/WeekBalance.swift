import Foundation

// The week behind the next gym session (owner, 2026-12-01: "work on the workout algorithm… really dig deep"):
// 1. Pull balance: pushing vs pulling over the last 7 days, push-ups included. When pushing is well ahead,
//    the next upper-body session puts its pulls first.
// 2. Runs, rides and sport as leg load: a hard one from Apple Health, measured by the watch, keeps heavy
//    legs out for a day or two, even before the athlete rates it. It is never counted as leg *strength*.
// 3. Hard sets per muscle group: a ceiling by training stage and season, so weeks don't creep too high;
//    a region at its ceiling keeps the main lifts and trims the extras.
// Every rule only ever adds rest or takes volume away; nothing here is shown as a score.
// Evidence: docs/WEEK-BALANCE-RESEARCH.md. Pure Foundation, in the engine harness.

/// A Health workout that worked the legs without lifting: a hard run, ride or game.
public struct LegCardio: Sendable, Equatable, Codable {
    /// Health's activity name ("Run", "Ride", "Soccer").
    public var activity: String
    /// 0 = today.
    public var daysAgo: Int
    /// Days the legs want after it before heavy leg work (`WorkoutTagging.recoveryDays(.lower, after:)`).
    public var recoveryDays: Int

    public init(activity: String, daysAgo: Int, recoveryDays: Int) {
        self.activity = activity
        self.daysAgo = daysAgo
        self.recoveryDays = recoveryDays
    }

    /// Heavy legs still wait.
    public var holdsLegs: Bool { daysAgo < recoveryDays }
    /// Days until heavy legs are fine again (0: already).
    public var daysLeft: Int { max(0, recoveryDays - daysAgo) }

    /// "run", "ride", "soccer game"… for inside a sentence.
    public var noun: String {
        switch WorkoutTagging.kind(ofActivity: activity) {
        case .sport: tr("\(activity.lowercased()) session")
        default: activity == "Track" ? "track session" : activity.lowercased()
        }
    }
}

public enum WeekBalance {
    // MARK: Push and pull

    public enum Side: Sendable { case push, pull }

    static let pushMuscles: Set<String> = ["chest", "front-delts", "triceps"]
    static let pullMuscles: Set<String> = ["lats", "upper-back", "rear-delts", "rotator-cuff"]

    /// Push or pull, for an upper-body strength or accessory exercise (nil: neither, or both — a
    /// push-up-plus works both and counts as neither).
    public static func side(_ profile: ExerciseProfile) -> Side? {
        guard profile.isUpper, !profile.isLower, ["primary", "secondary", "accessory"].contains(profile.role) else { return nil }
        let main = Set(profile.primaryMuscles)
        let push = !main.isDisjoint(with: pushMuscles)
        let pull = !main.isDisjoint(with: pullMuscles)
        return push == pull ? nil : (push ? .push : .pull)
    }

    /// Push-ups count one set per "+10" (ten done in one go is a set).
    public static func pushUpSets(_ count: Int) -> Int { max(0, count) / PushUpLog.step }

    /// The last 7 days' push-ups (today included) as working sets, per day (0 = today).
    public static func pushUpWeek(_ log: PushUpLog, today: Date, calendar: Calendar = .current) -> [(daysAgo: Int, sets: Int)] {
        (0...6).compactMap { back in
            guard let day = calendar.date(byAdding: .day, value: -back, to: calendar.startOfDay(for: today)) else { return nil }
            let sets = pushUpSets(log.count(on: PushUpLog.key(day, calendar: calendar)))
            return sets > 0 ? (back, sets) : nil
        }
    }

    /// The week's pushing and pulling, in working sets.
    public struct Sides: Sendable, Equatable {
        public var push: Int
        public var pull: Int
        /// Of `push`: the sets that were push-ups.
        public var pushUps: Int

        public init(push: Int = 0, pull: Int = 0, pushUps: Int = 0) {
            self.push = push
            self.pull = pull
            self.pushUps = pushUps
        }

        /// Pulling is behind: at least 6 more pushing sets than pulling, and pushing at least half as
        /// much again (pull ≥ push for the shoulders; a few sets either way is noise).
        public var pullBehind: Bool {
            push - pull >= 6 && Double(push) >= 1.5 * Double(pull)
        }
    }

    // MARK: Hard sets per muscle group

    /// The roles that count as working sets for a muscle (prep, power, skill, mobility and conditioning don't).
    public static func countsAsWorkSet(_ profile: ExerciseProfile) -> Bool {
        ["primary", "secondary", "accessory"].contains(profile.role)
    }

    /// The groups whose weekly sets are watched, per region (core rides along in every session).
    public static func watched(_ region: GymRegion) -> Set<MuscleGroup> {
        switch region {
        case .upper: [.chest, .upperBack, .shoulders]
        case .lower: [.quads, .glutes, .hamstrings]
        case .core: []
        }
    }

    /// Weekly hard sets per muscle group, most a week is allowed to reach: by stage (youth first:
    /// fewer, better sets), and lower in season, where the job is keeping strength, not building it.
    public static func ceiling(stage: TrainingStage, phase: SeasonPhase) -> Int {
        let base: Int
        switch stage {
        case .foundation: base = 12
        case .development: base = 14
        case .performance: base = 18
        }
        return phase == .inSeason || phase == .postSeason ? min(base, 12) : base
    }

    /// A region is full when fewer than this many sets are left under the ceiling: one more session
    /// would clearly go past it (a session gives its main group about 4–6).
    public static let sessionSets = 4.0

    /// Credit-weighted working sets per group over the last 7 days (today included).
    /// `sets`: each set's day (0 = today) and its catalogue muscle weights.
    public static func groupSets(_ sets: [(daysAgo: Int, muscles: [String: Double])]) -> [MuscleGroup: Double] {
        var total: [MuscleGroup: Double] = [:]
        for set in sets where set.daysAgo >= 0 && set.daysAgo <= 6 {
            for (group, credit) in MuscleTraining.groupCredits(set.muscles) { total[group, default: 0] += credit }
        }
        return total
    }

    /// Regions whose watched groups have no room for another session this week.
    public static func fullRegions(_ groupSets: [MuscleGroup: Double], stage: TrainingStage, phase: SeasonPhase) -> Set<GymRegion> {
        let limit = Double(ceiling(stage: stage, phase: phase))
        return Set([GymRegion.upper, .lower].filter { region in
            watched(region).contains { (groupSets[$0] ?? 0) > limit - sessionSets }
        })
    }

    /// The fullest watched group of a region and its sets, for a sentence ("quads: 15 sets").
    public static func fullest(_ region: GymRegion, in groupSets: [MuscleGroup: Double]) -> (group: MuscleGroup, sets: Int)? {
        watched(region).compactMap { group in groupSets[group].map { (group, Int($0.rounded())) } }
            .max { $0.1 != $1.1 ? $0.1 < $1.1 : $0.0.rawValue > $1.0.rawValue }
    }

    // MARK: Runs, rides and sport

    /// How a workout loads the legs: impact (running, jumping, field sport: the muscles brake every
    /// stride, which is what leaves them weaker the next day), smooth (cycling, rowing: pushing only),
    /// or not really (swimming, strength, light).
    public enum LegImpact: Sendable { case impact, smooth, none }

    public static func legImpact(activity: String) -> LegImpact {
        switch activity {
        case "Run", "Track", "Hike", "Stairs", "Jump rope": return .impact
        case "Ride", "Row", "Elliptical", "Cross-country ski", "Climb", "Cardio",
             "Downhill ski", "Snowboard", "Snow sports", "Skate": return .smooth
        // Sports that barely load the legs (and water sports): no leg hold.
        case "Swim", "Water fitness", "Water polo", "Water sports", "Paddle", "Surf", "Sailing", "Archery", "Bowling",
             "Equestrian", "Curling", "Golf": return .none
        default: return WorkoutTagging.kind(ofActivity: activity) == .sport ? .impact : .none
        }
    }

    /// What a run, ride or game did to the legs, from the watch alone (effort on the 1–10 scale from
    /// heart rate, `WearableLoad.effort`, or the athlete's rating once they gave one). Only a hard one
    /// counts — effort 7+ for 30 min or more, or 75 min of anything (`WearableLoad.isHard`):
    /// - smooth → light (not the same day; Sporer & Wenger 2003);
    /// - impact → solid (through the next day), but a long easy one (effort under 5, a slow hike) → light;
    /// - a run of 90 min or more at effort 6+ → very hard (through the second day after). Games and field
    ///   sport stay at solid: the day-two game caution is the twin's, from the athlete's own mornings.
    /// Nil: it doesn't hold the legs.
    public static func legBand(activity: String, minutes: Int, effort: Int) -> WorkoutTagging.Band? {
        let impact = legImpact(activity: activity)
        guard impact != .none, (effort >= 7 && minutes >= 30) || minutes >= 75 else { return nil }
        if impact == .smooth || effort < 5 { return .light }
        if ["Run", "Track"].contains(activity), minutes >= 90, effort >= 6 { return .veryHard }
        return .solid
    }
}
