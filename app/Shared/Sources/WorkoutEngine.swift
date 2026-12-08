import Foundation

// V6 workout engine, part 1: the decision (docs/VERSION-6.md §4–§9, §24).
//
//   athlete + sport demands + season + schedule + recent load + check-in
//     → SessionDecision (what kind of session, how long, what for, what to avoid, why)
//     → SessionBuilder (which exercises, in which order, how much)
//     → PlanExplanation (the same decision in plain words)
//
// Pure and deterministic: every input is a parameter.

public enum SessionType: String, Codable, Sendable, CaseIterable {
    /// Short supplemental work after team practice (15–35 min).
    case afterPractice
    /// The main development session on a day without practice (45–75 min).
    case gymDevelopment
    /// The day before a game: short, sharp, low fatigue.
    case primer
    /// A programmed conditioning session.
    case conditioning
    /// Easy movement after a game or a hard stretch.
    case recovery
    /// Mobility with a purpose (5–20 min).
    case mobility
    /// Away from home: no equipment.
    case travel
    /// Rest is part of the plan.
    case rest

    public var title: String {
        switch self {
        case .afterPractice: "After-practice strength"
        case .gymDevelopment: "Gym development day"
        case .primer: "Game-eve primer"
        case .conditioning: "Conditioning"
        case .recovery: "Recovery session"
        case .mobility: "Mobility"
        case .travel: "Travel session"
        case .rest: "Rest day"
        }
    }
}

public enum MobilityPurpose: String, Codable, Sendable {
    case preTraining, targeted, recovery, eveningDownshift

    public var title: String {
        switch self {
        case .preTraining: "Movement prep"
        case .targeted: "Targeted mobility"
        case .recovery: "Recovery movement"
        case .eveningDownshift: "Evening downshift"
        }
    }
}

/// Things that are good exercise but wrong for today (§8).
public enum AvoidToday: String, Codable, Sendable, CaseIterable {
    case heavyLowerBody = "heavy_lower_body"
    case highVolumeLowerBody = "high_volume_lower_body"
    case hardConditioning = "hard_conditioning"
    case highImpact = "high_impact"
    case maxSprinting = "max_sprinting"
    case newHardExercises = "new_hard_exercises"
    case heavyUpperBody = "heavy_upper_body"

    public var phrase: String {
        switch self {
        case .heavyLowerBody: "heavy lower-body lifting"
        case .highVolumeLowerBody: "a lot of leg volume"
        case .hardConditioning: "hard conditioning"
        case .highImpact: "jumping and other high-impact work"
        case .maxSprinting: "all-out sprinting"
        case .newHardExercises: "hard new exercises"
        case .heavyUpperBody: "heavy upper-body work"
        }
    }
}

/// Why the plan looks the way it does. Codes first; words in PlanExplanation.
public enum PlanReason: String, Codable, Sendable, CaseIterable {
    case practiceToday = "PRACTICE_TODAY"
    case hardTeamPractice = "HARD_TEAM_PRACTICE"
    case lightTeamPractice = "LIGHT_TEAM_PRACTICE"
    case noPracticeToday = "NO_PRACTICE_TODAY"
    case gameToday = "GAME_TODAY"
    case gameTomorrow = "GAME_TOMORROW"
    case gameWithin48h = "GAME_WITHIN_48H"
    case gameYesterday = "GAME_YESTERDAY"
    case lowReadiness = "LOW_READINESS"
    case belowNormalReadiness = "BELOW_NORMAL_READINESS"
    case soreLegs = "SORE_LEGS"
    case painReported = "PAIN_REPORTED"
    case returnAfterIllness = "RETURN_AFTER_ILLNESS"
    case examOrLongDay = "EXAM_OR_LONG_SCHOOL_DAY"
    case manyDaysInARow = "MANY_DAYS_IN_A_ROW"
    case inSeason = "IN_SEASON"
    case preSeason = "PRE_SEASON"
    case offSeason = "OFF_SEASON"
    case postSeason = "POST_SEASON"
    case limitedTime = "LIMITED_TIME"
    case sportProvidesConditioning = "SPORT_PROVIDES_CONDITIONING"
    case conditioningGap = "CONDITIONING_GAP"
    case lowerBodyTrainedRecently = "LOWER_BODY_TRAINED_RECENTLY"
    case plannedRestDay = "PLANNED_REST_DAY"
    case reflectionVeryHard = "REFLECTION_VERY_HARD"
    case reflectionSomethingHurt = "REFLECTION_SOMETHING_HURT"
    case beginner = "NEW_TO_LIFTING"
    case developmentGoal = "DEVELOPMENT_GOAL"
    case travelling = "TRAVELLING"
    case youngAthlete = "YOUNG_ATHLETE"
    /// The twin steered the day (see `TwinSteer`).
    case twinSlowGameRecovery = "TWIN_SLOW_GAME_RECOVERY"
    case twinLoadSpike = "TWIN_LOAD_SPIKE"
    /// The first two strength sessions for a new lifter or after two weeks
    /// without one: a bit lighter (the repeated-bout effect).
    case firstSessionsBack = "FIRST_SESSIONS_BACK"
    case twinSpeedFocus = "TWIN_SPEED_FOCUS"
    /// The twin agent (`TwinAgent`): short nights for this athlete, or flat mornings the body agrees with.
    case twinShortSleep = "TWIN_SHORT_SLEEP"
    case twinFlatDays = "TWIN_FLAT_DAYS"
    /// Training stage (docs/TRAINING-RESEARCH.md §1): learning the movements
    /// and general strength first; the specific, faster work comes with training age.
    case stageFoundation = "STAGE_FOUNDATION"
    case stagePerformance = "STAGE_PERFORMANCE"
    /// In season: fewer sets, the same quality — strength stays when intensity stays (§6).
    case inSeasonKeepIntensity = "IN_SEASON_KEEP_INTENSITY"
    /// Strength first, then a bike or rower rather than running, so the two interfere less (§7).
    case strengthBeforeCardio = "STRENGTH_BEFORE_CARDIO"
    /// The session added the sport's proven injury-prevention exercise (§5).
    case sportInjuryRisk = "SPORT_INJURY_RISK"
    /// More pulling than pressing, for the shoulders (§4).
    case pullBalancesPush = "PULL_BALANCES_PUSH"
    /// Jump landings held to what this stage can absorb (§3).
    case landingsCapped = "LANDINGS_CAPPED"
    /// Jumps yesterday: today's power work is throws, 48 hours between jump blocks (Part 2, A10).
    case jumpsYesterday = "JUMPS_YESTERDAY"
    /// A tournament or meet within ten days: half the sets, the same weights (Bosquet 2007; Part 2, A9).
    case taper = "TAPER"
    /// The athlete said what today holds ("What's on today?"): their word wins over the schedule.
    case choseGym = "ATHLETE_CHOSE_GYM"
    case choseLight = "ATHLETE_CHOSE_LIGHT"
    case choseRest = "ATHLETE_CHOSE_REST"
    /// Asked for the gym, but safety (recovery, a game tomorrow or today) made it a lighter session.
    case choseGymMadeLighter = "ATHLETE_CHOSE_GYM_MADE_LIGHTER"
    /// A week without a lower-body lift on practice days: one short, heavy leg lift keeps strength in season.
    case weeklyHeavyLegs = "WEEKLY_HEAVY_LEGS"
    /// The week's strength session on a practice day: no free day away from
    /// the games (owner, 2026-11-27; Part 2, A4: one strength session every
    /// 7 days in season, two when the schedule allows).
    case strengthAfterPractice = "WEEK_STRENGTH_AFTER_PRACTICE"
    /// What the athlete told ATHLE (the shared context, `AthleteContext`).
    case highLowerBodyFatigue = "HIGH_LOWER_BODY_FATIGUE"
    case lowerBodyFatigue = "LOWER_BODY_FATIGUE"
    case highUpperBodyFatigue = "HIGH_UPPER_BODY_FATIGUE"
    case recentHighSprintExposure = "RECENT_HIGH_SPRINT_EXPOSURE"
    case practiceCoveredConditioning = "PRACTICE_COVERED_CONDITIONING"
    case limitedEquipment = "LIMITED_EQUIPMENT"
    case availableTimeToday = "AVAILABLE_TIME_TODAY"
    /// The week behind the session (`WeekBalance`, owner 2026-12-01): a hard run, ride or game from
    /// Health holds heavy legs; pushing well ahead of pulling puts the pulls first; a region at its
    /// weekly set ceiling keeps the main lifts and trims the extras.
    case hardLegCardio = "HARD_LEG_CARDIO"
    case weekPullBehind = "WEEK_PULL_BEHIND"
    case weekSetsFull = "WEEK_SETS_FULL"
    /// Today's practice is dry land / off-ice / off-court fitness (`SportLanguage.Covers.dryLand`): strength and
    /// conditioning are already done, so the session after it is easy movement.
    case dryLandToday = "DRY_LAND_TODAY"
    /// An area whose pain the athlete said is gone comes back over ten days (`PainReturn`):
    /// lighter work for it first, never a diagnosis, only ever less load.
    case painReturn = "PAIN_RETURN"
}

