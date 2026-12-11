import Foundation

// The developer portal's window into the app's real workout engine (owner,
// 2026-12-03). The app's Foundation-only sources are compiled into this
// program unchanged (tools/engine-sources.sh), so a scenario gives the same
// decision and the same session the app would.
//
//   aos-engine meta            -> sports, choices and the scenario matrix (JSON)
//   aos-engine plan < req.json -> decision, explanation, session (JSON)
//   aos-engine simulate < sim.json -> a whole simulated block, day by day (Simulation.swift)
//   aos-engine suite <dir> [outdir] -> every scenario in <dir>; summary JSON, exit 1 on a safety failure
//
// AOS_CONTENT_DIST points at the built content packs (content/dist).

// MARK: - Catalogue

let distPath = ProcessInfo.processInfo.environment["AOS_CONTENT_DIST"] ?? "content/dist"
let catalogue = CatalogueLoader.load(from: URL(fileURLWithPath: distPath))
let fixedDate = Date(timeIntervalSince1970: 1_790_000_000)

let equipmentPresets: [String: Set<String>] = [
    "fullGym": ["dumbbell", "barbell", "rack", "bench", "pull-up-bar", "band", "box", "med-ball", "wall", "cones",
                "kettlebell", "weight-plate", "trap-bar", "low-bar", "step", "mini-band", "slider", "cable-machine",
                "lat-pulldown", "foam-roller", "jump-rope", "bumper-plates", "landmine", "hurdle", "ball", "stick", "partner"],
    "home": ["dumbbell", "band", "mini-band", "jump-rope", "wall", "step", "foam-roller", "ball"],
    "bodyweight": ["wall"],
]

// MARK: - Request

struct RecentDay: Codable {
    var daysAgo: Int
    var practice: String?
    var game: Bool?
    var heavyLower: Bool?
    var lowerPattern: String?
    var upperPattern: String?
    var conditioningMinutes: Int?
    var capacities: [String]?
    var sessionType: String?
}

struct Scenario: Codable {
    var sport: String
    var position: String?
    var format: String?
    var age: Int?
    var experience: String?
    var phase: String?
    var goals: [String]?
    var practice: String?            // light | normal | hard | nil
    var gameToday: Bool?
    var daysToNextGame: Int?
    var daysSinceLastGame: Int?
    var daysToKeyEvent: Int?
    var readiness: String?           // low | belowNormal | normal | good
    var soreLegs: Bool?
    var painAreas: [String]?
    var illnessReturnDay: Int?
    var painReturnArea: String?      // a PainArea easing back in after pain (PainReturn)
    var painReturnDay: Int?          // its ramp day 1…10
    var examOrLongDay: Bool?
    var daysTrainedInARow: Int?
    var availableMinutes: Int?
    var plannedGymDay: Bool?
    var travelling: Bool?
    var beforeSession: Bool?
    var evening: Bool?
    var twin: [String]?
    var said: [String]?
    var reflectionDayFelt: Int?
    var reflectionBodyFelt: Int?
    var recent: [RecentDay]?
    var requested: String?           // a SessionType, or nil for the engine's choice
    var gymFocus: String?            // auto | upper | lower | core | full
    var gymLength: Int?              // 30 | 60 | 90, nil: the advisor's
    var lowerDaysAgo: Int?           // gym history for the advisor
    var upperDaysAgo: Int?
    var coreDaysAgo: Int?
    var equipment: String?           // fullGym | home | bodyweight
    var contactsLeft: Int?
    var jumpedYesterday: Bool?
    var trainsUnderCoach: Bool?
    var seed: String?
}

func practiceIntensity(_ value: String?) -> PracticeIntensity? {
    switch value {
    case "light": .light
    case "normal": .normal
    case "hard": .hard
    default: nil
    }
}

func readinessLevel(_ value: String?) -> ReadinessLevel {
    switch value {
    case "low": .low
    case "belowNormal": .belowNormal
    case "good": .good
    default: .normal
    }
}

