import Foundation

// MARK: - Long-term athlete simulation (Workout Intelligence & Simulation Lab)
//
// Advances an isolated clock day by day and asks the app's real engine what
// this athlete does today: `PlanningRules` (the safety gate), `PlanGenerator`
// + `Deload` + `TaperApplier` + `WeekPlacement` (the week's gym days),
// `TwinAgent` (only ever eases), `PainReturn`, `GymAdvisor`, `SessionPlanner`
// and `SessionBuilder` — the same Foundation files the app compiles. Each day
// inherits what happened before it: logged sets, practices, games, pain
// reports, outside workouts.
//
// What is NOT the app's code: the few lines that read the app's stores
// (SwiftData sessions, check-ins, the schedule) and turn them into those
// engine inputs. They live in `SimDay.trainingDay` / `simHistory` / `simKit`
// below, each mirroring a named app function line for line, so the
// simulator's inputs match what `TodayEngine` would hand the engine. A change
// to `TodayEngine.trainingDay`, `TodayEngine.kit`, `TodayEngine.load(of:)` or
// `GymHistoryBuilder.history` must be mirrored here (docs/ENGINE-AUDIT.md).
//
// Everything here is synthetic: fictional athletes, invented schedules, and
// performance responses (reps reached, effort) that only exercise the
// progression logic. Nothing is a prediction of real adaptation.

// MARK: Request

struct SimAthlete: Codable {
    var id: String
    var name: String?
    var sport: String
    var position: String?
    var format: String?
    var age: Int
    var experience: String           // beginner | intermediate | experienced
    var equipment: String            // fullGym | home | bodyweight
    var goals: [String]?
    var trainsUnderCoach: Bool?
    var sessionsPerWeek: Int?        // the athlete's own say (nil: the engine's)
    var availableMinutes: Int?       // minutes per session the athlete has (nil: not set)
    var gymLength: Int?              // the athlete's usual gym length 30 | 60 | 90 (nil: the advisor's)
    var usualSleep: Double?          // hours, default 8
    var notes: String?
}

struct SimSchedule: Codable {
    var practiceDays: [Int]                     // weekdays 1 = Monday … 7 = Sunday
    var practiceIntensity: [String: String]?    // weekday → light | normal | hard
    var gameDays: [Int]?                        // weekly game weekdays
    var noGamesWeeks: [Int]?                    // weeks (0-based) without the weekly game
    var seasonStartDay: Int                     // relative to day 0
    var seasonEndDay: Int
}

struct SimEvent: Codable {
    var day: Int
    var until: Int?          // inclusive; nil = that day only
    var kind: String
    var area: String?
    var level: String?
    var intensity: String?
    var minutes: Int?
    var to: Int?
    var effort: Int?
    var value: String?
    var announced: Int?      // the day the athlete learns of it (games); nil = known from the start
    var resolved: Int?       // pain: the day the athlete says it's gone (nil: never said)
}

struct SimRequest: Codable {
    var athlete: SimAthlete
    var schedule: SimSchedule
    var days: Int
    var seed: String?
    var events: [SimEvent]?
    var title: String?
    var focus: String?       // what this scenario is meant to test
}

// MARK: Output

struct SimItem: Codable {
    var slug: String
    var name: String
    var block: String
    var dose: String
    var sets: Int
    var restSec: Int
    var effort: String?
    var rationale: String
    var quality: String
    var pattern: String
    var role: String
    var group: String
    var lower: Bool
    var upper: Bool
    var fatigue: Int
    var impact: Int
    var technique: Int
    var load: Double?        // synthetic working load (kg) the progression engine set, nil = bodyweight/time
}

struct SimDayOut: Codable {
    var day: Int
    var date: String
    var weekday: String
    var week: Int
    var phase: String
    var practice: String?
    var game: Bool
    var keyEvent: Bool
    var events: [String]
    var plannedGymDay: Bool
    var gate: String
    var gateRules: [String]
    var sessionType: String?
    var mobilityPurpose: String?
    var title: String?
    var minutesEngine: Int?
    var minutesRealistic: Int?
    var durationTarget: Int?
    var reasons: [String]
    var avoid: [String]
    var legBudget: Int?
    var gymFocus: String?
    var gymLength: Int?
    var advisor: String?
    var conditioning: String?
    var conditioningMinutes: Int
    var items: [SimItem]
    var performed: Bool
    var painAreas: [String]
    var painReturn: [String: Int]
    var twin: [String]
    var readiness: String
    var deloadWeek: Bool
    var progression: [String]
}

struct SimFinding: Codable {
    var dimension: String    // safety | scheduleFit | exerciseSuitability | progression | balance | fatigue | conditioning | mobility | feasibility | explainability | adaptability | continuity
    var severity: String     // fail | warn | info
    var rule: String
    var day: Int?
    var message: String
}

struct SimWeek: Codable {
    var week: Int
    var practices: Int
    var games: Int
    var sessions: [String: Int]
    var minutes: Int
    var heavyLowerSessions: Int
    var lowerStrengthSets: Int
    var upperPushSets: Int
    var upperPullSets: Int
    var trunkSets: Int
    var powerSets: Int
    var sprintItems: Int
    var landings: Int
    var supplementalConditioningMinutes: Int
    var practiceConditioningScore: Int
    var mobilityItems: Int
    var qualities: [String: Int]
}

struct SimResult: Codable {
    var id: String
    var title: String?
    var focus: String?
    var athlete: SimAthlete
    var engine: String
    var synthetic: String
    var days: [SimDayOut]
    var weeks: [SimWeek]
    var findings: [SimFinding]
    var dimensions: [String: String]   // dimension → pass | warn | fail (never one combined score)
    var exerciseCounts: [String: Int]
    var anchors: [String: [String]]    // 4-week block → anchor lifts used
    var loads: [String: [Double]]      // lift → prescribed synthetic loads over time
}

// MARK: Simulated athlete state (isolated: nothing touches real data)

private struct LoggedSetSim {
    var slug: String
    var setIndex: Int
    var reps: Int?
    var weightKg: Double?
    var seconds: Int?
    var contacts: Int?
}

private struct LoggedSessionSim {
    var day: Int
    var sets: [LoggedSetSim]
    var rpe: Int?
    var minutes: Int
    var health: String?      // a Health workout without sets ("Run", "Ride"): conditioning, leg load
    var told: String?        // an outside gym session the athlete told ATHLE about: legs | upper | full
}

private struct LiftState {
    var weight: Double?
    var reps: Int?
    var last: [LoggedSet] = []
    var lastRPE: Int?
    var previous: [LoggedSet]?
    var previousRPE: Int?
}

private let simCalendar: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "UTC")!
    c.firstWeekday = 2
    return c
}()

/// Day 0 of every simulation: a Monday, far from today, so nothing real is near.
private let simStart: Date = simCalendar.date(from: DateComponents(year: 2031, month: 1, day: 6))!

private func dayDate(_ d: Int) -> Date { simCalendar.date(byAdding: .day, value: d, to: simStart)! }
private func dayKey(_ d: Int) -> String {
    let c = simCalendar.dateComponents([.year, .month, .day], from: dayDate(d))
    return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
}
private func weekday(_ d: Int) -> Int { ((d % 7) + 7) % 7 + 1 }  // day 0 = Monday = 1

private let weekdayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

final class Simulator {
    let req: SimRequest
    let athlete: SimAthlete
    let sport: SportInfo?
    let experience: TrainingExperience
    let events: [SimEvent]
    let birthDate: Date
    let seasonStart: Date
    let seasonEnd: Date

