import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Push-ups in the gym planner's load (owner, 2026-12-01): only a big day counts, and only ever as more rest.
final class PushUpLoadTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ d: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 15))!
    }

    func testSmallDaysChangeNothing() {
        let log = PushUpLog(days: ["2026-12-01": 90])
        XCTAssertNil(PushUpLoad.exposure(log, today: day(1), calendar: calendar), "90 spread through the day is practice")
    }

    func testABigDayHoldsTheUpperBody() {
        let log = PushUpLog(days: ["2026-11-30": 160])
        let push = PushUpLoad.exposure(log, today: day(1), calendar: calendar)
        XCTAssertEqual(push, PushUpLoad.Exposure(daysAgo: 1, count: 160))
        // No gym upper session in two weeks: upper body trained yesterday, 48 h.
        let merged = PushUpLoad.merge(daysSince: nil, recovery: 2, with: push!)
        XCTAssertEqual(merged.daysSince, 1)
        XCTAssertEqual(merged.recovery, 2)
    }

    func testAUsualDayIsNotHardButASpikeIs() {
        var days: [String: Int] = [:]
        for d in 1...20 { days[String(format: "2026-11-%02d", d)] = 120 }
        days["2026-11-30"] = 130            // their usual: no extra rest
        var log = PushUpLog(days: days)
        XCTAssertEqual(PushUpLoad.usual(log, before: day(1), calendar: calendar), 120)
        XCTAssertNil(PushUpLoad.exposure(log, today: day(1), calendar: calendar))
        log.days["2026-12-01"] = 190         // 1.5× their usual
        XCTAssertEqual(PushUpLoad.exposure(log, today: day(1), calendar: calendar)?.count, 190)
        XCTAssertTrue(PushUpLoad.isHard(count: 200, usual: 180), "200+ is always a hard day")
    }

    func testOnlyEverAddsRest() {
        let push = PushUpLoad.Exposure(daysAgo: 0, count: 150)
        // Gym upper session today with a longer rated rest (3 days): push-ups never shorten it.
        let merged = PushUpLoad.merge(daysSince: 0, recovery: 3, with: push)
        XCTAssertEqual(merged.daysSince, 0)
        XCTAssertEqual(merged.recovery, 3)
        // Gym upper 5 days ago (ready), push-ups today: rest starts today.
        let later = PushUpLoad.merge(daysSince: 5, recovery: 2, with: push)
        XCTAssertEqual(later.daysSince, 0)
        XCTAssertEqual(later.recovery, 2)
        // An older push-up day never moves a newer session's clock back.
        let older = PushUpLoad.merge(daysSince: 0, recovery: 2, with: PushUpLoad.Exposure(daysAgo: 2, count: 150))
        XCTAssertEqual(older.daysSince, 0)
        XCTAssertEqual(older.recovery, 2)
    }

    func testTheAdvisorNamesThePushUps() {
        var history = GymHistory(daysSince: [.lower: 4, .core: 4])
        history.daysSince[.upper] = 1
        history.recoveryOverride[.upper] = 2
        history.pushUps = PushUpLoad.Exposure(daysAgo: 1, count: 160)
        XCTAssertTrue(history.upperHeldByPushUps)
        // A gym upper session yesterday holds it anyway: the reason stays the gym session.
        history.gymUpperDaysSince = 1
        history.gymUpperRecovery = 2
        XCTAssertFalse(history.upperHeldByPushUps)
    }
}

/// Push-ups done in a workout go into the counter (owner, 2026-12-01), and leave it again on Undo.
final class WorkoutPushUpTests: XCTestCase {
    func testOnlyRealPushUpSetsCount() {
        XCTAssertEqual(PushUpLog.workoutReps(slug: "push-up", reps: 12, setIndex: 0), 12)
        XCTAssertEqual(PushUpLog.workoutReps(slug: "incline-push-up", reps: 15, setIndex: 2), 15)
        XCTAssertNil(PushUpLog.workoutReps(slug: "push-up-plus", reps: 12, setIndex: 0), "a shoulder-blade drill")
        XCTAssertNil(PushUpLog.workoutReps(slug: "push-up-isometric", reps: nil, setIndex: 0), "a hold has no reps")
        XCTAssertNil(PushUpLog.workoutReps(slug: "push-up", reps: 0, setIndex: 0))
        XCTAssertNil(PushUpLog.workoutReps(slug: "bench-press", reps: 8, setIndex: 0))
    }

    func testAWorkoutSetGoesInOnceAndUndoTakesItBack() {
        let defaults = UserDefaults(suiteName: "WorkoutPushUpTests")!
        defaults.removePersistentDomain(forName: "WorkoutPushUpTests")
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 17))!
        var log = PushUpLog(days: ["2026-12-01": 30])
        PushUpStore.save(log, defaults)
        PushUpStore.addWorkoutSet(id: "a", slug: "push-up", reps: 12, setIndex: 0, date: date, defaults, calendar: calendar)
        PushUpStore.addWorkoutSet(id: "a", slug: "push-up", reps: 12, setIndex: 0, date: date, defaults, calendar: calendar)
        log = PushUpStore.load(defaults)
        XCTAssertEqual(log.count(on: "2026-12-01"), 42, "once, however often it's saved")
        PushUpStore.removeWorkoutSet(id: "a", defaults)
        XCTAssertEqual(PushUpStore.load(defaults).count(on: "2026-12-01"), 30, "Undo takes exactly those back")
        XCTAssertTrue(PushUpStore.workoutSets(defaults).isEmpty)
    }
}
