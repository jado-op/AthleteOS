import Foundation

/// Asking for an App Store rating only after a good moment (a new personal
/// best) — never on a day pain was reported, a low check-in or a game the
/// athlete rated poorly, never twice for the same app version, never twice
/// within four months, and not in the first week.
public enum RatingMoment {
    static let lastAskedKey = "rating.lastAsked"
    static let lastAskedVersionKey = "rating.lastAskedVersion"

    public static func shouldAsk(now: Date, firstUse: Date, lastAsked: Date?, painToday: Bool, roughDay: Bool = false,
                                 version: String? = nil, lastAskedVersion: String? = nil, calendar: Calendar = .current) -> Bool {
        guard !painToday, !roughDay else { return false }
        if let version, version == lastAskedVersion { return false }
        guard let week = calendar.date(byAdding: .day, value: 7, to: firstUse), now >= week else { return false }
        if let lastAsked, let next = calendar.date(byAdding: .day, value: 120, to: lastAsked), now < next { return false }
        return true
    }

    /// A day that isn't a good moment: a game rated "Poorly" or "Not my best"
    /// (1–2 of 5), or a check-in that eased today's training (amber or red).
    public static func roughDay(gameRatings: [Int], bands: [ReadinessBand?]) -> Bool {
        gameRatings.contains { (1...2).contains($0) } || bands.contains { $0 == .amber || $0 == .red }
    }

    /// "1.0 (241)": the marketing version stays 1.0, so the build tells versions apart.
    public static func appVersion(_ info: [String: Any]? = Bundle.main.infoDictionary) -> String? {
        guard let short = info?["CFBundleShortVersionString"] as? String else { return nil }
        let build = info?["CFBundleVersion"] as? String
        return build.map { "\(short) (\($0))" } ?? short
    }

    static let firstUseKey = "rating.firstUse"

    /// The first day the app was opened on this phone (set once).
    public static var firstUse: Date {
        if let date = UserDefaults.standard.object(forKey: firstUseKey) as? Date { return date }
        UserDefaults.standard.set(Date.now, forKey: firstUseKey)
        return .now
    }

    /// Whether to ask now (and remember that we did, with the app version).
    public static func consume(firstUse: Date, now: Date = .now, roughDay: Bool = false) -> Bool {
        let defaults = UserDefaults.standard
        let last = defaults.object(forKey: lastAskedKey) as? Date
        let version = appVersion()
        guard shouldAsk(now: now, firstUse: firstUse, lastAsked: last, painToday: PainStore.report(on: now) != nil, roughDay: roughDay,
                        version: version, lastAskedVersion: defaults.string(forKey: lastAskedVersionKey)) else { return false }
        defaults.set(now, forKey: lastAskedKey)
        if let version { defaults.set(version, forKey: lastAskedVersionKey) }
        return true
    }
}