/// Where an athlete is in their development (docs/TRAINING-RESEARCH.md §1:
/// Lloyd & Oliver's Youth Physical Development model, the NSCA's long-term
/// athletic development statement). Training age matters as much as birthday.
public enum TrainingStage: String, Codable, Sendable, CaseIterable {
    /// New to lifting or under 14: movement skill, landing, general strength, variety.
    case foundation
    /// Some training age: strength first, power built on it.
    case development
    /// Experienced and 16+: more specific power and speed, still inside the youth envelope.
    case performance

    public static func of(age: Int, experience: TrainingExperience) -> TrainingStage {
        if experience == .beginner || age < 14 { return .foundation }
        if experience == .experienced, age >= 16 { return .performance }
        return .development
    }

    /// Jump landings one session may hold (the weekly cap still applies on top).
    public var sessionLandingCap: Int {
        switch self {
        case .foundation: 40
        case .development: 60
        case .performance: 80
        }
    }

    public var title: String {
        switch self {
        case .foundation: "Foundation"
        case .development: "Development"
        case .performance: "Performance"
        }
    }
}

/// What the athlete's twin (TwinAnalysis, their own data) has found that
/// changes how they should train. The twin is the one model of the athlete;
/// the planner reads these like any other signal and says so in "Why".
public enum TwinSteer: String, Codable, Sendable, CaseIterable {
    /// Two days after a game they still feel it: day 2 stays light for the legs too.
    case slowGameRecovery
    /// This week's load jumped well above their usual: less volume, no hard conditioning.
    case loadSpike
    /// Strength is rising but sprint/jump tests aren't: power and speed come first.
    case strengthNotSpeed
    /// Two of the last three nights an hour under the athlete's own usual, last night one of them (`TwinAgent`):
    /// a bit shorter, nothing all-out.
    case shortSleepRun
    /// Flatter mornings by the athlete's own answers, and two body signs agree (`HeartSignals.flat`): an easier day.
    case flatDays

    /// The twin's insight behind it.
    public static func from(_ insights: [TwinInsightKind]) -> Set<TwinSteer> {
        var steers: Set<TwinSteer> = []
        if insights.contains(.recoveryAfterGames) { steers.insert(.slowGameRecovery) }
        if insights.contains(.loadSpike) { steers.insert(.loadSpike) }
        if insights.contains(.strengthNotSpeed) { steers.insert(.strengthNotSpeed) }
        return steers
    }
}

/// How the athlete feels this morning (from the check-in).
public enum ReadinessLevel: Int, Codable, Sendable, Comparable {
    case low = 0, belowNormal = 1, normal = 2, good = 3
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}

public enum PracticeIntensity: Int, Codable, Sendable {
    case light = 1, normal = 2, hard = 3
}

/// One past day, for the fatigue budget and weekly balance.
public struct DayLoad: Sendable, Equatable, Codable {
    public var daysAgo: Int
    public var practice: PracticeIntensity?
    public var game: Bool
    /// The session's capacity exposure (1 per capacity trained as a target).
    public var capacities: [Capacity]
    /// Main lower-body pattern trained ("squat", "hinge"…), for alternation.
    public var lowerPattern: String?
    /// Main upper-body pattern trained ("push", "pull").
    public var upperPattern: String?
    public var heavyLower: Bool
    public var conditioningMinutes: Int
    public var sessionType: SessionType?

    public init(daysAgo: Int, practice: PracticeIntensity? = nil, game: Bool = false, capacities: [Capacity] = [],
                lowerPattern: String? = nil, upperPattern: String? = nil, heavyLower: Bool = false,
                conditioningMinutes: Int = 0, sessionType: SessionType? = nil) {
        self.daysAgo = daysAgo
        self.practice = practice
        self.game = game
        self.capacities = capacities
        self.lowerPattern = lowerPattern
        self.upperPattern = upperPattern
        self.heavyLower = heavyLower
        self.conditioningMinutes = conditioningMinutes
        self.sessionType = sessionType
    }
}

public struct RecentLoad: Sendable, Equatable, Codable {
    /// The last 7 days (daysAgo 1…7), any order.
    public var days: [DayLoad]

    public init(days: [DayLoad] = []) { self.days = days }

    var week: [DayLoad] { days.filter { $0.daysAgo >= 1 && $0.daysAgo <= 7 } }

