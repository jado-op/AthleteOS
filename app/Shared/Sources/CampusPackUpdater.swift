#if os(iOS) && !APP_EXTENSION
import CryptoKit
import Foundation

/// Fetches a newer Campus pack from the server (owner, 2026-12-09: "ja" to a signed pack; spec §7.10).
/// Order: the manifest's Ed25519 signature against the key built into the app → schema, release, app
/// build and size limits → the pack → its exact size and sha256 → it decodes with lessons → installed
/// (`CampusPackCache.install`), used from the next launch. Any failure leaves everything as it was;
/// the bundled pack always works offline. Nothing about the athlete is sent: two plain GETs.
enum CampusPackUpdater {
    /// The public half of the server's signing key (`backend/routes/campus.js`, key id campus-2026-12).
    static let publicKey = "I3Fh9v6f6Kz8RTPq6XMP1IE5CMq7G1oSBs7PbaOKzgg="
    static let maxBytes = 8_000_000

    struct Envelope: Decodable {
        let manifest: String
        let signature: String
    }

    struct Manifest: Decodable {
        let release: Int
        let schemaVersion: Int
        let sha256: String
        let bytes: Int
        let minimumAppBuild: Int
        let alg: String
    }

    /// The manifest, only when its signature is valid for this exact text.
    static func verified(_ envelope: Envelope, key: String = publicKey) -> Manifest? {
        guard let text = envelope.manifest.data(using: .utf8),
              let signature = Data(base64Encoded: envelope.signature),
              let raw = Data(base64Encoded: key),
              let publicKey = try? Curve25519.Signing.PublicKey(rawRepresentation: raw),
              publicKey.isValidSignature(signature, for: text) else { return nil }
        return try? JSONDecoder().decode(Manifest.self, from: text)
    }

    static func refresh(packsBaseURL: URL, session: URLSession = .shared) async {
        do {
            var request = URLRequest(url: packsBaseURL.appending(path: "campus/manifest.json"))
            request.timeoutInterval = 15
            let (data, response) = try await session.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200,
                  let envelope = try? JSONDecoder().decode(Envelope.self, from: data),
                  let manifest = verified(envelope) else { return }
            let active = max(campusPackRelease, CampusPackCache.info()?.release ?? 0)
            let build = Int(Double(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "") ?? 0)
            guard manifest.alg == "Ed25519", manifest.schemaVersion == CampusPackCache.schemaVersion,
                  manifest.release > active, manifest.minimumAppBuild <= build,
                  manifest.bytes > 0, manifest.bytes <= maxBytes else { return }
            var packRequest = URLRequest(url: packsBaseURL.appending(path: "campus/pack.json"))
            packRequest.timeoutInterval = 60
            let (pack, packResponse) = try await session.data(for: packRequest)
            guard (packResponse as? HTTPURLResponse)?.statusCode == 200, pack.count == manifest.bytes,
                  CampusPackCache.sha256Hex(pack) == manifest.sha256,
                  let json = String(data: pack, encoding: .utf8),
                  let decoded = CampusPackStore.decode(json), !decoded.lessons.isEmpty else { return }
            try CampusPackCache.install(pack, info: .init(release: manifest.release, sha256: manifest.sha256,
                                                          schemaVersion: manifest.schemaVersion))
        } catch {
            // Offline or a bad answer: the pack in use stays.
        }
    }
}
#else
import Foundation

/// Widgets and the Watch compile the screens that call this; only the iPhone app downloads packs.
enum CampusPackUpdater {
    static func refresh(packsBaseURL: URL, session: URLSession = .shared) async {}
}
#endif
