import XCTest
#if canImport(Engine)
@testable import Engine
#endif

final class LiveSetTests: XCTestCase {
    func testWeightRowOnlyForLoadedRepsWork() {
        XCTAssertTrue(LiveSet.showsWeight(kind: "reps", load: "moderate", equipment: ["barbell", "rack"], weightKg: 0))
        XCTAssertTrue(LiveSet.showsWeight(kind: "reps", load: nil, equipment: ["dumbbell"], weightKg: 0))
        XCTAssertTrue(LiveSet.showsWeight(kind: "reps", load: "light", equipment: ["none"], weightKg: 0))
        // Bodyweight, bands and stretches: no weight row.
        XCTAssertFalse(LiveSet.showsWeight(kind: "reps", load: "bodyweight", equipment: ["none"], weightKg: 0))
        XCTAssertFalse(LiveSet.showsWeight(kind: "reps", load: "light band", equipment: ["band"], weightKg: 0))
        XCTAssertFalse(LiveSet.showsWeight(kind: "reps", load: "assisted", equipment: ["pull-up-bar"], weightKg: 0))
        XCTAssertFalse(LiveSet.showsWeight(kind: "time", load: "moderate", equipment: ["dumbbell"], weightKg: 0))
        // A weight logged before always shows (a weighted pull-up).
        XCTAssertTrue(LiveSet.showsWeight(kind: "reps", load: "bodyweight", equipment: ["pull-up-bar"], weightKg: 10))
    }

    func testRingOnlyWithSeveralSets() {
        XCTAssertFalse(LiveSet.showsRing(sets: 1))
        XCTAssertTrue(LiveSet.showsRing(sets: 3))
    }

    func testValuesLine() {
        XCTAssertEqual(LiveSet.values(kind: "reps", reps: 8, weight: "60 kg", seconds: 0, distance: "", contacts: 0, perSide: false), "8 reps · 60 kg")
        XCTAssertEqual(LiveSet.values(kind: "reps", reps: 10, weight: nil, seconds: 0, distance: "", contacts: 0, perSide: true), "10 reps each side")
        XCTAssertEqual(LiveSet.values(kind: "time", reps: 0, weight: nil, seconds: 30, distance: "", contacts: 0, perSide: true), "0:30 each side")
        XCTAssertEqual(LiveSet.values(kind: "time", reps: 0, weight: nil, seconds: 75, distance: "", contacts: 0, perSide: false), "1:15")
        XCTAssertEqual(LiveSet.values(kind: "contacts", reps: 0, weight: nil, seconds: 0, distance: "", contacts: 1, perSide: false), "1 jump")
        XCTAssertEqual(LiveSet.values(kind: "distance", reps: 0, weight: nil, seconds: 0, distance: "20 m", contacts: 0, perSide: false), "20 m")
    }

    func testHoldOneSideRunsDownAndFinishes() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let clock = HoldClock(startedAt: start, seconds: 30, perSide: false)
        XCTAssertEqual(clock.reading(at: start).remaining, 30)
        XCTAssertEqual(clock.reading(at: start.addingTimeInterval(0.4)).remaining, 30)
        XCTAssertEqual(clock.reading(at: start.addingTimeInterval(29.5)).remaining, 1)
        XCTAssertFalse(clock.reading(at: start.addingTimeInterval(29.9)).finished)
        XCTAssertTrue(clock.reading(at: start.addingTimeInterval(30)).finished)
        XCTAssertEqual(clock.endsAt, start.addingTimeInterval(30))
        XCTAssertEqual(clock.loggedSeconds(at: start.addingTimeInterval(45)), 30)
        // Stopped early: what was held, never 0.
        XCTAssertEqual(clock.loggedSeconds(at: start.addingTimeInterval(12.7)), 12)
        XCTAssertEqual(clock.loggedSeconds(at: start.addingTimeInterval(0.2)), 1)
    }

    func testHoldEachSideSwitchesInTheMiddle() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let clock = HoldClock(startedAt: start, seconds: 20, perSide: true)
        XCTAssertEqual(clock.totalSeconds, 20 + HoldClock.switchSeconds + 20)
        XCTAssertEqual(clock.reading(at: start.addingTimeInterval(5)).phase, .work(side: 0))
        let switching = clock.reading(at: start.addingTimeInterval(21))
        XCTAssertEqual(switching.phase, .switchSides)
        XCTAssertEqual(switching.remaining, 4)
        XCTAssertEqual(clock.reading(at: start.addingTimeInterval(26)).phase, .work(side: 1))
        XCTAssertEqual(clock.reading(at: start.addingTimeInterval(26)).remaining, 19)
        // A phone locked through the whole set: finished when it comes back.
        XCTAssertTrue(clock.reading(at: start.addingTimeInterval(300)).finished)
        // Stopped during the switch: the first side was held in full.
        XCTAssertEqual(clock.loggedSeconds(at: start.addingTimeInterval(22)), 20)
        // Stopped 8 s into the second side: 8 s each side is what was managed.
        XCTAssertEqual(clock.loggedSeconds(at: start.addingTimeInterval(33)), 8)
    }
}
