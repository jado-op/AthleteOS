import XCTest
#if canImport(Engine)
@testable import Engine
#endif

final class PushUpTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 15))!
    }

    func testAddAndTakeBack() {
        var log = PushUpLog()
        log.add(on: "2026-11-29")
        log.add(on: "2026-11-29")
        XCTAssertEqual(log.count(on: "2026-11-29"), 20)
        log.remove(on: "2026-11-29")
        XCTAssertEqual(log.count(on: "2026-11-29"), 10)
        log.remove(on: "2026-11-29")
        log.remove(on: "2026-11-29")
        XCTAssertEqual(log.count(on: "2026-11-29"), 0)
        XCTAssertNil(log.days["2026-11-29"], "an empty day leaves no entry")
        XCTAssertNil(log.firstDay)
    }

    func testBarsFromTheFirstDayWithZeroDays() {
        let log = PushUpLog(days: ["2026-11-25": 30, "2026-11-27": 10])
        let (bars, weekly) = log.bars(today: day(2026, 11, 29), calendar: calendar)
        XCTAssertFalse(weekly)
        XCTAssertEqual(bars.map(\.count), [30, 0, 10, 0, 0])
        XCTAssertEqual(log.total, 40)
        XCTAssertEqual(log.firstDay, "2026-11-25")
    }

    func testLongHistoryBecomesWeeks() {
        var log = PushUpLog()
        log.add(50, on: "2026-06-01") // a Monday
        log.add(20, on: "2026-06-03")
        log.add(10, on: "2026-11-29")
        let (bars, weekly) = log.bars(today: day(2026, 11, 29), calendar: calendar)
        XCTAssertTrue(weekly)
        XCTAssertEqual(bars.first?.count, 70)
        XCTAssertEqual(bars.last?.count, 10)
        XCTAssertEqual(bars.reduce(0) { $0 + $1.count }, 80)
        XCTAssertEqual(bars.count, 26) // Mon 1 Jun to Sun 29 Nov: 182 days
    }

    func testNothingCountedNoChart() {
        XCTAssertTrue(PushUpLog().bars(today: day(2026, 11, 29), calendar: calendar).bars.isEmpty)
    }

    func testDayKeyRoundTrip() {
        let key = PushUpLog.key(day(2026, 3, 9), calendar: calendar)
        XCTAssertEqual(key, "2026-03-09")
        XCTAssertEqual(PushUpLog.date(key, calendar: calendar).map { calendar.component(.day, from: $0) }, 9)
    }
}