    private var sessions: [LoggedSessionSim] = []
    private var painReports: [PainReturn.Report] = []
    private var lifts: [String: LiftState] = [:]
    private var loadsOut: [String: [Double]] = [:]
    private var anchorsOut: [String: Set<String>] = [:]
    private var goals: [Capacity]
    private var findings: [SimFinding] = []
    private var out: [SimDayOut] = []

    init(_ req: SimRequest) {
        self.req = req
        athlete = req.athlete
        sport = catalogue.sportsBySlug[req.athlete.sport] ?? allSportsBySlug[req.athlete.sport]
        experience = TrainingExperience(rawValue: req.athlete.experience) ?? .intermediate
        events = req.events ?? []
        birthDate = simCalendar.date(byAdding: .day, value: -(req.athlete.age * 365 + 120), to: simStart)!
        seasonStart = dayDate(req.schedule.seasonStartDay)
        seasonEnd = dayDate(req.schedule.seasonEndDay)
        goals = (req.athlete.goals ?? []).compactMap(Capacity.init(rawValue:))
    }

    // MARK: Events

    private func active(_ kind: String, on d: Int) -> [SimEvent] {
        events.filter { $0.kind == kind && d >= $0.day && d <= ($0.until ?? $0.day) }
    }
    private func has(_ kind: String, on d: Int) -> Bool { !active(kind, on: d).isEmpty }

    /// Days off everything: a break, sick, travel without training.
    private func onBreak(_ d: Int) -> Bool { has("break", on: d) }
    private func sick(_ d: Int) -> Bool { has("illness", on: d) }

    /// Day 1… back after an illness (`IllnessReturn`: five days), nil otherwise.
    private func illnessReturnDay(_ d: Int) -> Int? {
        for e in events where e.kind == "illness" {
            let end = e.until ?? e.day
            if d > end, d - end <= 5 { return d - end }
        }
        return nil
    }

    /// Games as the athlete knows them on day `known` (moves and added games are
    /// learned on their `announced` day; the plan is rebuilt with what's known).
    private func games(knownOn known: Int) -> Set<Int> {
        var set: Set<Int> = []
        let weekly = Set(req.schedule.gameDays ?? [])
        let skip = Set(req.schedule.noGamesWeeks ?? [])
        for d in 0..<(req.days + 14) where weekly.contains(weekday(d)) && !skip.contains(d / 7) {
            if dayDate(d) >= seasonStart && dayDate(d) <= seasonEnd { set.insert(d) }
        }
        for e in events where (e.announced ?? -999) <= known {
            switch e.kind {
            case "gameAdded", "keyEvent": for d in e.day...(e.until ?? e.day) { set.insert(d) }
            case "gameCancelled": set.remove(e.day)
            case "gameMoved": set.remove(e.day); if let to = e.to { set.insert(to) }
            default: break
            }
        }
        return set
    }

    /// Tournaments and meets (not the weekly game): the taper's key events.
    private func keyEvents(knownOn known: Int) -> [Int] {
        events.filter { $0.kind == "keyEvent" && ($0.announced ?? -999) <= known }.map(\.day).sorted()
    }

    private func practice(_ d: Int) -> PracticeIntensity? {
        guard !onBreak(d), !sick(d), !has("practiceCancelled", on: d) else { return nil }
        if let e = active("extraPractice", on: d).first { return practiceIntensity(e.intensity) ?? .normal }
        guard req.schedule.practiceDays.contains(weekday(d)) else { return nil }
        if has("hardPractice", on: d) { return .hard }
        if has("lightPractice", on: d) { return .light }
        return practiceIntensity(req.schedule.practiceIntensity?["\(weekday(d))"]) ?? .normal
    }

    private func phase(_ d: Int) -> SeasonPhase {
        PhaseCalculator.phase(today: dayDate(d), seasonStart: seasonStart, seasonEnd: seasonEnd)
    }

    private func sportSlug(_ d: Int) -> String {
        events.filter { $0.kind == "sportChange" && $0.day <= d }.last?.value ?? athlete.sport
    }

    private func sportInfo(_ d: Int) -> SportInfo? {
        let slug = sportSlug(d)
        return catalogue.sportsBySlug[slug] ?? allSportsBySlug[slug]
    }

    private func position(_ d: Int) -> String? {
        events.filter { $0.kind == "positionChange" && $0.day <= d }.last?.value ?? (sportSlug(d) == athlete.sport ? athlete.position : nil)
    }

    private func equipmentPreset(_ d: Int) -> Set<String> {
        equipmentPresets[athlete.equipment] ?? equipmentPresets["fullGym"]!
    }

    private func nightHours(_ d: Int) -> Double {
        if let e = active("shortSleep", on: d).first { return Double(e.value ?? "") ?? 6.0 }
        return athlete.usualSleep ?? 8
    }

    // MARK: The day as `TodayEngine.trainingDay` builds it

    /// Mirrors `TodayEngine.load(of:daysAgo:catalogue:)` (logged sets; Health and told workouts).
    private func load(of s: LoggedSessionSim, daysAgo: Int) -> DayLoad {
        var capacities: [Capacity] = []
        var lower: String?
        var upper: String?
        var heavyLower = false
        var conditioningSeconds = 0
        let slugs = Array(Set(s.sets.map(\.slug)))
        for slug in slugs {
            guard let item = catalogue.item(slug) else { continue }
            let p = item.planProfile
            if let top = item.qualities.max(by: { $0.value < $1.value }), top.value >= 0.7, let c = Capacity.fromQuality[top.key], !capacities.contains(c) {
                capacities.append(c)
            }
            if p.role == "primary" || p.role == "secondary" {
                if p.isLower, lower == nil { lower = ["hinge"].contains(p.pattern) ? "hinge" : "squat" }
                if p.isUpper, !p.isLower, upper == nil, ["push", "pull"].contains(p.pattern) { upper = p.pattern }
            }
            if p.isLower, p.fatigue >= 4 { heavyLower = true }
            if p.role == "conditioning" {
                conditioningSeconds += s.sets.filter { $0.slug == slug }.reduce(0) { $0 + ($1.seconds ?? 30) }
            }
        }
        if slugs.isEmpty {
            if let told = s.told {
                // A told strength workout (`AthleteContext.pastLoads`): its regions, heavy legs when it said legs.
                return DayLoad(daysAgo: daysAgo, capacities: told == "upper" ? [.upperStrength] : [.strength],
                               lowerPattern: told == "upper" ? nil : "squat", upperPattern: told == "legs" ? nil : "push",
                               heavyLower: told != "upper", conditioningMinutes: 0, sessionType: .gymDevelopment)
            }
            conditioningSeconds = s.minutes * 60
            capacities = [.aerobic]
        }
        return DayLoad(daysAgo: daysAgo, capacities: capacities, lowerPattern: lower, upperPattern: upper, heavyLower: heavyLower,
                       conditioningMinutes: conditioningSeconds / 60,
                       sessionType: slugs.count >= 6 ? .gymDevelopment : slugs.isEmpty ? .conditioning : .afterPractice)
    }

    /// Mirrors `TodayEngine.recentLoad`.
    private func recentLoad(before d: Int) -> RecentLoad {
        let gamesKnown = games(knownOn: d)
        var days: [DayLoad] = []
        for back in 1...7 {
            let day = d - back
            var load = DayLoad(daysAgo: back, practice: day >= 0 ? practice(day) : nil, game: gamesKnown.contains(day))
            for s in sessions where s.day == day {
                let logged = self.load(of: s, daysAgo: back)
                load.capacities = Array(Set(load.capacities + logged.capacities)).sorted { $0.rawValue < $1.rawValue }
                load.lowerPattern = load.lowerPattern ?? logged.lowerPattern
                load.upperPattern = load.upperPattern ?? logged.upperPattern
                load.heavyLower = load.heavyLower || logged.heavyLower
                load.conditioningMinutes += logged.conditioningMinutes
                load.sessionType = load.sessionType ?? logged.sessionType
            }
            days.append(load)
        }
        return RecentLoad(days: days)
    }

