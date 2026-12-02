import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Every sport in its own words (owner, 2026-12-01: "skiing can be dry land or on snow… it's not a match but a race").
final class SportLanguageTests: XCTestCase {
    func testEverySportHasItsOwnWords() {
        let missing = allSportsBySlug.keys.filter { SportLanguage.table[$0] == nil }.sorted()
        XCTAssertEqual(missing, [], "sports without their own words")
        for (slug, words) in SportLanguage.table {
            XCTAssertNotNil(allSportsBySlug[slug], "\(slug) isn't a sport the app knows")
            XCTAssertFalse(words.kinds.isEmpty, slug)
            XCTAssertEqual(Set(words.kinds.map(\.name)).count, words.kinds.count, "\(slug) has a kind twice")
        }
    }

    func testSkiersRaceAndTrainOnSnowOrDryLand() {
        let ski = SportLanguage.of("skiing")
        XCTAssertEqual(ski.event, "race")
        XCTAssertEqual(ski.didYou, "Did you race?")
        XCTAssertEqual(ski.howDidItGo, "How did the race go?")
        XCTAssertEqual(ski.eventDay, "Race day")
        XCTAssertEqual(ski.kinds.map(\.name), ["On snow", "Dry land"])
        XCTAssertEqual(ski.kind(named: "Dry land")?.covers, .dryLand)
        XCTAssertTrue(ski.hasKinds)
        XCTAssertEqual(ski.result, .time)
    }

    func testEachFamilyKeepsItsOwnShape() {
        XCTAssertEqual(SportLanguage.of("swimming-diving").event, "race")
        XCTAssertEqual(SportLanguage.of("tennis").events, "matches")
        XCTAssertEqual(SportLanguage.of("fencing").verb, "fence")
        XCTAssertEqual(SportLanguage.of("wrestling").positionLabel, "Weight class")
        XCTAssertEqual(SportLanguage.of("track-and-field").positionLabel, "Event group")
        XCTAssertEqual(SportLanguage.of("rowing").kind(named: "Erg")?.covers, .conditioning)
        XCTAssertEqual(SportLanguage.of("marching-band-athletics").practice, "rehearsal")
        XCTAssertFalse(SportLanguage.of("soccer").hasKinds, "one kind: nothing to pick")
        XCTAssertEqual(SportLanguage.of("soccer").didYou, "Did you play?")
        XCTAssertEqual(SportLanguage.of("golf").result, .strokes)
        XCTAssertEqual(SportLanguage.of("golf").event, "round")
    }

    func testFormatsAndUnknownSports() {
        XCTAssertEqual(SportLanguage.of("unified-sports", format: "track").event, "meet")
        XCTAssertEqual(SportLanguage.of("unified-sports", format: "soccer").event, "game", "no format entry: the sport's words")
        XCTAssertEqual(SportLanguage.of("quidditch").event, "game")
        XCTAssertEqual(SportLanguage.of(nil).verb, "play")
    }

    func testTheGymAdvisorSpeaksTheSport() {
        var day = TrainingDay(date: Date(timeIntervalSince1970: 1_790_000_000), phase: .inSeason, age: 16, experience: .intermediate,
                              demands: SportDemandsTable.demands(sport: nil, position: nil), daysToNextGame: 1, plannedGymDay: true)
        let ski = SportLanguage.of("skiing")
        day.event = ski.event
        day.eventPast = ski.past
        XCTAssertEqual(GymAdvisor.advise(day: day, history: GymHistory(daysSince: [.upper: 3, .lower: 5])).notToday[.lower],
                       "Race tomorrow — legs stay fresh")
        day.daysToNextGame = nil
        day.daysSinceLastGame = 1
        XCTAssertEqual(GymAdvisor.advise(day: day, history: GymHistory(daysSince: [.upper: 3, .lower: 5])).notToday[.lower],
                       "You raced yesterday")
    }
}

/// Practice kinds steer the plan (owner, 2026-12-01): dry land already trained strength and fitness.
final class PracticeKindPlanTests: XCTestCase {
    private func day(covers: SportLanguage.Covers?) -> TrainingDay {
        var day = TrainingDay(date: Date(timeIntervalSince1970: 1_790_000_000), phase: .inSeason, age: 16, experience: .intermediate,
                              demands: SportDemandsTable.demands(sport: nil, position: nil), practice: .normal, plannedGymDay: false)
        day.practiceCovers = covers
        day.practiceKindNoun = covers == .dryLand ? "dry land" : nil
        return day
    }

    func testAfterDryLandOnlyEasyMovement() {
        let decision = SessionPlanner.decide(day(covers: .dryLand))
        XCTAssertEqual(decision.sessionType, .mobility)
        XCTAssertTrue(decision.reasons.contains(.dryLandToday))
        XCTAssertTrue(decision.avoids(.heavyLowerBody))
    }

    func testOnSnowStaysTheUsualAfterPractice() {
        let decision = SessionPlanner.decide(day(covers: nil))
        XCTAssertEqual(decision.sessionType, .afterPractice)
        XCTAssertFalse(decision.reasons.contains(.dryLandToday))
    }

    func testAnErgCoversConditioning() {
        let decision = SessionPlanner.decide(day(covers: .conditioning))
        XCTAssertEqual(decision.sessionType, .afterPractice)
        XCTAssertTrue(decision.reasons.contains(.practiceCoveredConditioning))
        XCTAssertTrue(decision.avoids(.hardConditioning))
    }

