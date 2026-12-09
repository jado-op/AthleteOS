import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Distances follow the app's one unit choice (miles with pounds); stored values stay km.
final class DistanceUnitsTests: XCTestCase {
    func testAmountsInKilometresAndMiles() {
        XCTAssertEqual(DistanceUnits.amount(km: 5.24, imperial: false), "5.2 km")
        XCTAssertEqual(DistanceUnits.amount(km: 24.4, imperial: false), "24 km")
        XCTAssertEqual(DistanceUnits.amount(km: 5, imperial: true), "3.1 mi")
        XCTAssertEqual(DistanceUnits.amount(km: 42.195, imperial: true), "26 mi")
    }

    func testTypedMilesAreSavedAsKilometres() {
        XCTAssertEqual(DistanceUnits.km(fromTyped: 3, imperial: true), 4.828032, accuracy: 0.0001)
        XCTAssertEqual(DistanceUnits.km(fromTyped: 3, imperial: false), 3)
    }

    func testPaceAndSpeed() {
        XCTAssertEqual(DistanceUnits.pace(km: 5, minutes: 25, imperial: false), "5:00 min per km")
        XCTAssertEqual(DistanceUnits.pace(km: 5, minutes: 25, imperial: true), "8:03 min per mi")
        XCTAssertEqual(DistanceUnits.speed(km: 24, minutes: 60, imperial: false), "24 km/h")
        XCTAssertEqual(DistanceUnits.speed(km: 24, minutes: 60, imperial: true), "15 mph")
        XCTAssertNil(DistanceUnits.pace(km: 0, minutes: 25, imperial: false))
        XCTAssertNil(DistanceUnits.pace(km: 0.01, minutes: 90, imperial: false), "no hour-long kilometre")
    }

    func testTheTwinSaysDistancesInTheAthletesUnit() {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        let now = c.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 12))!
        var input = KnowledgeInput(base: TwinInput(now: now))
        input.imperial = true
        for back in [2, 6, 10, 14] {
            input.cardio.append(.init(date: c.date(byAdding: .day, value: -back, to: now)!, activity: "Run", minutes: 36, km: 6))
        }
        let line = TwinKnowledgeEngine.build(input, calendar: c).lines.first { $0.id == "training.distance" }
        XCTAssertEqual(line?.text, "In the last four weeks: 15 mi running in 4 runs.")
        XCTAssertEqual(line?.evidence?.unit, "mi")
    }
}
