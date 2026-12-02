import Foundation
#if canImport(HealthKit)
import HealthKit
#endif

/// §17. The app must work fully for someone who refuses every permission,
/// so every call here degrades to "nil / false" rather than throwing at the
/// caller. Nonisolated and Sendable: HealthKit's store is thread-safe, and
/// keeping the async work off the main actor avoids moving non-Sendable
/// HealthKit objects across isolation boundaries.
public final class HealthKitManager: @unchecked Sendable {
    public static let shared = HealthKitManager()

    #if canImport(HealthKit)
    let store = HKHealthStore()
    #endif

    public init() {}

    public var isAvailable: Bool {
        #if canImport(HealthKit)
        HKHealthStore.isHealthDataAvailable()
        #else
        false
        #endif
    }

    /// Shows the system sheet (only ever after the app's own reason-first
    /// screen, HealthPermissionView). Returns whether the request completed;
    /// HealthKit deliberately never reveals whether READ access was granted.
    @discardableResult
    public func requestAuthorization() async -> Bool {
        #if canImport(HealthKit)
        guard isAvailable else { return false }
        let read = Self.readTypes
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        do {
            try await store.requestAuthorization(toShare: share, read: read)
            return true
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    #if canImport(HealthKit)
    /// Everything the app reads: sleep, workouts and their routes, and every
    /// measurement on the health insights page (`HealthMetric`).
    static var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = [HKCategoryType(.sleepAnalysis), HKObjectType.workoutType()]
        #if os(iOS)
        types.insert(HKSeriesType.workoutRoute())
        #endif
        for metric in HealthMetric.allCases { types.insert(metric.quantityType) }
        types.insert(HKQuantityType(.heartRate))
        // The athlete's own effort rating from Apple's Workout app (their answer, never asked twice).
        if #available(iOS 18.0, watchOS 11.0, *) { types.insert(HKQuantityType(.workoutEffortScore)) }
        return types
    }
    #endif

    /// Whether asking again would show Apple's sheet — true when something
    /// new is needed (resting heart rate was added for the check-in).
    public func needsAuthorization() async -> Bool {
        #if canImport(HealthKit)
        guard isAvailable else { return false }
        let status = try? await store.statusForAuthorizationRequest(toShare: [HKObjectType.workoutType()], read: Self.readTypes)
        return status == .shouldRequest
        #else
        return false
        #endif
    }

    /// This morning's resting heart rate and the athlete's usual one (the
    /// median of the 4 weeks before). nil without data or permission; no
    /// baseline until there are at least 7 days of it.
    public func restingHeartRate(on day: Date = .now, calendar: Calendar = .current) async -> (today: Double, usual: Double?)? {
        #if canImport(HealthKit)
        await todayAndUsual(HKQuantityType(.restingHeartRate), unit: HKUnit.count().unitDivided(by: .minute()), on: day, calendar: calendar)
        #else
        return nil
        #endif
    }

    /// This morning's heart-rate variability (SDNN, ms — what Apple Watch
    /// records; WHOOP, Oura and others write it too) and the usual one.
    public func heartRateVariability(on day: Date = .now, calendar: Calendar = .current) async -> (today: Double, usual: Double?)? {
        #if canImport(HealthKit)
        await todayAndUsual(HKQuantityType(.heartRateVariabilitySDNN), unit: .secondUnit(with: .milli), on: day, calendar: calendar)
        #else
        return nil
        #endif
    }

    /// Hours asleep for each of the last `days` nights that has data, dated by
    /// the morning; oldest first. One read, the same nights as the Health card.
    public func sleepNights(days: Int = 14, now: Date = .now, calendar: Calendar = .current) async -> [TwinPoint] {
        let today = calendar.startOfDay(for: now)
        guard let first = calendar.date(byAdding: .day, value: -(days - 1), to: today),
              let nights = try? await healthNights(from: first, to: now, calendar: calendar) else { return [] }
        return nights.filter { $0.morning >= first && $0.morning <= today }.map { TwinPoint(date: $0.morning, value: $0.asleepHours) }
    }

    #if canImport(HealthKit)
    /// One value per day **per device** (the day's average from that source),
    /// so a new watch or a second band never looks like a change in the body
    /// (`HeartSignals` compares one device with itself).
    public func dailyBySource(resting: Bool, days: Int, calendar: Calendar = .current) async -> [HeartNight] {
        let type = resting ? HKQuantityType(.restingHeartRate) : HKQuantityType(.heartRateVariabilitySDNN)
        let unit = resting ? HKUnit.count().unitDivided(by: .minute()) : HKUnit.secondUnit(with: .milli)
        return await bySource(type, unit: unit, days: days, byMorning: false, calendar: calendar)
    }

    /// Breathing rate (breaths a minute) or wrist temperature (°C) during sleep, one value per night and device,
    /// dated by the morning the night ends on (owner, 2026-12-02, research D).
    public func nightlyBySource(temperature: Bool, days: Int, calendar: Calendar = .current) async -> [HeartNight] {
        let type = temperature ? HKQuantityType(.appleSleepingWristTemperature) : HKQuantityType(.respiratoryRate)
        let unit = temperature ? HKUnit.degreeCelsius() : HKUnit.count().unitDivided(by: .minute())
        return await bySource(type, unit: unit, days: days, byMorning: true, calendar: calendar)
    }

    /// Daily averages per device. `byMorning`: a night's readings (evening and after midnight) belong to its morning.
    private func bySource(_ type: HKQuantityType, unit: HKUnit, days: Int, byMorning: Bool, calendar: Calendar) async -> [HeartNight] {
        guard isAvailable else { return [] }
        let today = calendar.startOfDay(for: .now)
        guard let start = calendar.date(byAdding: .day, value: -(days - 1), to: today) else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now, options: [])
        let samples: [(Date, String, Double)] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKQuantitySample] ?? []).map {
                    ($0.startDate, $0.sourceRevision.source.bundleIdentifier, $0.quantity.doubleValue(for: unit))
                })
            }
            store.execute(query)
        }
        var perDay: [String: [Double]] = [:]
        var dates: [String: Date] = [:]
        for (date, source, value) in samples {
            // A night runs 18:00 → noon (the app's one night window); a reading between noon and 18:00 is no night's.
            if byMorning, (12..<18).contains(calendar.component(.hour, from: date)) { continue }
            let day = calendar.startOfDay(for: byMorning ? date.addingTimeInterval(12 * 3600) : date)
            let key = "\(day.timeIntervalSince1970)|\(source)"
            perDay[key, default: []].append(value)
            dates[key] = day
        }
        return perDay.compactMap { key, values -> HeartNight? in
            guard let day = dates[key], let source = key.split(separator: "|", maxSplits: 1).last else { return nil }
            return HeartNight(date: day, value: values.reduce(0, +) / Double(values.count), source: String(source))
        }.sorted { $0.date < $1.date }
    }

    /// Today's latest value and the median of the daily values over the 4
    /// weeks before (from 7 days of data).
    private func todayAndUsual(_ type: HKQuantityType, unit: HKUnit, on day: Date, calendar: Calendar) async -> (today: Double, usual: Double?)? {
        guard isAvailable else { return nil }
        let today = calendar.startOfDay(for: day)
        guard let start = calendar.date(byAdding: .day, value: -28, to: today),
              let end = calendar.date(byAdding: .day, value: 1, to: today) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let samples: [(date: Date, bpm: Double)] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                let values = (samples as? [HKQuantitySample] ?? []).map { ($0.startDate, $0.quantity.doubleValue(for: unit)) }
                continuation.resume(returning: values.map { (date: $0.0, bpm: $0.1) })
            }
            store.execute(query)
        }
        return RestingHeartRate.summarize(samples, today: today, calendar: calendar)
    }
    #endif

    /// Hours actually asleep in the night ending on `morning` (18:00 the day
    /// before until noon), summing only asleep stages — never `inBed` — and
    /// merging overlapping iPhone/Watch samples. nil when there is no data
    /// or no permission.
    public func sleepHours(forNightEnding morning: Date = .now, calendar: Calendar = .current) async -> Double? {
        let day = calendar.startOfDay(for: morning)
        // The night belongs to its morning; a sleep that ends by 14:00 is in (a lie-in stays one night).
        let end = min(day.addingTimeInterval(14 * 3600), max(morning, .now))
        guard let nights = try? await healthNights(from: day, to: end, calendar: calendar),
              let night = nights.first(where: { calendar.isDate($0.morning, inSameDayAs: day) }) else { return nil }
        return night.asleepHours > 0 ? night.asleepHours : nil
    }

    /// Workouts other apps and devices wrote (a run on the watch, a WHOOP
    /// session…), never the ones this app saved. Newest first; empty without
    /// data or permission.
    public func externalWorkouts(since start: Date) async -> [ExternalWorkout] {
        #if canImport(HealthKit)
        guard isAvailable else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now, options: [])
        let own = Bundle.main.bundleIdentifier.map { String($0.split(separator: ".").prefix(3).joined(separator: ".")) } ?? "com.studentathlete.app"
        let workouts: [ExternalWorkout] = await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: 50, sortDescriptors: [sort]) { _, samples, _ in
                let workouts = (samples as? [HKWorkout] ?? [])
                    .filter { !$0.sourceRevision.source.bundleIdentifier.hasPrefix(own) }
                    .map(HealthKitManager.external)
                continuation.resume(returning: workouts)
            }
            store.execute(query)
        }
        return await enrich(workouts)
        #else
        return []
        #endif
    }

    #if canImport(HealthKit)
    /// A Health workout as the plan keeps it: times, activity, average heart rate, distance, source.
    static func external(_ workout: HKWorkout) -> ExternalWorkout {
        let bpm = HKUnit.count().unitDivided(by: .minute())
        var distanceTypes: [HKQuantityTypeIdentifier] = [.distanceWalkingRunning, .distanceCycling, .distanceSwimming,
                                                         .distanceDownhillSnowSports]
        if #available(iOS 18.0, watchOS 11.0, *) {
            distanceTypes += [.distanceRowing, .distancePaddleSports, .distanceCrossCountrySkiing]
        }
        let meters = distanceTypes.lazy
            .compactMap { workout.statistics(for: HKQuantityType($0))?.sumQuantity()?.doubleValue(for: .meter()) }
            .first { $0 > 0 }
        var external = ExternalWorkout(
            start: workout.startDate, end: workout.endDate,
            activity: activityName(workout.workoutActivityType),
            averageHeartRate: workout.statistics(for: HKQuantityType(.heartRate))?.averageQuantity()?.doubleValue(for: bpm),
            source: workout.sourceRevision.source.name, id: workout.uuid.uuidString
        )
        external.distanceKm = meters.map { $0 / 1000 }
        return external
    }
    #endif

    /// Adds what a workout's own samples say (owner, 2026-12-02, docs/HEALTH-DATA-RESEARCH.md B): the heart-rate
    /// series as time in zones (`WorkoutTagging.zoneEffort`), and the effort the athlete rated on the watch itself
    /// (Workout app, iOS 18+), which is their own answer.
    func enrich(_ workouts: [ExternalWorkout]) async -> [ExternalWorkout] {
        var out: [ExternalWorkout] = []
        for var workout in workouts {
            if workout.minutes >= 10 {
                let samples = await heartRateSeries(from: workout.start, to: workout.end)
                workout.heartRateByMinute = WorkoutTagging.byMinute(samples, start: workout.start, end: workout.end)
            }
            workout.ratedEffort = await ratedEffort(from: workout.start, to: workout.end)
            out.append(workout)
        }
        return out
    }

    /// Every heart-rate reading between two moments, oldest first.
    func heartRateSeries(from start: Date, to end: Date) async -> [WorkoutTagging.HeartSample] {
        #if canImport(HealthKit)
        guard isAvailable, end > start else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let bpm = HKUnit.count().unitDivided(by: .minute())
        return await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)
            let query = HKSampleQuery(sampleType: HKQuantityType(.heartRate), predicate: predicate, limit: HKObjectQueryNoLimit,
                                      sortDescriptors: [sort]) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKQuantitySample] ?? []).map {
                    WorkoutTagging.HeartSample(date: $0.startDate, bpm: $0.quantity.doubleValue(for: bpm))
                })
            }
            store.execute(query)
        }
        #else
        return []
        #endif
    }

    /// The effort (1–10) the athlete gave this workout in Apple's Workout app; nil when none (or before iOS 18).
    func ratedEffort(from start: Date, to end: Date) async -> Int? {
        #if canImport(HealthKit)
        guard isAvailable else { return nil }
        if #available(iOS 18.0, watchOS 11.0, *) {
            // The rating is saved for the workout's own time span; a little slack either side.
            let predicate = HKQuery.predicateForSamples(withStart: start.addingTimeInterval(-60), end: end.addingTimeInterval(3600), options: [])
            let values: [Double] = await withCheckedContinuation { continuation in
                let query = HKSampleQuery(sampleType: HKQuantityType(.workoutEffortScore), predicate: predicate, limit: 5,
                                          sortDescriptors: nil) { _, samples, _ in
                    continuation.resume(returning: (samples as? [HKQuantitySample] ?? [])
                        .filter { abs($0.startDate.timeIntervalSince(start)) < 300 }
                        .map { $0.quantity.doubleValue(for: .appleEffortScore()) })
                }
                store.execute(query)
            }
            guard let value = values.first, value >= 1 else { return nil }
            return min(10, Int(value.rounded()))
        }
        return nil
        #else
        return nil
        #endif
    }

    /// Average and highest heart rate between two moments (a finished
    /// session), from a watch or band. nil without data or permission.
    public func heartRate(from start: Date, to end: Date) async -> HeartRateSummary? {
        #if canImport(HealthKit)
        guard isAvailable, end > start else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let bpm = HKUnit.count().unitDivided(by: .minute())
        let values: [Double] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: HKQuantityType(.heartRate), predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKQuantitySample] ?? []).map { $0.quantity.doubleValue(for: bpm) })
            }
            store.execute(query)
        }
        return HeartRateSummary(values)
        #else
        return nil
        #endif
    }

    /// Writes ONE workout for a finished session and returns its UUID, which
    /// the caller stores on `Session.healthKitWorkoutId` so it is never
    /// written twice (§16/§17). Returns the existing id untouched if one is
    /// already recorded.
    public func saveWorkout(start: Date, end: Date, sportSlug: String?, existingId: String?) async -> String? {
        if let existingId { return existingId }
        #if canImport(HealthKit)
        guard isAvailable, end > start else { return nil }
        guard store.authorizationStatus(for: HKObjectType.workoutType()) == .sharingAuthorized else { return nil }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = Self.activityType(for: sportSlug)
        configuration.locationType = .unknown
        let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: .local())
        do {
            try await builder.beginCollection(at: start)
            try await builder.endCollection(at: end)
            let workout = try await builder.finishWorkout()
            return workout?.uuid.uuidString
        } catch {
            return nil
        }
        #else
        return nil
        #endif
    }

    #if canImport(HealthKit)
    /// §16: "the workout type mapped from the sport (.hockey, .soccer,
    /// .traditionalStrengthTraining for gym work)".
    static func activityType(for sportSlug: String?) -> HKWorkoutActivityType {
        switch sportSlug {
        case "soccer": .soccer
        case "football", "flag-football": .americanFootball
        case "basketball", "unified-basketball", "wheelchair-basketball": .basketball
        case "baseball", "beep-baseball": .baseball
        case "softball": .softball
        case "volleyball", "boys-volleyball", "sand-volleyball", "sitting-volleyball": .volleyball
        case "ice-hockey", "inline-hockey", "adapted-floor-hockey", "field-hockey", "field-hockey-goalkeeping": .hockey
        case "lacrosse", "lacrosse-box": .lacrosse
        case "tennis": .tennis
        case "golf", "disc-golf": .golf
        case "swimming-diving", "adapted-swimming", "water-polo": .swimming
        case "cross-country", "track-and-field", "indoor-track-and-field", "unified-track", "para-track", "orienteering": .running
        case "wrestling": .wrestling
        case "gymnastics": .gymnastics
        case "rowing": .rowing
        case "skiing": .downhillSkiing
        case "snowboarding": .snowboarding
        case "fencing": .fencing
        case "badminton": .badminton
        case "table-tennis": .tableTennis
        case "squash": .squash
        case "racquetball": .racquetball
        case "pickleball": .pickleball
        case "team-handball": .handball
        case "rugby": .rugby
        case "archery": .archery
        case "cycling", "mountain-biking", "bmx": .cycling
        case "sailing": .sailing
        case "surfing": .surfingSports
        case "judo": .martialArts
        case "climbing": .climbing
        case "equestrian": .equestrianSports
        case "bowling": .bowling
        case "competitive-dance", "step-team": .socialDance
        case "triathlon", "triathlon-duathlon": .mixedCardio
        default: .traditionalStrengthTraining
        }
    }
    #endif
}

