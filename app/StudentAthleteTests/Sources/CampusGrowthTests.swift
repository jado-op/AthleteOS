import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// V10 Campus "Keep growing": four sections, facts, links and the twin's pick.
final class CampusGrowthTests: XCTestCase {
    func testEveryTopicIsInExactlyOneSection() {
        let placed = GrowArea.allCases.flatMap(\.topicIDs)
        XCTAssertEqual(Set(placed).count, placed.count, "no topic twice")
        XCTAssertEqual(Set(placed), Set(campusTopics.map(\.id)), "every topic has a section")
        for area in GrowArea.allCases { XCTAssertFalse(area.lessons.isEmpty, area.title) }
    }

    func testNewTopicsTeachSubstancesAndBodySignals() {
        XCTAssertEqual(GrowArea.of(lesson: "sub-alcohol"), .nutrition)
        XCTAssertEqual(GrowArea.of(lesson: "sub-nicotine"), .nutrition)
        XCTAssertEqual(GrowArea.of(lesson: "su-checklist"), .nutrition)
        XCTAssertEqual(GrowArea.of(lesson: "bs-hrv"), .recovery)
        XCTAssertEqual(GrowArea.of(lesson: "ps-self-talk"), .mental)
        XCTAssertEqual(GrowArea.of(lesson: "ts-power"), .training)
    }

    func testFactsAndLinksPointAtRealLessons() {
        for id in CampusFacts.byLesson.keys { XCTAssertNotNil(LessonPicker.lesson(id), "fact for \(id)") }
        for fact in CampusFacts.byLesson.values {
            XCTAssertFalse(fact.source.isEmpty)
            if let share = fact.share { XCTAssertTrue((0...1).contains(share)) }
        }
        for (id, links) in CampusLinks.explicit {
            XCTAssertNotNil(LessonPicker.lesson(id), id)
            for link in links { XCTAssertNotNil(LessonPicker.lesson(link), "\(id) → \(link)") }
        }
        let next = CampusLinks.next(after: "sub-alcohol-recovery", learned: [])
        XCTAssertEqual(next.map(\.id), ["bs-hrv", "sleep-power"], "alcohol links across to recovery")
        XCTAssertEqual(CampusLinks.next(after: "sub-alcohol-recovery", learned: ["bs-hrv"]).first?.id, "sleep-power", "unread first")
        XCTAssertFalse(CampusLinks.next(after: "ts-power", learned: []).contains { $0.id == "ts-power" })
    }

    func testTheTwinPicksTheReading() {
        let day = LessonPicker.Context()
        XCTAssertEqual(CampusRecommend.pick(body: .init(hrvLow: true), day: day)?.id, "bs-hrv")
        XCTAssertEqual(CampusRecommend.pick(body: .init(hrvLow: true, restingRaised: true), day: day)?.id, "bs-resting-hr")
        XCTAssertEqual(CampusRecommend.pick(body: .init(lastNight: 6.2, usualNight: 7.6), day: day)?.id, "sleep-power")
        XCTAssertEqual(CampusRecommend.pick(body: .init(lastNight: 7.2, usualNight: 7.6), day: day)?.id, nil, "a normal night says nothing")
        XCTAssertEqual(CampusRecommend.pick(body: .init(recoveryPercent: 28), day: day)?.id, "bs-recovery-strain")
        XCTAssertEqual(CampusRecommend.pick(body: .init(hrvLow: true), day: .init(pain: true))?.id, "pain", "pain first")
        XCTAssertEqual(CampusRecommend.pick(body: .init(hrvLow: true), day: .init(learned: ["bs-hrv"]))?.id, "bs-trends", "the next unread one")
        XCTAssertEqual(CampusRecommend.pick(body: .init(), day: .init(daysToGame: 1))?.id, "pressure", "the day's situation next")
        XCTAssertEqual(CampusRecommend.pick(body: .init(recoveryPercent: 70), day: day)?.id, "bs-recovery-strain", "explains a new score")
        XCTAssertNil(CampusRecommend.pick(body: .init(recoveryPercent: 70), day: .init(learned: ["bs-recovery-strain"])))
    }

    func testSubstanceLessonsTeachNeverPrescribe() {
        let lessons = substanceLessons + substanceExtraSupplementLessons
        for lesson in lessons {
            let text = (lesson.sections.map(\.body) + lesson.takeaways).joined(separator: " ").lowercased()
            for phrase in ["you should take", "take this", "recommended dose", "grams per day", "mg per"] {
                XCTAssertFalse(text.contains(phrase), "\(lesson.id): “\(phrase)”")
            }
        }
    }
}
