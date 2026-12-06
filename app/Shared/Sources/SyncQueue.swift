import Foundation
import SwiftData

/// §3: "Writes are queued, never lost... the drain is idempotent on
/// clientId." Sessions are always logged locally first (`SessionLogger`) and
/// are fully usable before this ever runs; this is what pushes them to the
/// backend when connectivity allows. Safe to call as often as convenient —
/// app foreground, reconnect, a manual retry — since every push is
/// idempotent by `clientId` on the server (§14, §21's sync idempotency test).
@MainActor
public struct SyncQueue {
    private let apiClient: APIClient
    private let tokenStore: any TokenStore
    private let modelContext: ModelContext

    public init(apiClient: APIClient, tokenStore: any TokenStore, modelContext: ModelContext) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
        self.modelContext = modelContext
    }

    /// Pushes every locally-logged session not yet marked synced. A session
    /// that fails to push (offline, server error, not signed in yet) is left
    /// untouched — `syncedAt` stays nil, so the very next drain retries it —
    /// and one session's failure never affects any other already-synced or
    /// still-pending session.
    @discardableResult
    public func drainPendingSessions() async -> (succeeded: Int, failed: Int) {
        // Swift 5 flattens `try?` against an already-Optional return type, so
        // this single `guard let` covers both "not signed in yet" (nil) and
        // "Keychain read failed" (throw) the same way.
        guard let token = try? tokenStore.read() else { return (0, 0) }

        // Only finished sessions: one still open (the phone locked during a
        // rest) goes up once it ends, with every set.
        let descriptor = FetchDescriptor<Session>(predicate: #Predicate { $0.syncedAt == nil && $0.endedAt != nil })
        guard let pending = try? modelContext.fetch(descriptor) else { return (0, 0) }

        var succeeded = 0
        var failed = 0
        func request(for session: Session) -> APIClient.SyncSessionRequest {
            APIClient.SyncSessionRequest(
                session: .init(
                    clientId: session.clientId, startedAt: session.startedAt, endedAt: session.endedAt,
                    sessionRPE: session.sessionRPE, minutes: session.minutes,
                    source: session.source.rawValue, plannedSessionId: session.plannedSession?.id,
                    healthKitWorkoutId: session.healthKitWorkoutId
                ),
                sets: session.sets.map { set in
                    .init(
                        clientId: set.clientId, itemSlug: set.itemSlug, setIndex: set.setIndex,
                        reps: set.reps, weightKg: set.weightKg, seconds: set.seconds,
                        distanceM: set.distanceM, contacts: set.contacts, side: set.side
                    )
                }
            )
        }
        for session in pending {
            // Deleted while an earlier one was on its way (history, log out): skip it.
            guard !session.isDeleted, session.modelContext != nil else { continue }
            let sent = request(for: session)
            do {
                try await apiClient.syncSession(sent, sessionToken: token)
                guard !session.isDeleted, session.modelContext != nil else { continue }
                // Edited while it was on its way: it stays pending and goes up again.
                if Self.same(sent, request(for: session)) { session.syncedAt = .now }
                succeeded += 1
            } catch {
                failed += 1
            }
        }

        try? modelContext.save()
        return (succeeded, failed)
    }

    /// Pushes every check-in created or edited since its last push. The
    /// server upserts per athlete per day (§14), so a retry or an edit never
    /// creates a second row for the same morning.
    @discardableResult
    public func drainPendingCheckIns() async -> (succeeded: Int, failed: Int) {
        guard let token = try? tokenStore.read() else { return (0, 0) }
        let descriptor = FetchDescriptor<CheckIn>(predicate: #Predicate { $0.syncedAt == nil })
        guard let pending = try? modelContext.fetch(descriptor) else { return (0, 0) }

        var succeeded = 0
        var failed = 0
        func payload(for checkIn: CheckIn) -> APIClient.CheckInPayload {
            APIClient.CheckInPayload(
                clientId: checkIn.clientId, date: checkIn.date, sleepQuality: checkIn.sleepQuality,
                sleepHours: checkIn.sleepHours, soreness: checkIn.soreness, sorenessAreas: checkIn.sorenessAreas,
                energy: checkIn.energy, stress: checkIn.stress,
                readinessBand: checkIn.readinessBand?.rawValue, readinessZ: checkIn.readinessZ
            )
        }
        for checkIn in pending {
            guard !checkIn.isDeleted, checkIn.modelContext != nil else { continue }
            let sent = payload(for: checkIn)
            do {
                try await apiClient.syncCheckIn(sent, sessionToken: token)
                guard !checkIn.isDeleted, checkIn.modelContext != nil else { continue }
                if Self.same(sent, payload(for: checkIn)) { checkIn.syncedAt = .now }
                succeeded += 1
            } catch {
                failed += 1
            }
        }
        try? modelContext.save()
        return (succeeded, failed)
    }

    /// Two payloads say the same thing (an edit in flight makes them differ).
    private static func same<T: Encodable>(_ a: T, _ b: T) -> Bool {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let x = try? encoder.encode(a), let y = try? encoder.encode(b) else { return false }
        return x == y
    }
}