/// A workout from another app or device, as the plan cares about it.
public struct ExternalWorkout: Codable, Sendable, Equatable {
    public var start: Date
    public var end: Date
    public var activity: String
    public var averageHeartRate: Double?
    /// The app or device that recorded it ("Garmin Connect", "Apple Watch"…).
    public var source: String?
    /// The HealthKit sample's UUID (nil in workouts saved before 2026-11-19).
    public var id: String?
    /// Kilometres, when the device measured distance.
    public var distanceKm: Double? = nil
    /// The heart rate minute by minute (`WorkoutTagging.byMinute`); nil when the series doesn't cover the
    /// workout (many non-Apple devices save only an average).
    public var heartRateByMinute: [Double]? = nil
    /// The effort the athlete rated in Apple's Workout app (1–10): their own answer.
    public var ratedEffort: Int? = nil

    public init(start: Date, end: Date, activity: String, averageHeartRate: Double?, source: String? = nil, id: String? = nil) {
        self.start = start
        self.end = end
        self.activity = activity
        self.averageHeartRate = averageHeartRate
        self.source = source
        self.id = id
    }

    /// The brand to name in a sentence ("Your Garmin saw…"); "watch" when unknown.
    public var device: String {
        WearableBrand.name(fromSource: source) ?? "watch"
    }

    public var minutes: Int { max(0, Int(end.timeIntervalSince(start) / 60)) }

    /// How hard it was without asking: the athlete's own watch rating, else the heart rate — time in zones
    /// when the series covers the workout, never below what the average alone says (only ever adds load).
    public func effort(age: Int) -> Int {
        if let ratedEffort { return ratedEffort }
        let average = WearableLoad.effort(averageHeartRate: averageHeartRate, minutes: minutes, age: age)
        return WorkoutTagging.measuredEffort(zones: heartRateByMinute.flatMap { WorkoutTagging.zoneEffort($0, age: age) }, average: average)
    }
}

/// Heart rate over a stretch of time.
public struct HeartRateSummary: Sendable, Equatable {
    public let average: Int
    public let max: Int

    public init?(_ values: [Double]) {
        guard !values.isEmpty else { return nil }
        average = Int((values.reduce(0, +) / Double(values.count)).rounded())
        max = Int((values.max() ?? 0).rounded())
    }

    public init(average: Int, max: Int) {
        self.average = average
        self.max = max
    }
}

