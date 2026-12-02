import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The three boxes under the twin's body and their lists (owner, 2026-12-02): every change against the athlete's own
/// start, biggest first, nothing before it has enough data, body changes in neutral words.
final class TwinChangesTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.firstWeekday = 2
        return c
    }()
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // 2027-01-15 12:00 UTC

    private func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now))! }

    private func lift(_ name: String, _ values: [Double], every: Int = 7, higherIsBetter: Bool = true, unit: String = "kg") -> PerformanceRecord {
        let history = values.enumerated().map { TwinPoint(date: day(-(values.count - 1 - $0.offset) * every), value: $0.element) }
        return PerformanceRecord(id: "lift.\(name)", name: name, unit: unit, higherIsBetter: higherIsBetter, history: history, source: .custom(name))
    }

    func testPerformancesRunFromTheFirstResultToTheBestBiggestFirst() {
        var input = ChangesInput(now: now)
        input.performances = [lift("Squat", [80, 85, 82.5, 92.5, 90]), lift("Pull-ups", [6, 7, 8], unit: "reps"),
                              lift("Sprint", [3.31, 3.30, 3.24], higherIsBetter: false, unit: "s")]
        let changes = TwinChanges.build(input, calendar: calendar)
        XCTAssertEqual(changes.map(\.name), ["Pull-ups", "Squat", "Sprint"])
        let squat = changes.first { $0.name == "Squat" }
        XCTAssertEqual(squat?.change, "+12.5 kg")
        XCTAssertEqual(squat?.fromTo, "80 kg → 92.5 kg")
        XCTAssertEqual(changes.first { $0.name == "Sprint" }?.change, "−0.07 s")
    }

    func testAPerformanceNeedsTwoResultsTwoWeeksApart() {
        var input = ChangesInput(now: now)
        input.performances = [lift("Bench", [50, 55], every: 5), lift("Deadlift", [100])]
        XCTAssertTrue(TwinChanges.build(input, calendar: calendar).isEmpty)
    }

    func testBodyChangesAreWeeklyNeutralAndNeedFourWeeks() {
        var input = ChangesInput(now: now)
        input.restingHeart = (0..<56).map { HeartNight(date: day(-$0), value: $0 > 28 ? 55 : 52, source: "Watch") }
        input.sleep = Dictionary(uniqueKeysWithValues: (0..<20).map { (day(-$0), 7.5) })
        let changes = TwinChanges.build(input, calendar: calendar)
        let heart = changes.first { $0.id == "body.heart" }
        XCTAssertEqual(heart?.change, "−3 bpm")
        XCTAssertEqual(heart?.lineID, "body.heart")
        XCTAssertNil(changes.first { $0.id == "habits.sleep" }, "no change, no line")
        XCTAssertFalse(changes.contains { $0.change.contains("better") || $0.change.contains("worse") })

        var short = ChangesInput(now: now)
        short.restingHeart = (0..<20).map { HeartNight(date: day(-$0), value: $0 > 10 ? 55 : 52, source: "Watch") }
        XCTAssertNil(TwinChanges.build(short, calendar: calendar).first { $0.id == "body.heart" }, "3 weeks isn't enough")
    }

    func testBedtimeSaysLaterOrEarlierInMinutes() {
        var input = ChangesInput(now: now)
        input.bedtimes = Dictionary(uniqueKeysWithValues: (0..<42).map { (day(-$0), $0 > 21 ? -80.0 : -60.0) })
        XCTAssertEqual(TwinChanges.build(input, calendar: calendar).first { $0.id == "habits.bedtime" }?.change, "20 min later")
    }

    func testMindChangesFromWeeklyCalm() {
        var input = ChangesInput(now: now)
        input.calm = [3.0, 3.0, 3.4, 3.9, 3.9].enumerated().map { TwinPoint(date: day(-(4 - $0.offset) * 7), value: $0.element) }
        let calm = TwinChanges.area(TwinChanges.build(input, calendar: calendar), .mind).first
        XCTAssertEqual(calm?.name, "Calm")
        XCTAssertEqual(calm?.change, "+0.9")
        XCTAssertEqual(calm?.fromTo, "3.0 of 5 → 3.9 of 5")
    }
}