    public func exposure(_ capacity: Capacity) -> Int { week.reduce(0) { $0 + ($1.capacities.contains(capacity) ? 1 : 0) } }
    public var conditioningMinutes: Int { week.reduce(0) { $0 + $1.conditioningMinutes } }
    public var practiceDays: Int { week.filter { $0.practice != nil }.count }
    public var gymSessions: Int { week.filter { $0.sessionType == .gymDevelopment }.count }
    public var daysSinceHeavyLower: Int? { week.filter(\.heavyLower).map(\.daysAgo).min() }
    /// The most recent main lower / upper pattern.
    public var lastLowerPattern: String? { week.filter { $0.lowerPattern != nil }.min { $0.daysAgo < $1.daysAgo }?.lowerPattern }
    public var lastUpperPattern: String? { week.filter { $0.upperPattern != nil }.min { $0.daysAgo < $1.daysAgo }?.upperPattern }
    public var yesterday: DayLoad? { days.first { $0.daysAgo == 1 } }
}

/// What last night's reflection told the engine (§18).
public struct ReflectionSignal: Sendable, Equatable, Codable {
    /// 1 easy … 4 very hard.
    public var dayFelt: Int?
    /// 1 good, 2 tired, 3 very tired, 4 something hurt (EveningOptions.body).
    public var bodyFelt: Int?

    public init(dayFelt: Int? = nil, bodyFelt: Int? = nil) {
        self.dayFelt = dayFelt
        self.bodyFelt = bodyFelt
    }

    public var veryHard: Bool { (dayFelt ?? 0) >= 4 || bodyFelt == 3 }
    public var somethingHurt: Bool { bodyFelt == 4 }
}

public extension TrainingDay {
    /// Whether the next strength session is one of the first two back: no
    /// strength session yet, the newest one 14+ days ago, or only one since a
    /// 14-day gap. Muscles get sorest after the first session back and adapt
    /// fast (repeated-bout effect), so two sessions are enough.
    static func isComeback(strengthDays: [Date], before day: Date, calendar: Calendar = .current) -> Bool {
        let today = calendar.startOfDay(for: day)
        let past = Array(Set(strengthDays.map { calendar.startOfDay(for: $0) }.filter { $0 < today })).sorted(by: >)
        func gap(_ a: Date, _ b: Date) -> Int { calendar.dateComponents([.day], from: b, to: a).day ?? 0 }
        guard let newest = past.first, gap(today, newest) < 14 else { return true }
        guard past.count >= 2 else { return true }
        return gap(newest, past[1]) >= 14
    }

    /// The twin's game-recovery caution today: two days after a game, for an
    /// athlete whose own day-two mornings still show it. Not when it would take
    /// the only heavy-leg slot of a two-games week — a game within two days and
    /// no heavy legs for a week (in-season legs need a heavy exposure, Part 2 A4);
    /// the game-eve rules still hold then. The planner and the gym advisor both read this.
    var twinHoldsLegsAfterGame: Bool {
        guard daysSinceLastGame == 2, twin.contains(.slowGameRecovery) else { return false }
        if let next = daysToNextGame, next <= 2, (recent.daysSinceHeavyLower ?? 8) >= 7 { return false }
        return true
    }
}

/// Everything the engine knows about today.
public struct TrainingDay: Sendable {
    public var date: Date
    public var phase: SeasonPhase
    public var age: Int
    public var experience: TrainingExperience
    public var demands: SportDemands
    /// The athlete's development goals, most important first.
    public var goals: [Capacity]
    /// Team practice today (nil: none).
    public var practice: PracticeIntensity?
    public var gameToday: Bool
    /// 1 = a game tomorrow. Nil: none in the next week.
    public var daysToNextGame: Int?
    /// 1 = a game yesterday.
    public var daysSinceLastGame: Int?
    public var readiness: ReadinessLevel
    public var soreLegs: Bool
    public var painAreas: Set<PainArea>
    /// 1…5 after being sick (nil: not returning).
    public var illnessReturnDay: Int?
    /// Areas whose pain the athlete said is gone, by ramp day 1…10 (`PainReturn`):
    /// eased back in, lighter first. The head is never here (its own safety path).
    public var painReturn: [PainArea: Int] = [:]
    public var examOrLongDay: Bool
    public var daysTrainedInARow: Int
    /// Minutes the athlete has (nil: not limited).
    public var availableMinutes: Int?
    public var recent: RecentLoad
    public var reflection: ReflectionSignal?
    /// Whether the week plan has a gym session on this day.
    public var plannedGymDay: Bool
    public var travelling: Bool
    /// Time of day: before today's practice or game, or the evening.
    public var beforeSession: Bool
    public var evening: Bool
    /// What the twin has found that changes training.
    public var twin: Set<TwinSteer> = []
    /// What the athlete said today holds (empty: "let ATHLE decide").
    /// Practice and a game are already in `practice` / `gameToday`; gym,
    /// something light and rest steer the session type here.
    public var said: Set<DayChoice> = []
    /// The gym session's focus and length, when it's a gym day (nil: the engine's own mix).
    public var gym: GymRequest? = nil
    /// The week put its strength session on this practice day (no free day
    /// away from the games): after practice it's a real strength dose, not
    /// the short add-on (owner, 2026-11-27; Part 2, A4).
    public var strengthAfterPractice: Bool = false
    /// Days until the next tournament or meet (not a weekly league game): the
    /// taper window (docs/GYM-ALGORITHM-RESEARCH.md Part 2, A9).
    public var daysToKeyEvent: Int? = nil
    /// What the athlete told ATHLE that matters today (tired regions,
    /// sprint-heavy practice, temporary equipment and time).
    public var context: ContextSignals = ContextSignals()
    /// One of the first two strength sessions for a new lifter or after 14+
    /// days without one (`TrainingDay.isComeback`): fewer sets, easier effort.
    /// Only ever adds caution (twin priors, step 5).
    public var gymComeback: Bool = false
    /// The sport's own words (`SportLanguage`): "race", "raced" — for the reasons the engine writes.
    public var event: String = "game"
    public var events: String = "games"
    public var eventPast: String = "played"
    public var practiceWord: String = "practice"
    /// What today's kind of practice already trains (on snow vs dry land; nil: the sport's usual practice).
    public var practiceCovers: SportLanguage.Covers? = nil
    /// Its name in a sentence ("dry land").
    public var practiceKindNoun: String? = nil
    var Event: String { event.prefix(1).uppercased() + event.dropFirst() }
    /// A hard run, ride or game from Health (`WeekBalance.legBand`): while it holds, no heavy legs.
    public var legCardio: LegCardio? = nil
    /// The last 7 days pushed well more than they pulled (`WeekBalance.Sides.pullBehind`): pulls first.
    public var pullBehind: Bool = false
    /// Push-ups are part of this week's pushing (for the sentence that says why pulling leads).
    public var pushUpsThisWeek: Bool = false
    /// Regions at the week's set ceiling (`WeekBalance.fullRegions`): main lifts stay, extras trimmed.
    public var setsFull: Set<GymRegion> = []
    /// Within ten days of a tournament or meet: half the gym sets, same weights.
    public var tapering: Bool { (daysToKeyEvent ?? 99) >= 1 && (daysToKeyEvent ?? 99) <= 10 }
    /// Training stage, from age and training age.
    public var stage: TrainingStage { TrainingStage.of(age: age, experience: experience) }

