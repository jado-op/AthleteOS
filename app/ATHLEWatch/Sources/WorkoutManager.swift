import Foundation
import HealthKit
import Observation

/// §16: "Start an HKWorkoutSession with an HKLiveWorkoutBuilder when the
/// session begins... That is what keeps the app foregrounded between sets,
/// and it gives heart rate and active energy free. Ending it writes one
/// HKWorkout — store its UUID on Session.healthKitWorkoutId so the phone
/// never writes a duplicate." Everything degrades gracefully when Health
/// access is denied: the session still logs, it just isn't kept alive or
/// written to Health.
///
/// V9 Watch (2026-12-11): also pause / resume, distance for runs, walks and rides, the average heart rate and the
/// heart-rate zone (208 − 0.7 × age, the same max the phone's effort zones use). A free activity tracked here
/// (practice, a run, a ride) is only a Health workout: the phone imports it and asks what it was, like any other.
@MainActor
@Observable
final class WorkoutManager: NSObject {
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    private(set) var heartRate: Double = 0
    private(set) var averageHeartRate: Double = 0
    private(set) var activeEnergy: Double = 0
    private(set) var distance: Double = 0
    private(set) var isRunning = false
    private(set) var isPaused = false
    /// Set when Health couldn't run the workout: the sets still save; heart rate stops.
    private(set) var problem: String?
    /// Wall-clock start, and time spent paused (the clock shows moving time).
    private(set) var startDate: Date?
    private var pausedAt: Date?
    private var pausedTotal: TimeInterval = 0

    /// The athlete's age, for the zone's max heart rate.
    var age: Int = 16

    static func activityType(forSport slug: String, hasSportDrills: Bool) -> HKWorkoutActivityType {
        guard hasSportDrills else { return .traditionalStrengthTraining }
        return sportType(slug) ?? .traditionalStrengthTraining
    }

    /// The sport's own Health type (practice tracked on the Watch shows as that sport in Health).
    static func sportType(_ slug: String) -> HKWorkoutActivityType? {
        let map: [String: HKWorkoutActivityType] = [
            "soccer": .soccer, "football": .americanFootball, "flag-football": .americanFootball,
            "basketball": .basketball, "unified-basketball": .basketball, "wheelchair-basketball": .basketball,
            "baseball": .baseball, "softball": .softball, "volleyball": .volleyball, "boys-volleyball": .volleyball,
            "sand-volleyball": .volleyball, "tennis": .tennis, "ice-hockey": .hockey, "inline-hockey": .hockey,
            "field-hockey": .hockey, "lacrosse": .lacrosse, "lacrosse-box": .lacrosse, "rugby": .rugby,
            "wrestling": .wrestling, "golf": .golf, "rowing": .rowing, "cycling": .cycling, "gymnastics": .gymnastics,
            "fencing": .fencing, "badminton": .badminton, "table-tennis": .tableTennis, "squash": .squash,
            "team-handball": .handball, "climbing": .climbing, "track-and-field": .trackAndField,
            "cross-country": .running, "water-polo": .waterPolo, "martial-arts": .martialArts, "judo": .martialArts,
            "bowling": .bowling, "archery": .archery, "skiing": .downhillSkiing, "surfing": .surfingSports,
            "racquetball": .racquetball, "pickleball": .pickleball, "disc-golf": .discSports, "ultimate": .discSports,
            "swimming": .swimming, "dance": .cardioDance, "cheerleading": .gymnastics, "boxing": .boxing,
        ]
        return map[slug]
    }

    /// Moving time in seconds at `date`.
    func elapsed(at date: Date = .now) -> Int {
        guard let startDate else { return 0 }
        let paused = pausedTotal + (pausedAt.map { date.timeIntervalSince($0) } ?? 0)
        return max(0, Int(date.timeIntervalSince(startDate) - paused))
    }

