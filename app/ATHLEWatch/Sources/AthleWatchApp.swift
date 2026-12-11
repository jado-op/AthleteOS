import SwiftData
import SwiftUI
import WidgetKit

@main
struct AthleWatchApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try AthleteStore.makeContainer()
        } catch {
            // The Watch's store holds sets logged with no phone and no
            // signal — failing loudly beats silently logging into memory.
            fatalError("Could not open the Watch store: \(error)")
        }
        PhoneWatchBridge.shared.activate()
    }

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .tint(AppTheme.spark)
        }
        .modelContainer(container)
    }
}

/// Drains everything logged on the Watch straight to the backend when there
/// is a signal (Wi-Fi/LTE, or the phone's connection) — §16.
@MainActor
enum WatchSync {
    static func drain(context: ModelContext) async {
        let queue = SyncQueue(
            apiClient: APIClient(baseURL: AppConfig.backendBaseURL),
            tokenStore: KeychainTokenStore(), modelContext: context
        )
        await queue.drainPendingSessions()
        await queue.drainPendingCheckIns()
    }
}

/// The Watch's own "+10" taps per day (a running total). The phone counts only what it hasn't yet
/// (`PushUpStore.applyWatch`), and says in each payload how many of them it already has.
enum WatchPushUps {
    static let key = "watch.pushUpTaps"

    static func taps(on day: String) -> Int {
        (UserDefaults.standard.dictionary(forKey: key) as? [String: Int])?[day] ?? 0
    }

    static func set(_ total: Int, on day: String) {
        var all = UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:]
        all[day] = max(0, total)
        if all.count > 20 { all = Dictionary(uniqueKeysWithValues: all.sorted { $0.key > $1.key }.prefix(14).map { ($0.key, $0.value) }) }
        UserDefaults.standard.set(all, forKey: key)
    }

    /// Today's push-ups: the phone's count plus the Watch taps it hasn't counted yet.
    static func shown(_ payload: WatchTodayPayload?, now: Date = .now) -> Int {
        let day = PushUpStore.today(now)
        let today = payload?.isForToday == true
        let phone = today ? payload?.pushUpsToday ?? 0 : 0
        let counted = today ? payload?.pushUpsFromWatch ?? 0 : 0
        return max(0, phone + taps(on: day) - counted)
    }
}