    public init(date: Date, phase: SeasonPhase, age: Int, experience: TrainingExperience, demands: SportDemands,
                goals: [Capacity] = [], practice: PracticeIntensity? = nil, gameToday: Bool = false,
                daysToNextGame: Int? = nil, daysSinceLastGame: Int? = nil, readiness: ReadinessLevel = .normal,
                soreLegs: Bool = false, painAreas: Set<PainArea> = [], illnessReturnDay: Int? = nil,
                examOrLongDay: Bool = false, daysTrainedInARow: Int = 0, availableMinutes: Int? = nil,
                recent: RecentLoad = RecentLoad(), reflection: ReflectionSignal? = nil, plannedGymDay: Bool = true,
                travelling: Bool = false, beforeSession: Bool = false, evening: Bool = false, twin: Set<TwinSteer> = [],
                said: Set<DayChoice> = []) {
        self.twin = twin
        self.said = said
        self.beforeSession = beforeSession
        self.evening = evening
        self.date = date
        self.phase = phase
        self.age = age
        self.experience = experience
        self.demands = demands
        self.goals = goals
        self.practice = practice
        self.gameToday = gameToday
        self.daysToNextGame = daysToNextGame
        self.daysSinceLastGame = daysSinceLastGame
        self.readiness = readiness
        self.soreLegs = soreLegs
        self.painAreas = painAreas
        self.illnessReturnDay = illnessReturnDay
        self.examOrLongDay = examOrLongDay
        self.daysTrainedInARow = daysTrainedInARow
        self.availableMinutes = availableMinutes
        self.recent = recent
        self.reflection = reflection
        self.plannedGymDay = plannedGymDay
        self.travelling = travelling
    }
}

/// §24: the structured decision. The UI and any language layer only explain it.
public struct SessionDecision: Sendable, Equatable, Codable {
    public var sessionType: SessionType
    public var mobilityPurpose: MobilityPurpose?
    /// Minutes the session should take.
    public var durationTarget: Int
    public var primaryTargets: [Capacity]
    public var maintain: [Capacity]
    public var avoidToday: [AvoidToday]
    public var reasons: [PlanReason]
    /// A conditioning block or session, when programmed.
    public var conditioning: ConditioningType?
    public var conditioningMinutes: Int
    /// 0 … 3: how much leg loading is allowed today.
    public var legBudget: Int
    /// Main lower / upper pattern to train (alternates through the week).
    public var lowerPattern: String?
    public var upperPattern: String?
    /// The athlete's training stage (nil: a decision from before stages existed).
    public var stage: TrainingStage? = nil
    /// A gym session the athlete shaped: what it trains (nil: the engine's own mix).
    public var gymFocus: GymFocus? = nil
    /// Why that focus, in one sentence ("Legs today: upper body yesterday …").
    public var gymNote: String? = nil

    public func avoids(_ avoid: AvoidToday) -> Bool { avoidToday.contains(avoid) }
}

