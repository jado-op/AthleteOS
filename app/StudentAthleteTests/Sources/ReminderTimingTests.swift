import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The morning reminder learns when the athlete really checks in.
final class ReminderTimingTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// 2026-11-23 is a Monday.
    private func at(_ day: Int, _ minute: Int) -> ReminderTiming.Moment {
        let date = calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: minute / 60, minute: minute % 60))!
        return ReminderTiming.Moment(date: date, minute: minute)
    }

    private let now = Calendar(identifier: .gregorian).date(from: DateComponents(timeZone: TimeZone(identifier: "UTC"), year: 2026, month: 12, day: 1, hour: 20))!

    func testFewerThanSevenCheckInsKeepTheSetTime() {
        let moments = (23...28).map { at($0, 7 * 60 + 40) }
        XCTAssertNil(ReminderTiming.usual(moments, setMinute: 7 * 60, now: now, calendar: calendar))
    }

    func testWeekdaysAndWeekendsEachFollowTheirOwnMedian() {
        // Weekdays (Fri 20, Mon 23 – Fri 27, Mon 30) around 7:30, weekend (Sat 21, Sat 28, Sun 29) around 9:00.
        let weekdays = [at(20, 450), at(23, 450), at(24, 455), at(25, 440), at(26, 470), at(27, 450), at(30, 445)]
        let weekends = [at(28, 540), at(29, 560), at(21, 530)]
        let moments = weekdays + weekends
        let usual = ReminderTiming.usual(moments, setMinute: 8 * 60, now: now, calendar: calendar)
        XCTAssertEqual(usual?.weekday, 440)   // median 7:30, ten minutes before
        XCTAssertEqual(usual?.weekend, 530)   // median 9:00 → 8:50, within 90 min of 8:00
        // Set at 7:00: the weekend stops at 8:30, never more than 90 minutes later.
        XCTAssertEqual(ReminderTiming.usual(moments, setMinute: 7 * 60, now: now, calendar: calendar)?.weekend, 8 * 60 + 30)
    }

    func testNeverMoreThanNinetyMinutesFromTheSetTimeNorOutsideTheMorning() {
        let late = (16...30).map { at($0, 11 * 60 + 30) }
        let usual = ReminderTiming.usual(late, setMinute: 7 * 60, now: now, calendar: calendar)
        XCTAssertEqual(usual?.weekday, 8 * 60 + 30)   // 11:20 → 10:30 cap → set + 90
        let early = (16...30).map { at($0, 5 * 60) }
        XCTAssertEqual(ReminderTiming.usual(early, setMinute: 6 * 60 + 30, now: now, calendar: calendar)?.weekday, 5 * 60 + 30)
    }

    func testOnlyTheLastThreeWeeksCount() {
        let old = (1...12).map { at($0, 9 * 60) }
        XCTAssertNil(ReminderTiming.usual(old, setMinute: 7 * 60, now: now, calendar: calendar))
    }

    func testAKindOfDayWithTooFewMorningsKeepsTheUsualRule() {
        // Seven weekday mornings, no weekend ones.
        let moments = [23, 24, 25, 26, 27, 30].map { at($0, 480) } + [at(20, 480)]
        let usual = ReminderTiming.usual(moments, setMinute: 7 * 60, now: now, calendar: calendar)
        XCTAssertEqual(usual?.weekday, 470)
        XCTAssertNil(usual?.weekend)
    }

    func testOneMomentPerMorning() {
        let defaults = UserDefaults(suiteName: "ReminderTimingTests")!
        defaults.removePersistentDomain(forName: "ReminderTimingTests")
        ReminderTiming.record(at(23, 450).date, calendar: calendar, defaults)
        ReminderTiming.record(at(23, 600).date, calendar: calendar, defaults)
        XCTAssertEqual(ReminderTiming.moments(defaults).map(\.minute), [450])
    }
}