/// The Watch keeps its own App Group container, so it writes its own
/// snapshot for its own complication.
@MainActor
enum WatchSnapshotWriter {
    static func write(payload: WatchTodayPayload, athlete: Athlete?) {
        let today = payload.isForToday
        let checkedIn = payload.checkedInOnPhone && today || (athlete.map { AthleteStats.todaysCheckIn($0) != nil } ?? false)
        let sessionsThisWeek: Int = athlete.map { athlete in
            let interval = Calendar.current.dateInterval(of: .weekOfYear, for: .now)
            return athlete.sessions.filter { interval?.contains($0.startedAt) ?? false }.count
        } ?? 0
        var snapshot = WidgetSnapshot(
            day: .now, sportName: payload.sportName,
            sessionTitle: today ? payload.sessionTitle : nil,
            sessionMinutes: today ? payload.sessionMinutes : nil,
            exerciseCount: today ? payload.items.count : 0,
            isGameDay: today && payload.isGameDay, checkedIn: checkedIn, readiness: nil,
            nextGameDate: payload.nextGameDate,
            sessionsThisWeek: sessionsThisWeek, plannedThisWeek: 0
        )
        snapshot.doneToday = today && payload.doneToday == true || (athlete.map { WatchRootView.finishedToday($0) } ?? false)
        snapshot.eventWord = payload.eventWord
        snapshot.pushUpsToday = WatchPushUps.shown(payload)
        guard let url = WidgetSnapshot.fileURL, let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: url, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// V9 Watch home (owner, 2026-12-11): pages you scroll through with the crown, each lit by its area's tone —
/// Today (the plan, its why, Start), Body (Recovery %, sleep, Strain, muscle readiness), the next 7 days,
/// push-ups, today's Campus read and Breathe. "…" holds the check-in, the evening, tracking an activity,
/// "Something hurts" and the emergency card.
struct WatchRootView: View {
    enum HomePage: String, Hashable { case today, body, week, pushUps, learn, calm }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var athletes: [Athlete]
    @State private var payload = WatchTodayPayload.loadFromDevice()
    @State private var page: HomePage = .today
    @State private var showingSession = false
    @State private var showingCheckIn = false
    @State private var showingReflection = false
    @State private var breathe: Int?
    @State private var activity: WatchActivity?
    @State private var reflectedToday = MindsetStore.reflection(on: .now) != nil
    @State private var pushUps = 0

    private var athlete: Athlete? {
        guard let payload else { return athletes.first }
        return athletes.first { $0.id == payload.athleteId } ?? athletes.first
    }

    /// A workout finished today, logged on this Watch.
    static func finishedToday(_ athlete: Athlete) -> Bool {
        athlete.sessions.contains { Calendar.current.isDateInToday($0.startedAt) && $0.endedAt != nil }
    }

    /// Today's workout is done, on the phone or here: no second Start.
    private var doneToday: Bool {
        (payload?.doneToday == true && payload?.isForToday == true) || (athlete.map { Self.finishedToday($0) } ?? false)
    }

    /// Tonight's reflection, done here or on the phone.
    private var reflectionDone: Bool {
        reflectedToday || (payload?.reflectedOnPhone == true && payload?.isForToday == true)
    }

    private var eventWord: String { payload?.eventWord ?? "Game" }

    private var checkedInToday: Bool {
        (payload?.checkedInOnPhone == true && payload?.isForToday == true)
            || (athlete.map { AthleteStats.todaysCheckIn($0) != nil } ?? false)
    }

    private var isEvening: Bool { Calendar.current.component(.hour, from: .now) >= 18 && !DemoData.isEnabled }

    private var age: Int {
        athlete.map { Calendar.current.dateComponents([.year], from: $0.birthDate, to: .now).year ?? 16 } ?? 16
    }

    var body: some View {
        NavigationStack {
            if let payload, let athlete {
                home(payload: payload, athlete: athlete)
            } else {
                setupView
            }
        }
        .task {
            // App Store screenshots: a seeded day, with no phone needed.
            if DemoData.isEnabled { WatchDemo.seed() }
            reload()
            let arguments = ProcessInfo.processInfo.arguments
            if DemoData.isEnabled, arguments.contains("-checkIn") { showingCheckIn = true }
            if DemoData.isEnabled, let index = arguments.firstIndex(of: "-page"), arguments.indices.contains(index + 1),
               let shown = HomePage(rawValue: arguments[index + 1]) {
                page = shown
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: PhoneWatchBridge.payloadDidChange)) { _ in reload() }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                reload()
                Task { await WatchSync.drain(context: modelContext) }
            }
        }
    }

    private var setupView: some View {
        VStack(spacing: 10) {
            Text("ATHLE")
                .font(.system(size: 22, weight: .thin))
                .tracking(4)
            Text("Open ATHLE on your iPhone")
                .font(.system(size: 16, weight: .semibold))
                .multilineTextAlignment(.center)
            Text("Your plan arrives here once, then everything works without your phone.")
                .font(.system(size: 12))
                .foregroundStyle(WatchInk.secondary)
                .multilineTextAlignment(.center)
        }
        .containerBackground(for: .navigation) { WatchTone.training.page }
    }