public enum SessionPlanner {
    /// The main session for today. `requested` asks for a specific kind (the
    /// athlete opened "Mobility"), which still respects every safety rule.
    public static func decide(_ day: TrainingDay, requested: SessionType? = nil) -> SessionDecision {
        // Last night felt very hard: today counts as below normal (§18–19).
        var day = day
        if day.reflection?.veryHard == true, day.readiness > .belowNormal { day.readiness = .belowNormal }
        var reasons: [PlanReason] = []
        var avoid: Set<AvoidToday> = []
        func add(_ reason: PlanReason) { if !reasons.contains(reason) { reasons.append(reason) } }

        switch day.phase {
        case .inSeason: add(.inSeason)
        case .preSeason: add(.preSeason)
        case .offSeason: add(.offSeason)
        case .postSeason: add(.postSeason)
        }
        if day.experience == .beginner { add(.beginner); avoid.insert(.newHardExercises) }
        if day.age < 15 { add(.youngAthlete) }
        switch day.stage {
        case .foundation: add(.stageFoundation)
        case .performance: add(.stagePerformance)
        case .development: break
        }

        // Signals that make the day easier.
        if day.readiness == .low { add(.lowReadiness) }
        if day.readiness == .belowNormal { add(.belowNormalReadiness) }
        if day.soreLegs { add(.soreLegs); avoid.formUnion([.heavyLowerBody, .highImpact]) }
        if !day.painAreas.isEmpty { add(.painReported) }
        if let reflection = day.reflection {
            if reflection.veryHard { add(.reflectionVeryHard) }
            if reflection.somethingHurt { add(.reflectionSomethingHurt) }
        }
        if let illness = day.illnessReturnDay {
            add(.returnAfterIllness)
            avoid.formUnion([.hardConditioning, .heavyLowerBody, .maxSprinting])
            if illness <= 2 { avoid.insert(.highVolumeLowerBody) }
        }
        // Pain the athlete said is gone: its area comes back over ten days (`PainReturn`).
        // The builder keeps the hard work for that area out; here, the whole-body parts
        // (jumps, sprints, running) that would land on a lower-body area.
        if !day.easing.isEmpty {
            add(.painReturn)
            let lower: Set<PainArea> = [.leg, .knee, .ankle, .hip]
            if !day.easing(.light).isDisjoint(with: lower) {
                avoid.formUnion([.heavyLowerBody, .highImpact, .maxSprinting, .hardConditioning])
            } else if !day.easing(.moderate).isDisjoint(with: lower) {
                avoid.insert(.maxSprinting)
            }
            if !day.easing(.light).isDisjoint(with: [.shoulder, .chest, .arm, .back, .neck]) { avoid.insert(.heavyUpperBody) }
        }
        if day.examOrLongDay { add(.examOrLongDay) }
        if day.daysTrainedInARow >= 6 { add(.manyDaysInARow) }
        if let next = day.daysToNextGame {
            if next == 1 {
                add(.gameTomorrow)
                avoid.formUnion([.heavyLowerBody, .highVolumeLowerBody, .hardConditioning, .highImpact])
            } else if next == 2 {
                add(.gameWithin48h)
                avoid.formUnion([.highVolumeLowerBody, .hardConditioning])
            }
        }
        if day.tapering, !day.gameToday { add(.taper); avoid.insert(.hardConditioning) }
        if day.daysSinceLastGame == 1 { add(.gameYesterday); avoid.formUnion([.heavyLowerBody, .highImpact, .maxSprinting]) }
        // The twin: this athlete still feels a game two days later.
        if day.twinHoldsLegsAfterGame {
            add(.twinSlowGameRecovery)
            avoid.formUnion([.heavyLowerBody, .highImpact, .maxSprinting])
        }
        // The twin: this week's load jumped — hold the volume, no hard conditioning.
        if day.twin.contains(.loadSpike) {
            add(.twinLoadSpike)
            avoid.insert(.hardConditioning)
        }
        // The twin agent: short nights for this athlete — nothing all-out, no hard new exercises.
        if day.twin.contains(.shortSleepRun) {
            add(.twinShortSleep)
            avoid.formUnion([.maxSprinting, .newHardExercises])
        }
        // The twin agent: flatter mornings and the body agrees — an easier day.
        if day.twin.contains(.flatDays) {
            add(.twinFlatDays)
            avoid.formUnion([.hardConditioning, .maxSprinting, .highImpact, .newHardExercises])
        }
        if let since = day.recent.daysSinceHeavyLower, since <= 1 { add(.lowerBodyTrainedRecently); avoid.insert(.heavyLowerBody) }
        // What the athlete told ATHLE (AthleteContext): tired regions and
        // what practice already gave. Words, never a number.
        let context = day.context
        if context.lowerFatigue >= 3 {
            add(.highLowerBodyFatigue)
            avoid.formUnion([.heavyLowerBody, .highVolumeLowerBody, .highImpact, .maxSprinting, .hardConditioning])
        } else if context.lowerFatigue == 2 {
            add(.lowerBodyFatigue)
            avoid.formUnion([.heavyLowerBody, .highImpact, .maxSprinting])
        } else if context.lowerFatigue == 1 {
            add(.lowerBodyFatigue)
            avoid.insert(.highImpact)
        }
        if context.upperFatigue >= 2 { add(.highUpperBodyFatigue); avoid.insert(.heavyUpperBody) }
        if context.recentSprinting { add(.recentHighSprintExposure); avoid.formUnion([.maxSprinting, .hardConditioning]) }
        if context.conditioningCovered { add(.practiceCoveredConditioning); avoid.insert(.hardConditioning) }
        if context.equipment != nil, !day.travelling { add(.limitedEquipment) }

        let mustRecover = day.readiness == .low || (day.reflection?.somethingHurt ?? false) || day.daysTrainedInARow >= 7
            || (day.illnessReturnDay.map { $0 <= 2 } ?? false)
        // What the athlete said today holds. Gym wins over "something light" when both.
        let saidGym = day.said.contains(.gym)
        let saidLight = day.said.contains(.light) && !saidGym
        let saidRest = day.said.contains(.rest) && day.practice == nil && !day.gameToday

        // 1. What kind of session.
        var type: SessionType
        var purpose: MobilityPurpose?
        if day.gameToday {
            // Away or at home: the game decides. Before it a warm-up, after it a wind-down.
            add(.gameToday)
            if day.travelling { add(.travelling) }
            type = .mobility
            purpose = day.beforeSession ? .preTraining : (day.evening ? .eveningDownshift : .recovery)
            if saidGym { add(.choseGym); add(.choseGymMadeLighter) }
        } else if saidRest {
            // The athlete's rest day: nothing to do, and nothing lost.
            add(.choseRest)
            type = .rest
        } else if saidLight {
            // Something light: mobility and easy movement, whatever else the day holds.
            add(.choseLight)
            if let practice = day.practice {
                add(.practiceToday)
                if practice == .hard { add(.hardTeamPractice) }
                if practice == .light { add(.lightTeamPractice) }
                avoid.formUnion([.hardConditioning, .maxSprinting, .highImpact])
            }
            if day.travelling { add(.travelling) }
            type = .mobility
            if day.beforeSession, day.practice != nil { purpose = .preTraining }
            else if day.evening { purpose = .eveningDownshift }
            else if day.practice != nil || mustRecover || day.daysSinceLastGame == 1 { purpose = .recovery }
            else { purpose = .targeted }
        } else if day.travelling {
            add(.travelling)
            // Travelling never overrides a body that needs to recover.
            type = mustRecover ? .mobility : .travel
            if mustRecover { purpose = .recovery }
        } else if let practice = day.practice, day.practiceCovers == .dryLand, !saidGym {
            // Dry land already was the strength and fitness session: what's left is easy movement.
            add(.practiceToday)
            add(.dryLandToday)
            if practice == .hard { add(.hardTeamPractice) }
            type = .mobility
            purpose = day.beforeSession ? .preTraining : .recovery
            avoid.formUnion([.hardConditioning, .maxSprinting, .highImpact, .heavyLowerBody])
        } else if let practice = day.practice {
            add(.practiceToday)
            if day.practiceCovers == .conditioning { add(.practiceCoveredConditioning); avoid.insert(.hardConditioning) }
            if practice == .hard { add(.hardTeamPractice) }
            if practice == .light { add(.lightTeamPractice) }
            type = mustRecover ? .mobility : .afterPractice
            if mustRecover { purpose = .recovery }
            if saidGym {
                // Practice and the gym: a full session only after a short, easy
                // practice; otherwise the after-practice session is the gym part.
                add(.choseGym)
                if !mustRecover, practice == .light, day.daysToNextGame != 1 { type = .gymDevelopment } else { add(.choseGymMadeLighter) }
            }
            // Practice already gave the conditioning and the running.
            avoid.formUnion([.hardConditioning, .maxSprinting, .highImpact])
        } else if saidGym {
            // The athlete's own gym session, on any day. Safety still decides how hard.
            add(.noPracticeToday)
            add(.choseGym)
            if mustRecover {
                type = .recovery
                add(.choseGymMadeLighter)
            } else if day.daysToNextGame == 1 {
                type = .primer
                add(.choseGymMadeLighter)
            } else {
                type = .gymDevelopment
            }
        } else {
            add(.noPracticeToday)
            if mustRecover || day.daysSinceLastGame == 1 {
                type = .recovery
            } else if day.daysToNextGame == 1 {
                type = .primer
            } else if day.plannedGymDay {
                type = .gymDevelopment
            } else if conditioningRemaining(day) >= 20, day.readiness >= .normal, !avoid.contains(.hardConditioning) || day.demands.need == .aerobicBase {
                type = .conditioning
            } else {
                add(.plannedRestDay)
                type = .rest
            }
        }
        // Home asks for "after practice" on every practice day; the athlete's
        // own word (light, rest, a full gym session) stays.
        // Dry land already was the strength session: Home's routine "after practice" request doesn't undo it.
        let routineRequest = requested == .afterPractice && (saidLight || saidRest || (saidGym && type == .gymDevelopment) || reasons.contains(.dryLandToday))
        if let requested, requested != type, !routineRequest {
            switch requested {
            case .mobility:
                type = .mobility
                if purpose == nil {
                    if day.beforeSession && (day.gameToday || day.practice != nil) { purpose = .preTraining }
                    else if day.evening { purpose = .eveningDownshift }
                    else if day.practice != nil || day.gameToday { purpose = .recovery }
                    else { purpose = .targeted }
                }
            case .gymDevelopment, .afterPractice, .primer, .conditioning:
                // Asked for training on a day that says otherwise: the safe version of it.
                if !mustRecover && !day.gameToday { type = requested }
            case .travel:
                if mustRecover { type = .mobility; purpose = .recovery } else { type = .travel }
            default:
                type = requested
            }
        }

        // First strength sessions back: less leg volume (the soreness comes from volume).
        if day.gymComeback, type == .gymDevelopment || type == .afterPractice {
            add(.firstSessionsBack)
            avoid.insert(.highVolumeLowerBody)
        }

        // A hard run, ride or game from Health still in the legs: running leaves them weaker for a day
        // or two, so no heavy or jumping legs yet (docs/WEEK-BALANCE-RESEARCH.md).
        if let cardio = day.legCardio, cardio.holdsLegs, type != .rest, type != .mobility {
            add(.hardLegCardio)
            avoid.formUnion([.heavyLowerBody, .highImpact, .maxSprinting])
        }

        // 2. How much leg loading is allowed.
        var legBudget = 3
        if let practice = day.practice {
            let practiceLegs = min(3, max(0, day.demands.practiceLegLoad + (practice == .hard ? 1 : practice == .light ? -1 : 0)))
            // Low-leg-load sports (swimming, golf) still get leg strength after practice.
            legBudget = max(0, 3 - practiceLegs + (practice == .light ? 1 : 0))
        }
        if avoid.contains(.heavyLowerBody) { legBudget = min(legBudget, 1) }
        if day.gameToday { legBudget = 0 }
        if day.daysToNextGame == 1 || day.soreLegs || day.readiness == .low { legBudget = min(legBudget, day.practice == nil ? 1 : 0) }
        // A sport that practices most days would otherwise never lift heavy
        // legs in season. One short, heavy lower-body exposure a week keeps
        // the strength (Rønnestad 2011): after practice, once the legs have
        // gone 6 days without a lower-body lift, with no game within 2 days
        // and a normal (or better) check-in. Few sets, so practice recovery holds.
        let lastLowerLift = day.recent.week.filter { $0.heavyLower || $0.lowerPattern != nil }.map(\.daysAgo).min()
        if type == .afterPractice, day.practice != nil, legBudget < 2, day.recent.week.count >= 6, (lastLowerLift ?? 99) >= 6,
           !day.gameToday, (day.daysToNextGame ?? 99) > 2, day.readiness >= .normal, !day.soreLegs,
           !avoid.contains(.heavyLowerBody), !mustRecover {
            legBudget = 2
            avoid.insert(.highVolumeLowerBody)
            add(.weeklyHeavyLegs)
        }
        // The week's strength session on a practice day: a proper dose after a
        // normal or light practice, away from the game, on a normal day. Few
        // leg sets (high volume stays out), so practice recovery holds.
        if type == .afterPractice, day.strengthAfterPractice, let practice = day.practice, practice != .hard, !reasons.contains(.hardLegCardio),
           (day.daysToNextGame ?? 99) > 2, day.readiness >= .normal, !day.soreLegs, !mustRecover, !day.gameToday {
            legBudget = max(legBudget, 2)
            avoid.insert(.highVolumeLowerBody)
            add(.strengthAfterPractice)
        }
        // Legs the athlete said are tired: very tired = no leg loading, tired = light only.
        if day.context.lowerFatigue >= 3 { legBudget = 0 } else if day.context.lowerFatigue == 2 { legBudget = min(legBudget, 1) }
        if legBudget <= 1 { avoid.insert(.highVolumeLowerBody) }
        if legBudget <= 1, day.practice != nil, day.context.lowerFatigue < 2 { add(.lowerBodyTrainedRecently) }

        // 3. How long. A gym session the athlete shaped takes the time they chose.
        let gym = type == .gymDevelopment ? day.gym : nil
        var duration = durationTarget(type: type, day: day, add: add)
        if let gym {
            // First sessions back: the chosen length, ten minutes shorter (the
            // builder then fills that time, not the full one).
            duration = gym.length.minutes - (day.gymComeback && gym.length != .quick ? 10 : 0)
            if let told = day.context.minutes, told < duration { duration = max(10, told); add(.availableTimeToday) }
        }

        // 4. What for.
        var (primary, maintain) = targets(type: type, day: day, legBudget: legBudget, avoid: avoid)
        if let gym { (primary, maintain) = gymTargets(gym.focus, day: day, legBudget: legBudget, avoid: avoid) }
        if !day.goals.isEmpty, primary.contains(where: day.goals.contains) || maintain.contains(where: day.goals.contains) { add(.developmentGoal) }
        if day.twin.contains(.strengthNotSpeed), primary.contains(where: { [.power, .acceleration, .speed].contains($0) }) { add(.twinSpeedFocus) }

        // 5. Conditioning.
        var conditioning: ConditioningType?
        var conditioningMinutes = 0
        let remaining = conditioningRemaining(day)
        if day.demands.practiceConditioning >= 2, day.practice != nil || day.recent.practiceDays >= 3 { add(.sportProvidesConditioning) }
        switch type {
        case .conditioning:
            conditioning = conditioningType(day, avoid: avoid)
            conditioningMinutes = min(max(remaining, 20), duration - 8)
            add(.conditioningGap)
        case .gymDevelopment where gym?.length == .full && (day.stage == .foundation || day.readiness < .normal || (day.daysToNextGame ?? 9) <= 2):
            // Research rule 13: the finisher only with a training base, on a normal day, away from games.
            break
        case .gymDevelopment where gym?.length == .full:
            // The full session ends with a finisher on a bike or rower — easy
            // when today calls for it (research rule: strength first, then cardio).
            // Hard intervals right after heavy legs blunt the strength and power
            // gains of trained athletes (Part 2, A26: Petré 2021, Robineau 2016):
            // after a leg day they ride easy; intervals belong to upper-body days.
            let heavyLegsToday = (gym?.focus == .lower || gym?.focus == .full) && legBudget >= 2
            let trained = day.stage == .performance || (day.stage == .development && day.experience == .experienced)
            let easyOnly = avoid.contains(.hardConditioning) || day.readiness < .normal || (heavyLegsToday && trained)
            let kind = easyOnly ? ConditioningType.aerobicBase : conditioningType(day, avoid: avoid)
            conditioning = kind
            conditioningMinutes = kind == .aerobicBase ? (heavyLegsToday && trained ? 15 : 20) : (day.age < 16 ? 12 : 15)
            add(.conditioningGap)
        case .gymDevelopment where gym?.length == .quick:
            break
        case .gymDevelopment where remaining >= 10 && duration >= 50:
            let kind = conditioningType(day, avoid: avoid)
            if !(avoid.contains(.hardConditioning) && kind != .aerobicBase && kind != .recovery) {
                conditioning = kind
                conditioningMinutes = min(remaining, kind == .aerobicBase ? 20 : 12, max(8, duration / 5))
                add(.conditioningGap)
                if !primary.contains(.aerobic) && !primary.contains(.repeatedEffort) {
                    maintain.append(kind == .aerobicBase || kind == .tempo ? .aerobic : .repeatedEffort)
                }
            }
        case .recovery:
            conditioning = .recovery
            conditioningMinutes = max(10, duration - 10)
        default:
            break
        }

        // In season the strength work keeps its intensity and loses volume
        // (Rønnestad 2011; Bosquet 2007): said once, where it applies.
        if [.inSeason, .postSeason].contains(day.phase), [.gymDevelopment, .afterPractice].contains(type),
           day.experience != .beginner, primary.contains(.strength) || primary.contains(.upperStrength) {
            add(.inSeasonKeepIntensity)
        }
        // Concurrent training: conditioning after the lifting, on a bike or rower
        // when the legs lifted (Wilson 2012: running interferes more than cycling).
        if type == .gymDevelopment, conditioning != nil, conditioning != .recovery, primary.contains(.strength) {
            add(.strengthBeforeCardio)
        }

        // 6. Which patterns (alternate through the week).
        let lower = day.recent.lastLowerPattern == "squat" ? "hinge" : "squat"
        // Pushing well ahead this week (push-ups included): pulling leads until it catches up.
        let upper = day.pullBehind ? "pull" : day.recent.lastUpperPattern == "push" ? "pull" : "push"
        if day.pullBehind, [.gymDevelopment, .afterPractice, .travel].contains(type), gym.map({ $0.focus.regions.contains(.upper) }) ?? true {
            add(.weekPullBehind)
        }
        // A region at the week's set ceiling: the session keeps its main lifts, the extras go.
        let trains: Set<GymRegion> = gym?.focus.regions ?? [.upper, .lower]
        if [.gymDevelopment, .afterPractice].contains(type), !day.setsFull.isDisjoint(with: trains) { add(.weekSetsFull) }
        // Legs asked for on a day they need to stay fresh: lighter leg work, said plainly.
        var gymNote: String? = gym?.note
        if let gym, gym.focus == .lower, legBudget < 2 {
            gymNote = avoid.contains(.heavyLowerBody) ? "Legs today, kept light: they need to stay fresh." : "Legs today, kept light: practice already loads them."
        }

        primary = Array(primary.prefix(3))
        return SessionDecision(
            sessionType: type, mobilityPurpose: type == .mobility ? (purpose ?? .targeted) : nil,
            durationTarget: duration, primaryTargets: primary,
            maintain: Array(maintain.filter { !primary.contains($0) }.prefix(3)),
            avoidToday: AvoidToday.allCases.filter(avoid.contains), reasons: reasons,
            conditioning: conditioning, conditioningMinutes: conditioningMinutes, legBudget: legBudget,
            lowerPattern: [.gymDevelopment, .afterPractice, .travel].contains(type) ? lower : nil,
            upperPattern: [.gymDevelopment, .afterPractice, .primer, .travel].contains(type) ? upper : nil,
            stage: day.stage,
            gymFocus: gym?.focus,
            gymNote: gymNote
        )
    }

