#if os(iOS) && !APP_EXTENSION
import AuthenticationServices
import CryptoKit
import Foundation
import Security
import UIKit

/// Fitbit and Pixel Watch without Apple Health (owner, 2026-12-08): the athlete signs in with Google once
/// (system browser, PKCE, read-only scopes), and the phone reads the Google Health API itself. The tokens stay in
/// this phone's keychain (never backed up, never on our server); what comes back joins the same stores Apple Health
/// fills (`ExternalWorkoutStore`, `MeasuredSleepStore`, `HeartStore`), so the plan, the check-in and the twin read
/// it like any watch. Shown only when the build has a Google client ID (`GoogleHealthClientID` in Info.plist).
@MainActor
final class GoogleHealthSync: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    static let shared = GoogleHealthSync()

    @Published private(set) var connected = GoogleHealthSync.refreshToken != nil
    @Published private(set) var working = false
    @Published private(set) var problem: String?

    /// The iOS OAuth client from the Google Cloud project (public, not a secret). Empty = the feature is off.
    nonisolated static var clientID: String {
        (Bundle.main.object(forInfoDictionaryKey: "GoogleHealthClientID") as? String ?? "").trimmingCharacters(in: .whitespaces)
    }
    nonisolated static var isAvailable: Bool { clientID.hasSuffix(".apps.googleusercontent.com") }
    /// Google's redirect for an iOS client: the reversed client ID as the scheme.
    private nonisolated static var scheme: String {
        "com.googleusercontent.apps." + clientID.replacingOccurrences(of: ".apps.googleusercontent.com", with: "")
    }
    private nonisolated static var redirect: String { scheme + ":/oauth2redirect" }

    // MARK: Sign in and out

    func connect() async {
        guard Self.isAvailable, !working else { return }
        working = true
        problem = nil
        defer { working = false }
        let verifier = Self.randomURLSafe(64)
        let challenge = Data(SHA256.hash(data: Data(verifier.utf8))).base64URL
        let state = Self.randomURLSafe(24)
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        components.queryItems = [
            .init(name: "client_id", value: Self.clientID), .init(name: "redirect_uri", value: Self.redirect),
            .init(name: "response_type", value: "code"), .init(name: "scope", value: GoogleHealth.scopes.joined(separator: " ")),
            .init(name: "code_challenge", value: challenge), .init(name: "code_challenge_method", value: "S256"),
            .init(name: "state", value: state), .init(name: "access_type", value: "offline"), .init(name: "prompt", value: "consent"),
        ]
        guard let url = components.url else { return }
        do {
            let callback = try await signIn(url)
            let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
            guard items.first(where: { $0.name == "state" })?.value == state,
                  let code = items.first(where: { $0.name == "code" })?.value else {
                problem = items.contains { $0.name == "error" } ? "Google didn't give access. Nothing was connected." : nil
                return
            }
            let token = try await Self.token([
                "grant_type": "authorization_code", "code": code, "code_verifier": verifier,
                "client_id": Self.clientID, "redirect_uri": Self.redirect,
            ])
            guard let refresh = token.refresh_token else {
                problem = "Google didn't give lasting access. Try again."
                return
            }
            Self.refreshToken = refresh
            access = (token.access_token, Date.now.addingTimeInterval(Double(token.expires_in ?? 3600) - 60))
            connected = true
            UserDefaults.standard.removeObject(forKey: Self.lastReadKey)
            await self.refresh(force: true)
        } catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
            // Closed the sheet: nothing to say.
        } catch {
            problem = "Couldn't reach Google. Check the connection and try again."
        }
    }

    /// Signs out at Google too and forgets every Google reading kept on this phone. Workouts already in the
    /// athlete's training stay (they're their sessions now).
    func disconnect() async {
        if let token = Self.refreshToken {
            var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/revoke")!)
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.httpBody = Self.form(["token": token])
            _ = try? await URLSession.shared.data(for: request)
        }
        Self.refreshToken = nil
        access = nil
        connected = false
        for key in [Self.workoutsKey, Self.lastReadKey] { UserDefaults.standard.removeObject(forKey: key) }
        HeartStore.forget(source: GoogleHealth.source)
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
    }

    private func signIn(_ url: URL) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: Self.scheme) { callback, error in
                if let callback { continuation.resume(returning: callback) } else { continuation.resume(throwing: error ?? URLError(.cancelled)) }
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            if !session.start() { continuation.resume(throwing: URLError(.cannotConnectToHost)) }
        }
    }

    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first ?? ASPresentationAnchor()
        }
    }

    // MARK: Reading

    private static let workoutsKey = "health.google.workouts.v1"
    private static let lastReadKey = "health.google.lastRead"
    private var access: (token: String, until: Date)?

    /// The workouts of the last days, as `ExternalWorkout`s (what `ExternalWorkoutStore.refresh` merges in).
    static var workouts: [ExternalWorkout] {
        guard refreshToken != nil, let data = UserDefaults.standard.data(forKey: workoutsKey),
              let saved = try? JSONDecoder().decode([GoogleHealth.Workout].self, from: data) else { return [] }
        return saved.map { workout in
            var external = ExternalWorkout(start: workout.start, end: workout.end, activity: workout.activity,
                                           averageHeartRate: workout.averageHeartRate, source: GoogleHealth.source, id: workout.id)
            external.distanceKm = workout.distanceKm
            return external
        }
    }

    /// Reads Google at most every 20 minutes (the app calls it on every open, before the Health reads):
    /// workouts of the last 3 days, 28 nights, 90 days of resting heart rate and HRV, 60 of breathing and temperature.
    func refresh(force: Bool = false, now: Date = .now, calendar: Calendar = .current) async {
        guard Self.isAvailable, connected, !working || force, !DemoData.isEnabled else { return }
        if !force, let last = UserDefaults.standard.object(forKey: Self.lastReadKey) as? Date, now.timeIntervalSince(last) < 20 * 60 { return }
        guard let token = await accessToken() else { return }
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        func back(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now)) ?? now }

        if let data = await Self.all("exercise", from: back(3), to: tomorrow, token: token) {
            let workouts = data.flatMap { GoogleHealth.workouts($0) }.filter { $0.end <= now }
            UserDefaults.standard.set(try? JSONEncoder().encode(workouts), forKey: Self.workoutsKey)
        }
        if let data = await Self.all("sleep", from: back(27), to: tomorrow, token: token) {
            MeasuredSleepStore.merge(google: data.flatMap { GoogleHealth.nights($0, calendar: calendar) }, now: now, calendar: calendar)
        }
        var changed = false
        for kind in GoogleHealth.DailyKind.allCases {
            let days = (kind == .restingHeartRate || kind == .variability) ? 90 : 60
            guard let data = await Self.all(kind.rawValue, from: back(days), to: tomorrow, token: token) else { continue }
            changed = HeartStore.merge(data.flatMap { GoogleHealth.daily($0, kind: kind, calendar: calendar) }, kind: kind) || changed
        }
        UserDefaults.standard.set(now, forKey: Self.lastReadKey)
        if changed { NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil) }
    }

    /// Every page of one type (at most 20, a safe bound); nil when Google refused (then nothing is replaced).
    private static func all(_ type: String, from: Date, to: Date, token: String) async -> [Data]? {
        var pages: [Data] = []
        var next: String?
        for _ in 0..<20 {
            guard let url = GoogleHealth.url(type, from: from, to: to, pageToken: next) else { return nil }
            var request = URLRequest(url: url)
            request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
            guard let (data, response) = try? await URLSession.shared.data(for: request),
                  (response as? HTTPURLResponse)?.statusCode == 200 else { return pages.isEmpty ? nil : pages }
            pages.append(data)
            next = GoogleHealth.page(data)?.nextPageToken
            if (next ?? "").isEmpty { break }
        }
        return pages
    }

    private func accessToken() async -> String? {
        if let access, access.until > .now { return access.token }
        guard let refresh = Self.refreshToken,
              let token = try? await Self.token(["grant_type": "refresh_token", "refresh_token": refresh, "client_id": Self.clientID]) else { return nil }
        if token.access_token.isEmpty {
            // Access was taken back at Google (or expired): show it as not connected.
            Self.refreshToken = nil
            connected = false
            return nil
        }
        access = (token.access_token, Date.now.addingTimeInterval(Double(token.expires_in ?? 3600) - 60))
        return token.access_token
    }

    private struct Token: Decodable {
        var access_token: String
        var expires_in: Int?
        var refresh_token: String?
    }

    /// The token endpoint. A refused refresh (400 invalid_grant) comes back as an empty token, a network error throws.
    private static func token(_ fields: [String: String]) async throws -> Token {
        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = form(fields)
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 400 || status == 401 { return Token(access_token: "") }
        guard status == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(Token.self, from: data)
    }

    private static func form(_ fields: [String: String]) -> Data {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return Data(fields.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")" }
            .joined(separator: "&").utf8)
    }

    private static func randomURLSafe(_ count: Int) -> String {
        var bytes = [UInt8](repeating: 0, count: count)
        _ = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        return Data(bytes).base64URL
    }

    // MARK: Keychain (this device only, never in a backup)

    private static let service = "com.studentathlete.app.googlehealth"

    nonisolated static var refreshToken: String? {
        get {
            let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                        kSecAttrAccount as String: "refresh", kSecReturnData as String: true,
                                        kSecMatchLimit as String: kSecMatchLimitOne]
            var result: AnyObject?
            guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
            return String(data: data, encoding: .utf8)
        }
        set {
            let match: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                        kSecAttrAccount as String: "refresh"]
            SecItemDelete(match as CFDictionary)
            guard let newValue else { return }
            var add = match
            add[kSecValueData as String] = Data(newValue.utf8)
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(add as CFDictionary, nil)
        }
    }
}

private extension Data {
    var base64URL: String {
        base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
#else
import Foundation

/// The Watch app and the widgets don't sign in to Google: the same names, switched off.
@MainActor
final class GoogleHealthSync: ObservableObject {
    static let shared = GoogleHealthSync()
    @Published private(set) var connected = false
    @Published private(set) var working = false
    @Published private(set) var problem: String?
    nonisolated static var isAvailable: Bool { false }
    static var workouts: [ExternalWorkout] { [] }
    func connect() async {}
    func disconnect() async {}
    func refresh(force: Bool = false, now: Date = .now, calendar: Calendar = .current) async {}
}
#endif
