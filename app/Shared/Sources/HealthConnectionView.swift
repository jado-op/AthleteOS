import SwiftData
import SwiftUI

/// Me → Apple Health (owner, 2026-11-19): the one way data from a watch, band
/// or app comes in. What is arriving, from whom, and how to let a device write
/// to Health. No brand gets its own connection: Apple Watch, Garmin, Suunto,
/// Fitbit and the rest are all read the same way.
struct HealthConnectionView: View {
    let athlete: Athlete
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var model = HealthInsightsViewModel()
    @State private var working = false
    /// The last few days of workouts other apps and devices wrote to Health (owner, 2026-12-01: "my Suunto
    /// workout was in Apple Health but the app didn't get it"): each with where it stands.
    @State private var workouts: [ExternalWorkout] = []
    @State private var loadingWorkouts = true
    /// Bumped after "Count it", so each row reads its status again.
    @State private var statusRevision = 0
    @ObservedObject private var google = GoogleHealthSync.shared
    @State private var confirmDisconnect = false

    /// Who wrote the data, newest measurement first ("Apple Watch", "Garmin Connect").
    private var sources: [String] {
        let snapshot = model.snapshot
        let named = snapshot.series.values.sorted { ($0.latestDate ?? .distantPast) > ($1.latestDate ?? .distantPast) }
            .compactMap(\.latestSource) + snapshot.workouts.map(\.source)
        var seen: Set<String> = []
        return named.filter { seen.insert($0).inserted }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(onLeading: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle("Apple Health", subtitle: "Every watch, band and app, one way in.")
                        .padding(.bottom, Space.xl)
                    VStack(alignment: .leading, spacing: Space.s) {
                        status
                        workoutsSection
                        setup
                        if GoogleHealthSync.isAvailable { googleCard }
                        garminCard
                    }
                    Text(GoogleHealthSync.isAvailable
                         ? "ATHLE reads what your devices write to Apple Health, and Fitbit or Pixel Watch data from Google when you connect it, only on this phone. None of it goes to our server, to coaches or to parents."
                         : "ATHLE connects to no watch maker directly. It reads what your devices write to Apple Health, only on this phone, and never sends it to our server, to coaches or to parents.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Space.xxxl)
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
                .containerRelativeFrame(.horizontal)
            }
        }
        .appScreen()
        .task { await model.load() }
        .task { await refreshWorkouts() }
    }

    // MARK: What is arriving

    @ViewBuilder private var status: some View {
        AuraCard(.body, focus: UnitPoint(x: 0.85, y: 0.2), radius: 220) {
            VStack(alignment: .leading, spacing: Space.s) {
                Text(model.phase == .ready ? "Connected" : (model.phase == .loading ? "Checking…" : "Not seen yet"))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                switch model.phase {
                case .ready:
                    BigFigure("\(model.widgets.count)", unit: model.widgets.count == 1 ? "insight" : "insights", size: 52)
                    Text(model.sections.map(\.category.title).joined(separator: " · "))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.ink)
                    if !sources.isEmpty {
                        Text("From " + sources.prefix(4).joined(separator: ", ") + ".")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("They're in your twin, under More insights into your health.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                case .unavailable:
                    Text("Apple Health isn't on this device.")
                        .scaledFont(size: 28, weight: .regular, relativeTo: .largeTitle)
                        .tracking(-0.6)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                default:
                    Text("Nothing from Apple Health yet.")
                        .scaledFont(size: 28, weight: .regular, relativeTo: .largeTitle)
                        .tracking(-0.6)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Workouts from other apps

    @ViewBuilder private var workoutsSection: some View {
        if HealthKitManager.shared.isAvailable, !DemoData.isEnabled {
            VStack(alignment: .leading, spacing: Space.s) {
                Text(tr("Workouts from the last \(HealthWorkoutInbox.importDays) days"))
                    .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    .foregroundStyle(AppTheme.ink)
                if loadingWorkouts {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 56)
                } else if workouts.isEmpty {
                    EmptyNote(systemImage: "figure.run", title: "None in Apple Health yet.",
                              detail: "If your watch recorded one, open its app once so it syncs to Health, then come back.")
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(workouts.enumerated()), id: \.offset) { position, workout in
                            if position > 0 { Divider().overlay(AppTheme.hairline) }
                            workoutRow(workout)
                        }
                    }
                    .id(statusRevision)
                }
            }
            .cardStyle()
        }
    }

    private func workoutRow(_ workout: ExternalWorkout) -> some View {
        let status = HealthWorkoutInbox.status(of: workout, sessions: athlete.sessions,
                                               age: PlanGenerator.ageInYears(birthDate: athlete.birthDate, now: .now),
                                               competitions: athlete.competitions)
        return HStack(alignment: .center, spacing: Space.s) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(tr("\(workout.activity) · \(workout.minutes) min"))
                    .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                    .foregroundStyle(AppTheme.ink)
                Text("\(workout.start.formatted(.dateTime.weekday(.abbreviated).hour().minute())) · \(workout.source ?? "Health")")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
                Text(status.line)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(status.line == "In your training" ? AppTheme.green : AppTheme.secondaryText)
            }
            Spacer(minLength: Space.xs)
            if status.canCount, let id = workout.id {
                Button("Count it") {
                    HealthWorkoutInbox.countAnyway(id)
                    if HealthWorkoutInbox.importNew(athlete: athlete, context: modelContext, workouts: workouts) > 0 {
                        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
                    }
                    statusRevision += 1
                }
                .buttonStyle(.secondaryCompact)
                .accessibilityLabel(tr("Count \(workout.activity) as training"))
            }
        }
        .padding(.vertical, Space.s)
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
    }

