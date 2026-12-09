import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Recovery %, strain 0–10 and muscle readiness 1–4: against the athlete's own usual, only from data that exists.
final class BodyScoresTests: XCTestCase {
    func testNoBodyAndNoCheckInMeansNoRecovery() {
        var input = BodyScores.RecoveryInput()
        XCTAssertNil(BodyScores.recovery(input))
        input.sleepLast = 8
        input.sleepUsual = 8
        XCTAssertNil(BodyScores.recovery(input), "sleep alone isn't a recovery read")
    }

    func testAUsualMorningReadsModerateToHigh() {
        var input = BodyScores.RecoveryInput()
        input.hrvRecent = 60; input.hrvUsual = 60
        input.restingLatest = 52; input.restingUsual = 52
        input.sleepLast = 8; input.sleepUsual = 8
        input.checkInZ = 0
        let r = BodyScores.recovery(input)!
        XCTAssertEqual(r.percent, 66)
    }

    func testTwoSignsReadLowerAndBetterDaysHigher() {
        var usual = BodyScores.RecoveryInput()
        usual.hrvRecent = 60; usual.hrvUsual = 60; usual.restingLatest = 52; usual.restingUsual = 52
        var tired = usual
        tired.hrvRecent = 50; tired.restingLatest = 57
        var fresh = usual
        fresh.hrvRecent = 72; fresh.restingLatest = 49; fresh.checkInZ = 0.8
        let u = BodyScores.recovery(usual)!.percent
        let t = BodyScores.recovery(tired)!
        let f = BodyScores.recovery(fresh)!
        XCTAssertLessThan(t.percent, 34)
        XCTAssertEqual(t.band, .low)
        XCTAssertGreaterThan(f.percent, 80)
        XCTAssertLessThan(t.percent, u)
        XCTAssertEqual(t.parts.first?.name, "Heart rate variability")
    }

    func testCheckInAloneIsEnoughAndStaysInRange() {
        var input = BodyScores.RecoveryInput()
        input.checkInZ = -9
        XCTAssertGreaterThanOrEqual(BodyScores.recovery(input)!.percent, 1)
        input.checkInZ = 9
        XCTAssertLessThanOrEqual(BodyScores.recovery(input)!.percent, 99)
    }

    func testStrain() {
        XCTAssertEqual(BodyScores.strain([]).value, 0)
        XCTAssertEqual(BodyScores.strain([]).word, "Rest")
        let easy = BodyScores.strain([.init(minutes: 30, rpe: 3, name: "Mobility")])
        XCTAssertEqual(easy.value, 1.8)
        let practice = BodyScores.strain([.init(minutes: 90, rpe: 7, name: "Practice")])
        XCTAssertEqual(practice.value, 7.5)
        XCTAssertEqual(practice.word, "Hard")
        let twice = BodyScores.strain([.init(minutes: 90, rpe: 7, name: "Practice"), .init(minutes: 60, rpe: 7, name: "Gym")])
        XCTAssertGreaterThanOrEqual(twice.value, 9)
        XCTAssertLessThan(twice.value, 10.01)
        let unrated = BodyScores.strain([.init(minutes: 45, rpe: nil, name: "Gym")])
        XCTAssertEqual(unrated.unratedMinutes, 45)
        XCTAssertEqual(unrated.load, 45 * BodyScores.unratedEffort)
    }

    func testMuscles() {
        let fresh = BodyScores.muscles(GymHistory())
        // The owner's scale: 1 = ready … 4 = most tired.
        XCTAssertEqual(fresh.map(\.score), [1, 1, 1])
        XCTAssertEqual(fresh.map(\.word), ["Ready", "Ready", "Ready"])
        XCTAssertEqual(fresh.map(\.label), ["Legs", "Core", "Upper body"])

        let history = GymHistory(daysSince: [.lower: 0, .upper: 1, .core: 0])
        let m = BodyScores.muscles(history)
        XCTAssertEqual(m[0].score, 4, "legs trained today")
        XCTAssertEqual(m[0].reason, "Ready in 3 days")
        XCTAssertEqual(m[1].score, 2, "core recovers within the day")
        XCTAssertEqual(m[2].score, 3, "upper body halfway")

        let later = BodyScores.muscles(GymHistory(daysSince: [.lower: 2]))
        XCTAssertEqual(later[0].score, 3)
        XCTAssertEqual(later[0].reason, "Ready tomorrow")

        var run = GymHistory()
        run.legCardio = LegCardio(activity: "Run", daysAgo: 0, recoveryDays: 2)
        XCTAssertEqual(BodyScores.muscles(run)[0].score, 4)

        let full = BodyScores.muscles(GymHistory(), full: [.upper], tired: [.lower])
        XCTAssertEqual(full[0].score, 3)
        XCTAssertEqual(full[2].score, 2)
    }

    func testDots() {
        XCTAssertEqual(BodyScores.dots(0.72), 7)
        XCTAssertEqual(BodyScores.dots(0), 0)
        XCTAssertEqual(BodyScores.dots(1.4), 10)
    }
}