    /// 1 … 5 from the share of the max heart rate (under 60 %, 60–70, 70–80, 80–90, 90+); nil without a reading.
    var zone: Int? {
        guard heartRate > 0 else { return nil }
        let max = 208 - 0.7 * Double(age)
        let share = heartRate / max
        switch share {
        case ..<0.6: return 1
        case ..<0.7: return 2
        case ..<0.8: return 3
        case ..<0.9: return 4
        default: return 5
        }
    }

    func start(activity: HKWorkoutActivityType, outdoor: Bool = false) {
        startDate = .now
        guard HKHealthStore.isHealthDataAvailable(), session == nil else { return }
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        let read: Set<HKObjectType> = [
            HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling),
        ]
        store.requestAuthorization(toShare: share, read: read) { [weak self] granted, _ in
            guard granted else { return }
            Task { @MainActor in self?.begin(activity, outdoor: outdoor) }
        }
    }

    private func begin(_ activity: HKWorkoutActivityType, outdoor: Bool) {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = activity
        configuration.locationType = outdoor ? .outdoor : .unknown
        do {
            let session = try HKWorkoutSession(healthStore: store, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
            session.delegate = self
            builder.delegate = self
            self.session = session
            self.builder = builder
            let begun = startDate ?? Date()
            session.startActivity(with: begun)
            builder.beginCollection(withStart: begun) { _, _ in }
            isRunning = true
        } catch {
            isRunning = false
            problem = "Heart rate is off for this session — your sets still save."
        }
    }

    func pause() {
        guard !isPaused else { return }
        isPaused = true
        pausedAt = .now
        session?.pause()
    }

    func resume() {
        guard isPaused else { return }
        if let pausedAt { pausedTotal += Date.now.timeIntervalSince(pausedAt) }
        pausedAt = nil
        isPaused = false
        session?.resume()
    }

    /// Ends the workout and hands back the saved HKWorkout's UUID (nil if
    /// Health access wasn't granted or nothing was running).
    func end(completion: @escaping @MainActor (String?) -> Void) {
        if isPaused { resume() }
        guard let session, let builder else {
            completion(nil)
            return
        }
        session.end()
        isRunning = false
        builder.endCollection(withEnd: Date()) { _, _ in
            builder.finishWorkout { workout, _ in
                let id = workout?.uuid.uuidString
                Task { @MainActor in completion(id) }
            }
        }
        self.session = nil
        self.builder = nil
    }

    /// Throws the workout away (nothing written to Health).
    func discard() {
        session?.end()
        builder?.discardWorkout()
        session = nil
        builder = nil
        isRunning = false
    }

    fileprivate func failed() {
        isRunning = false
        problem = "Heart rate stopped — your sets still save."
    }

    fileprivate func update(heartRate: Double?, average: Double?, energy: Double?, distance: Double?) {
        if let heartRate { self.heartRate = heartRate }
        if let average { self.averageHeartRate = average }
        if let energy { self.activeEnergy = energy }
        if let distance { self.distance = distance }
    }
}

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let bpmUnit = HKUnit.count().unitDivided(by: .minute())
        let heart = workoutBuilder.statistics(for: HKQuantityType(.heartRate))
        let bpm = heart?.mostRecentQuantity()?.doubleValue(for: bpmUnit)
        let average = heart?.averageQuantity()?.doubleValue(for: bpmUnit)
        let kcal = workoutBuilder.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?.doubleValue(for: .kilocalorie())
        let walked = workoutBuilder.statistics(for: HKQuantityType(.distanceWalkingRunning))?.sumQuantity()?.doubleValue(for: .meter())
        let rode = workoutBuilder.statistics(for: HKQuantityType(.distanceCycling))?.sumQuantity()?.doubleValue(for: .meter())
        let metres = (walked ?? 0) + (rode ?? 0)
        Task { @MainActor in self.update(heartRate: bpm, average: average, energy: kcal, distance: metres > 0 ? metres : nil) }
    }
}

extension WorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState, date: Date
    ) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in self.failed() }
    }
}
