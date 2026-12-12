import SwiftData
import SwiftUI

@main
struct AthleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    /// Light by default; dark only when the athlete turns it on (Me → Settings → Dark mode).
    @AppStorage(AppAppearance.storageKey) private var darkMode = false
    @AppStorage(AppLanguage.storageKey) private var languageChoice = ""
    private let container: ModelContainer

    init() {
        // Tell ATHLE's server words from the last download, so they work offline from the first tap.
        TellLexiconStore.shared.loadCached()
        do {
            container = try AthleteStore.makeContainer()
        } catch {
            // §14's local store is the device's only copy of everything not
            // yet synced — a container that fails to open is not a state the
            // app can silently paper over with an in-memory fallback.
            fatalError("Could not open the on-device store: \(error)")
        }
        PhoneWatchBridge.shared.activate()
        MetricsReporter.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // Links and QR codes (aos://…, api.lejacob.dev/fitness/…) open
                // the team or workout they point to — after setup, if
                // it isn't done yet. The lock-screen card's links
                // (athle://checkin, athle://workout) open that screen.
                .onOpenURL { url in
                    if !IntentRoute.open(url) { DeepLinkCenter.shared.open(url) }
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    if let url = activity.webpageURL { DeepLinkCenter.shared.open(url) }
                }
                .tint(AppTheme.accent)
                // V9: the light mist, unless the athlete switched dark mode on.
                .preferredColorScheme(darkMode ? .dark : .light)
                .onChange(of: darkMode) { _, dark in AppAppearance.apply(dark: dark) }
                .onAppear { AppAppearance.apply(dark: darkMode) }
                // The system's standard text size and up (V3: calmer type; the
                // athlete's own larger sizes still work).
                .dynamicTypeSize(.large ... .accessibility3)
                // The athlete's language (Me → Settings → Language): dates and numbers follow it, and a change
                // redraws every screen at once (each Text looks its sentence up as it is built).
                .environment(\.locale, AppLanguage.locale)
                .id(languageChoice)
        }
        .modelContainer(container)
    }
}

/// §15: onboarding runs once per device. Whether it has already run is
/// decided by whether a local `Athlete` row exists yet, the same signal an
/// offline-first app with no separate "is onboarded" flag would use anywhere
/// else in the store. Once an athlete exists, whether they have a sport
/// picked decides onboarding vs. the real five-tab app.
@MainActor
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var athletes: [Athlete]
    @State private var onboardingComplete = false
    /// Log out / delete account in progress: nothing signed-in stays on
    /// screen while its rows are removed.
    @State private var wiping = false
    /// A returning athlete's backup is coming back down after sign-in.
    @State private var restoring = false

    private var apiClient: APIClient {
        APIClient(baseURL: AppConfig.backendBaseURL)
    }

    private var packDownloader: PackDownloader {
        PackDownloader(client: apiClient, packsDirectory: AppConfig.packsDirectory())
    }

    var body: some View {
        content
            .task {
                DemoData.seedIfNeeded(context: modelContext)
                SportAliasMigration.migrate(modelContext)
            }
            // Under 16 in the EU: is a parent's OK needed, and has it come?
            .task(id: athletes.first?.birthDate) {
                if let birthDate = athletes.first?.birthDate { ParentConsentRegion.refresh(birthDate: birthDate) }
            }
            .task(id: scenePhase) {
                if scenePhase == .active {
                    await ParentConsentCheck.checkIfDue(apiClient: apiClient)
                    await WinterIcon.apply()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: LocalWipe.willWipe)) { _ in wiping = true }
            .onReceive(NotificationCenter.default.publisher(for: LocalWipe.didWipe)) { _ in
                onboardingComplete = false
                wiping = false
            }
    }

    @ViewBuilder
    private var content: some View {
        if wiping {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .appScreen()
        } else if restoring {
            VStack(spacing: 16) {
                ProgressView()
                Text("Getting your account back…")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .appScreen()
        } else if let athlete = athletes.first {
            if athlete.sports.isEmpty {
                SetupFlowView(athlete: athlete)
            } else {
                MainTabView(athlete: athlete, apiClient: apiClient)
            }
        } else if onboardingComplete {
            // @Query can lag a `save()` by a run-loop tick; a nil athlete
            // here is that transient race, not a real "needs onboarding"
            // state, so this falls back to a brief loading state rather than
            // flashing back to the age gate.
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .appScreen()
        } else {
            OnboardingView(apiClient: apiClient, packDownloader: packDownloader, onRestoring: { restoring = $0 }) {
                onboardingComplete = true
            }
        }
    }
}