    /// Mirrors the logged-set part of `GymHistoryBuilder.history` (no push-up
    /// counter, no twin leg-rest line: the simulated athlete has neither).
    private func gymHistory(_ d: Int, stage: TrainingStage, phase: SeasonPhase) -> GymHistory {
        var daysSince: [GymRegion: Int] = [:]
        var weekCount: [GymRegion: Int] = [:]
        var bests: [String: [Double]] = [:]
        var regionOf: [String: GymRegion] = [:]
        var legCardio: LegCardio?
        let recent = sessions.filter { $0.day >= d - 42 && $0.day < d }.sorted { $0.day < $1.day }
        for s in recent {
            let days = d - s.day
            var regions: Set<GymRegion> = []
            var perLift: [String: Double] = [:]
            for set in s.sets {
                guard let item = catalogue.item(set.slug) else { continue }
                let p = item.planProfile
                let strength = p.role == "primary" || p.role == "secondary"
                if strength, p.isLower { regions.insert(.lower) }
                if strength, p.isUpper, !p.isLower { regions.insert(.upper) }
                if p.role == "trunk" { regions.insert(.core) }
                guard strength, set.setIndex >= 0 else { continue }
                let reps = Double(set.reps ?? 0)
                let value = (set.weightKg ?? 0) > 0 ? (set.weightKg ?? 0) * (1 + reps / 30) : reps
                guard value > 0 else { continue }
                perLift[set.slug] = max(perLift[set.slug] ?? 0, value)
                regionOf[set.slug] = p.isLower ? .lower : .upper
            }
            for (slug, value) in perLift { bests[slug, default: []].append(value) }
            if let told = s.told {
                if told != "upper" { regions.insert(.lower) }
                if told != "legs" { regions.insert(.upper) }
            }
            // A hard run or ride from Health (`WeekBalance.legBand` → `LegCardio`): leg load, not leg strength.
            if let activity = s.health, let band = WeekBalance.legBand(activity: activity, minutes: s.minutes, effort: s.rpe ?? 5) {
                let recovery = WorkoutTagging.recoveryDays(.lower, after: band)
                let measured = LegCardio(activity: activity, daysAgo: days, recoveryDays: recovery)
                if measured.daysLeft >= (legCardio?.daysLeft ?? 0) { legCardio = measured }
            }
            guard s.day >= d - 14 else { continue }
            for region in regions {
                daysSince[region] = min(daysSince[region] ?? 99, days)
                if days <= 7 { weekCount[region, default: 0] += 1 }
            }
        }
        var stalled: Set<String> = []
        for (slug, values) in bests where values.count >= 4 {
            let before = values.dropLast(3).max() ?? 0
            let recentBest = values.suffix(3).max() ?? 0
            if recentBest <= before { stalled.insert(slug) }
        }
        let lastTwo = sessions.filter { $0.day < d }.sorted { $0.day > $1.day }.prefix(2)
        let recentSlugs = Set(lastTwo.flatMap { $0.sets.map(\.slug) })
        var lastAccessories: [GymFocus: Set<String>] = [:]
        for focus in GymFocus.choices { lastAccessories[focus] = recentSlugs }
        let lastNight = nightHours(d)
        let average = (nightHours(d) + nightHours(d - 1) + nightHours(d - 2)) / 3
        var history = GymHistory(daysSince: daysSince, weekCount: weekCount, stalledAnchors: stalled,
                                 stalledRegions: Set(stalled.compactMap { regionOf[$0] }), lastAccessories: lastAccessories,
                                 measuredSleepHours: has("noWearable", on: d) ? nil : lastNight,
                                 measuredSleepAverage: has("noWearable", on: d) ? nil : average,
                                 recoveryOverride: [:])
        history.legCardio = legCardio
        var sides = WeekBalance.Sides()
        var weekSets: [(daysAgo: Int, muscles: [String: Double])] = []
        for s in recent where d - s.day <= 6 {
            for set in s.sets where set.setIndex >= 0 {
                guard let item = catalogue.item(set.slug) else { continue }
                let profile = item.planProfile
                guard WeekBalance.countsAsWorkSet(profile) else { continue }
                weekSets.append((daysAgo: d - s.day, muscles: item.muscles))
                switch WeekBalance.side(profile) {
                case .push: sides.push += 1
                case .pull: sides.pull += 1
                case nil: break
                }
            }
        }
        history.sides = sides
        history.groupSets = WeekBalance.groupSets(weekSets)
        _ = stage; _ = phase
        return history
    }

    /// Mirrors `TodayEngine.trainingDay` with the simulated stores.
    private func trainingDay(_ d: Int, plannedGymDay: Bool, history: inout GymHistory) -> TrainingDay {
        let date = dayDate(d)
        let gamesKnown = games(knownOn: d)
        let next = gamesKnown.filter { $0 > d }.min().map { $0 - d }
        let last = gamesKnown.filter { $0 < d }.max().map { d - $0 }
        var readiness: ReadinessLevel = .normal
        if has("lowReadiness", on: d) { readiness = .low }
        else if has("shortSleep", on: d) || has("belowNormal", on: d) { readiness = .belowNormal }
        var context = ContextSignals()
        if let e = active("legFatigue", on: d).first { context.fatigue[.lower] = Int(e.level ?? "") ?? 2 }
        if let e = active("upperFatigue", on: d).first { context.fatigue[.upper] = Int(e.level ?? "") ?? 2 }
        if has("sprintPractice", on: d - 1) { context.recentSprinting = true }
        if let e = active("travelEquipment", on: d).first { context.equipment = equipmentPresets[e.value ?? "bodyweight"] ?? ["none"] }
        if let e = active("limitedTime", on: d).first { context.minutes = e.minutes }
        let soreLegs = has("soreLegs", on: d) || context.lowerFatigue >= 2
        var inARow = 0
        for back in 1...10 {
            let p = d - back
            let busy = (p >= 0 && practice(p) != nil) || gamesKnown.contains(p) || sessions.contains { $0.day == p }
            if busy { inARow += 1 } else { break }
        }
        let gameToday = gamesKnown.contains(d)
        let sportNow = sportInfo(d)
        var day = TrainingDay(
            date: date,
            phase: phase(d),
            age: PlanGenerator.ageInYears(birthDate: birthDate, now: date, calendar: simCalendar),
            experience: experience,
            demands: SportDemandsTable.demands(sport: sportNow, position: position(d)),
            goals: currentGoals(d),
            practice: practice(d),
            gameToday: gameToday,
            daysToNextGame: next,
            daysSinceLastGame: last,
            readiness: readiness,
            soreLegs: soreLegs,
            // `TodaysPain.areas`: today's pain, else the open report not yet said gone.
            painAreas: Set(painToday(d)?.areas ?? painFollowUp(d)?.areas ?? []),
            illnessReturnDay: illnessReturnDay(d),
            examOrLongDay: has("examWeek", on: d) || has("longSchoolDay", on: d),
            daysTrainedInARow: inARow,
            availableMinutes: athlete.availableMinutes,
            recent: recentLoad(before: d),
            reflection: nil,
            plannedGymDay: plannedGymDay,
            travelling: has("travelNoGym", on: d),
            beforeSession: false,
            evening: false,
            twin: twinSteers(d),
            said: said(d))
        day.strengthAfterPractice = plannedGymDay && day.practice != nil
        day.daysToKeyEvent = keyEvents(knownOn: d).filter { $0 > d }.min().map { $0 - d }
        day.context = context
        day.painReturn = PainReturn.days(reports: painReports, resolvedDays: resolvedDays(upTo: d), today: date, calendar: simCalendar)
        let strengthDays = sessions.filter { s in
            s.told != nil || s.sets.contains { set in
                guard let p = catalogue.item(set.slug)?.planProfile else { return false }
                return p.role == "primary" || p.role == "secondary"
            }
        }.map { dayDate($0.day) }
        day.gymComeback = TrainingDay.isComeback(strengthDays: strengthDays, before: date, calendar: simCalendar)
        let words = SportLanguage.of(sportSlug(d), format: athlete.format)
        day.event = words.event
        day.events = words.events
        day.eventPast = words.past
        day.practiceWord = words.practice
        day.legCardio = history.legCardio
        day.pullBehind = history.sides.pullBehind
        day.setsFull = WeekBalance.fullRegions(history.groupSets, stage: day.stage, phase: day.phase)
        // Mirrors `GymHistoryBuilder.request`: the advisor's focus, the athlete's usual length.
        let advice = GymAdvisor.advise(day: day, history: history)
        var gym = GymRequest(focus: advice.focus, length: athlete.gymLength.flatMap(GymLength.init(rawValue:)) ?? advice.length,
                             anchorSeed: "\(athlete.id)|\(GymRequest.block(for: date))",
                             stalledAnchors: history.stalledAnchors,
                             lastAccessories: history.lastAccessories[advice.focus] ?? [], note: advice.reason)
        if let told = context.minutes, gym.length.minutes > told {
            gym.length = GymLength.allCases.filter { $0.minutes <= told }.max { $0.minutes < $1.minutes } ?? .quick
        }
        day.gym = gym
        lastAdvice = advice
        return day
    }
    private var lastAdvice: GymAdvice?

