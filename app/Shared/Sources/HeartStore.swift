import Foundation

/// Daily resting heart rate and HRV from Apple Health, per device, kept on
/// this phone only (`health.` keys are never backed up — Health data stays
/// on the device). The check-in and the twin read it through `HeartSignals`.
@MainActor
enum HeartStore {
    /// Day → device → value.
    static let restingKey = "health.heart.resting.v2"
    static let variabilityKey = "health.heart.variability.v2"
    /// Breathing rate and wrist temperature during sleep (research D), by morning.
    static let breathingKey = "health.night.breathing.v1"
    static let temperatureKey = "health.night.temperature.v1"
    /// Enough for a 28-night usual now and two months ago.
    static let keepDays = 100

    static var resting: [HeartNight] { load(restingKey) }
    static var variability: [HeartNight] { load(variabilityKey) }
    static var breathing: [HeartNight] { load(breathingKey) }
    static var temperature: [HeartNight] { load(temperatureKey) }

    /// Reads the last 90 days of resting heart rate and HRV and 60 nights of
    /// breathing rate and wrist temperature from Health (any watch or band that writes
    /// there). When anything new arrived, the plan and Home redraw with it.
    static func refresh() async {
        #if canImport(HealthKit)
        guard HealthKitManager.shared.isAvailable, !DemoData.isEnabled else { return }
        let rhr = await HealthKitManager.shared.dailyBySource(resting: true, days: 90)
        let hrv = await HealthKitManager.shared.dailyBySource(resting: false, days: 90)
        let breaths = await HealthKitManager.shared.nightlyBySource(temperature: false, days: 60)
        let wrist = await HealthKitManager.shared.nightlyBySource(temperature: true, days: 60)
        let restingChanged = save(rhr, key: restingKey)
        let variabilityChanged = save(hrv, key: variabilityKey)
        let breathingChanged = save(breaths, key: breathingKey, decimals: 10)
        let temperatureChanged = save(wrist, key: temperatureKey, decimals: 100)
        let changed = restingChanged || variabilityChanged || breathingChanged || temperatureChanged
        if changed { NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil) }
        #endif
    }

    /// Daily values from the Google Health API (Fitbit, Pixel Watch), kept as their own device: the signals
    /// compare one device with itself, so a Fitbit learns its own usual. Returns whether anything changed.
    @discardableResult
    static func merge(_ values: [GoogleHealth.Daily], kind: GoogleHealth.DailyKind) -> Bool {
        let nights = values.map { HeartNight(date: $0.date, value: $0.value, source: GoogleHealth.source) }
        switch kind {
        case .restingHeartRate: return save(nights, key: restingKey)
        case .variability: return save(nights, key: variabilityKey)
        case .breathing: return save(nights, key: breathingKey, decimals: 10)
        case .temperature: return save(nights, key: temperatureKey, decimals: 100)
        }
    }

    /// Forgets one device's values (Google disconnected).
    static func forget(source: String) {
        for key in [restingKey, variabilityKey, breathingKey, temperatureKey] {
            guard var stored = UserDefaults.standard.dictionary(forKey: key) as? [String: [String: Double]] else { continue }
            for day in stored.keys { stored[day]?.removeValue(forKey: source) }
            UserDefaults.standard.set(stored.filter { !$0.value.isEmpty }, forKey: key)
        }
    }

    /// This morning, read the careful way.
    static func morning(now: Date = .now, calendar: Calendar = .current) -> HeartMorning {
        HeartSignals.morning(restingHeartRate: resting, variability: variability, breathing: breathing, temperature: temperature,
                             now: now, calendar: calendar)
    }

    private static func load(_ key: String) -> [HeartNight] {
        let stored = UserDefaults.standard.dictionary(forKey: key) as? [String: [String: Double]] ?? [:]
        var nights: [HeartNight] = []
        for (day, sources) in stored {
            guard let date = TwinInputBuilder.day(day, calendar: .current) else { continue }
            for (source, value) in sources {
                nights.append(HeartNight(date: date, value: value, source: source))
            }
        }
        // By day, then device, so the order is the same every time.
        nights.sort { first, second in
            if first.date != second.date { return first.date < second.date }
            return (first.source ?? "") < (second.source ?? "")
        }
        return nights
    }

    /// Merges what Health returned (it may hold less than we kept: a reset
    /// phone, a watch unpaired) and drops days older than `keepDays`.
    /// Returns whether anything changed; writes only then.
    private static func save(_ nights: [HeartNight], key: String, decimals: Double = 10) -> Bool {
        guard !nights.isEmpty else { return false }
        let before = UserDefaults.standard.dictionary(forKey: key) as? [String: [String: Double]] ?? [:]
        var values = before
        for night in nights where night.value > 0 {
            values[DayKey.of(night.date), default: [:]][night.source ?? "unknown"] = (night.value * decimals).rounded() / decimals
        }
        let cutoff = DayKey.of(Calendar.current.date(byAdding: .day, value: -keepDays, to: .now) ?? .now)
        values = values.filter { $0.key >= cutoff }
        guard values != before else { return false }
        UserDefaults.standard.set(values, forKey: key)
        return true
    }
}
