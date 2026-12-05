import XCTest

/// Smart reminders: a later check-in at weekends, the reflection after
/// practice, and a bedtime for nine hours before tomorrow's start.
final class ReminderPlanTests: XCTestCase {
    private let calendar = Calendar(identifier: .gregorian)
    private func day(_ d: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 9, day: d))! } // 21 = Monday

    private var settings: ReminderScheduler.Settings {
        ReminderScheduler.Settings(checkInEnabled: true, checkInHour: 7, checkInMinute: 0, gameRemindersEnabled: true,
                                   reflectionEnabled: true, reflectionHour: 20, reflectionMinute: 30, bedtimeEnabled: true)
    }

    func testWeekendCheckInsComeLaterAndTheReflectionFollowsPractice() {
        let monday = ReminderScheduler.plan(for: day(21), settings: settings, practice: PracticeTime(start: 15 * 60, end: 17 * 60), sessionTomorrowStart: nil, calendar: calendar)
        XCTAssertEqual(monday.checkIn, 7 * 60)
        XCTAssertEqual(monday.reflection, 18 * 60, "an hour after practice ends")
        let saturday = ReminderScheduler.plan(for: day(26), settings: settings, practice: nil, sessionTomorrowStart: nil, calendar: calendar)
        XCTAssertEqual(saturday.checkIn, 7 * 60 + 75)
        XCTAssertEqual(saturday.reflection, 20 * 60 + 30)
        var plain = settings
        plain.smartTiming = false
        XCTAssertEqual(ReminderScheduler.plan(for: day(26), settings: plain, practice: nil, sessionTomorrowStart: nil, calendar: calendar).checkIn, 7 * 60)
    }

    func testTheLearnedCheckInTimeLeadsWhenSmartTimingIsOn() {
        let usual = ReminderTiming.Usual(weekday: 7 * 60 + 20, weekend: nil)
        XCTAssertEqual(ReminderScheduler.plan(for: day(21), settings: settings, practice: nil, sessionTomorrowStart: nil,
                                              usual: usual, calendar: calendar).checkIn, 7 * 60 + 20)
        // No weekend time learned yet: the weekend rule as before.
        XCTAssertEqual(ReminderScheduler.plan(for: day(26), settings: settings, practice: nil, sessionTomorrowStart: nil,
                                              usual: usual, calendar: calendar).checkIn, 7 * 60 + 75)
        var plain = settings
        plain.smartTiming = false
        XCTAssertEqual(ReminderScheduler.plan(for: day(21), settings: plain, practice: nil, sessionTomorrowStart: nil,
                                              usual: usual, calendar: calendar).checkIn, 7 * 60)
    }

    func testBedtimeGivesNineHoursAndMovesEarlierForAnEarlyStart() {
        XCTAssertEqual(Bedtime.suggested(wakeMinutes: 7 * 60, firstSessionTomorrow: nil), 22 * 60)
        XCTAssertEqual(Bedtime.suggested(wakeMinutes: 7 * 60, firstSessionTomorrow: 8 * 60), 21 * 60 + 30, "up 90 minutes before an 8:00 start")
        let monday = ReminderScheduler.plan(for: day(21), settings: settings, practice: nil, sessionTomorrowStart: nil, calendar: calendar)
        XCTAssertEqual(monday.bedtime, 22 * 60 - 30, "the nudge comes 30 minutes before")
        let friday = ReminderScheduler.plan(for: day(25), settings: settings, practice: nil, sessionTomorrowStart: nil, calendar: calendar)
        XCTAssertEqual(friday.bedtime, 22 * 60 + 75 - 30, "Saturday's later wake-up means a later bedtime")
        // Up at 9:30: bed at 0:30, the nudge at 0:00 — not pulled back to 20:00.
        var late = settings
        late.checkInHour = 9
        late.checkInMinute = 30
        XCTAssertEqual(ReminderScheduler.plan(for: day(21), settings: late, practice: nil, sessionTomorrowStart: nil, calendar: calendar).bedtime,
                       24 * 60, "after midnight stays after midnight")
    }

    func testAGameWithATimeUsesItAndOneWithoutUsesTheUsualTime() {
        let at7pm = day(21).addingTimeInterval(19 * 3600)
        XCTAssertEqual(GameTime.start(at7pm, usualMinutes: 17 * 60, calendar: calendar), at7pm)
        XCTAssertEqual(GameTime.start(day(21), usualMinutes: 17 * 60, calendar: calendar), day(21).addingTimeInterval(17 * 3600))
    }
}

/// Ratings are asked only at good moments.
final class RatingMomentTests: XCTestCase {
    func testOnlyAfterTheFirstWeekNeverWithPainAndNotTooOften() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let day = { (n: Double) in start.addingTimeInterval(n * 86_400) }
        XCTAssertFalse(RatingMoment.shouldAsk(now: day(3), firstUse: start, lastAsked: nil, painToday: false), "not in the first week")
        XCTAssertTrue(RatingMoment.shouldAsk(now: day(10), firstUse: start, lastAsked: nil, painToday: false))
        XCTAssertFalse(RatingMoment.shouldAsk(now: day(10), firstUse: start, lastAsked: nil, painToday: true), "never after a pain report")
        XCTAssertFalse(RatingMoment.shouldAsk(now: day(60), firstUse: start, lastAsked: day(10), painToday: false))
        XCTAssertTrue(RatingMoment.shouldAsk(now: day(140), firstUse: start, lastAsked: day(10), painToday: false))
    }

    func testAtMostOncePerAppVersionAndNeverOnARoughDay() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let day = { (n: Double) in start.addingTimeInterval(n * 86_400) }
        XCTAssertFalse(RatingMoment.shouldAsk(now: day(140), firstUse: start, lastAsked: day(10), painToday: false,
                                              version: "1.0 (240)", lastAskedVersion: "1.0 (240)"), "once per version")
        XCTAssertTrue(RatingMoment.shouldAsk(now: day(140), firstUse: start, lastAsked: day(10), painToday: false,
                                             version: "1.0 (241)", lastAskedVersion: "1.0 (240)"))
        XCTAssertFalse(RatingMoment.shouldAsk(now: day(10), firstUse: start, lastAsked: nil, painToday: false, roughDay: true))

        XCTAssertTrue(RatingMoment.roughDay(gameRatings: [2], bands: []), "a game rated \"Not my best\"")
        XCTAssertTrue(RatingMoment.roughDay(gameRatings: [], bands: [.amber]), "a check-in that eased training")
        XCTAssertTrue(RatingMoment.roughDay(gameRatings: [], bands: [.red]))
        XCTAssertFalse(RatingMoment.roughDay(gameRatings: [3, 5], bands: [.green, nil]))
        XCTAssertFalse(RatingMoment.roughDay(gameRatings: [0], bands: []), "0 = not said")

        XCTAssertEqual(RatingMoment.appVersion(["CFBundleShortVersionString": "1.0", "CFBundleVersion": "241"]), "1.0 (241)")
        XCTAssertNil(RatingMoment.appVersion([:]))
    }
}