    /// Reads Health again (the same read the app does on open) and logs what counts.
    private func refreshWorkouts() async {
        guard HealthKitManager.shared.isAvailable, !DemoData.isEnabled else {
            loadingWorkouts = false
            return
        }
        await ExternalWorkoutStore.refresh(sportSlug: athlete.activeSport?.sportSlug, birthDate: athlete.birthDate)
        if !athlete.isDeleted, HealthWorkoutInbox.importNew(athlete: athlete, context: modelContext) > 0 {
            NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
        }
        let calendar = Calendar.current
        let since = calendar.date(byAdding: .day, value: -(HealthWorkoutInbox.importDays - 1), to: calendar.startOfDay(for: .now)) ?? .distantPast
        workouts = ExternalWorkoutStore.recent.filter { $0.start >= since }
        loadingWorkouts = false
    }

    // MARK: Letting a device in

    private var setup: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            Text("Set it up once")
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
            step(1, "Allow ATHLE to read Health: sleep, heart, activity, workouts and body measurements.")
            step(2, "Apple Watch writes to Health by itself. For any other watch, band or ring, turn on Apple Health in its own app (Garmin Connect, Suunto, Polar Flow, COROS, Oura, WHOOP…) and allow it to write."
                 + (GoogleHealthSync.isAvailable ? " Fitbit and Pixel Watch don't write to Health: connect them below." : ""))
            step(3, "That's all. New data shows up by itself, and only what your devices actually measure.")
            // Once data arrives the athlete has allowed it; changes go through Settings.
            if model.phase != .ready {
                Button(working ? "Connecting…" : "Allow in Apple Health") {
                    working = true
                    Task {
                        await model.connect()
                        working = false
                    }
                }
                .buttonStyle(.secondary)
                .disabled(working || !HealthKitManager.shared.isAvailable)
            }
            Text("Changed your mind? Settings → Health → Data Access & Devices → ATHLE.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    // MARK: Fitbit and Pixel Watch (Google Health API)

    private var googleCard: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text("Fitbit or Pixel Watch")
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
            Text(google.connected
                 ? "Connected through Google. Workouts, sleep, resting heart rate, HRV, breathing rate and temperature come in like any watch's."
                 : "They don't write to Apple Health. Sign in with the Google account your Fitbit app uses, and ATHLE reads your workouts, sleep and heart data straight from Google.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let problem = google.problem {
                Text(problem)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if google.connected {
                Button("Disconnect") { confirmDisconnect = true }
                    .buttonStyle(.secondaryCompact)
                    .disabled(google.working)
                    .confirmationDialog("Disconnect Fitbit?", isPresented: $confirmDisconnect, titleVisibility: .visible) {
                        Button("Disconnect", role: .destructive) { Task { await google.disconnect() } }
                    } message: {
                        Text("ATHLE forgets the Google sign-in and the heart and sleep readings it kept from it. Workouts already in your training stay.")
                    }
            } else {
                Button(google.working ? "Connecting…" : "Connect with Google") {
                    Task {
                        await google.connect()
                        await refreshWorkouts()
                    }
                }
                .buttonStyle(.secondary)
                .disabled(google.working)
            }
            Text("Read only, and only on this phone. The Google sign-in is kept in this phone's keychain.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    // MARK: Garmin (writes to Health itself; owner, 2026-12-08)

    private var garminCard: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            Text("Garmin")
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
            step(1, "Open Garmin Connect on this phone.")
            step(2, "Tap More (☰) → Settings → Connected Apps → Apple Health.")
            step(3, "Turn on everything it offers: activities, sleep, heart rate, steps. Then sync your watch once.")
            Text("Your Garmin workouts, nights and heart data then reach ATHLE through Health, usually within minutes of a sync.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
            Text("\(number)")
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(AppTheme.secondaryText)
                // One column for the numbers, so every step's text starts on the same edge.
                .frame(width: 16, alignment: .leading)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
