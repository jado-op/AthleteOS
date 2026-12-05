import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The Sunday look back: when it shows, one highlight by fixed priority, the week ahead read from the plan.
final class WeekReviewTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// 2026-11-23 is a Monday; 11-29 a Sunday.
    private func at(_ day: Int, _ hour: Int = 9, month: Int = 11) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    func testShowsFromSundayNoonUntilMondayMorning() {
        XCTAssertNil(WeekReview.reviewedWeek(now: at(29, 11), calendar: calendar))
        XCTAssertEqual(WeekReview.reviewedWeek(now: at(29, 12), calendar: calendar), at(23, 0))
        XCTAssertEqual(WeekReview.reviewedWeek(now: at(30, 8), calendar: calendar), at(23, 0))
        XCTAssertNil(WeekReview.reviewedWeek(now: at(30, 12), calendar: calendar))
        XCTAssertNil(WeekReview.reviewedWeek(now: at(27, 18), calendar: calendar))
    }

    func testNotForNewAthletesAndGoneOnceSeen() {
        XCTAssertNil(WeekReview.due(now: at(29, 15), daysWithData: 2, seenKey: nil, calendar: calendar))
        XCTAssertEqual(WeekReview.due(now: at(29, 15), daysWithData: 3, seenKey: nil, calendar: calendar), at(23, 0))
        XCTAssertNil(WeekReview.due(now: at(30, 7), daysWithData: 9, seenKey: "2026-11-23", calendar: calendar))
        // Last week's dismissal doesn't hide this week's.
        XCTAssertNotNil(WeekReview.due(now: at(29, 15), daysWithData: 9, seenKey: "2026-11-16", calendar: calendar))
    }

    func testDoneLineSaysOnlyWhatHappened() {
        let done = WeekReview.Done(workouts: 3, mobility: 0, practices: 1, games: 2, checkIns: 5)
        XCTAssertEqual(WeekReview.doneLine(done, event: "match", events: "matches"), "3 workouts · 1 practice · 2 matches · 5 check-ins")
        XCTAssertEqual(WeekReview.doneLine(WeekReview.Done(workouts: 0, mobility: 0, practices: 0, games: 0, checkIns: 0)), "A quiet week")
        XCTAssertEqual(WeekReview.plural("training"), "training sessions")
    }

    func testGamesCountTheCalendarsDays() {
        let game = TrainingCalendar.Item(kind: .game, state: .done, title: "Match")
        let practice = TrainingCalendar.Item(kind: .practice, state: .done, title: "Team practice")
        XCTAssertEqual(WeekReview.games(in: [[game], [practice], [], [game, practice]]), 2)
    }

    func testANewBestComesFirst() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        input.records = [PerformanceRecord(id: "lift.squat", name: "Back squat", unit: "kg", higherIsBetter: true,
                                           history: [TwinPoint(date: at(10), value: 95), TwinPoint(date: at(25), value: 100)],
                                           source: .lift("barbell-back-squat"))]
        input.games = [WeekReview.Game(date: at(28, 15), title: "Match", rating: 5)]
        let highlight = WeekReview.highlight(input, calendar: calendar)
        XCTAssertEqual(highlight, .best(name: "Back squat", value: 100, before: 95, unit: "kg"))
        XCTAssertEqual(WeekReview.line(highlight!, calendar: calendar), "New best: Back squat 100 kg, up from 95 kg.")
    }

    func testAFirstResultIsNoBestAndAFasterTimeIs() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        input.records = [PerformanceRecord(id: "test.sprint", name: "20 m sprint", unit: "s", higherIsBetter: false,
                                           history: [TwinPoint(date: at(24), value: 3.4)], source: .test("sprint"))]
        XCTAssertNil(WeekReview.highlight(input, calendar: calendar))
        input.records[0].history.insert(TwinPoint(date: at(2), value: 3.5), at: 0)
        XCTAssertEqual(WeekReview.highlight(input, calendar: calendar), .best(name: "20 m sprint", value: 3.4, before: 3.5, unit: "s"))
    }

    func testAGameRatedWellNeverOneRatedLowOrUnrated() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        input.games = [WeekReview.Game(date: at(25, 18), title: "Match", rating: 3),
                       WeekReview.Game(date: at(28, 15), title: "Match", rating: nil)]
        XCTAssertNil(WeekReview.highlight(input, calendar: calendar))
        input.games.append(WeekReview.Game(date: at(26, 18), title: "Match", rating: 4))
        let highlight = WeekReview.highlight(input, calendar: calendar)
        XCTAssertEqual(highlight, .game(title: "Match", day: at(26, 18), rating: 4))
        XCTAssertEqual(WeekReview.line(highlight!, event: "match", calendar: calendar), "Your match on Thursday: you rated it 4 of 5.")
    }

    func testABigWeekAgainstTheAthletesOwnUsual() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        // Four weeks before: 240, 270, 300, 250 minutes.
        for (back, minutes) in [(1, 240), (2, 270), (3, 300), (4, 250)] {
            input.minutes.append((date: calendar.date(byAdding: .day, value: -7 * back + 2, to: at(23))!, minutes: minutes))
        }
        input.minutes.append((date: at(24), minutes: 200))
        input.minutes.append((date: at(27), minutes: 160))
        let highlight = WeekReview.highlight(input, calendar: calendar)
        XCTAssertEqual(highlight, .bigWeek(minutes: 360, usual: 260))
        XCTAssertEqual(WeekReview.line(highlight!, calendar: calendar),
                       "Your most training in five weeks: about 6 h, against a usual week of about 4 h 20 min.")
        // Not the most of the five: nothing.
        input.minutes.append((date: calendar.date(byAdding: .day, value: -12, to: at(23))!, minutes: 200))
        XCTAssertNil(WeekReview.highlight(input, calendar: calendar))
    }

    func testABigWeekNeedsAUsual() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        input.minutes = [(date: at(24), minutes: 400), (date: at(16), minutes: 100)]
        XCTAssertNil(WeekReview.highlight(input, calendar: calendar))
    }

    func testATwinLineLearnedThisWeekIsTheLastChoice() {
        var input = WeekReview.Inputs(monday: at(23, 0))
        input.learned = [WeekReview.LearnedLine(text: "Old line.", firstSeen: at(10)),
                         WeekReview.LearnedLine(text: "You sleep about 8 h on nights before games.", firstSeen: at(27))]
        XCTAssertEqual(WeekReview.highlight(input, calendar: calendar), .learned(text: "You sleep about 8 h on nights before games."))
    }

    func testTheWeekAheadIsReadFromThePlanOfRecord() {
        func day(_ d: Int, _ items: [TrainingCalendar.Item]) -> PlannedDay { PlannedDay(date: at(d, 0), items: items) }
        let workout = TrainingCalendar.Item(kind: .workout, state: .planned, title: "Strength")
        let game = TrainingCalendar.Item(kind: .game, state: .planned, title: "Match")
        let off = TrainingCalendar.Item(kind: .off, state: .planned, title: "Can't train")
        // Built Sunday the 29th: today + 7 days.
        let planned = [day(29, []), day(30, [workout]), PlannedDay(date: at(1, 0, month: 12), items: [off]),
                       PlannedDay(date: at(2, 0, month: 12), items: [workout]), PlannedDay(date: at(5, 0, month: 12), items: [game]),
                       PlannedDay(date: at(6, 0, month: 12), items: [])]
        let ahead = WeekReview.ahead(planned, now: at(29, 17), calendar: calendar)
        XCTAssertEqual(ahead?.days.count, 5)
        XCTAssertEqual(ahead?.workouts, 2)
        XCTAssertEqual(ahead?.games, 1)
        XCTAssertEqual(ahead?.daysOff, 1)
        XCTAssertEqual(ahead.map { WeekReview.aheadLine($0, event: "match", events: "matches") }, "2 workouts · 1 match · 1 day off")
        // Monday morning: the rest of this week.
        XCTAssertEqual(WeekReview.ahead(planned, now: at(30, 8), calendar: calendar)?.days.first?.date, at(30, 0))
        // Not review time: nothing.
        XCTAssertNil(WeekReview.ahead(planned, now: at(27, 8), calendar: calendar))
    }
}
