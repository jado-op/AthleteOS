import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The week behind the next gym session (owner, 2026-12-01): pulling catches up with pushing, a hard run or
/// game holds heavy legs without counting as leg strength, and hard sets per muscle stay under a ceiling.
final class WeekBalanceTests: XCTestCase {
    private static let catalogue: Catalogue = {
        let dist = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "content/dist")
        let fallback = URL(fileURLWithPath: ProcessInfo.processInfo.environment["AOS_CONTENT_DIST"] ?? "/root/fitness/content/dist")
        return CatalogueLoader.load(from: FileManager.default.fileExists(atPath: dist.path) ? dist : fallback)
    }()

    private static let items = catalogue.itemsBySlug.values.sorted { $0.slug < $1.slug }

    private let fullGym: Set<String> = ["dumbbell", "barbell", "rack", "bench", "pull-up-bar", "band", "box", "med-ball", "wall", "cones",
                                        "kettlebell", "weight-plate", "trap-bar", "low-bar", "step", "mini-band", "slider", "cable-machine",
                                        "lat-pulldown", "foam-roller", "jump-rope", "bumper-plates", "landmine", "hurdle", "ball", "stick", "partner"]
    private let date = Date(timeIntervalSince1970: 1_790_000_000)

    private func day(phase: SeasonPhase = .offSeason, gym: GymRequest? = nil) -> TrainingDay {
        var day = TrainingDay(date: date, phase: phase, age: 16, experience: .intermediate,
                              demands: SportDemandsTable.demands(sport: Self.catalogue.sportsBySlug["soccer"], position: nil),
                              plannedGymDay: true)
        day.gym = gym
        return day
    }

    private func build(_ day: TrainingDay) -> (SessionDecision, GeneratedSession) {
        let decision = SessionPlanner.decide(day, requested: .gymDevelopment)
        let kit = AthleteKit(catalogue: Self.catalogue, sport: Self.catalogue.sportsBySlug["soccer"], equipment: fullGym, seed: "week")
        return (decision, SessionBuilder.build(decision, day: day, kit: kit))
    }

    private func request(_ focus: GymFocus, _ length: GymLength) -> GymRequest {
        GymRequest(focus: focus, length: length, anchorSeed: "athlete|1")
    }

    private func profile(_ slug: String) -> ExerciseProfile? { Self.catalogue.item(slug)?.planProfile }

    // MARK: Push and pull

    func testExercisesSortIntoPushAndPull() {
        let push = Self.items.first { $0.planProfile.group == "push-horizontal" && $0.planProfile.role == "primary" }
        let pull = Self.items.first { $0.planProfile.group == "pull-horizontal" && $0.planProfile.role == "primary" }
        XCTAssertEqual(push.flatMap { WeekBalance.side($0.planProfile) }, .push)
        XCTAssertEqual(pull.flatMap { WeekBalance.side($0.planProfile) }, .pull)
        let squat = Self.items.first { $0.planProfile.group == "squat-bilateral" }
        XCTAssertNil(squat.flatMap { WeekBalance.side($0.planProfile) }, "legs are neither")
    }

    func testPullingIsBehindOnlyWhenClearlyBehind() {
        XCTAssertFalse(WeekBalance.Sides(push: 9, pull: 6).pullBehind, "a few sets either way is noise")
        XCTAssertTrue(WeekBalance.Sides(push: 14, pull: 6).pullBehind)
        XCTAssertTrue(WeekBalance.Sides(push: 6, pull: 0).pullBehind)
        XCTAssertFalse(WeekBalance.Sides(push: 20, pull: 14).pullBehind, "6 more, but not half as much again")
    }

    func testPushUpsCountAsPushingSets() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let today = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 15))!
        let log = PushUpLog(days: ["2026-12-01": 40, "2026-11-28": 100, "2026-11-20": 200, "2026-11-30": 5])
        let week = WeekBalance.pushUpWeek(log, today: today, calendar: calendar)
        XCTAssertEqual(week.map(\.daysAgo), [0, 3], "older than a week and under ten don't count")
        XCTAssertEqual(week.map(\.sets), [4, 10], "one set per ten")
    }

    func testPullingLeadsTheUpperSessionWhileBehind() {
        var behind = day(gym: request(.upper, .standard))
        behind.pullBehind = true
        let (decision, session) = build(behind)
        XCTAssertTrue(decision.reasons.contains(.weekPullBehind))
        let anchors = session.items.filter { $0.rationale.hasPrefix("Anchor") }.compactMap { profile($0.itemSlug) }
        XCTAssertEqual(anchors.first.flatMap(WeekBalance.side), .pull, "the row leads")
        XCTAssertEqual(anchors.filter { WeekBalance.side($0) == .pull }.count, 2, "a vertical pull joins as an anchor")

        var quick = day(gym: request(.upper, .quick))
        quick.pullBehind = true
        let quickAnchors = build(quick).1.items.filter { $0.rationale.hasPrefix("Anchor") }.compactMap { profile($0.itemSlug) }
        XCTAssertTrue(quickAnchors.allSatisfy { WeekBalance.side($0) == .pull }, "a quick session keeps the two pulls")

        let (_, usual) = build(day(gym: request(.upper, .standard)))
        let usualAnchors = usual.items.filter { $0.rationale.hasPrefix("Anchor") }.compactMap { profile($0.itemSlug) }
        XCTAssertEqual(usualAnchors.first.flatMap(WeekBalance.side), .push, "balanced weeks keep the usual order")
    }

    func testThePlannersOwnMixPullsWhileBehind() {
        var behind = day()
        behind.pullBehind = true
        behind.recent = RecentLoad(days: [DayLoad(daysAgo: 2, upperPattern: "pull")])
        XCTAssertEqual(SessionPlanner.decide(behind, requested: .gymDevelopment).upperPattern, "pull", "pulling again, not the usual alternation")
    }

    func testTheAdvisorSaysWhyPullingLeads() {
        var history = GymHistory(daysSince: [.upper: 4, .lower: 1, .core: 1])
        history.sides = WeekBalance.Sides(push: 18, pull: 4, pushUps: 12)
        let advice = GymAdvisor.advise(day: day(), history: history)
        XCTAssertEqual(advice.focus, .upper)
        XCTAssertTrue(advice.reason.contains("pulling first — 18 pushing sets this week with push-ups to 4 pulling"), advice.reason)
    }

    // MARK: Runs, rides and sport

    func testOnlyHardRunsAndRidesHoldTheLegs() {
        XCTAssertNil(WeekBalance.legBand(activity: "Run", minutes: 40, effort: 5), "an easy run doesn't")
        XCTAssertEqual(WeekBalance.legBand(activity: "Run", minutes: 40, effort: 7), .solid)
        XCTAssertEqual(WeekBalance.legBand(activity: "Run", minutes: 95, effort: 7), .veryHard, "a long, hard run")
        XCTAssertEqual(WeekBalance.legBand(activity: "Run", minutes: 95, effort: 5), .solid, "long counts, but easy isn't very hard")
        XCTAssertEqual(WeekBalance.legBand(activity: "Soccer", minutes: 95, effort: 8), .solid, "game day two is the twin's call")
        XCTAssertEqual(WeekBalance.legBand(activity: "Hike", minutes: 120, effort: 3), .light, "a slow hike: not the same day only")
        XCTAssertEqual(WeekBalance.legBand(activity: "Soccer", minutes: 60, effort: 8), .solid, "field sport brakes like running")
        XCTAssertEqual(WeekBalance.legBand(activity: "Ride", minutes: 60, effort: 8), .light, "cycling: not the same day")
        XCTAssertNil(WeekBalance.legBand(activity: "Swim", minutes: 60, effort: 9), "swimming doesn't load the legs like that")
        XCTAssertNil(WeekBalance.legBand(activity: "Strength training", minutes: 60, effort: 9), "a lift counts as a lift, not here")
        XCTAssertEqual(WorkoutTagging.recoveryDays(.lower, after: .solid), 2)
    }

    func testAHardRunHoldsHeavyLegsButNeverCountsAsLegDay() {
        var history = GymHistory(daysSince: [.upper: 1, .core: 1])
        history.legCardio = LegCardio(activity: "Run", daysAgo: 1, recoveryDays: 2)
        let advice = GymAdvisor.advise(day: day(), history: history)
        XCTAssertEqual(advice.notToday[.lower], "Your run yesterday was hard on the legs — ready tomorrow")
        XCTAssertNil(history.daysSince[.lower], "leg day stays as due as before")
        XCTAssertEqual(history.stillRecovering.first { $0.region == .lower }?.days, 1)

        history.legCardio = LegCardio(activity: "Run", daysAgo: 2, recoveryDays: 2)
        XCTAssertNil(GymAdvisor.advise(day: day(), history: history).notToday[.lower], "two days later: ready")
    }

    func testALegLiftExplainsItselfBeforeTheRun() {
        var history = GymHistory(daysSince: [.lower: 1, .upper: 3])
        history.legCardio = LegCardio(activity: "Run", daysAgo: 1, recoveryDays: 2)
        let advice = GymAdvisor.advise(day: day(), history: history)
        XCTAssertTrue(advice.notToday[.lower]?.hasPrefix("Legs trained yesterday") ?? false, advice.notToday[.lower] ?? "")
    }

    func testThePlannerKeepsLegsLightAfterAHardRun() {
        var after = day(gym: request(.lower, .standard))
        after.legCardio = LegCardio(activity: "Run", daysAgo: 0, recoveryDays: 2)
        let (decision, session) = build(after)
        XCTAssertTrue(decision.reasons.contains(.hardLegCardio))
        XCTAssertTrue(decision.avoids(.heavyLowerBody))
        XCTAssertTrue(decision.avoids(.highImpact))
        XCTAssertLessThanOrEqual(decision.legBudget, 1)
        XCTAssertEqual(session.title, "Legs, kept light")
        XCTAssertTrue(session.explanation?.parts.contains { $0.answer.contains("Your run today was hard on the legs") } ?? false)

        var done = after
        done.legCardio = LegCardio(activity: "Run", daysAgo: 2, recoveryDays: 2)
        XCTAssertFalse(SessionPlanner.decide(done, requested: .gymDevelopment).reasons.contains(.hardLegCardio))
    }

    // MARK: Hard sets per muscle

    func testTheCeilingFollowsStageAndSeason() {
        XCTAssertEqual(WeekBalance.ceiling(stage: .foundation, phase: .offSeason), 12)
        XCTAssertEqual(WeekBalance.ceiling(stage: .development, phase: .offSeason), 14)
        XCTAssertEqual(WeekBalance.ceiling(stage: .performance, phase: .offSeason), 18)
        XCTAssertEqual(WeekBalance.ceiling(stage: .performance, phase: .inSeason), 12, "in season the job is keeping")
    }

    func testABigWeekFillsTheRegion() {
        let squat = Self.items.first { $0.planProfile.group == "squat-bilateral" && $0.planProfile.role == "primary" }!
        let sets = Array(repeating: (daysAgo: 2, muscles: squat.muscles), count: 11)
        let groups = WeekBalance.groupSets(sets + [(daysAgo: 8, muscles: squat.muscles)])
        XCTAssertEqual(groups[.quads] ?? 0, 11, accuracy: 0.01, "last week's sets don't count")
        XCTAssertEqual(WeekBalance.fullRegions(groups, stage: .development, phase: .offSeason), [.lower], "11 + a session > 14")
        XCTAssertEqual(WeekBalance.fullRegions(groups, stage: .performance, phase: .offSeason), [], "18 has room")
        XCTAssertEqual(WeekBalance.fullest(.lower, in: groups)?.group, .quads)
    }

    func testAFullRegionKeepsTheAnchorsAndTrimsTheExtras() {
        let (_, usual) = build(day(gym: request(.lower, .standard)))
        var big = day(gym: request(.lower, .standard))
        big.setsFull = [.lower]
        let (decision, trimmed) = build(big)
        XCTAssertTrue(decision.reasons.contains(.weekSetsFull))
        let anchors = { (s: GeneratedSession) in s.items.filter { $0.rationale.hasPrefix("Anchor") }.map(\.itemSlug) }
        XCTAssertEqual(anchors(trimmed), anchors(usual), "the main lifts stay")
        let sets = { (s: GeneratedSession) in s.items.filter { [.secondaryStrength, .accessory, .primaryStrength].contains($0.block) }.reduce(0) { $0 + $1.dose.sets } }
        XCTAssertLessThan(sets(trimmed), sets(usual))
        XCTAssertLessThanOrEqual(trimmed.estimatedMinutes, usual.estimatedMinutes)
        // The sport's prevention work (soccer: Nordics) keeps its sets.
        let staple = { (s: GeneratedSession) in s.items.filter { self.profile($0.itemSlug)?.group == "hamstring-eccentric" }.map(\.dose.sets) }
        XCTAssertFalse(staple(trimmed).isEmpty)
        XCTAssertEqual(staple(trimmed).max(), staple(usual).max(), "fewer extras, but the staple keeps its sets")
    }

    func testTheAdvisorPrefersARegionWithRoom() {
        var history = GymHistory(daysSince: [.upper: 3, .lower: 4, .core: 1])
        XCTAssertTrue(GymAdvisor.advise(day: day(), history: history).focus.regions.contains(.lower), "legs are due")
        history.groupSets = [.quads: 12, .glutes: 10]
        let advice = GymAdvisor.advise(day: day(), history: history)
        XCTAssertNotEqual(advice.focus, .lower, advice.reason)
        XCTAssertNotEqual(advice.focus, .full, advice.reason)
    }
}