func trainingDay(_ s: Scenario) -> TrainingDay {
    let sport = catalogue.sportsBySlug[s.sport] ?? allSportsBySlug[s.sport]
    let recent = RecentLoad(days: (s.recent ?? []).map { r in
        DayLoad(daysAgo: r.daysAgo, practice: practiceIntensity(r.practice), game: r.game ?? false,
                capacities: (r.capacities ?? []).compactMap(Capacity.init(rawValue:)),
                lowerPattern: r.lowerPattern, upperPattern: r.upperPattern, heavyLower: r.heavyLower ?? false,
                conditioningMinutes: r.conditioningMinutes ?? 0, sessionType: r.sessionType.flatMap(SessionType.init(rawValue:)))
    })
    let reflection: ReflectionSignal? = (s.reflectionDayFelt == nil && s.reflectionBodyFelt == nil)
        ? nil : ReflectionSignal(dayFelt: s.reflectionDayFelt, bodyFelt: s.reflectionBodyFelt)
    var day = TrainingDay(
        date: fixedDate,
        phase: s.phase.flatMap(SeasonPhase.init(rawValue:)) ?? .inSeason,
        age: s.age ?? 16,
        experience: s.experience.flatMap(TrainingExperience.init(rawValue:)) ?? .intermediate,
        demands: SportDemandsTable.demands(sport: sport, position: s.position),
        goals: (s.goals ?? []).compactMap(Capacity.init(rawValue:)),
        practice: practiceIntensity(s.practice),
        gameToday: s.gameToday ?? false,
        daysToNextGame: s.daysToNextGame,
        daysSinceLastGame: s.daysSinceLastGame,
        readiness: readinessLevel(s.readiness),
        soreLegs: s.soreLegs ?? false,
        painAreas: Set((s.painAreas ?? []).compactMap(PainArea.init(rawValue:))),
        illnessReturnDay: s.illnessReturnDay,
        examOrLongDay: s.examOrLongDay ?? false,
        daysTrainedInARow: s.daysTrainedInARow ?? 0,
        availableMinutes: s.availableMinutes,
        recent: recent,
        reflection: reflection,
        plannedGymDay: s.plannedGymDay ?? true,
        travelling: s.travelling ?? false,
        beforeSession: s.beforeSession ?? false,
        evening: s.evening ?? false,
        twin: Set((s.twin ?? []).compactMap(TwinSteer.init(rawValue:))),
        said: Set((s.said ?? []).compactMap(DayChoice.init(rawValue:))))
    day.daysToKeyEvent = s.daysToKeyEvent
    if let area = s.painReturnArea.flatMap(PainArea.init(rawValue:)), let rampDay = s.painReturnDay {
        day.painReturn = [area: rampDay]
    }
    return day
}

// MARK: - Response

struct ItemOut: Codable {
    var slug: String
    var name: String
    var block: String?
    var blockTitle: String?
    var dose: String
    var restSec: Int
    var effort: String?
    var rationale: String
    var quality: String
    var muscles: [String]
    var venue: String?
}

struct AdviceOut: Codable {
    var focus: String
    var length: Int
    var reason: String
    var notToday: [String: String]
    var chosenFocus: String
    var chosenLength: Int
}

struct PlanOut: Codable {
    var stage: String
    var decision: SessionDecision
    var sessionTypeTitle: String
    var reasons: [[String: String]]
    var avoid: [[String: String]]
    var gym: AdviceOut?
    var title: String?
    var minutes: Int?
    var summary: String?
    var explanation: [PlanExplanation.Part]
    var items: [ItemOut]
}

func doseText(_ d: Dose) -> String {
    var amount: String
    switch d.kind {
    case "time": amount = "\(d.seconds ?? 0) s"
    case "distance": amount = "\(Int(d.metres ?? 0)) m"
    case "contacts": amount = "\(d.contacts ?? 0) contacts"
    default: amount = "\(d.reps ?? 0) reps"
    }
    if d.perSide == true { amount += " each side" }
    var text = d.sets > 1 ? "\(d.sets) × \(amount)" : amount
    if let load = d.load, !load.isEmpty { text += " · \(load)" }
    if let tempo = d.tempo, !tempo.isEmpty { text += " · tempo \(tempo)" }
    return text
}

