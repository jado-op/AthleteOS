import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Editing a logged push-up set (the edit pencil, owner 2026-12-03): the counter follows the new count on the day it
/// was counted, and a set it never counted is left alone (never counted twice).
final class PushUpEditTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "PushUpEditTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    private let slug = PushUpLog.workoutSlugs.sorted().first!

    func testAnEditedSetMovesTheCountOnItsOwnDay() {
        let d = defaults()
        let date = Date(timeIntervalSince1970: 1_800_014_400)
        let day = PushUpLog.key(date, calendar: .current)
        PushUpStore.addWorkoutSet(id: "s1", slug: slug, reps: 12, setIndex: 0, date: date, d)
        XCTAssertEqual(PushUpStore.load(d).count(on: day), 12)
        PushUpStore.changeWorkoutSet(id: "s1", slug: slug, reps: 20, setIndex: 0, d)
        XCTAssertEqual(PushUpStore.load(d).count(on: day), 20)
        PushUpStore.changeWorkoutSet(id: "s1", slug: slug, reps: nil, setIndex: 0, d)
        XCTAssertEqual(PushUpStore.load(d).count(on: day), 0)
        XCTAssertNil(PushUpStore.workoutSets(d)["s1"])
    }

    func testASetTheCounterNeverCountedIsLeftAlone() {
        let d = defaults()
        PushUpStore.changeWorkoutSet(id: "untracked", slug: slug, reps: 30, setIndex: 0, d)
        XCTAssertTrue(PushUpStore.load(d).days.isEmpty)
    }
}
