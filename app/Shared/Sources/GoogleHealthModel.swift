import Foundation

/// Watches that don't write to Apple Health (owner, 2026-12-08: "add the API from Google… so ATHLE is more powerful
/// with a smartwatch that is not from Apple"): Fitbit and Pixel Watch through the Google Health API (the Fitbit Web
/// API's successor, `https://health.googleapis.com/v4`). The phone reads it directly — nothing goes through our
/// server — and turns it into the same things Apple Health gives the app: workouts, nights, resting heart rate, HRV,
/// breathing rate and temperature during sleep. Garmin, Polar, Suunto, COROS, WHOOP and Oura write to Apple Health
/// themselves. This file is the format only (Foundation, harness); `GoogleHealthSync` does the calls.
public enum GoogleHealth {
    public static let base = URL(string: "https://health.googleapis.com/v4/users/me/dataTypes/")!
    /// Read-only, and only what the app uses (every Google Health scope is "restricted": Google reviews the app).
    public static let scopes = [
        "https://www.googleapis.com/auth/googlehealth.activity_and_fitness.readonly",
        "https://www.googleapis.com/auth/googlehealth.sleep.readonly",
        "https://www.googleapis.com/auth/googlehealth.health_metrics_and_measurements.readonly",
    ]
    /// How a Google workout or night is named as its source: the brand sentences read "Fitbit" from it.
    public static let source = "Fitbit via Google Health"

    // MARK: What the app keeps

    public struct Workout: Equatable, Sendable, Codable {
        public var id: String
        public var start: Date
        public var end: Date
        public var activity: String
        public var averageHeartRate: Double?
        public var distanceKm: Double?
    }

    public struct Night: Equatable, Sendable {
        /// The morning it ended on.
        public var morning: Date
        public var fellAsleep: Date
        public var asleepHours: Double
    }

    public struct Daily: Equatable, Sendable {
        public var date: Date
        public var value: Double
    }

    // MARK: The wire format (int64 values arrive as strings)

    struct Page: Decodable {
        var dataPoints: [DataPoint]?
        var nextPageToken: String?
    }

    struct DataPoint: Decodable {
        var name: String?
        var exercise: Exercise?
        var sleep: Sleep?
        var dailyRestingHeartRate: DailyValue?
        var dailyHeartRateVariability: DailyValue?
        var dailyRespiratoryRate: DailyValue?
        var dailySleepTemperatureDerivations: DailyValue?
    }

    struct Interval: Decodable {
        var startTime: String?
        var endTime: String?
    }

    struct Exercise: Decodable {
        var interval: Interval?
        var exerciseType: String?
        var displayName: String?
        var activeDuration: String?
        var metricsSummary: Metrics?
    }

    struct Metrics: Decodable {
        var distanceMillimeters: Flexible?
        var averageHeartRateBeatsPerMinute: Flexible?
    }

    struct Sleep: Decodable {
        struct Summary: Decodable { var minutesAsleep: Flexible? }
        struct Metadata: Decodable { var mainSleep: Bool? }
        var interval: Interval?
        var summary: Summary?
        var metadata: Metadata?
    }

    struct CivilDate: Decodable { var year: Int; var month: Int; var day: Int }

    /// Every daily type: a date and the one value the app reads.
    struct DailyValue: Decodable {
        var date: CivilDate?
        var beatsPerMinute: Flexible?
        var averageHeartRateVariabilityMilliseconds: Flexible?
        var breathsPerMinute: Flexible?
        var nightlyTemperatureCelsius: Flexible?
    }

