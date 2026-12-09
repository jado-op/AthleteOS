import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Easing an area back in after the athlete said their pain is gone
/// (`PainReturn`, roadmap #21): ten days, lighter first, only ever less load,
/// never a diagnosis, never the head.
final class PainReturnTests: XCTestCase {
    private static let catalogue: Catalogue = {
        let dist = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "content/dist")
        let fallback = URL(fileURLWithPath: ProcessInfo.processInfo.environment["AOS_CONTENT_DIST"] ?? "/root/fitness/content/dist")
        return CatalogueLoader.load(from: FileManager.default.fileExists(atPath: dist.path) ? dist : fallback)
    }()

    private let fullGym: Set<String> = ["dumbbell", "barbell", "rack", "bench", "pull-up-bar", "band", "box", "med-ball", "wall", "cones",
                                        "kettlebell", "weight-plate", "trap-bar", "low-bar", "step", "mini-band", "slider", "cable-machine",
                                        "lat-pulldown", "foam-roller", "jump-rope", "bumper-plates", "landmine", "hurdle", "ball", "stick", "partner"]
    private let date = Date(timeIntervalSince1970: 1_790_000_000)

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private func key(_ daysAgo: Int) -> String {
        PainReturn.key(calendar.date(byAdding: .day, value: -daysAgo, to: date) ?? date, calendar)
    }

    private func report(_ daysAgo: Int, _ areas: Set<PainArea>) -> PainReturn.Report {
        PainReturn.Report(day: key(daysAgo), areas: areas)
    }

    // MARK: Which areas, which day

    func testStages() {
        XCTAssertNil(PainReturn.stage(0))
        XCTAssertEqual(PainReturn.stage(1), .light)
        XCTAssertEqual(PainReturn.stage(3), .light)
        XCTAssertEqual(PainReturn.stage(4), .moderate)
        XCTAssertEqual(PainReturn.stage(7), .moderate)
        XCTAssertEqual(PainReturn.stage(8), .steady)
        XCTAssertEqual(PainReturn.stage(10), .steady)
        XCTAssertNil(PainReturn.stage(11))
    }

    func testTheDaySaidGoneIsDayOne() {
        let reports = [report(4, [.knee])]
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(0)], today: date, calendar: calendar), [.knee: 1])
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(1)], today: date, calendar: calendar), [.knee: 2])
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(9)], today: date, calendar: calendar), [:],
                       "a report after the day said gone isn't what it cleared")
        // Day 10 is the last; day 11 is back to normal.
        let old = [report(12, [.knee])]
        XCTAssertEqual(PainReturn.days(reports: old, resolvedDays: [key(9)], today: date, calendar: calendar), [.knee: 10])
        XCTAssertEqual(PainReturn.days(reports: old, resolvedDays: [key(10)], today: date, calendar: calendar), [:])
    }

    func testNoGoneNoRamp() {
        XCTAssertEqual(PainReturn.days(reports: [report(3, [.ankle])], resolvedDays: [], today: date, calendar: calendar), [:])
    }

    func testTheHeadAndSomewhereElseNeverRamp() {
        let reports = [report(3, [.head, .knee, .other])]
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(1)], today: date, calendar: calendar), [.knee: 2])
        XCTAssertEqual(PainReturn.days(reports: [report(3, [.head])], resolvedDays: [key(1)], today: date, calendar: calendar), [:])
    }

    func testOnlyTheFirstGoneStartsTheRamp() {
        // Every pain-free check-in is a "gone" day; only the first after the report clears it.
        let days = PainReturn.days(reports: [report(6, [.shoulder])], resolvedDays: [key(5), key(4), key(3), key(0)],
                                   today: date, calendar: calendar)
        XCTAssertEqual(days, [.shoulder: 6])
    }

    func testEveryOpenAreaRampsNotOnlyTheLatestReport() {
        let days = PainReturn.days(reports: [report(6, [.knee]), report(4, [.shoulder])], resolvedDays: [key(2)],
                                   today: date, calendar: calendar)
        XCTAssertEqual(days, [.knee: 3, .shoulder: 3])
    }

    func testNewPainInTheAreaGoesBackToThePainPath() {
        // Knee said gone 3 days ago, then it hurt again yesterday: no ramp, the pain path has it.
        let reports = [report(6, [.knee]), report(1, [.knee])]
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(3)], today: date, calendar: calendar), [:])
        // Said gone again today: a new ramp from day 1.
        XCTAssertEqual(PainReturn.days(reports: reports, resolvedDays: [key(3), key(0)], today: date, calendar: calendar), [.knee: 1])
        // Pain somewhere else doesn't end the knee's ramp.
        let other = [report(6, [.knee]), report(1, [.shoulder])]
        XCTAssertEqual(PainReturn.days(reports: other, resolvedDays: [key(3)], today: date, calendar: calendar), [.knee: 4])
    }

    func testReportsOlderThanTheFollowUpWindowDontRamp() {
        XCTAssertEqual(PainReturn.days(reports: [report(30, [.hip])], resolvedDays: [key(2)], today: date, calendar: calendar), [:])
    }

    // MARK: The session

    private func gymDay(_ ramp: [PainArea: Int], pain: Set<PainArea> = []) -> TrainingDay {
        var day = TrainingDay(date: date, phase: .offSeason, age: 17, experience: .experienced,
                              demands: SportDemandsTable.demands(sport: Self.catalogue.sportsBySlug["basketball"], position: "guard"),
                              painAreas: pain, plannedGymDay: true)
        day.painReturn = ramp
        return day
    }

    private func build(_ day: TrainingDay) -> (SessionDecision, GeneratedSession) {
        let decision = SessionPlanner.decide(day)
        let kit = AthleteKit(catalogue: Self.catalogue, sport: Self.catalogue.sportsBySlug["basketball"], positionSlug: "guard",
                             equipment: fullGym, seed: "test")
        return (decision, SessionBuilder.build(decision, day: day, kit: kit))
    }

    private let workBlocks: Set<SessionBlock> = [.primaryStrength, .secondaryStrength, .accessory, .power, .skill]

    func testLightDaysKeepHardWorkOffTheArea() {
        let (decision, session) = build(gymDay([.knee: 2]))
        XCTAssertTrue(decision.reasons.contains(.painReturn))
        XCTAssertTrue(decision.avoids(.highImpact))
        XCTAssertTrue(decision.avoids(.maxSprinting))
        XCTAssertFalse(session.items.isEmpty)
        for item in session.items {
            guard let catalogueItem = Self.catalogue.item(item.itemSlug), PainFilter.loads(catalogueItem, areas: [.knee]) else { continue }
            XCTAssertFalse(PainReturn.tooHard(catalogueItem, stage: .light), "\(item.itemSlug) is too hard for a knee on day 2")
            if workBlocks.contains(item.block ?? .prep) {
                XCTAssertLessThanOrEqual(item.dose.sets, 2, "\(item.itemSlug)")
                XCTAssertEqual(item.effort, "Easing your knee back in: stop each set with 4 or more reps left.")
            }
        }
        XCTAssertTrue(session.explanation?.summary.contains("Knee: day 2 of 10 easing back in after the pain cleared") ?? false,
                      session.explanation?.summary ?? "")
    }

    func testModerateDaysTakeOneSetOff() {
        let (_, session) = build(gymDay([.shoulder: 5]))
        let loaded = session.items.filter { item in
            guard workBlocks.contains(item.block ?? .prep), let catalogueItem = Self.catalogue.item(item.itemSlug) else { return false }
            return PainFilter.loads(catalogueItem, areas: [.shoulder])
        }
        XCTAssertFalse(loaded.isEmpty, "the shoulder trains again by day 5")
        for item in loaded {
            guard let catalogueItem = Self.catalogue.item(item.itemSlug) else { continue }
            XCTAssertFalse(PainReturn.tooHard(catalogueItem, stage: .moderate), item.itemSlug)
            XCTAssertEqual(item.effort, "Easing your shoulder back in: stop each set with 3–4 reps left, nothing all-out.")
            XCTAssertLessThanOrEqual(item.dose.sets, 3)
        }
    }

    func testTheRampOnlyEverTakesLoadAway() {
        let (_, plain) = build(gymDay([:]))
        let (_, eased) = build(gymDay([.knee: 1]))
        func kneeSets(_ s: GeneratedSession) -> Int {
            s.items.filter { item in
                guard let catalogueItem = Self.catalogue.item(item.itemSlug) else { return false }
                return workBlocks.contains(item.block ?? .prep) && PainFilter.loads(catalogueItem, areas: [.knee])
            }.reduce(0) { $0 + $1.dose.sets }
        }
        XCTAssertLessThan(kneeSets(eased), kneeSets(plain))
        XCTAssertLessThanOrEqual(eased.estimatedMinutes, plain.estimatedMinutes + 5)
    }

    func testAfterTenDaysNothingChanges() {
        let (plainDecision, plain) = build(gymDay([:]))
        let (decision, session) = build(gymDay([.knee: 11]))
        XCTAssertFalse(decision.reasons.contains(.painReturn))
        XCTAssertEqual(decision, plainDecision)
        XCTAssertEqual(session.items.map(\.itemSlug), plain.items.map(\.itemSlug))
    }

    func testPainTodayWinsOverTheRamp() {
        // Hurting again today: the area is out altogether, not eased.
        let day = gymDay([.knee: 3], pain: [.knee])
        XCTAssertTrue(day.easing.isEmpty)
        XCTAssertFalse(SessionPlanner.decide(day).reasons.contains(.painReturn))
    }

    func testTheAdvisorDoesntFocusOnAnAreaInItsLightDays() {
        // Legs long overdue, but a knee in its first days back: not a leg day yet.
        let history = GymHistory(daysSince: [.upper: 1])
        let knee = GymAdvisor.advise(day: gymDay([.knee: 2]), history: history)
        XCTAssertNotEqual(knee.focus, .lower)
        XCTAssertNotEqual(knee.focus, .full)
        XCTAssertEqual(knee.notToday[.lower], "Your knee is easing back in after the pain cleared")
        // Day 4 on: legs may be the focus again (the builder still keeps it moderate).
        XCTAssertNil(GymAdvisor.advise(day: gymDay([.knee: 4]), history: history).notToday[.lower])
        let shoulder = GymAdvisor.advise(day: gymDay([.shoulder: 1]), history: GymHistory(daysSince: [.lower: 1]))
        XCTAssertNotEqual(shoulder.focus, .upper)
        XCTAssertNotNil(shoulder.notToday[.upper])
    }

    func testTheHeadIsNeverEasedInTheEngine() {
        XCTAssertTrue(gymDay([.head: 2]).easing.isEmpty)
    }

    func testCopyIsCalmPrivateAndNeverADiagnosis() {
        for day in 1...10 {
            let line = PainReturn.line(area: .ankle, day: day) ?? ""
            XCTAssertTrue(line.hasPrefix("Ankle / foot: day \(day) of 10"), line)
            for word in ["injury", "injured", "sprain", "strain", "tear", "diagnos", "healed", "!"] {
                XCTAssertFalse(line.lowercased().contains(word), "\(word) in \(line)")
            }
        }
        XCTAssertNil(PainReturn.line(area: .ankle, day: 11))
        // Body words never reach the Lock Screen.
        XCTAssertNil(PlanExplanation.lockScreenBecause([.painReturn]))
        XCTAssertEqual(PlanExplanation.because([.painReturn]), "Easing back in after pain")
    }
}
