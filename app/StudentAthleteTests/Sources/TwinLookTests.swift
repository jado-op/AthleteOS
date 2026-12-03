import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The twin's look pass (owner, 2026-12-03: "still doesn't look super great"): the hero's lit words, the word beside
/// each reading so it reads without colour, and the day rulers.
final class TwinLookTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // a Friday

    private func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now))! }
    private func reading(_ kind: TwinReading.Kind, _ input: ReadingsInput) -> TwinReading {
        TwinReadings.build(input, calendar: calendar).first { $0.kind == kind }!
    }
    private func lit(_ text: String) -> [String] { TwinPage.keyRanges(text).map { String(text[$0]) } }

    func testHeroLightsNumbersAndDays() {
        XCTAssertEqual(lit("Last night was 1 h 25 min shorter than your usual."), ["1 h 25 min"])
        XCTAssertEqual(lit("Your legs are ready again on Thursday."), ["Thursday"])
        XCTAssertEqual(lit("You rated 4 of 10 games best after 8 h of sleep."), ["4 of 10", "8 h"])
        XCTAssertEqual(lit("Your resting heart is 52 bpm."), ["52 bpm"], "the full stop stays dim")
    }

    func testASentenceWithoutKeyWordsIsLitWhole() {
        let text = "Calm before games goes with your best ones."
        XCTAssertEqual(lit(text), [text])
    }

    func testSleepSaysItsStateInWords() {
        var input = ReadingsInput(now: now)
        input.sleep = Dictionary(uniqueKeysWithValues: (1...20).map { (day(-$0), 7.83) })
        input.sleep[day(0)] = 6.42
        XCTAssertEqual(reading(.sleep, input).slotState, "short")
        input.sleep[day(0)] = 7.83
        XCTAssertEqual(reading(.sleep, input).slotState, "usual")
        XCTAssertNil(reading(.sleep, input).progress)
    }

    func testLearningShowsNightsSoFar() {
        var input = ReadingsInput(now: now)
        input.sleep = Dictionary(uniqueKeysWithValues: (0..<9).map { (day(-$0), 7.0) })
        let sleep = reading(.sleep, input)
        XCTAssertEqual(sleep.slotState, "learning")
        XCTAssertEqual(sleep.progress, TwinReading.Progress(have: 9, need: 14))
    }

    func testTheWeekIsSoFarAndTrainingNeverLights() {
        var input = ReadingsInput(now: now)
        input.weeklyMinutes = [300, 320, 360, 120].enumerated().map { TwinPoint(date: day(-(3 - $0.offset) * 7), value: $0.element) }
        let week = reading(.week, input)
        XCTAssertEqual(week.slotState, "so far")
        XCTAssertNil(week.progress)
        input.weeklyMinutes = [0, 300, 120].enumerated().map { TwinPoint(date: day(-(2 - $0.offset) * 7), value: $0.element) }
        XCTAssertEqual(reading(.week, input).progress, TwinReading.Progress(have: 1, need: 3), "weeks with training, of the 3 a usual needs")
    }

    func testLegsRulerFillsAsTheyRecover() {
        var input = ReadingsInput(now: now)
        input.legRecoveryDays = 3
        input.legsReadyIn = 2
        XCTAssertEqual(reading(.legs, input).progress, TwinReading.Progress(have: 1, need: 3))
        input.legsReadyIn = 0
        XCTAssertEqual(reading(.legs, input).progress, TwinReading.Progress(have: 3, need: 3), "ready = every day filled")
        input.legsReadyIn = 5
        XCTAssertEqual(reading(.legs, input).progress?.have, 0, "a longer rest than usual never goes below empty")
        XCTAssertNil(reading(.legs, input).slotState)
    }
}
