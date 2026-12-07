import SwiftData
import SwiftUI

/// §15's six onboarding screens, this batch wiring the first two plus the
/// pack download that follows them: age gate (§2) → Sign in with Apple →
/// downloads the core pack, "and the app is usable the moment the pack
/// lands." Sport/position/season/equipment/coach/HealthKit are later work —
/// there is no sport catalogue pack to choose from until M6 generates one.
///
/// Marked `@MainActor` explicitly (redundant with `View`'s own `body`, but
/// not with its other methods) so every method here — including the ones
/// called from async `Task` closures — stays on the same isolation domain as
/// the `ModelContext` and SwiftUI state it touches; `SWIFT_STRICT_CONCURRENCY
/// = complete` (project.yml) enforces this at compile time, not just review.
@MainActor
public struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var step: Step = .ageGate
    @State private var birthDate: Date?
    @State private var errorMessage: String?
    @State private var showingDemo = false
    @State private var askingParent = false
    /// Under 16 in the EU: no account until a parent agrees (ParentConsent).
    private var consent = ParentConsentGate()

    private let apiClient: APIClient
    private let packDownloader: PackDownloader
    private let onComplete: () -> Void
    private let onRestoring: (Bool) -> Void

    private enum Step {
        case ageGate
        case signIn
        case downloadingCore
    }

    /// `onRestoring(true)` while a returning athlete's backup is brought
    /// back after sign-in, so the root view can hold off deciding between
    /// setup and the app until the restored sports are in.
    public init(apiClient: APIClient, packDownloader: PackDownloader,
                onRestoring: @escaping (Bool) -> Void = { _ in }, onComplete: @escaping () -> Void) {
        self.apiClient = apiClient
        self.packDownloader = packDownloader
        self.onRestoring = onRestoring
        self.onComplete = onComplete
    }

    public var body: some View {
        Group {
            switch step {
            case .ageGate:
                AgeGateView { dob in
                    birthDate = dob
                    ParentConsentRegion.refresh(birthDate: dob)
                    step = .signIn
                }
            case .signIn:
                signInStep
            case .downloadingCore:
                downloadingStep
            }
        }
    }

    private var signInStep: some View {
        VStack(spacing: 0) {
            HStack {
                CircleIconButton(systemImage: "chevron.left", accessibilityLabel: "Back") { step = .ageGate }
                StepProgressBar(progress: 0.3)
                    .padding(.leading, 16)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    // V9: the first screen's one aura card (training lemon) carries the promise.
                    AuraCard(.training, focus: .topTrailing) {
                        VStack(alignment: .leading, spacing: 20) {
                            Image("Logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .accessibilityHidden(true)
                            Headline([.strong("Train smarter for your sport."), .soft(" A plan built around your season, your position and your next game.")], size: 32)
                        }
                    }
                    Button { showingDemo = true } label: {
                        Label("See your first day · 1 min", systemImage: "play.circle.fill")
                    }
                    .buttonStyle(.secondary)
                    VStack(alignment: .leading, spacing: 18) {
                        feature("calendar", AuraTone.game.mark, "A weekly plan that knows your season", "Build in the off-season, stay sharp in-season, peak for game day.")
                        feature("figure.run", AuraTone.training.mark, "1 tap to start, every set logged", "Step-by-step pictures with the muscles each exercise trains.")
                        feature("eye", AuraTone.mind.mark, "A coach that notices", "Readiness, muscle balance and what to train next — every week.")
                        feature("hand.raised.fill", AuraTone.body.mark, "Private by design", "Sign in with Apple only. No email, no ads, no tracking.")
                    }
                }
                .padding(24)
            }

            VStack(spacing: 12) {
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.ink)
                        .multilineTextAlignment(.center)
                }
                if consent.isNeeded {
                    // GDPR Art. 8: the whole app on the phone, no account until a parent agrees.
                    Text("You're under 16, so a parent agrees before anything leaves this phone. Your training works the same.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Continue on this phone") { continueAsGuest() }
                        .buttonStyle(.primary)
                    Button("Ask a parent") { askingParent = true }
                        .buttonStyle(.quiet)
                    Text("You can also ask later in Me.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    AppleSignInButton(
                        onSuccess: { identityToken, rawNonce, authorizationCode in
                            handleSignIn(identityToken: identityToken, rawNonce: rawNonce, authorizationCode: authorizationCode)
                        },
                        onFailure: { _ in
                            errorMessage = "Sign in didn't finish — try again."
                        }
                    )
                    .frame(height: 56)
                    .clipShape(Capsule())
                    Text("By continuing you agree to the Terms and Privacy Policy.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                    // Guideline 5.1.1(v): the training itself needs no account.
                    Button("Continue without an account") { continueAsGuest() }
                        .buttonStyle(.quiet)
                    Text("Everything stays on this phone. Sign in later in Me to back it up.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .appScreen()
        .sheet(isPresented: $showingDemo) { FirstDayDemo() }
        .sheet(isPresented: $askingParent) { AskParentSheet() }
    }

    private func feature(_ icon: String, _ tint: Color, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            // V9: a thin glyph in a glass circle (no tinted icon tiles); the tone stays a small dot.
            Image(systemName: icon)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 44, height: 44)
                .background(AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                .overlay(alignment: .topTrailing) {
                    Circle().fill(tint).frame(width: 6, height: 6).offset(x: -3, y: 3)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
    }

    private var downloadingStep: some View {
        // V8: one big sentence while the library downloads.
        VStack(alignment: .leading, spacing: 20) {
            Spacer()
            Headline([.strong("Getting your library ready."),
                      .soft(" Exercises, drills and their pictures — downloaded once, then everything works offline.")], size: 34)
                .padding(.horizontal, 28)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal, 28)
                Button("Continue offline") { onComplete() }
                    .buttonStyle(.primary)
                    .padding(.horizontal, 28)
            } else {
                ProgressView()
                    .tint(AppTheme.ink)
                    .padding(.horizontal, 28)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .appScreen()
    }

    private func handleSignIn(identityToken: String, rawNonce: String, authorizationCode: String?) {
        errorMessage = nil
        // Captured while this view is on screen: the root view swaps it out
        // as soon as the athlete exists, and the work below carries on.
        let context = modelContext
        Task {
            do {
                let response = try await apiClient.signInWithApple(
                    identityToken: identityToken, rawNonce: rawNonce, birthDate: birthDate,
                    authorizationCode: authorizationCode
                )
                // Best-effort: a Keychain write failing here shouldn't block
                // onboarding — it only means the very first sync drain after
                // this session has nothing to authenticate with and quietly
                // no-ops (SyncQueue) until the athlete signs in again.
                try? KeychainTokenStore().save(response.sessionToken)
                // A returning athlete (new phone, reinstall) gets everything
                // back before choosing between setup and the app.
                onRestoring(true)
                let athlete = persistAthlete(from: response, in: context)
                await CloudSync.sync(athlete: athlete, context: context, apiClient: apiClient)
                await CloudSync.restoreRows(athlete: athlete, context: context, apiClient: apiClient, full: true)
                onRestoring(false)
                step = .downloadingCore
                await downloadCorePack(into: context)
            } catch {
                errorMessage = "Couldn't sign in — check your connection and try again."
            }
        }
    }

    /// No account: a local athlete (the age gate still applies), the core
    /// library, and the same setup. Signing in later keeps all of it.
    private func continueAsGuest() {
        errorMessage = nil
        let context = modelContext
        let athlete = Athlete(appleUserId: Athlete.guestPrefix + UUID().uuidString, birthDate: birthDate ?? .now)
        context.insert(athlete)
        try? context.save()
        step = .downloadingCore
        Task { await downloadCorePack(into: context) }
    }

    private func persistAthlete(from response: APIClient.AuthResponse, in context: ModelContext) -> Athlete {
        let athlete = Athlete(
            id: response.athlete.id,
            appleUserId: response.athlete.appleUserId,
            birthDate: response.athlete.birthDate
        )
        context.insert(athlete)
        try? context.save()
        return athlete
    }

    private func downloadCorePack(into context: ModelContext) async {
        do {
            let manifest = try await packDownloader.fetchManifest()
            guard let coreEntry = manifest.packs.first(where: { $0.slug == "core" }) else {
                onComplete()
                return
            }
            try await packDownloader.download(slug: "core", manifest: manifest)
            try DownloadedPackRecorder(context: context).record(slug: "core", version: coreEntry.version)
            onComplete()
        } catch {
            // §3: "a free user always has at least one sport downloaded and
            // fully usable offline" is a steady-state guarantee, not a
            // first-launch one — a first launch with zero signal shouldn't
            // strand someone on a spinner forever, so let them continue and
            // retry the download later from Tab 5.
            errorMessage = "No connection — you can finish downloading from Settings later."
        }
    }
}