    /// A number Google sends as a JSON number or as a string (int64).
    struct Flexible: Decodable {
        var value: Double?
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let number = try? container.decode(Double.self) { value = number }
            else if let text = try? container.decode(String.self) { value = Double(text) }
            else { value = nil }
        }
    }

    static func page(_ data: Data) -> Page? { try? JSONDecoder().decode(Page.self, from: data) }

    // MARK: Reading

    /// RFC 3339, with or without fractions of a second.
    static func date(_ text: String?) -> Date? {
        guard let text else { return nil }
        let plain = ISO8601DateFormatter()
        if let date = plain.date(from: text) { return date }
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return fractional.date(from: text)
    }

    public static func workouts(_ data: Data) -> [Workout] {
        (page(data)?.dataPoints ?? []).compactMap { point in
            guard let exercise = point.exercise, let start = date(exercise.interval?.startTime),
                  let end = date(exercise.interval?.endTime), end > start else { return nil }
            let km = exercise.metricsSummary?.distanceMillimeters?.value.map { $0 / 1_000_000 }
            let heart = exercise.metricsSummary?.averageHeartRateBeatsPerMinute?.value
            return Workout(id: "google:" + (point.name ?? "\(start.timeIntervalSince1970)"), start: start, end: end,
                           activity: activity(type: exercise.exerciseType, name: exercise.displayName),
                           averageHeartRate: heart.flatMap { $0 > 0 ? $0 : nil }, distanceKm: km.flatMap { $0 > 0.05 ? $0 : nil })
        }
    }

    /// The main sleep of each night (naps never add hours: the app's one night definition), by the morning it ended.
    public static func nights(_ data: Data, calendar: Calendar = .current) -> [Night] {
        var best: [Date: Night] = [:]
        for point in page(data)?.dataPoints ?? [] {
            guard let sleep = point.sleep, sleep.metadata?.mainSleep != false,
                  let start = date(sleep.interval?.startTime), let end = date(sleep.interval?.endTime),
                  let minutes = sleep.summary?.minutesAsleep?.value, minutes > 0 else { continue }
            let morning = calendar.startOfDay(for: end)
            let night = Night(morning: morning, fellAsleep: start, asleepHours: minutes / 60)
            if (best[morning]?.asleepHours ?? 0) < night.asleepHours { best[morning] = night }
        }
        return best.values.sorted { $0.morning < $1.morning }
    }

    /// One daily type: resting heart rate, HRV, breathing rate or temperature during sleep.
    public enum DailyKind: String, CaseIterable, Sendable {
        case restingHeartRate = "daily-resting-heart-rate"
        case variability = "daily-heart-rate-variability"
        case breathing = "daily-respiratory-rate"
        case temperature = "daily-sleep-temperature-derivations"

        /// The filter field (snake case, as Google's filters want it).
        var field: String { rawValue.replacingOccurrences(of: "-", with: "_") + ".date" }
    }

    public static func daily(_ data: Data, kind: DailyKind, calendar: Calendar = .current) -> [Daily] {
        (page(data)?.dataPoints ?? []).compactMap { point in
            let payload: DailyValue? = switch kind {
            case .restingHeartRate: point.dailyRestingHeartRate
            case .variability: point.dailyHeartRateVariability
            case .breathing: point.dailyRespiratoryRate
            case .temperature: point.dailySleepTemperatureDerivations
            }
            guard let payload, let civil = payload.date,
                  let day = calendar.date(from: DateComponents(year: civil.year, month: civil.month, day: civil.day)) else { return nil }
            let value: Double? = switch kind {
            case .restingHeartRate: payload.beatsPerMinute?.value
            case .variability: payload.averageHeartRateVariabilityMilliseconds?.value
            case .breathing: payload.breathsPerMinute?.value
            case .temperature: payload.nightlyTemperatureCelsius?.value
            }
            guard let value, value > 0 || kind == .temperature else { return nil }
            return Daily(date: day, value: value)
        }
    }

    // MARK: Requests

    /// "2026-12-01" (Google's civil date).
    static func civil(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// The URL for one page of a type from `from` up to (not including) `to`.
    public static func url(_ type: String, from: Date, to: Date, pageToken: String? = nil, calendar: Calendar = .current) -> URL? {
        let field: String
        var path = type + "/dataPoints"
        var pageSize = 1000
        switch type {
        case "exercise":
            field = "exercise.interval.civil_start_time"
            path += ":reconcile"
            pageSize = 25
        case "sleep":
            field = "sleep.interval.civil_end_time"
            path += ":reconcile"
            pageSize = 25
        default:
            field = (DailyKind(rawValue: type)?.field) ?? type.replacingOccurrences(of: "-", with: "_") + ".date"
        }
        let filter = tr("\(field) >= \"\(civil(from, calendar: calendar))\" AND \(field) < \"\(civil(to, calendar: calendar))\"")
        var components = URLComponents(url: base.appending(path: path), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "filter", value: filter), URLQueryItem(name: "pageSize", value: "\(pageSize)")]
            + (pageToken.map { [URLQueryItem(name: "pageToken", value: $0)] } ?? [])
        return components?.url
    }

    // MARK: Activity names (the same words Apple Health's workouts get)

    /// Google's exercise type ("RUNNING", "WEIGHTLIFTING"…) or its display name, as the app names activities.
    public static func activity(type: String?, name: String?) -> String {
        let text = ((type ?? "") + " " + (name ?? "")).uppercased().replacingOccurrences(of: "-", with: "_").replacingOccurrences(of: " ", with: "_")
        let table: [(String, String)] = [
            ("TREADMILL", "Run"), ("RUN", "Run"), ("JOG", "Run"), ("HIK", "Hike"), ("WALK", "Walk"),
            ("SPIN", "Ride"), ("BIK", "Ride"), ("CYCL", "Ride"), ("SWIM", "Swim"), ("ROW", "Row"),
            ("WEIGHT", "Strength training"), ("STRENGTH", "Strength training"), ("CIRCUIT", "HIIT"), ("INTERVAL", "HIIT"),
            ("HIIT", "HIIT"), ("BOOTCAMP", "HIIT"), ("CROSSFIT", "Cross training"), ("CORE", "Core"), ("YOGA", "Yoga"),
            ("PILATES", "Pilates"), ("STRETCH", "Mobility"), ("ELLIPTICAL", "Elliptical"), ("STAIR", "Stairs"),
            ("JUMP_ROPE", "Jump rope"), ("SOCCER", "Soccer"), ("FOOTBALL", "Football"), ("BASKETBALL", "Basketball"),
            ("VOLLEYBALL", "Volleyball"), ("ICE_HOCKEY", "Hockey"), ("HOCKEY", "Hockey"), ("TENNIS", "Tennis"),
            ("TABLE_TENNIS", "Table tennis"), ("BADMINTON", "Badminton"), ("BASEBALL", "Baseball"), ("SOFTBALL", "Softball"),
            ("LACROSSE", "Lacrosse"), ("RUGBY", "Rugby"), ("HANDBALL", "Handball"), ("GOLF", "Golf"), ("SKI", "Downhill ski"),
            ("SNOWBOARD", "Snowboard"), ("CLIMB", "Climb"), ("BOULDER", "Climb"), ("MARTIAL", "Martial arts"), ("KARATE", "Martial arts"),
            ("BOXING", "Boxing"), ("KICKBOX", "Boxing"), ("WRESTL", "Wrestling"), ("GYMNASTIC", "Gymnastics"), ("DANC", "Dance"),
            ("SKAT", "Skate"), ("SURF", "Surf"), ("PADDLE", "Paddle"), ("KAYAK", "Paddle"), ("FENCING", "Fencing"),
            ("SQUASH", "Squash"), ("PICKLEBALL", "Pickleball"), ("CRICKET", "Cricket"), ("WATER_POLO", "Water polo"),
            ("AEROBIC", "Cardio"), ("CARDIO", "Cardio"), ("TRACK", "Track"),
        ]
        // Table tennis and ice hockey before their shorter names.
        let ordered = table.sorted { $0.0.count > $1.0.count }
        return ordered.first { text.contains($0.0) }?.1 ?? "Workout"
    }
}
