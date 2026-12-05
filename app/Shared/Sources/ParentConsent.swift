import Foundation

/// GDPR Art. 8 (owner, 2026-12-05: "on the phone only until a parent
/// confirms"). An athlete under 16 whose phone is set to an EU/EEA country
/// or Switzerland uses the whole app on the phone, but nothing personal goes
/// to our server — no account, backup, team, parent summary, shared workout
/// or push token — until a parent says yes on the emailed link
/// (backend/src/routes/consent.js). 16 and up, or anywhere else: never asked.
///
/// Foundation only (engine harness). The one gate every request passes is
/// `APIClient.perform` → `ParentConsent.allows(method:path:serverAllowed:)`.
public enum ParentConsent {
    public static let ageOfConsent = 16

    /// EU27 + Iceland, Liechtenstein, Norway (EEA) + Switzerland.
    public static let regions: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT",
        "LU", "MT", "NL", "PL", "PT", "RO", "SK", "SI", "ES", "SE",
        "IS", "LI", "NO", "CH",
    ]

    /// The day consent stops being needed (the 16th birthday), or nil when
    /// it never was: outside the region, or already 16.
    public static func neededUntil(birthDate: Date, regionCode: String?, now: Date = .now,
                                   calendar: Calendar = .current) -> Date? {
        guard let code = regionCode?.uppercased(), regions.contains(code),
              let sixteen = calendar.date(byAdding: .year, value: ageOfConsent, to: calendar.startOfDay(for: birthDate)),
              now < sixteen else { return nil }
        return sixteen
    }

    public static func needsConsent(birthDate: Date, regionCode: String?, now: Date = .now,
                                    calendar: Calendar = .current) -> Bool {
        neededUntil(birthDate: birthDate, regionCode: regionCode, now: now, calendar: calendar) != nil
    }

    /// Whether personal data may go to the server.
    public static func allowsServer(neededUntil: Date?, approved: Bool, now: Date = .now) -> Bool {
        guard let neededUntil, now < neededUntil else { return true }
        return approved
    }

    /// The one gate for requests while consent is missing: reading (packs,
    /// animations, codes), deleting (account, backups, leaving a team),
    /// asking a parent and reporting content stay possible; anything that
    /// sends data up — signing in, sync, teams, parent email, sharing, push
    /// tokens — doesn't.
    public static func allows(method: String, path: String, serverAllowed: Bool) -> Bool {
        if serverAllowed { return true }
        switch method.uppercased() {
        case "GET", "HEAD", "DELETE": return true
        default:
            let trimmed = path.hasSuffix("/") ? String(path.dropLast()) : path
            return trimmed.hasSuffix("/consent/requests") || trimmed == "consent/requests" || trimmed.hasSuffix("/reports")
        }
    }

    /// The error a held-back request throws (HTTP 451 "Unavailable For Legal Reasons").
    public static let blockedStatus = 451
    public static let blockedCode = "parent_consent_needed"
}

/// What the phone knows about consent, in UserDefaults (`consent.` keys;
/// never backed up — `CloudSync` only takes its own prefixes). Log out keeps
/// it (`LocalWipe`), so the same athlete can sign back in; deleting
/// everything forgets it.
public enum ParentConsentStore {
    public enum Status: String, Sendable {
        case notAsked, pending, approved, declined, expired
    }

    static let neededUntilKey = "consent.neededUntil"
    static let statusKey = "consent.status"
    static let requestIdKey = "consent.requestId"
    static let secretKey = "consent.pollSecret"
    static let parentEmailKey = "consent.parentEmail"
    static let decidedAtKey = "consent.decidedAt"
    static let checkedAtKey = "consent.checkedAt"
    static var keys: [String] { [neededUntilKey, statusKey, requestIdKey, secretKey, parentEmailKey, decidedAtKey, checkedAtKey] }

    /// Called whenever the athlete's birth date is known (onboarding, every launch).
    public static func refresh(birthDate: Date, regionCode: String?, now: Date = .now,
                               calendar: Calendar = .current, defaults: UserDefaults = .standard) {
        if let until = ParentConsent.neededUntil(birthDate: birthDate, regionCode: regionCode, now: now, calendar: calendar) {
            defaults.set(until.timeIntervalSince1970, forKey: neededUntilKey)
        } else {
            defaults.removeObject(forKey: neededUntilKey)
        }
    }

    public static func neededUntil(defaults: UserDefaults = .standard) -> Date? {
        let raw = defaults.double(forKey: neededUntilKey)
        return raw > 0 ? Date(timeIntervalSince1970: raw) : nil
    }

    /// Consent is needed now and no parent has said yes.
    public static func isNeeded(now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        !serverAllowed(now: now, defaults: defaults)
    }

    public static func serverAllowed(now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        ParentConsent.allowsServer(neededUntil: neededUntil(defaults: defaults), approved: status(defaults: defaults) == .approved, now: now)
    }

    public static func status(defaults: UserDefaults = .standard) -> Status {
        defaults.string(forKey: statusKey).flatMap(Status.init(rawValue:)) ?? .notAsked
    }

    public static func parentEmail(defaults: UserDefaults = .standard) -> String? {
        defaults.string(forKey: parentEmailKey)
    }

    /// The open or approved request: what the app polls and sends at sign-in.
    public static func request(defaults: UserDefaults = .standard) -> (id: String, secret: String)? {
        guard let id = defaults.string(forKey: requestIdKey), let secret = defaults.string(forKey: secretKey) else { return nil }
        return (id, secret)
    }

    public static func saveRequest(id: String, secret: String, parentEmail: String, defaults: UserDefaults = .standard) {
        defaults.set(id, forKey: requestIdKey)
        defaults.set(secret, forKey: secretKey)
        defaults.set(parentEmail, forKey: parentEmailKey)
        defaults.set(Status.pending.rawValue, forKey: statusKey)
        defaults.removeObject(forKey: decidedAtKey)
    }

    /// The server's answer for the stored request.
    public static func record(_ status: Status, now: Date = .now, defaults: UserDefaults = .standard) {
        let before = self.status(defaults: defaults)
        defaults.set(status.rawValue, forKey: statusKey)
        defaults.set(now.timeIntervalSince1970, forKey: checkedAtKey)
        if status != before, status == .approved || status == .declined {
            defaults.set(now.timeIntervalSince1970, forKey: decidedAtKey)
        }
    }

    /// Asked on foreground, at most every 5 minutes, while a request is
    /// open — and now and then after a yes, so a parent can withdraw it.
    public static func shouldCheck(now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        guard request(defaults: defaults) != nil, neededUntil(defaults: defaults) != nil else { return false }
        let last = defaults.double(forKey: checkedAtKey)
        let gap: TimeInterval
        switch status(defaults: defaults) {
        case .pending: gap = 5 * 60
        case .approved: gap = 6 * 3600
        case .notAsked, .declined, .expired: return false
        }
        return last == 0 || now.timeIntervalSince1970 - last >= gap
    }

    /// The consent keys, to carry over a log-out.
    public static func snapshot(defaults: UserDefaults = .standard) -> [String: Any] {
        var out: [String: Any] = [:]
        for key in keys { if let value = defaults.object(forKey: key) { out[key] = value } }
        return out
    }

    public static func restore(_ snapshot: [String: Any], defaults: UserDefaults = .standard) {
        for (key, value) in snapshot { defaults.set(value, forKey: key) }
    }
}