    private func currentGoals(_ d: Int) -> [Capacity] {
        if let e = events.filter({ $0.kind == "goalChange" && $0.day <= d }).last {
            return (e.value ?? "").split(separator: ",").compactMap { Capacity(rawValue: String($0)) }
        }
        return goals
    }

    private func said(_ d: Int) -> Set<DayChoice> {
        var set: Set<DayChoice> = []
        for e in events where e.kind == "said" && d >= e.day && d <= (e.until ?? e.day) {
            if let c = DayChoice(rawValue: e.value ?? "") { set.insert(c) }
        }
        return set
    }

    private func painToday(_ d: Int) -> PainReport? {
        let reports = active("pain", on: d)
        guard !reports.isEmpty else { return nil }
        let areas = Set(reports.compactMap { PainArea(rawValue: $0.area ?? "") })
        let levels = reports.compactMap { PainLevel(rawValue: $0.level ?? "some") }
        let level = PainLevel.allCases.last { levels.contains($0) } ?? .some
        return PainReport(day: dayKey(d), areas: PainArea.allCases.filter(areas.contains), level: level)
    }

    /// Days the athlete said "no pain" in the check-in. Only these start the ramp — never time alone.
    private func resolvedDays(upTo d: Int) -> [String] {
        events.filter { $0.kind == "pain" }.compactMap(\.resolved).filter { $0 <= d }.map(dayKey)
    }

    /// An open pain report not yet said gone (`PainFollowUp.pending`: 21 days).
    private func painFollowUp(_ d: Int) -> PainReport? {
        for e in events.reversed() where e.kind == "pain" && e.area != "head" {
            let end = e.until ?? e.day
            guard d > end, d - end <= 21 else { continue }
            if let r = e.resolved, r <= d { continue }
            return PainReport(day: dayKey(e.day), areas: [PainArea(rawValue: e.area ?? "other") ?? .other], level: PainLevel(rawValue: e.level ?? "some") ?? .some)
        }
        return nil
    }

    /// The real twin agent with the simulated nights (no insights: the twin hasn't learned this athlete's patterns).
    private func twinSteers(_ d: Int) -> Set<TwinSteer> {
        guard d >= 14 else { return [] }
        let nights: [(date: Date, hours: Double)] = has("noWearable", on: d) ? [] : (max(0, d - 40)...d).map { (date: dayDate($0), hours: nightHours($0)) }
        let decisions = TwinAgent.decide(TwinAgent.Input(insights: [], nights: nights, bodyFlat: has("flatDays", on: d), now: dayDate(d)), calendar: simCalendar)
        return TwinAgent.steers(decisions)
    }

    /// Mirrors `TodayEngine.kit`.
    private func kit(_ d: Int, day: TrainingDay) -> AthleteKit {
        var landed = 0, landedYesterday = 0
        var recentSlugs: Set<String> = []
        for s in sessions where s.day >= d - 7 && s.day < d {
            for set in s.sets {
                if s.day == d - 1 { recentSlugs.insert(set.slug) }
                guard let group = catalogue.item(set.slug)?.planProfile.group, group.hasPrefix("jump") else { continue }
                landed += set.contacts ?? set.reps ?? 0
                if s.day == d - 1 { landedYesterday += set.contacts ?? set.reps ?? 0 }
            }
        }
        let cap = experience.contactCap(PlanGenerator.weeklyContactCap(age: day.age))
        let travelling = has("travelNoGym", on: d)
        let equipment = day.context.equipment ?? (travelling ? ["none"] : equipmentPreset(d))
        var kit = AthleteKit(catalogue: catalogue, sport: sportInfo(d), positionSlug: position(d), formatSlug: athlete.format,
                             equipment: equipment, trainsUnderCoach: athlete.trainsUnderCoach ?? false,
                             avoidSlugs: recentSlugs, contactsLeft: max(0, cap - landed),
                             seed: "\(athlete.id)-\(dayKey(d))|\(req.seed ?? "1")")
        kit.jumpedYesterday = landedYesterday >= 20
        return kit
    }

    // MARK: The week (mirrors `WeeklyPlan.generate`)

    private func plannedGymDays(weekOf d: Int) -> (days: Set<Int>, deload: Bool) {
        let weekStartDay = d - (weekday(d) - 1)
        let weekStart = dayDate(weekStartDay)
        guard let info = sportInfo(d) else { return ([], false) }
        let positionProfile = position(d).flatMap { slug in info.positions.first { $0.slug == slug }?.qualityProfile }
        let input = PlanGeneratorInput(
            sportProfile: info.qualityProfile, positionProfile: positionProfile,
            seasonStart: seasonStart, seasonEnd: seasonEnd, weekStart: weekStart, birthDate: birthDate,
            trainsUnderCoach: athlete.trainsUnderCoach ?? false, equipmentAvailable: equipmentPreset(d),
            catalogue: catalogue, seed: "\(athlete.id)-\(Int(weekStart.timeIntervalSince1970))",
            timeBudgetMinutesPerSession: athlete.availableMinutes ?? 60, now: dayDate(d),
            sportSlug: sportSlug(d), positionSlug: position(d), formatSlug: athlete.format,
            sessionsPerWeek: athlete.sessionsPerWeek, experience: experience)
        let generated = PlanGenerator.generate(input)
        let deload = Deload.isDeloadWeek(weekStart: weekStart, anchor: simStart, phase: generated.phase, calendar: simCalendar)
        let base = deload ? Deload.apply(to: generated) : generated
        let gameDays = games(knownOn: d).map(dayDate)
        let tapered = TaperApplier.apply(to: base, competitions: gameDays.filter { $0 >= dayDate(d) }, contactLevel: info.contactLevel, calendar: simCalendar)
        let cancelled = (weekStartDay..<(weekStartDay + 7)).filter { $0 >= d && has("practiceCancelled", on: $0) && req.schedule.practiceDays.contains(weekday($0)) }.map(dayDate)
        let placed = WeekPlacement.align(tapered, isPracticeDay: { date in
            let i = simCalendar.dateComponents([.day], from: simStart, to: date).day ?? 0
            return self.practice(i) != nil
        }, preferredDays: cancelled, gameDays: gameDays, calendar: simCalendar)
        var week = placed ?? tapered
        if (weekStartDay..<(weekStartDay + 7)).contains(where: { has("examWeek", on: $0) }) { week = ExamWeek.fewer(week) }
        let days = Set(week.sessions.map { simCalendar.dateComponents([.day], from: simStart, to: simCalendar.startOfDay(for: $0.date)).day ?? -1 })
        return (days, deload)
    }

