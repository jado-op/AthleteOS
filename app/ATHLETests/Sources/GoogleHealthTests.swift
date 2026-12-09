import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Fitbit / Pixel Watch through the Google Health API: Google's answers become the same things Apple Health gives.
final class GoogleHealthTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    func testWorkoutsFromExerciseSessions() {
        let json = """
        {"dataPoints":[
          {"name":"users/1/dataTypes/exercise/dataPoints/abc","exercise":{
            "interval":{"startTime":"2026-12-07T17:00:00Z","endTime":"2026-12-07T17:45:00.250Z"},
            "exerciseType":"RUNNING","displayName":"Run","activeDuration":"2700s",
            "metricsSummary":{"distanceMillimeters":8200000,"averageHeartRateBeatsPerMinute":"152"}}},
          {"name":"users/1/dataTypes/exercise/dataPoints/def","exercise":{
            "interval":{"startTime":"2026-12-06T09:00:00Z","endTime":"2026-12-06T10:00:00Z"},
            "exerciseType":"WEIGHTLIFTING","metricsSummary":{}}},
          {"name":"broken","exercise":{"interval":{"startTime":"2026-12-06T09:00:00Z"}}}
        ],"nextPageToken":""}
        """
        let workouts = GoogleHealth.workouts(Data(json.utf8))
        XCTAssertEqual(workouts.count, 2)
        XCTAssertEqual(workouts[0].activity, "Run")
        XCTAssertEqual(workouts[0].averageHeartRate, 152)
        XCTAssertEqual(workouts[0].distanceKm ?? 0, 8.2, accuracy: 0.001)
        XCTAssertEqual(workouts[0].id, "google:users/1/dataTypes/exercise/dataPoints/abc")
        XCTAssertEqual(workouts[1].activity, "Strength training")
        XCTAssertNil(workouts[1].averageHeartRate)
        XCTAssertNil(workouts[1].distanceKm)
    }

    func testActivityNamesMatchHealth() {
        XCTAssertEqual(GoogleHealth.activity(type: "TABLE_TENNIS", name: nil), "Table tennis")
        XCTAssertEqual(GoogleHealth.activity(type: "TENNIS", name: nil), "Tennis")
        XCTAssertEqual(GoogleHealth.activity(type: "ICE_HOCKEY", name: nil), "Hockey")
        XCTAssertEqual(GoogleHealth.activity(type: "SOCCER", name: nil), "Soccer")
        XCTAssertEqual(GoogleHealth.activity(type: nil, name: "Treadmill"), "Run")
        XCTAssertEqual(GoogleHealth.activity(type: "OUTDOOR_BIKE", name: nil), "Ride")
        XCTAssertEqual(GoogleHealth.activity(type: "SOMETHING_NEW", name: nil), "Workout")
        // Every name is one the app's workout rules know (or Health's "Other").
        for type in ["RUNNING", "WALKING", "BIKING", "SWIMMING", "WEIGHTLIFTING", "HIIT", "YOGA", "BASKETBALL"] {
            let name = GoogleHealth.activity(type: type, name: nil)
            XCTAssertNotEqual(name, "Workout", type)
        }
    }

    func testMainSleepByMorning() {
        let json = """
        {"dataPoints":[
          {"sleep":{"interval":{"startTime":"2026-12-06T22:40:00Z","endTime":"2026-12-07T06:50:00Z"},
                    "summary":{"minutesAsleep":"450"},"metadata":{"mainSleep":true}}},
          {"sleep":{"interval":{"startTime":"2026-12-07T13:00:00Z","endTime":"2026-12-07T13:40:00Z"},
                    "summary":{"minutesAsleep":"35"},"metadata":{"mainSleep":false}}},
          {"sleep":{"interval":{"startTime":"2026-12-07T23:00:00Z","endTime":"2026-12-08T06:00:00Z"},
                    "summary":{"minutesAsleep":"400"}}}
        ]}
        """
        let nights = GoogleHealth.nights(Data(json.utf8), calendar: calendar)
        XCTAssertEqual(nights.map(\.asleepHours), [7.5, 400.0 / 60], "naps never add hours")
        XCTAssertEqual(nights[0].morning, calendar.date(from: DateComponents(year: 2026, month: 12, day: 7)))
    }

    func testDailyValues() {
        let resting = """
        {"dataPoints":[{"dailyRestingHeartRate":{"date":{"year":2026,"month":12,"day":7},"beatsPerMinute":"54"}},
                       {"dailyRestingHeartRate":{"date":{"year":2026,"month":12,"day":6},"beatsPerMinute":"0"}}]}
        """
        let values = GoogleHealth.daily(Data(resting.utf8), kind: .restingHeartRate, calendar: calendar)
        XCTAssertEqual(values.map(\.value), [54], "a zero is no reading")
        let hrv = """
        {"dataPoints":[{"dailyHeartRateVariability":{"date":{"year":2026,"month":12,"day":7},"averageHeartRateVariabilityMilliseconds":61.4}}]}
        """
        XCTAssertEqual(GoogleHealth.daily(Data(hrv.utf8), kind: .variability, calendar: calendar).first?.value, 61.4)
        let temperature = """
        {"dataPoints":[{"dailySleepTemperatureDerivations":{"date":{"year":2026,"month":12,"day":7},"nightlyTemperatureCelsius":34.2,"baselineTemperatureCelsius":34.0}}]}
        """
        XCTAssertEqual(GoogleHealth.daily(Data(temperature.utf8), kind: .temperature, calendar: calendar).first?.value, 34.2)
        XCTAssertTrue(GoogleHealth.daily(Data("not json".utf8), kind: .breathing, calendar: calendar).isEmpty)
    }

    func testRequests() throws {
        let from = calendar.date(from: DateComponents(year: 2026, month: 12, day: 5))!
        let to = calendar.date(from: DateComponents(year: 2026, month: 12, day: 9))!
        let sleep = try XCTUnwrap(GoogleHealth.url("sleep", from: from, to: to, calendar: calendar))
        XCTAssertEqual(sleep.path, "/v4/users/me/dataTypes/sleep/dataPoints:reconcile")
        let items = URLComponents(url: sleep, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(items.first { $0.name == "filter" }?.value,
                       #"sleep.interval.civil_end_time >= "2026-12-05" AND sleep.interval.civil_end_time < "2026-12-09""#)
        XCTAssertEqual(items.first { $0.name == "pageSize" }?.value, "25")
        let resting = try XCTUnwrap(GoogleHealth.url("daily-resting-heart-rate", from: from, to: to, pageToken: "next", calendar: calendar))
        let restingItems = URLComponents(url: resting, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertTrue(restingItems.first { $0.name == "filter" }?.value?.hasPrefix("daily_resting_heart_rate.date >= ") ?? false)
        XCTAssertEqual(restingItems.first { $0.name == "pageToken" }?.value, "next")
        XCTAssertTrue(GoogleHealth.scopes.allSatisfy { $0.hasSuffix(".readonly") }, "read only, always")
    }
}