func plan(_ s: Scenario) -> PlanOut {
    var day = trainingDay(s)
    let sport = catalogue.sportsBySlug[s.sport] ?? allSportsBySlug[s.sport]

    // Gym: the athlete's pick, or the advisor's - as the app does every day.
    var daysSince: [GymRegion: Int] = [:]
    if let v = s.lowerDaysAgo { daysSince[.lower] = v }
    if let v = s.upperDaysAgo { daysSince[.upper] = v }
    if let v = s.coreDaysAgo { daysSince[.core] = v }
    let advice = GymAdvisor.advise(day: day, history: GymHistory(daysSince: daysSince))
    let picked = s.gymFocus.flatMap(GymFocus.init(rawValue:)) ?? .auto
    let focus = picked == .auto ? advice.focus : picked
    let length = s.gymLength.flatMap(GymLength.init(rawValue:)) ?? advice.length
    day.gym = GymRequest(focus: focus, length: length, anchorSeed: "devportal|\(s.seed ?? "1")",
                         note: focus == advice.focus ? advice.reason : nil)

    let decision = SessionPlanner.decide(day, requested: s.requested.flatMap(SessionType.init(rawValue:)))
    let kit = AthleteKit(catalogue: catalogue, sport: sport, positionSlug: s.position, formatSlug: s.format,
                         equipment: equipmentPresets[s.equipment ?? "fullGym"] ?? equipmentPresets["fullGym"]!,
                         trainsUnderCoach: s.trainsUnderCoach ?? false, contactsLeft: s.contactsLeft ?? 100,
                         seed: "devportal|\(s.seed ?? "1")")
    var mutableKit = kit
    mutableKit.jumpedYesterday = s.jumpedYesterday ?? false
    let session: GeneratedSession? = decision.sessionType == .rest ? nil : SessionBuilder.build(decision, day: day, kit: mutableKit)

    let items = (session?.items ?? []).sorted { $0.order < $1.order }.map { item -> ItemOut in
        let info = catalogue.item(item.itemSlug)
        return ItemOut(slug: item.itemSlug, name: info?.name ?? item.itemSlug, block: item.block?.rawValue,
                       blockTitle: item.block?.title, dose: doseText(item.dose), restSec: item.restSec,
                       effort: item.effort, rationale: item.rationale, quality: item.quality,
                       muscles: info.map { Array($0.muscles.filter { $0.value >= 0.5 }.keys).sorted() } ?? [],
                       venue: info.map { "\($0.venue)" })
    }
    return PlanOut(
        stage: day.stage.rawValue,
        decision: decision,
        sessionTypeTitle: decision.sessionType.title,
        reasons: decision.reasons.map { ["code": $0.rawValue, "text": String(describing: $0)] },
        avoid: decision.avoidToday.map { ["code": $0.rawValue, "text": $0.phrase] },
        gym: AdviceOut(focus: advice.focus.rawValue, length: advice.length.rawValue, reason: advice.reason,
                       notToday: Dictionary(uniqueKeysWithValues: advice.notToday.map { ($0.key.rawValue, $0.value) }),
                       chosenFocus: focus.rawValue, chosenLength: length.rawValue),
        title: session?.title, minutes: session?.estimatedMinutes,
        summary: session?.explanation?.summary,
        explanation: session?.explanation?.parts ?? [],
        items: items)
}

// MARK: - Meta

struct SportOut: Codable {
    var slug: String
    var name: String
    var featured: Bool
    var season: String
    var contactLevel: String
    var typicalSessionLength: Int
    var typicalWeeklyGames: Int
    var positions: [[String: String]]
    var formats: [[String: String]]
    var commonLoadAreas: [String]
    var practiceConditioning: Int
    var practiceLegLoad: Int
    var conditioningNeed: String
    var weeklyConditioningWithoutPractice: Int
    var weights: [String: Double]
    var drills: Int
    var exercisesThatFit: Int
}

struct MatrixCell: Codable {
    var scenario: String
    var sessionType: String
    var title: String?
    var minutes: Int?
    var exercises: [String]
    var reasons: [String]
}

struct MetaOut: Codable {
    var counts: [String: Int]
    var choices: [String: [String]]
    var sports: [SportOut]
    var matrixScenarios: [[String: String]]
    var matrix: [String: [MatrixCell]]
}

let archetypes: [(id: String, title: String, scenario: (String) -> Scenario)] = [
    ("offseason-gym", "Off-season, no practice, gym day", { Scenario(sport: $0, phase: "OFF_SEASON") }),
    ("preseason-gym", "Pre-season, no practice", { Scenario(sport: $0, phase: "PRE_SEASON") }),
    ("inseason-after-practice", "In season, after a normal practice", { Scenario(sport: $0, phase: "IN_SEASON", practice: "normal", daysToNextGame: 3) }),
    ("game-eve", "In season, game tomorrow", { Scenario(sport: $0, phase: "IN_SEASON", daysToNextGame: 1) }),
    ("day-after-game", "Day after a game", { Scenario(sport: $0, phase: "IN_SEASON", daysToNextGame: 6, daysSinceLastGame: 1) }),
    ("tired", "Low readiness, sore legs", { Scenario(sport: $0, phase: "IN_SEASON", readiness: "low", soreLegs: true) }),
]