    /// Conditioning minutes still to program this week.
    static func conditioningRemaining(_ day: TrainingDay) -> Int {
        let practiceDays = day.recent.practiceDays + (day.practice != nil ? 1 : 0)
        var target = day.demands.conditioningMinutes(practiceDays: practiceDays, phase: day.phase)
        // A conditioning goal adds programmed work — unless the sport is itself the conditioning.
        if day.demands.weeklyMinutesWithoutPractice > 0, day.goals.contains(where: { $0 == .aerobic || $0 == .repeatedEffort }) {
            target += 20
        }
        return max(0, target - day.recent.conditioningMinutes)
    }

    static func conditioningType(_ day: TrainingDay, avoid: Set<AvoidToday>) -> ConditioningType {
        if avoid.contains(.hardConditioning) || day.readiness < .normal || day.illnessReturnDay != nil { return .aerobicBase }
        // Off-season builds the base first; the sport's own kind comes closer to the season.
        if day.phase == .offSeason, day.demands.need != .aerobicBase, day.recent.exposure(.aerobic) == 0 { return .aerobicBase }
        if day.age < 14, day.demands.need == .anaerobic { return .aerobicPower }
        if day.goals.first(where: { $0 == .aerobic || $0 == .repeatedEffort }) == .aerobic { return .aerobicBase }
        return day.demands.need
    }