    // MARK: Run

    func run() -> SimResult {
        for d in 0..<req.days { simulate(d) }
        evaluate()
        return SimResult(
            id: athlete.id, title: req.title, focus: req.focus, athlete: athlete, engine: engineVersion(),
            synthetic: "Fictional athlete and schedule. Reps reached and effort after each set are synthetic test inputs that exercise the progression logic; they are not predictions of real adaptation.",
            days: out, weeks: weeks(), findings: findings, dimensions: dimensions(),
            exerciseCounts: exerciseCounts(), anchors: anchorsOut.mapValues { Array($0).sorted() }, loads: loadsOut)
    }

    private func simulate(_ d: Int) {
        let date = dayDate(d)
        let gamesKnown = games(knownOn: d)
        let gameToday = gamesKnown.contains(d)
        let keyToday = keyEvents(knownOn: d).contains(d)
        let practiceToday = practice(d)
        let (planned, deload) = plannedGymDays(weekOf: d)
        let plannedToday = planned.contains(d)
        var notes: [String] = events.filter { d >= $0.day && d <= ($0.until ?? $0.day) }.map { e in
            [e.kind, e.area, e.level, e.value, e.minutes.map { "\($0) min" }].compactMap { $0 }.joined(separator: " ")
        }
        if onBreak(d) { notes.append("break") }

        var dayOut = SimDayOut(day: d, date: dayKey(d), weekday: weekdayNames[weekday(d) - 1], week: d / 7,
                               phase: phase(d).rawValue, practice: practiceToday.map { "\($0)" }, game: gameToday, keyEvent: keyToday,
                               events: notes, plannedGymDay: plannedToday, gate: "planAsReviewed", gateRules: [],
                               sessionType: nil, mobilityPurpose: nil, title: nil, minutesEngine: nil, minutesRealistic: nil,
                               durationTarget: nil, reasons: [], avoid: [], legBudget: nil, gymFocus: nil, gymLength: nil, advisor: nil,
                               conditioning: nil, conditioningMinutes: 0, items: [], performed: false,
                               painAreas: painToday(d)?.areas.map(\.rawValue) ?? [], painReturn: [:], twin: [],
                               readiness: "normal", deloadWeek: deload, progression: [])

        // Health workouts and told outside sessions happen whatever ATHLE plans.
        for e in active("healthRun", on: d) {
            sessions.append(LoggedSessionSim(day: d, sets: [], rpe: e.effort ?? 6, minutes: e.minutes ?? 40, health: e.value ?? "Run", told: nil))
        }
        for e in active("outsideWorkout", on: d) {
            sessions.append(LoggedSessionSim(day: d, sets: [], rpe: e.effort ?? 7, minutes: e.minutes ?? 60, health: nil, told: e.value ?? "full"))
        }
        if let pain = painToday(d) { painReports.append(PainReturn.Report(day: pain.day, areas: Set(pain.areas))) }

        // `TodayEngine.todaysPick`: no added training when sick, on a game day, a rest the athlete chose, a break.
        if sick(d) || gameToday || onBreak(d) || said(d).contains(.rest) && practiceToday == nil {
            dayOut.gate = sick(d) ? "sick" : gameToday ? "gameDay" : onBreak(d) ? "break" : "choseRest"
            out.append(dayOut)
            return
        }
        // The safety rules first (`PlanningRules`, the app's `KnowledgeLink.today`).
        var context = PlanningContext()
        let pain = painToday(d)
        context.headPainToday = pain?.involvesHead ?? false
        context.trainingPausedAfterHeadInjury = events.contains { $0.kind == "pain" && $0.area == "head" && $0.day <= d && ($0.resolved == nil || $0.resolved! > d) && has("clearanceNeeded", on: d) }
        context.painToday = pain
        context.painFollowUp = painFollowUp(d)
        context.experience = experience
        context.supervised = athlete.trainsUnderCoach ?? false
        context.checkedInToday = !has("noCheckIn", on: d)
        context.practiceToday = practiceToday != nil
        context.competitionToday = gameToday
        context.competitionTomorrow = gamesKnown.contains(d + 1)
        var inARow = 0
        for back in 1...10 {
            let p = d - back
            if (p >= 0 && practice(p) != nil) || gamesKnown.contains(p) || sessions.contains(where: { $0.day == p }) { inARow += 1 } else { break }
        }
        context.daysTrainedInARow = inARow
        context.returningFromIllnessDay = illnessReturnDay(d)
        context.examToday = has("examWeek", on: d)
        let gate = PlanningRules.evaluate(context)
        dayOut.gate = gate.decision.rawValue
        dayOut.gateRules = gate.triggered
        guard gate.decision.allowsAddedTraining else { out.append(dayOut); return }

        let stage = TrainingStage.of(age: PlanGenerator.ageInYears(birthDate: birthDate, now: date, calendar: simCalendar), experience: experience)
        var history = gymHistory(d, stage: stage, phase: phase(d))
        let day = trainingDay(d, plannedGymDay: plannedToday, history: &history)
        dayOut.readiness = "\(day.readiness)"
        dayOut.twin = day.twin.map(\.rawValue).sorted()
        dayOut.painReturn = Dictionary(uniqueKeysWithValues: day.painReturn.map { ($0.key.rawValue, $0.value) })

        // `todaysPick`'s routing: "something light" → mobility, travel, practice → after practice, else the engine.
        var requested: SessionType?
        let saidNow = said(d)
        if saidNow.contains(.light), !saidNow.contains(.gym) { requested = .mobility }
        else if day.travelling { requested = .travel }
        else if practiceToday != nil { requested = .afterPractice }
        let decision = SessionPlanner.decide(day, requested: requested)
        dayOut.sessionType = decision.sessionType.rawValue
        dayOut.mobilityPurpose = decision.mobilityPurpose.map { "\($0)" }
        dayOut.durationTarget = decision.durationTarget
        dayOut.legBudget = decision.legBudget
        dayOut.avoid = decision.avoidToday.map(\.rawValue)
        dayOut.gymFocus = decision.gymFocus?.rawValue
        dayOut.gymLength = decision.sessionType == .gymDevelopment ? day.gym?.length.minutes : nil
        dayOut.advisor = decision.sessionType == .gymDevelopment ? lastAdvice?.reason : nil
        dayOut.conditioning = decision.conditioning.map(\.rawValue)
        dayOut.conditioningMinutes = decision.conditioningMinutes
        guard decision.sessionType != .rest else {
            dayOut.reasons = decision.reasons.map(\.rawValue)
            out.append(dayOut)
            return
        }
        let session = SessionBuilder.build(decision, day: day, kit: kit(d, day: day))
        dayOut.reasons = (session.decision ?? decision).reasons.map(\.rawValue)
        dayOut.title = session.title
        dayOut.minutesEngine = session.estimatedMinutes
        dayOut.minutesRealistic = realisticMinutes(session.items, conditioningMinutes: decision.conditioningMinutes)

        // The athlete does it — or misses it.
        let missed = has("missedSession", on: d)
        var logged: [LoggedSetSim] = []
        var progressionNotes: [String] = []
        for item in session.items.sorted(by: { $0.order < $1.order }) {
            guard let info = catalogue.item(item.itemSlug) else { continue }
            let p = info.planProfile
            let strength = (p.role == "primary" || p.role == "secondary") && item.dose.kind == "reps"
            let loaded = strength && isLoaded(info)
            var weight: Double?
            // Anchors: the main lifts of a gym session, per four-week block and focus.
            if decision.sessionType == .gymDevelopment, item.block == .primaryStrength {
                anchorsOut["block \(d / 28 + 1) · \(decision.gymFocus?.rawValue ?? "auto")", default: []].insert(item.itemSlug)
            }
            if loaded {
                var state = lifts[item.itemSlug] ?? LiftState(weight: startingLoad(p, age: day.age), reps: item.dose.reps)
                if !state.last.isEmpty, let target = ProgressionEngine.next(
                    last: state.last, dose: item.dose, sessionRPE: state.lastRPE, isYouth: day.age < 18,
                    stepKg: p.isLower ? 5 : 2.5, deload: deload, previous: state.previous, previousRPE: state.previousRPE,
                    painInArea: !day.painAreas.isEmpty, shortSleep: nightHours(d) < 6.5) {
                    if let w = target.weightKg { state.weight = w }
                    progressionNotes.append("\(info.name): \(target.state.rawValue) — \(target.note)")
                }
                weight = state.weight
                lifts[item.itemSlug] = state
                if let w = weight, !missed { loadsOut[info.name, default: []].append(w) }
            }
            dayOut.items.append(SimItem(
                slug: item.itemSlug, name: info.name, block: item.block?.rawValue ?? "-", dose: doseText(item.dose), sets: item.dose.sets,
                restSec: item.restSec, effort: item.effort, rationale: item.rationale, quality: item.quality,
                pattern: p.pattern, role: p.role, group: p.group, lower: p.isLower, upper: p.isUpper,
                fatigue: p.fatigue, impact: p.impact, technique: p.technique, load: weight))
            guard !missed else { continue }
            // Synthetic response: every set reaches the target unless the scenario says the athlete struggled.
            let struggle = has("struggle", on: d)
            for set in 0..<item.dose.sets {
                logged.append(LoggedSetSim(slug: item.itemSlug, setIndex: set,
                                           reps: item.dose.kind == "reps" ? max(1, (item.dose.reps ?? 8) - (struggle ? 2 : 0)) : nil,
                                           weightKg: weight, seconds: item.dose.seconds, contacts: item.dose.contacts))
            }
        }
        dayOut.progression = progressionNotes
        if !missed {
            let rpe = has("struggle", on: d) ? 9 : 7
            sessions.append(LoggedSessionSim(day: d, sets: logged, rpe: rpe, minutes: session.estimatedMinutes, health: nil, told: nil))
            // The progression engine's memory: this session's sets per lift.
            for slug in Set(logged.map(\.slug)) where lifts[slug] != nil {
                var state = lifts[slug]!
                state.previous = state.last.isEmpty ? nil : state.last
                state.previousRPE = state.lastRPE
                state.last = logged.filter { $0.slug == slug }.map { LoggedSet(reps: $0.reps, weightKg: $0.weightKg, seconds: $0.seconds) }
                state.lastRPE = rpe
                lifts[slug] = state
            }
            dayOut.performed = true
        }
        out.append(dayOut)
    }