    private func home(payload: WatchTodayPayload, athlete: Athlete) -> some View {
        TabView(selection: $page) {
            WatchTodayPage(
                payload: payload, doneToday: doneToday, eventWord: eventWord,
                askCheckIn: !checkedInToday && !isEvening, askReflection: isEvening && !reflectionDone,
                onStart: { showingSession = true }, onCheckIn: { showingCheckIn = true }, onReflect: { showingReflection = true }
            )
            .tag(HomePage.today)
            .containerBackground(for: .tabView) { WatchTone.training.page }

            WatchBodyPage(reading: payload.isForToday ? payload.body : nil)
                .tag(HomePage.body)
                .containerBackground(for: .tabView) { WatchTone.body.page }

            WatchWeekPage(days: payload.days ?? [], nextEvent: payload.nextGameDate, eventWord: eventWord)
                .tag(HomePage.week)
                .containerBackground(for: .tabView) { WatchTone.game.page }

            WatchPushUpPage(count: pushUps) { change in
                let day = PushUpStore.today()
                let taps = max(0, WatchPushUps.taps(on: day) + change)
                WatchPushUps.set(taps, on: day)
                pushUps = WatchPushUps.shown(payload)
                PhoneWatchBridge.shared.sendToPhone(day: day, pushUpsTotal: taps)
                WatchSnapshotWriter.write(payload: payload, athlete: athlete)
            }
            .tag(HomePage.pushUps)
            .containerBackground(for: .tabView) { WatchTone.training.page }

            WatchLearnPage(lesson: payload.lesson)
                .tag(HomePage.learn)
                .containerBackground(for: .tabView) { WatchTone.mind.page }

            WatchCalmPage { breathe = $0 }
                .tag(HomePage.calm)
                .containerBackground(for: .tabView) { WatchTone.calm.page }
        }
        .tabViewStyle(.verticalPage)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink {
                    WatchMoreView(
                        payload: payload, athlete: athlete, checkedIn: checkedInToday, reflected: reflectionDone,
                        onCheckIn: { showingCheckIn = true }, onReflect: { showingReflection = true },
                        onTrack: { activity = $0 }
                    )
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel("More")
            }
        }
        .fullScreenCover(isPresented: $showingSession) {
            WatchSessionView(items: payload.items, title: payload.sessionTitle ?? "Session", athlete: athlete,
                             sportSlug: payload.sportSlug, usesPounds: payload.usesPounds == true) {
                showingSession = false
                WatchSnapshotWriter.write(payload: payload, athlete: athlete)
            }
        }
        .fullScreenCover(item: $activity) { chosen in
            WatchActivityView(activity: chosen, sportSlug: payload.sportSlug, age: age) { activity = nil }
        }
        .fullScreenCover(isPresented: Binding(get: { breathe != nil }, set: { if !$0 { breathe = nil } })) {
            WatchBreatheView(minutes: breathe ?? 1) { breathe = nil }
        }
        .sheet(isPresented: $showingReflection) {
            WatchReflectionView {
                showingReflection = false
                reflectedToday = true
            }
        }
        .sheet(isPresented: $showingCheckIn) {
            WatchCheckInView(athlete: athlete) {
                showingCheckIn = false
                WatchSnapshotWriter.write(payload: payload, athlete: athlete)
                Task { await WatchSync.drain(context: modelContext) }
            }
        }
    }

    /// Adopts whatever the phone last sent: the athlete row the Watch's own
    /// sessions and check-ins attach to, and the token for direct syncing.
    private func reload() {
        payload = WatchTodayPayload.loadFromDevice()
        pushUps = WatchPushUps.shown(payload)
        guard let payload else { return }
        let id = payload.athleteId
        let existing = (try? modelContext.fetch(FetchDescriptor<Athlete>(predicate: #Predicate { $0.id == id })))?.first
        let athlete = existing ?? {
            let created = Athlete(id: payload.athleteId, appleUserId: payload.appleUserId, birthDate: payload.birthDate)
            modelContext.insert(created)
            return created
        }()
        try? modelContext.save()
        if let token = payload.sessionToken {
            try? KeychainTokenStore().save(token)
        }
        WatchSnapshotWriter.write(payload: payload, athlete: athlete)
    }
}

/// A believable day for App Store screenshots (`-demoData`), written as if
/// the phone had sent it.
@MainActor
enum WatchDemo {
    static func seed(now: Date = .now) {
        let calendar = Calendar.current
        let items = [
            WatchPlanItem(itemSlug: "split-squat", name: "Split squat", doseKind: "reps", sets: 3, reps: 8, seconds: nil,
                          metres: nil, contacts: nil, restSec: 90, isDrill: false, showsWeight: true, weightKg: 20),
            WatchPlanItem(itemSlug: "nordic-hamstring-curl", name: "Nordic hamstring curl", doseKind: "reps", sets: 3, reps: 5,
                          seconds: nil, metres: nil, contacts: nil, restSec: 90, isDrill: false),
            WatchPlanItem(itemSlug: "copenhagen-plank", name: "Copenhagen plank", doseKind: "time", sets: 2, reps: nil, seconds: 20,
                          metres: nil, contacts: nil, restSec: 60, isDrill: false),
            WatchPlanItem(itemSlug: "a-skip", name: "A-skip", doseKind: "distance", sets: 3, reps: nil, seconds: nil,
                          metres: 20, contacts: nil, restSec: 60, isDrill: true),
        ]
        let start = calendar.startOfDay(for: now)
        func day(_ offset: Int, _ kind: TrainingCalendar.Item.Kind, _ title: String, _ minutes: Int?) -> PlannedDay {
            let date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            return PlannedDay(date: date, items: [TrainingCalendar.Item(kind: kind, state: .planned, title: title, detail: nil)], minutes: minutes)
        }
        var payload = WatchTodayPayload(
            athleteId: "demo-athlete", appleUserId: "demo", birthDate: calendar.date(byAdding: .year, value: -16, to: now) ?? now,
            sportSlug: "soccer", sportName: "Soccer", sessionToken: nil, day: now, sessionTitle: "Speed & strength",
            sessionMinutes: 32, items: items, nextGameDate: calendar.date(byAdding: .day, value: 3, to: now),
            isGameDay: false, checkedInOnPhone: false, eventWord: "Match"
        )
        payload.firstName = "Sam"
        payload.because = "Match in 3 days · legs fresh again"
        payload.body = WatchBody(
            recoveryPercent: 72, recoveryWord: "Recovered",
            recoveryParts: [.init(name: "HRV", value: "64 ms · usual 58"), .init(name: "Resting heart", value: "52 · usual 53"),
                            .init(name: "Sleep", value: "7 h 40 min · usual 7 h 50 min")],
            strain: 4.2, strainWord: "Moderate", strainMinutes: 75, sleepLast: 7 + 40.0 / 60, sleepUsual: 7 + 50.0 / 60,
            muscles: [.init(label: "Legs", score: 2, word: "Almost"), .init(label: "Core", score: 1, word: "Ready"),
                      .init(label: "Upper body", score: 3, word: "Recovering")]
        )
        payload.days = [day(0, .workout, "Speed & strength", 32), day(1, .practice, "Practice", 90), day(2, .workout, "Upper body", 30),
                        day(3, .game, "Match", nil), day(4, .mobility, "Mobility", 15), day(5, .off, "Rest day", nil),
                        day(6, .workout, "Full body", 45)]
        payload.pushUpsToday = 40
        payload.lesson = WatchLesson(
            id: "sleep-basics", title: "Sleep is training", reason: "Your night was a little short", minutes: 4,
            factValue: "1.7", factUnit: "×", factLabel: "more likely to get injured when teens sleep under 8 hours",
            factSource: "Milewski et al., J Pediatr Orthop, 2014",
            takeaways: ["Same bedtime most nights", "Screens away 30 min before", "A short nap beats a late night"]
        )
        payload.saveOnDevice()
    }
}

/// The emergency card on the Watch, for someone helping.
struct WatchEmergencyView: View {
    let card: EmergencyCard

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !card.name.isEmpty { Text(card.name).font(.system(size: 17, weight: .semibold)) }
            if !card.allergies.isEmpty { row("Allergies", card.allergies) }
            if !card.medications.isEmpty { row("Medications", card.medications) }
            if !card.medicalNotes.isEmpty { row("Notes", card.medicalNotes) }
            ForEach(card.contacts) { contact in
                row(contact.relation.isEmpty ? "Call" : contact.relation, "\(contact.name) \(contact.phone)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundStyle(WatchInk.secondary)
            Text(value).font(.system(size: 14))
        }
    }
}
