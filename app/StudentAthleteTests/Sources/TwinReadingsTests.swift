import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The four readings on the twin's body: against the athlete's own usual, lit only by the engine's own rule,
/// training and legs never lit, and a check-in word when there is no watch.
final class TwinReadingsTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // 2027-01-15 12:00 UTC, a Friday

    private func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now))! }
    private func reading(_ kind: TwinReading.Kind, _ input: ReadingsInput) -> TwinReading {
        TwinReadings.build(input, calendar: calendar).first { $0.kind == kind }!
    }

    func testShortNightForTheAthleteLightsSleep() {
        var input = ReadingsInput(now: now)
        input.sleep = Dictionary(uniqueKeysWithValues: (1...20).map { (day(-$0), 7.83) })
        input.sleep[day(0)] = 6.42
        let sleep = reading(.sleep, input)
        XCTAssertTrue(sleep.lit)
        XCTAssertEqual(sleep.slotValue, "6 h 25 min")
        XCTAssertEqual(sleep.title, "Last night was 1 h 25 min shorter than your usual.")

        input.sleep[day(0)] = 7.5
        XCTAssertFalse(reading(.sleep, input).lit, "a little under is not short for her")
    }

    func testSleepBeforeItsUsualSaysWhatItNeeds() {
        var input = ReadingsInput(now: now)
        input.sleep = Dictionary(uniqueKeysWithValues: (0..<9).map { (day(-$0), 7.0) })
        let sleep = reading(.sleep, input)
        XCTAssertNil(sleep.band)
        XCTAssertEqual(sleep.learning, "9 of 14 nights")
        XCTAssertFalse(sleep.lit)
    }

    func testABigTrainingWeekIsNeverLit() {
        var input = ReadingsInput(now: now)
        input.weeklyMinutes = [300, 320, 360, 340, 900].enumerated().map { TwinPoint(date: day(-(4 - $0.offset) * 7), value: $0.element) }
        let week = reading(.week, input)
        XCTAssertFalse(week.lit)
        XCTAssertEqual(week.slotValue, "15 h")
        XCTAssertNil(week.band?.limit)
    }

    func testRecoveryWithoutAWatchUsesTheCheckIn() {
        var input = ReadingsInput(now: now)
        input.checkInWord = "Ready"
        let recovery = reading(.recovery, input)
        XCTAssertEqual(recovery.slotValue, "Ready")
        XCTAssertEqual(recovery.figureNote, "from your check-in")
        XCTAssertFalse(recovery.lit)
    }

    func testNoWatchMorningNamesNoBodySigns() {
        var input = ReadingsInput(now: now)
        input.morning = HeartMorning(usual: nil, lastTwo: [], raised: false, variabilityLow: false)
        input.checkInWord = "Ready"
        let recovery = reading(.recovery, input)
        XCTAssertTrue(recovery.factors.isEmpty, "nothing measured, nothing said")
        XCTAssertFalse(recovery.stats.contains { $0.label.contains("sign") })
        XCTAssertEqual(recovery.slotValue, "Ready")
    }

    func testRaisedHeartMarksOnlyTheTwoMorningsThatMadeIt() {
        var input = ReadingsInput(now: now)
        input.restingHeart = (0..<30).map { TwinPoint(date: day(-$0), value: $0 == 10 ? 70 : ($0 < 2 ? 58 : 52)) }.reversed()
        input.morning = HeartMorning(usual: 52, lastTwo: [58, 58], raised: true, variabilityLow: false)
        let recovery = reading(.recovery, input)
        XCTAssertEqual(recovery.series.filter(\.marked).count, 2, "the single 70 night ten days ago isn't the rule")
        XCTAssertNil(recovery.band?.limit)
        XCTAssertFalse(recovery.lit, "one sign alone stays quiet")
    }

    func testRecoveryLightsOnlyWithTwoSigns() {
        var input = ReadingsInput(now: now)
        input.morning = HeartMorning(usual: 52, lastTwo: [56, 57], raised: true, variabilityLow: false)
        XCTAssertFalse(reading(.recovery, input).lit, "one sign alone stays quiet")
        input.morning?.variabilityLow = true
        let recovery = reading(.recovery, input)
        XCTAssertTrue(recovery.lit)
        XCTAssertEqual(recovery.slotValue, "Take it easy")
        XCTAssertEqual(recovery.factors.filter(\.outside).count, 2)
    }

    func testLegsSayTheDayTheyAreReady() {
        var input = ReadingsInput(now: now)
        input.legsReadyIn = 3
        XCTAssertEqual(reading(.legs, input).slotValue, "Monday")
        input.legsReadyIn = 0
        XCTAssertEqual(reading(.legs, input).slotValue, "Ready")
        XCTAssertFalse(reading(.legs, input).lit)
    }
}