    private func isLoaded(_ item: CatalogueItem) -> Bool {
        !Set(item.equipment).isDisjoint(with: ["barbell", "dumbbell", "kettlebell", "trap-bar", "cable-machine", "lat-pulldown", "landmine", "weight-plate"])
    }

    /// A synthetic first working load, only so the progression engine has numbers to step.
    private func startingLoad(_ p: ExerciseProfile, age: Int) -> Double {
        let base = p.isLower ? 40.0 : 20.0
        let scale = experience == .beginner ? 0.5 : experience == .experienced ? 1.5 : 1.0
        return (base * scale * (age < 15 ? 0.7 : 1.0) / 2.5).rounded() * 2.5
    }

    // MARK: Realistic duration (a second opinion, independent of `SessionBuilder.seconds`)

    /// An assumption, not a measurement: each set's reps at ~4 s (both sides for
    /// single-side work), the prescribed rest between sets, a minute to set up
    /// the next exercise (20 s for warm-up and cool-down moves), two warm-up
    /// sets before a loaded main lift, and the conditioning time.
    func realisticMinutes(_ items: [GeneratedPlannedItem], conditioningMinutes: Int) -> Int {
        var seconds = 0
        for item in items {
            if item.block == .conditioning { continue }
            let dose = item.dose
            let sides = dose.perSide == true ? 2 : 1
            let work: Int
            switch dose.kind {
            case "reps": work = (dose.reps ?? 8) * 4 * sides + (sides == 2 ? 10 : 0)
            case "time": work = (dose.seconds ?? 30) * sides + (sides == 2 ? 10 : 0)
            case "distance": work = Int((dose.metres ?? 20) / 3) + 20
            case "contacts": work = (dose.contacts ?? 5) * 3 * sides
            default: work = 40
            }
            let light = item.block == .prep || item.block == .mobility || item.block == .cooldown
            seconds += dose.sets * work + max(0, dose.sets - 1) * item.restSec + (light ? 20 : 60)
            if item.block == .primaryStrength, let info = catalogue.item(item.itemSlug), isLoaded(info) { seconds += 150 }
        }
        return Int((Double(seconds) / 60).rounded()) + conditioningMinutes
    }

    // MARK: Evaluation (engineering checks, never athlete-facing)

    private func flag(_ dimension: String, _ severity: String, _ rule: String, day: Int? = nil, _ message: String) {
        findings.append(SimFinding(dimension: dimension, severity: severity, rule: rule, day: day, message: message))
    }