    static func durationTarget(type: SessionType, day: TrainingDay, add: (PlanReason) -> Void) -> Int {
        var minutes: Int
        switch type {
        case .gymDevelopment:
            minutes = [.beginner: 45, .intermediate: 55, .experienced: 65][day.experience] ?? 55
            switch day.phase {
            case .offSeason: minutes += 10
            case .preSeason: minutes += 5
            case .inSeason: minutes -= 15
            case .postSeason: minutes -= 15
            }
            if day.age < 15 { minutes -= 5 }
            if day.readiness == .belowNormal { minutes -= 10 }
            if day.daysToNextGame == 2 { minutes -= 10 }
            if let illness = day.illnessReturnDay { minutes -= illness <= 3 ? 20 : 10 }
            if day.examOrLongDay { minutes -= 15 }
            if day.twin.contains(.loadSpike) { minutes -= 10 }
            if day.twin.contains(.shortSleepRun) || day.twin.contains(.flatDays) { minutes -= 10 }
            if day.gymComeback { minutes -= 10 }
            minutes = min(75, max(35, minutes))
        case .afterPractice:
            minutes = day.phase == .inSeason ? 22 : 28
            if day.practice == .hard { minutes -= 5 }
            if day.practice == .light { minutes += 5 }
            if day.experience == .experienced { minutes += 5 }
            if day.readiness == .belowNormal || day.daysToNextGame == 1 { minutes -= 5 }
            if day.examOrLongDay { minutes -= 5 }
            if day.twin.contains(.loadSpike) { minutes -= 5 }
            if day.twin.contains(.shortSleepRun) || day.twin.contains(.flatDays) { minutes -= 5 }
            // The week's strength session on a practice day: a real dose, not the short add-on.
            let strengthDay = day.strengthAfterPractice && day.practice != .hard && (day.daysToNextGame ?? 99) > 2
                && day.readiness >= .normal && !day.soreLegs
            if strengthDay { minutes += 13 }
            minutes = min(strengthDay ? 45 : 35, max(15, minutes))
        case .primer: minutes = 20
        case .conditioning: minutes = day.phase == .offSeason ? 40 : 30
        case .recovery: minutes = 25
        case .mobility: minutes = day.gameToday ? 10 : 12
        case .travel: minutes = 20
        case .rest: minutes = 0
        }
        if let told = day.context.minutes, told < minutes, type != .rest {
            // The athlete said how long they have today: the session is rebuilt
            // for that time (fewer blocks by priority), not cut off at the end.
            add(.availableTimeToday)
            minutes = max(10, told)
        } else if let available = day.availableMinutes, available < minutes, type != .rest {
            add(.limitedTime)
            minutes = max(10, available)
        }
        return minutes
    }