func meta() -> MetaOut {
    let sports = Array(catalogue.sportsBySlug.values).sorted { ($0.featured ?? false) != ($1.featured ?? false) ? ($0.featured ?? false) : $0.name < $1.name }
    let sportOut = sports.map { sport -> SportOut in
        let demands = SportDemandsTable.demands(sport: sport, position: nil)
        let fitting = catalogue.itemsBySlug.values.filter { $0.fits(sport: sport.slug, position: nil) }
        return SportOut(
            slug: sport.slug, name: sport.name, featured: sport.featured ?? false, season: sport.season,
            contactLevel: sport.contactLevel, typicalSessionLength: sport.typicalSessionLength,
            typicalWeeklyGames: sport.typicalWeeklyGames,
            positions: sport.positions.map { ["slug": $0.slug, "name": $0.name] },
            formats: sport.formatList.map { ["slug": $0.slug, "name": $0.name] },
            commonLoadAreas: sport.commonLoadAreas,
            practiceConditioning: demands.practiceConditioning, practiceLegLoad: demands.practiceLegLoad,
            conditioningNeed: demands.need.rawValue, weeklyConditioningWithoutPractice: demands.weeklyMinutesWithoutPractice,
            weights: Dictionary(uniqueKeysWithValues: demands.weights.map { ($0.key.rawValue, ($0.value * 100).rounded() / 100) }),
            drills: fitting.filter { $0.itemSportSlug == sport.slug }.count,
            exercisesThatFit: fitting.count)
    }
    var matrix: [String: [MatrixCell]] = [:]
    for sport in sports where sport.featured == true {
        matrix[sport.slug] = archetypes.map { archetype in
            let out = plan(archetype.scenario(sport.slug))
            return MatrixCell(scenario: archetype.id, sessionType: out.decision.sessionType.rawValue, title: out.title,
                              minutes: out.minutes, exercises: out.items.map(\.name), reasons: out.reasons.compactMap { $0["code"] })
        }
    }
    return MetaOut(
        counts: ["sports": catalogue.sportsBySlug.count, "featuredSports": sports.filter { $0.featured == true }.count,
                 "items": catalogue.itemsBySlug.count],
        choices: [
            "phase": SeasonPhase.allCases.map(\.rawValue),
            "experience": TrainingExperience.allCases.map(\.rawValue),
            "capacity": Capacity.allCases.map(\.rawValue),
            "sessionType": SessionType.allCases.map(\.rawValue),
            "painArea": PainArea.allCases.map(\.rawValue),
            "dayChoice": DayChoice.allCases.map(\.rawValue),
            "twinSteer": TwinSteer.allCases.map(\.rawValue),
            "gymFocus": GymFocus.allCases.map(\.rawValue),
            "gymLength": GymLength.allCases.map { String($0.rawValue) },
            "planReason": PlanReason.allCases.map(\.rawValue),
            "avoidToday": AvoidToday.allCases.map(\.rawValue),
            "readiness": ["low", "belowNormal", "normal", "good"],
            "practice": ["light", "normal", "hard"],
            "equipment": ["fullGym", "home", "bodyweight"],
        ],
        sports: sportOut,
        matrixScenarios: archetypes.map { ["id": $0.id, "title": $0.title] },
        matrix: matrix)
}

// MARK: - Main

let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys]

func emit<T: Encodable>(_ value: T) {
    if let data = try? encoder.encode(value) { FileHandle.standardOutput.write(data) }
}

let command = CommandLine.arguments.dropFirst().first ?? "plan"
if catalogue.itemsBySlug.isEmpty {
    FileHandle.standardError.write("No content packs at \(distPath)\n".data(using: .utf8)!)
    exit(2)
}
switch command {
case "meta":
    emit(meta())
case "simulate":
    let input = FileHandle.standardInput.readDataToEndOfFile()
    do {
        emit(simulate(try JSONDecoder().decode(SimRequest.self, from: input)))
    } catch {
        FileHandle.standardError.write("Bad simulation: \(error)\n".data(using: .utf8)!)
        exit(1)
    }
case "suite":
    exit(runSuite(Array(CommandLine.arguments.dropFirst(2))))
default:
    let input = FileHandle.standardInput.readDataToEndOfFile()
    do {
        let scenario = try JSONDecoder().decode(Scenario.self, from: input)
        emit(plan(scenario))
    } catch {
        FileHandle.standardError.write("Bad scenario: \(error)\n".data(using: .utf8)!)
        exit(1)
    }
}