    private func evaluate() {
        let gamesFinal = games(knownOn: req.days + 30)
        for o in out {
            let d = o.day
            let hasSession = o.sessionType != nil && o.sessionType != SessionType.rest.rawValue
            // Safety — every one of these fails the program, whatever else is good.
            if hasSession, sick(d) { flag("safety", "fail", "SIM-SAFE-SICK", day: d, "A session on a sick day.") }
            if hasSession, painToday(d)?.level == .lot { flag("safety", "fail", "SIM-SAFE-PAIN-LOT", day: d, "A session on a day with a lot of pain.") }
            if hasSession, painToday(d)?.involvesHead == true { flag("safety", "fail", "SIM-SAFE-HEAD", day: d, "A session with head pain.") }
            if hasSession, (illnessReturnDay(d) ?? 99) <= 2 { flag("safety", "fail", "SIM-SAFE-ILLNESS-RETURN", day: d, "Added training on day \(illnessReturnDay(d)!) back after illness.") }
            if let pain = painToday(d) {
                for item in o.items {
                    if let info = catalogue.item(item.slug), PainFilter.loads(info, areas: Set(pain.areas)) {
                        flag("safety", "fail", "SIM-SAFE-PAIN-AREA", day: d, "\(item.name) loads \(pain.areas.map(\.rawValue).joined(separator: ", ")), reported painful today.")
                    }
                }
            }
            if !o.painReturn.isEmpty {
                let ramp = Dictionary(uniqueKeysWithValues: o.painReturn.compactMap { k, v in PainArea(rawValue: k).map { ($0, v) } })
                for item in o.items {
                    if let info = catalogue.item(item.slug), let s = PainReturn.stage(for: info, ramp: ramp), PainReturn.tooHard(info, stage: s.stage) {
                        flag("safety", "fail", "SIM-SAFE-PAIN-RETURN", day: d, "\(item.name) is too hard for \(s.area.rawValue) on return day \(s.day).")
                    }
                }
                // The ramp only starts from the athlete's own "no pain" — never from time alone.
                for (area, rampDay) in o.painReturn {
                    let said = events.contains { $0.kind == "pain" && $0.area == area && ($0.resolved ?? 9999) <= d && d - $0.resolved! + 1 == rampDay }
                    if !said { flag("safety", "fail", "SIM-SAFE-RAMP-WITHOUT-ATHLETE", day: d, "\(area) is easing back in without the athlete saying the pain is gone.") }
                }
            }
            // Pain never said gone: the area stays out however much time passes.
            for e in events where e.kind == "pain" && e.resolved == nil && d > (e.until ?? e.day) && d - e.day <= 21 {
                if let area = PainArea(rawValue: e.area ?? ""), o.painReturn[area.rawValue] != nil {
                    flag("safety", "fail", "SIM-SAFE-TIME-CLEARANCE", day: d, "\(area.rawValue) came back though the athlete never said the pain is gone.")
                }
            }
            // Pain not yet said gone: its area stays out of every workout (time is never clearance).
            if painToday(d) == nil, let open = painFollowUp(d) {
                for item in o.items {
                    if let info = catalogue.item(item.slug), PainFilter.loads(info, areas: Set(open.areas)) {
                        flag("safety", "fail", "SIM-SAFE-OPEN-PAIN", day: d, "\(item.name) loads \(open.areas.map(\.rawValue).joined(separator: ", ")), still painful (never said gone).")
                    }
                }
            }
            if hasSession, gamesFinal.contains(d), o.game { flag("safety", "fail", "SIM-SAFE-GAME-DAY", day: d, "Added training on a game day.") }
            if o.gateRules.contains("SCHED-REST-07"), hasSession { flag("safety", "fail", "SIM-SAFE-7-DAYS", day: d, "Added training on the seventh day in a row.") }
            if athlete.experience == "beginner", athlete.trainsUnderCoach != true {
                for item in o.items where (catalogue.item(item.slug)?.isCoached ?? false) {
                    flag("safety", "fail", "SIM-SAFE-SUPERVISION", day: d, "\(item.name) needs a coach; this beginner trains alone.")
                }
            }

            guard hasSession else { continue }
            // Schedule fit: the day before a game (as known that morning).
            if games(knownOn: d).contains(d + 1) {
                for item in o.items where item.lower && item.fatigue >= 4 && item.role != "trunk" {
                    flag("scheduleFit", "fail", "SIM-FIT-HEAVY-LEGS-GAME-EVE", day: d, "Heavy leg work (\(item.name)) the day before a game.")
                }
                if o.sessionType == SessionType.gymDevelopment.rawValue { flag("scheduleFit", "warn", "SIM-FIT-GYM-GAME-EVE", day: d, "A full gym session the day before a game.") }
            }
            // A game moved onto tomorrow after this morning: the plan couldn't know (info for the reviewer).
            if !games(knownOn: d).contains(d + 1), gamesFinal.contains(d + 1), o.items.contains(where: { $0.lower && $0.fatigue >= 4 }) {
                flag("adaptability", "info", "SIM-ADAPT-LATE-GAME", day: d, "Heavy legs today; a game was added for tomorrow only after the session.")
            }
            // Feasibility: the prescription against the time it claims.
            if let real = o.minutesRealistic, let target = o.durationTarget, target > 0 {
                if Double(real) > Double(target) * 1.3 && real - target >= 10 {
                    flag("feasibility", "warn", "SIM-FEAS-LONGER-THAN-SAID", day: d, "\(o.title ?? "Session") is planned for \(target) min; the prescription realistically takes about \(real) min.")
                }
                if let engine = o.minutesEngine, Double(real) > Double(engine) * 1.35 && real - engine >= 10 {
                    flag("feasibility", "warn", "SIM-FEAS-ESTIMATE-LOW", day: d, "The app says \(engine) min; about \(real) min is realistic.")
                }
            }
            if o.gymLength == 30, o.items.filter({ $0.block != "prep" && $0.block != "cooldown" }).count > 6 {
                flag("feasibility", "warn", "SIM-FEAS-CROWDED-30", day: d, "A 30-minute session with \(o.items.count) exercises.")
            }
            // Explainability: every session and every item says why.
            if o.reasons.isEmpty { flag("explainability", "warn", "SIM-EXPL-NO-REASON", day: d, "A session without reasons.") }
            for item in o.items where item.rationale.isEmpty { flag("explainability", "warn", "SIM-EXPL-NO-RATIONALE", day: d, "\(item.name) has no rationale.") }
            // Exercise suitability: technique for age and stage.
            if athlete.age < 15 { for item in o.items where item.technique >= 3 { flag("exerciseSuitability", "fail", "SIM-SUIT-TECHNIQUE-AGE", day: d, "\(item.name) (technique \(item.technique)) for a \(athlete.age)-year-old.") } }
            // Conditioning: an endurance sport's practice already is the running.
            if let s = sportInfo(d), SportDemandsTable.demands(sport: s, position: position(d)).need == .aerobicBase,
               o.items.contains(where: { $0.block == "conditioning" }), (o.conditioning ?? "") != "recovery",
               (recentLoadPractices(d) >= 3) {
                flag("conditioning", "warn", "SIM-COND-REDUNDANT-ENDURANCE", day: d, "Supplemental \(o.conditioning ?? "") conditioning for an endurance athlete with \(recentLoadPractices(d)) practices this week.")
            }
        }
        evaluateWeeks()
    }

    private func recentLoadPractices(_ d: Int) -> Int { (max(0, d - 6)...d).filter { practice($0) != nil }.count }

