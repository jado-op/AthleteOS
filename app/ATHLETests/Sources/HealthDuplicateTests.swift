import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Health can hold one workout twice (owner, 2026-12-02): it must count once, whatever app or device saved it.
final class HealthDuplicateTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    private func span(_ id: String, _ from: Double, _ to: Double, richness: Int = 0) -> HealthWorkouts.WorkoutSpan {
        HealthWorkouts.WorkoutSpan(id: id, start: start.addingTimeInterval(from * 60), end: start.addingTimeInterval(to * 60), richness: richness)
    }

    func testSameSourceCopyCountsOnce() {
        let a = HealthWorkout(id: "a", start: start, end: start.addingTimeInterval(3600), activity: "Run", source: "Apple Watch")
        let b = HealthWorkout(id: "b", start: start, end: start.addingTimeInterval(3600), activity: "Run", source: "Apple Watch",
                              averageHeartRate: 150)
        XCTAssertEqual(HealthWorkouts.unique([a, b]).map(\.id), ["b"], "the copy with heart rate stays")
    }

    func testOverlapMoreThanHalfIsOneSession() {
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 60), span("b", 5, 58, richness: 3)]), [1])
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 60), span("b", 50, 110)]), [0, 1], "a short overlap is two sessions")
    }

    func testSameIDTwiceAndZeroLengthCopies() {
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 60), span("a", 0, 60)]), [0])
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 0), span("b", 0.5, 0.5)]), [0])
    }

    func testBackToBackWorkoutsStayTwo() {
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 45), span("b", 45, 90), span("c", 120, 150)]), [0, 1, 2])
    }

    func testThreeCopiesKeepTheRichest() {
        XCTAssertEqual(HealthWorkouts.distinct([span("a", 0, 60, richness: 1), span("b", 1, 61, richness: 5), span("c", 0, 59)]), [1])
    }
}
