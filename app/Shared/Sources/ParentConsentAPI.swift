import Foundation

/// Asking a parent (GDPR Art. 8, `ParentConsent`): no account needed.
///   POST /consent/requests        { parentEmail, athleteFirstName? } → { id, pollSecret }
///   GET  /consent/requests/:id?secret=…   → { status }
extension APIClient {
    public struct ConsentRequestCreated: Decodable, Sendable {
        public let id: String
        public let pollSecret: String
    }

    private struct ConsentStatusResponse: Decodable, Sendable {
        let status: String
    }

    public func askParent(email: String, firstName: String?) async throws -> ConsentRequestCreated {
        var body: [String: String] = ["parentEmail": email]
        if let firstName, !firstName.isEmpty { body["athleteFirstName"] = firstName }
        var request = URLRequest(url: baseURL.appending(path: "consent/requests"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        let (data, response) = try await perform(request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 201 else {
            throw apiError(from: response, data: data)
        }
        do {
            return try JSONDecoder().decode(ConsentRequestCreated.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }

    public func consentStatus(id: String, secret: String) async throws -> ParentConsentStore.Status {
        var url = baseURL.appending(path: "consent/requests/\(id)")
        url.append(queryItems: [URLQueryItem(name: "secret", value: secret)])
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let (data, response) = try await perform(request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw apiError(from: response, data: data)
        }
        guard let decoded = try? JSONDecoder().decode(ConsentStatusResponse.self, from: data),
              let status = ParentConsentStore.Status(rawValue: decoded.status) else {
            throw APIError.decoding
        }
        return status
    }
}

/// The foreground check: asks the server about the stored request when it's
/// due (`ParentConsentStore.shouldCheck`), never in a loop. A request the
/// server no longer knows (swept after expiring) reads as expired.
@MainActor
public enum ParentConsentCheck {
    @discardableResult
    public static func checkIfDue(apiClient: APIClient, force: Bool = false) async -> ParentConsentStore.Status {
        guard let request = ParentConsentStore.request(),
              force || ParentConsentStore.shouldCheck() else { return ParentConsentStore.status() }
        do {
            let status = try await apiClient.consentStatus(id: request.id, secret: request.secret)
            ParentConsentStore.record(status)
        } catch APIClient.APIError.http(status: 404, _) {
            ParentConsentStore.record(.expired)
        } catch {
            // Offline: try again next time.
        }
        return ParentConsentStore.status()
    }
}