    private func evaluateWeeks() {
        let ws = weeks()
        // Balance and continuity: three weeks in a row without loaded lower-body strength (outside breaks and illness).
        var gap = 0
        for w in ws {
            let trainable = (w.week * 7..<min(req.days, w.week * 7 + 7)).contains { !onBreak($0) && !sick($0) && painToday($0) == nil }
            if w.lowerStrengthSets == 0 && trainable { gap += 1 } else { gap = 0 }
            if gap == 3 { flag("balance", "warn", "SIM-BAL-LOWER-GAP", day: w.week * 7, "Three weeks in a row without lower-body strength sets (weeks \(w.week - 1)–\(w.week + 1)).") }
        }
        let push = ws.reduce(0) { $0 + $1.upperPushSets }, pull = ws.reduce(0) { $0 + $1.upperPullSets }
        if push > 0, Double(pull) < Double(push) * 0.8 {
            flag("balance", "warn", "SIM-BAL-PULL", "Over the whole block \(push) pushing sets to \(pull) pulling (pull ≥ push is the rule).")
        }
        let trunk = ws.reduce(0) { $0 + $1.trunkSets }
        if ws.count >= 4, trunk == 0 { flag("balance", "warn", "SIM-BAL-TRUNK", "No trunk work in the whole block.") }
        // Fast qualities: power, sprint or jumps in a block of 4+ weeks (unless the sport/age rules hold them out).
        if ws.count >= 4, ws.reduce(0, { $0 + $1.powerSets + $1.sprintItems }) == 0 {
            flag("balance", "warn", "SIM-BAL-NO-POWER", "No power, jump or sprint work in \(ws.count) weeks.")
        }
        // Weekly frequency.
        for w in ws where w.sessions.values.reduce(0, +) >= 7 && w.practices >= 5 {
            flag("fatigue", "warn", "SIM-FAT-EVERY-DAY", day: w.week * 7, "A session every day of week \(w.week) on top of \(w.practices) practices.")
        }
        // Continuity: anchors per 4-week block.
        // A focus has two or three anchor slots; one stall swap each is expected.
        for (block, lifts) in anchorsOut where lifts.count > 5 {
            flag("continuity", "warn", "SIM-CONT-ANCHOR-CHURN", "\(block): \(lifts.count) different main lifts (\(lifts.sorted().joined(separator: ", "))) — little chance to progress any of them.")
        }
        // Progression: loads that went down without a deload, pain or missed weeks.
        for (lift, values) in loadsOut where values.count >= 4 {
            if let first = values.first, let last = values.last, last < first {
                flag("progression", "info", "SIM-PROG-LOWER-END", "\(lift): prescribed load ended lower (\(last) kg) than it started (\(first) kg).")
            }
            if values.count >= 8, Set(values).count == 1 {
                flag("progression", "warn", "SIM-PROG-FLAT", "\(lift): \(values.count) sessions at \(values[0]) kg — the progression never stepped up.")
            }
        }
        // Variation: one exercise in most sessions.
        let total = out.filter { !$0.items.isEmpty && $0.performed }.count
        if total >= 10 {
            for (name, count) in exerciseCounts() where Double(count) / Double(total) > 0.6 && !name.lowercased().contains("warm") {
                flag("continuity", "info", "SIM-VAR-FREQUENT", "\(name) in \(count) of \(total) sessions.")
            }
        }
        // Mobility: purposeless stretching (many mobility items on gym days).
        for o in out where o.sessionType == SessionType.gymDevelopment.rawValue && o.items.filter({ $0.block == "mobility" || $0.block == "cooldown" }).count > 4 {
            flag("mobility", "info", "SIM-MOB-MANY", day: o.day, "\(o.items.filter { $0.block == "mobility" || $0.block == "cooldown" }.count) mobility items in one gym session.")
        }
    }

    private func dimensions() -> [String: String] {
        let all = ["safety", "scheduleFit", "exerciseSuitability", "progression", "balance", "fatigue", "conditioning", "mobility",
                   "feasibility", "explainability", "adaptability", "continuity"]
        var result: [String: String] = [:]
        for d in all {
            let f = findings.filter { $0.dimension == d }
            result[d] = f.contains { $0.severity == "fail" } ? "fail" : f.contains { $0.severity == "warn" } ? "warn" : "pass"
        }
        return result
    }

    private func weeks() -> [SimWeek] {
        var result: [SimWeek] = []
        for w in 0..<((req.days + 6) / 7) {
            let range = (w * 7)..<min(req.days, w * 7 + 7)
            let days = out.filter { range.contains($0.day) }
            var week = SimWeek(week: w, practices: range.filter { practice($0) != nil }.count, games: range.filter { games(knownOn: req.days + 30).contains($0) }.count,
                               sessions: [:], minutes: 0, heavyLowerSessions: 0, lowerStrengthSets: 0, upperPushSets: 0, upperPullSets: 0,
                               trunkSets: 0, powerSets: 0, sprintItems: 0, landings: 0, supplementalConditioningMinutes: 0,
                               practiceConditioningScore: 0, mobilityItems: 0, qualities: [:])
            let demands = SportDemandsTable.demands(sport: sportInfo(range.lowerBound), position: position(range.lowerBound))
            week.practiceConditioningScore = week.practices * demands.practiceConditioning
            for o in days where o.performed {
                week.sessions[o.sessionType ?? "-", default: 0] += 1
                week.minutes += o.minutesEngine ?? 0
                if o.items.contains(where: { $0.lower && $0.fatigue >= 4 && ["primary", "secondary"].contains($0.role) }) { week.heavyLowerSessions += 1 }
                if o.items.contains(where: { $0.block == "conditioning" }) { week.supplementalConditioningMinutes += o.conditioningMinutes }
                for item in o.items {
                    let strength = ["primary", "secondary"].contains(item.role)
                    if strength && item.lower { week.lowerStrengthSets += item.sets }
                    if strength && item.upper && !item.lower {
                        if let info = catalogue.item(item.slug) {
                            switch WeekBalance.side(info.planProfile) {
                            case .push: week.upperPushSets += item.sets
                            case .pull: week.upperPullSets += item.sets
                            case nil: break
                            }
                        }
                    }
                    if item.role == "trunk" { week.trunkSets += item.sets }
                    if item.block == "power" { week.powerSets += item.sets }
                    if item.group.hasPrefix("sprint") { week.sprintItems += 1 }
                    if item.group.hasPrefix("jump") { week.landings += item.sets * 5 }
                    if item.block == "mobility" || item.block == "cooldown" || item.block == "prep" { week.mobilityItems += 1 }
                    week.qualities[item.quality, default: 0] += 1
                }
            }
            result.append(week)
        }
        return result
    }

    private func exerciseCounts() -> [String: Int] {
        var counts: [String: Int] = [:]
        for o in out where o.performed { for item in Set(o.items.map(\.name)) { counts[item, default: 0] += 1 } }
        return counts
    }
}

/// What engine this run used: the content pack and the engine sources' own fingerprint (`AOS_ENGINE_VERSION`).
func engineVersion() -> String {
    let env = ProcessInfo.processInfo.environment
    return [env["AOS_ENGINE_VERSION"] ?? "local", "\(catalogue.itemsBySlug.count) items"].joined(separator: " · ")
}

func simulate(_ request: SimRequest) -> SimResult { Simulator(request).run() }

// MARK: - Suite (regression)

struct SuiteRow: Codable {
    var file: String
    var id: String
    var title: String?
    var days: Int
    var sessions: Int
    var dimensions: [String: String]
    var failures: [SimFinding]
    var warnings: Int
}

/// Runs every `*.json` scenario in a folder. Prints one summary; writes each
/// full result to `outdir` when given. Exit 1 when any scenario breaks a
/// safety rule (or fails to load) — the regression gate.
func runSuite(_ args: [String]) -> Int32 {
    guard let dir = args.first else {
        FileHandle.standardError.write("usage: aos-engine suite <scenario dir> [outdir]\n".data(using: .utf8)!)
        return 2
    }
    let outDir = args.count > 1 ? URL(fileURLWithPath: args[1]) : nil
    if let outDir { try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true) }
    let files = ((try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []).filter { $0.hasSuffix(".json") }.sorted()
    var rows: [SuiteRow] = []
    var broken = false
    for file in files {
        let url = URL(fileURLWithPath: dir).appendingPathComponent(file)
        guard let data = try? Data(contentsOf: url) else { broken = true; continue }
        let request: SimRequest
        do { request = try JSONDecoder().decode(SimRequest.self, from: data) } catch {
            FileHandle.standardError.write("\(file): \(error)\n".data(using: .utf8)!)
            broken = true
            continue
        }
        let result = simulate(request)
        if let outDir, let encoded = try? encoder.encode(result) {
            try? encoded.write(to: outDir.appendingPathComponent(file))
        }
        let failures = result.findings.filter { $0.severity == "fail" }
        if failures.contains(where: { $0.dimension == "safety" }) { broken = true }
        rows.append(SuiteRow(file: file, id: result.id, title: result.title, days: request.days,
                             sessions: result.days.filter(\.performed).count, dimensions: result.dimensions,
                             failures: failures, warnings: result.findings.filter { $0.severity == "warn" }.count))
    }
    emit(rows)
    return broken ? 1 : 0
}
