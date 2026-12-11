import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The Watch's "+10" taps reach the phone as a running total per day (owner, 2026-12-11: the new Watch app):
/// the phone counts only the difference, so a repeated or late message never counts push-ups twice.
final class PushUpWatchTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "PushUpWatchTests-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    func testCountsOnlyTheDifference() {
        let d = defaults()
        PushUpStore.applyWatch(total: 20, on: "2026-12-11", d)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-11"), 20)
        // The same total again (a repeated message): nothing new.
        PushUpStore.applyWatch(total: 20, on: "2026-12-11", d)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-11"), 20)
        PushUpStore.applyWatch(total: 40, on: "2026-12-11", d)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-11"), 40)
        XCTAssertEqual(PushUpStore.watchTaps(on: "2026-12-11", d), 40)
    }

    func testTakeBackOnTheWatchTakesBackOnThePhone() {
        let d = defaults()
        var log = PushUpLog()
        log.add(30, on: "2026-12-11")  // taps on the phone itself
        PushUpStore.save(log, d)
        PushUpStore.applyWatch(total: 20, on: "2026-12-11", d)
        PushUpStore.applyWatch(total: 10, on: "2026-12-11", d)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-11"), 40)
    }

    func testDaysAreKeptApart() {
        let d = defaults()
        PushUpStore.applyWatch(total: 10, on: "2026-12-10", d)
        PushUpStore.applyWatch(total: 10, on: "2026-12-11", d)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-10"), 10)
        XCTAssertEqual(PushUpStore.load(d).count(on: "2026-12-11"), 10)
    }
}