    /// Development value: the sport's weight, the athlete's goals on top,
    /// less what was already trained this week.
    static func priority(_ capacity: Capacity, day: TrainingDay) -> Double {
        var value = day.demands.weights[capacity] ?? 0.3
        if let rank = day.goals.firstIndex(of: capacity) { value += rank == 0 ? 0.6 : 0.35 }
        // The twin: strength is rising, speed isn't — turn it into speed.
        if day.twin.contains(.strengthNotSpeed), [.power, .acceleration].contains(capacity) { value += 0.4 }
        // Training stage (YPD model): movement skill and landing first for new
        // or young athletes; the specific fast qualities with training age.
        switch day.stage {
        case .foundation where [.balance, .deceleration, .coordination].contains(capacity): value += 0.15
        case .performance where [.power, .acceleration, .speed].contains(capacity): value += 0.15
        default: break
        }
        let exposure = day.recent.exposure(capacity)
        value *= exposure == 0 ? 1.0 : exposure == 1 ? 0.75 : 0.5
        // Practice already trains speed and agility in field and court sports.
        if [.coordination, .speed, .acceleration, .deceleration].contains(capacity), day.demands.practiceLegLoad >= 3,
           day.phase == .inSeason || day.phase == .preSeason {
            value *= 0.6
        }
        return value
    }

    static func ranked(_ candidates: [Capacity], day: TrainingDay) -> [Capacity] {
        candidates.sorted { lhs, rhs in
            let l = priority(lhs, day: day), r = priority(rhs, day: day)
            return l != r ? l > r : lhs.rawValue < rhs.rawValue
        }
    }

    /// What a gym session with a focus develops.
    static func gymTargets(_ focus: GymFocus, day: TrainingDay, legBudget: Int, avoid: Set<AvoidToday>) -> (primary: [Capacity], maintain: [Capacity]) {
        let fast = day.readiness >= .normal && !avoid.contains(.highImpact) ? ranked([.power, .acceleration], day: day).first : nil
        switch focus {
        case .upper: return ([.upperStrength, .trunk], [.resilience, .mobility])
        case .core: return ([.trunk, .resilience], [.balance, .mobility])
        case .lower:
            return legBudget >= 2 ? ([.strength] + (fast.map { [$0] } ?? []), [.resilience, .trunk]) : ([.resilience, .trunk], [.mobility])
        case .full, .auto:
            var primary: [Capacity] = legBudget >= 2 ? [.strength, .upperStrength] : [.upperStrength]
            if let fast { primary.append(fast) }
            return (primary, [.trunk, .resilience])
        }
    }

    static func targets(type: SessionType, day: TrainingDay, legBudget: Int, avoid: Set<AvoidToday>) -> (primary: [Capacity], maintain: [Capacity]) {
        switch type {
        case .gymDevelopment:
            var primary: [Capacity] = []
            if legBudget >= 2 { primary.append(.strength) } else { primary.append(.upperStrength) }
            let speedPower = ranked([.power, .acceleration, .speed], day: day)
            if !avoid.contains(.highImpact) || !avoid.contains(.maxSprinting), day.readiness >= .normal, let first = speedPower.first {
                primary.append(first)
            }
            let others = ranked([.upperStrength, .coordination, .deceleration, .balance, .mobility], day: day).filter { !primary.contains($0) }
            if let goal = day.goals.first(where: { !primary.contains($0) && ![.aerobic, .repeatedEffort].contains($0) }) {
                primary.append(goal)
            } else if let next = others.first, primary.count < 3, legBudget >= 2 {
                primary.append(next == .upperStrength && primary.contains(.upperStrength) ? .trunk : next)
            }
            let maintain = ranked([.trunk, .resilience, .upperStrength, .mobility], day: day).filter { !primary.contains($0) }
            return (primary, Array(maintain.prefix(2)))
        case .afterPractice:
            var primary: [Capacity] = [.upperStrength, .trunk]
            if legBudget >= 2 { primary.insert(.strength, at: 1) }
            var maintain: [Capacity] = [.resilience]
            if let goal = day.goals.first, [.mobility, .balance, .trunk, .upperStrength].contains(goal), !primary.contains(goal) { maintain.append(goal) }
            return (primary, maintain)
        case .primer:
            return ([.power, .acceleration], [.trunk, .mobility])
        case .conditioning:
            let kind = conditioningType(day, avoid: avoid)
            return ([kind == .aerobicBase || kind == .tempo || kind == .aerobicPower ? .aerobic : .repeatedEffort], [.mobility])
        case .recovery:
            return ([.mobility], [.aerobic])
        case .mobility:
            return ([.mobility], [.balance])
        case .travel:
            return ([.strength, .upperStrength], [.trunk])
        case .rest:
            return ([], [])
        }
    }
}

/// The week's shape: which days without practice get a gym session.
public enum WeekPlanner {
    /// How many gym sessions this athlete should do in a week.
    public static func gymSessions(phase: SeasonPhase, experience: TrainingExperience, practiceDays: Int, override: Int? = nil) -> Int {
        if let override { return min(max(override, 1), 5) }
        var count: Int
        switch phase {
        case .offSeason: count = 3
        case .preSeason: count = practiceDays >= 4 ? 2 : 3
        case .inSeason: count = practiceDays >= 5 ? 1 : 2
        case .postSeason: count = 2
        }
        if experience == .beginner { count = min(count, 2) }
        return count
    }

    /// The gym days of a 7-day week (0 = the first day): days without practice
    /// or games first, never the day before a game, spread out.
    /// `days[i]` is (practice, game) for day i.
    public static func gymDays(days: [(practice: Bool, game: Bool)], count: Int) -> Set<Int> {
        guard count > 0 else { return [] }
        let n = days.count
        func score(_ i: Int) -> Int {
            if days[i].game { return -100 }
            var s = days[i].practice ? 0 : 10
            if i + 1 < n, days[i + 1].game { s -= 50 }
            if i > 0, days[i - 1].game { s -= 5 }
            return s
        }
        var chosen: [Int] = []
        let order = (0..<n).sorted { score($0) != score($1) ? score($0) > score($1) : $0 < $1 }
        for i in order where score(i) > -50 && chosen.count < count {
            // At least a day apart when possible.
            if chosen.contains(where: { abs($0 - i) < 2 }) { continue }
            chosen.append(i)
        }
        if chosen.count < count {
            for i in order where score(i) > -50 && chosen.count < count && !chosen.contains(i) { chosen.append(i) }
        }
        return Set(chosen)
    }
}