    func testHomesRoutineRequestDoesNotUndoDryLand() {
        // Home, Workout and the week plan ask for "after practice" on every practice day.
        let decision = SessionPlanner.decide(day(covers: .dryLand), requested: .afterPractice)
        XCTAssertEqual(decision.sessionType, .mobility)
        XCTAssertEqual(SessionPlanner.decide(day(covers: nil), requested: .afterPractice).sessionType, .afterPractice)
    }

    func testTheAthletesGymWordStillWins() {
        var said = day(covers: .dryLand)
        said.said = [.gym, .practice]
        XCTAssertNotEqual(SessionPlanner.decide(said).sessionType, .mobility)
    }
}

/// Tell AthleteOS hears the sport's own words (owner, 2026-12-01).
final class SportWordsTellTests: XCTestCase {
    func testAPracticeKindIsHeardInEnglishAndGerman() {
        let ski = SportLanguage.of("skiing")
        XCTAssertEqual(ski.kindMentioned(in: "Dry land was brutal today")?.name, "Dry land")
        XCTAssertEqual(ski.kindMentioned(in: "Heute Trockentraining, sehr hart")?.name, "Dry land")
        XCTAssertEqual(ski.kindMentioned(in: "Great day on the snow")?.name, "On snow")
        XCTAssertNil(ski.kindMentioned(in: "Practice was hard"), "no kind named")
        let rowing = SportLanguage.of("rowing")
        XCTAssertEqual(rowing.kindMentioned(in: "2k on the erg, legs gone")?.name, "Erg")
        XCTAssertNil(rowing.kindMentioned(in: "no energy at practice"), "erg is a whole word, not inside energy")
        XCTAssertNil(SportLanguage.of("soccer").kindMentioned(in: "dry land"), "one kind: nothing to tell apart")
        XCTAssertEqual(ski.kindsMentioned(in: "Dry land yesterday, on snow today").map(\.name), ["On snow", "Dry land"], "both named: the caller won't guess")
        XCTAssertNil(SportLanguage.of("tennis").kindMentioned(in: "practice was hard, lots of fitness"), "fitness alone isn't off-court")
    }

    func testDryLandIsAPracticeUnlessTheSeasonStarts() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 18, hour: 18))!
        let told = TellParser.parse("Dry land was brutal today", now: now, calendar: calendar).proposals
        XCTAssertFalse(told.contains { if case .season = $0 { true } else { false } }, "a hard dry land isn't pre-season")
        XCTAssertTrue(told.contains { if case .training(_, _, let level) = $0 { level == 3 } else { false } }, "\(told)")
        let german = TellParser.parse("Heute Trockentraining, sehr hart", now: now, calendar: calendar).proposals
        XCTAssertFalse(german.contains { if case .season = $0 { true } else { false } }, "\(german)")
    }
}

/// The result form follows the sport (owner, 2026-12-01: "results form please").
final class ResultEntryTests: XCTestCase {
    func testEachSportWritesItsResultItsOwnWay() {
        let soccer = ResultEntry.shape(SportLanguage.of("soccer").result)
        XCTAssertEqual(soccer.outcomes, [.win, .draw, .loss])
        XCTAssertTrue(soccer.usThem)
        XCTAssertFalse(soccer.asksPlace)
        XCTAssertEqual(ResultEntry.shape(SportLanguage.of("soccer").result, tournament: true).outcomes.last, .placed)

        let ski = ResultEntry.shape(SportLanguage.of("skiing").result)
        XCTAssertEqual(ski.outcomes, [], "a race is a place and a time")
        XCTAssertEqual(ski.valueLabel, "Time")
        XCTAssertTrue(ski.asksPlace)

        XCTAssertEqual(ResultEntry.shape(SportLanguage.of("tennis").result).outcomes, [.win, .loss], "no draws in tennis")
        XCTAssertEqual(ResultEntry.shape(SportLanguage.of("golf").result).valueLabel, "Strokes")
        XCTAssertEqual(ResultEntry.shape(SportLanguage.of("gymnastics").result).valueLabel, "Score")
        XCTAssertEqual(ResultEntry.shape(SportLanguage.of("powerlifting").result).valueLabel, "Total")
        XCTAssertNil(ResultEntry.shape(SportLanguage.of("sailing").result).valueLabel, "a regatta: the place")
    }

    func testTheScoreDecidesAndReadsBack() {
        XCTAssertEqual(ResultEntry.score(us: 3, them: 1), "3–1")
        XCTAssertEqual(ResultEntry.outcome(us: 3, them: 1), .win)
        XCTAssertEqual(ResultEntry.outcome(us: 2, them: 2), .draw)
        XCTAssertEqual(ResultEntry.outcome(us: 0, them: 1), .loss)
        XCTAssertEqual(ResultEntry.usThem("3-1")?.us, 3)
        XCTAssertEqual(ResultEntry.usThem("2–4")?.them, 4)
        XCTAssertNil(ResultEntry.usThem("6–4 3–6 7–5"), "sets aren't one score")
        XCTAssertNil(ResultEntry.usThem("11.84 s"))
    }

    func testASummaryWithoutAPlaceIsJustTheValue() {
        XCTAssertEqual(CompetitionResult(id: "x", outcome: .placed, score: "1:02.45", rating: 0).summary, "1:02.45")
        XCTAssertEqual(CompetitionResult(id: "x", outcome: .placed, placement: 3, score: "1:02.45", rating: 0).summary, "Placed 3rd · 1:02.45")
        XCTAssertEqual(CompetitionResult(id: "x", outcome: .loss, rating: 0).summary, "Lost")
        XCTAssertEqual(CompetitionResult(id: "x", outcome: .placed, rating: 4).summary, "Finished", "rated, no place or time: never blank")
    }
}
