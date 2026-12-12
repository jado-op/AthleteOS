import HealthKit
import SwiftUI
import WatchKit

// MARK: - Breathe

/// Box breathing on the wrist (Campus's mental skills): in 4 · hold 4 · out 4 · hold 4, a haptic at every change so
/// it works with eyes closed before a game. Reduce Motion: the words only, nothing grows.
struct WatchBreatheView: View {
    let minutes: Int
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now
    @State private var lastPhase = -1
    @State private var finished = false

    private static let phases: [(word: String, scale: Double)] = [("Breathe in", 1), ("Hold", 1), ("Breathe out", 0.55), ("Hold", 0.55)]
    private static let phaseSeconds = 4.0

    var body: some View {
        NavigationStack {
            Group {
                if finished {
                    VStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 34)).foregroundStyle(AppTheme.spark)
                        Text(tr("\(minutes) min of calm")).font(.system(size: 17, weight: .semibold))
                        Button("Done", action: onDone).buttonStyle(.spark)
                    }
                } else {
                    TimelineView(.animation(minimumInterval: 1 / 20)) { context in
                        let elapsed = context.date.timeIntervalSince(start)
                        let phase = Int(elapsed / Self.phaseSeconds) % 4
                        let within = (elapsed.truncatingRemainder(dividingBy: Self.phaseSeconds)) / Self.phaseSeconds
                        let from = Self.phases[(phase + 3) % 4].scale
                        let to = Self.phases[phase].scale
                        let scale = from + (to - from) * (0.5 - cos(within * .pi) / 2)
                        let left = Double(minutes * 60) - elapsed
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(RadialGradient(colors: [WatchTone.mind.colors[0].opacity(0.9), WatchTone.mind.colors[1].opacity(0.4), .clear],
                                                         center: .center, startRadius: 2, endRadius: 70))
                                    .scaleEffect(reduceMotion ? 0.8 : scale)
                                Text(Self.phases[phase].word)
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .frame(width: 130, height: 130)
                            Text(WatchFormat.clock(Int(max(0, left).rounded(.up))))
                                .font(.system(size: 13).monospacedDigit())
                                .foregroundStyle(WatchInk.secondary)
                        }
                        .onChange(of: phase) { _, new in
                            guard new != lastPhase else { return }
                            lastPhase = new
                            WKInterfaceDevice.current().play(new == 0 ? .directionUp : new == 2 ? .directionDown : .click)
                        }
                        .onChange(of: left <= 0) { _, over in
                            if over {
                                finished = true
                                WKInterfaceDevice.current().play(.success)
                            }
                        }
                    }
                }
            }
            .containerBackground(for: .navigation) { WatchTone.mind.page }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { onDone() } label: { Image(systemName: "xmark") }
                }
            }
        }
        .onAppear { start = .now }
    }
}

// MARK: - Track an activity

/// A free activity the Watch tracks without a plan (practice, a run, a ride…). It is only a Health workout: the
/// phone imports it like any watch workout and asks what it was ("Was this your practice?"), so nothing is said twice.
struct WatchActivity: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let outdoor: Bool
    let showsDistance: Bool

    static func all(sportName: String, eventWord: String) -> [WatchActivity] {
        [
            WatchActivity(id: "practice", title: tr("\(sportName) practice"), icon: "figure.run", outdoor: false, showsDistance: false),
            WatchActivity(id: "game", title: eventWord, icon: "sportscourt.fill", outdoor: false, showsDistance: false),
            WatchActivity(id: "run", title: "Run", icon: "figure.run", outdoor: true, showsDistance: true),
            WatchActivity(id: "gym", title: "Gym", icon: "dumbbell.fill", outdoor: false, showsDistance: false),
            WatchActivity(id: "ride", title: "Bike ride", icon: "figure.outdoor.cycle", outdoor: true, showsDistance: true),
            WatchActivity(id: "walk", title: "Walk", icon: "figure.walk", outdoor: true, showsDistance: true),
            WatchActivity(id: "mobility", title: "Mobility", icon: "figure.cooldown", outdoor: false, showsDistance: false),
        ]
    }
}

struct WatchActivityPicker: View {
    let sportName: String
    let eventWord: String
    let onPick: (WatchActivity) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                ForEach(WatchActivity.all(sportName: sportName, eventWord: eventWord)) { activity in
                    Button { onPick(activity) } label: {
                        WatchRow(icon: activity.icon, title: activity.title, tint: AppTheme.spark)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Track")
        .containerBackground(for: .navigation) { WatchTone.game.page }
    }
}

struct WatchActivityView: View {
    let activity: WatchActivity
    let sportSlug: String
    let age: Int
    let onClose: () -> Void

    @State private var workout = WorkoutManager()
    @State private var ended = false
    @State private var countdown = 3

    private var type: HKWorkoutActivityType {
        switch activity.id {
        case "practice", "game": WorkoutManager.sportType(sportSlug) ?? .other
        case "run": .running
        case "gym": .traditionalStrengthTraining
        case "ride": .cycling
        case "walk": .walking
        default: .flexibility
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if countdown > 0 {
                    WatchFigure(value: "\(countdown)", size: 70)
                        .task {
                            while countdown > 0 {
                                WKInterfaceDevice.current().play(.click)
                                try? await Task.sleep(for: .seconds(1))
                                countdown -= 1
                            }
                            workout.age = age
                            workout.start(activity: type, outdoor: activity.outdoor)
                            WKInterfaceDevice.current().play(.start)
                        }
                } else if ended {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 30)).foregroundStyle(AppTheme.spark)
                        Text(tr("\(activity.title) saved")).font(.system(size: 16, weight: .semibold)).multilineTextAlignment(.center)
                        Text("Your iPhone asks how it went.").font(.system(size: 12)).foregroundStyle(WatchInk.secondary)
                        Button("Done", action: onClose).buttonStyle(.spark)
                    }
                } else {
                    TabView {
                        live.containerBackground(for: .tabView) { WatchTone.game.page }
                        controls.containerBackground(for: .tabView) { WatchTone.calm.page }
                    }
                    .tabViewStyle(.verticalPage)
                }
            }
        }
    }

    private var live: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(activity.title, systemImage: activity.icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.spark)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                WatchFigure(value: WatchFormat.clock(workout.elapsed(at: context.date)), size: 40)
            }
            WatchHeartLine(workout: workout)
            if activity.showsDistance {
                WatchFigure(value: String(format: "%.2f", workout.distance / 1000), unit: "km", size: 26)
            }
            Text(tr("\(Int(workout.activeEnergy)) kcal"))
                .font(.system(size: 12))
                .foregroundStyle(WatchInk.secondary)
            if workout.isPaused {
                Text("Paused").font(.system(size: 12, weight: .semibold)).foregroundStyle(AppTheme.spark)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        VStack(spacing: 8) {
            Button(workout.isPaused ? "Resume" : "Pause") {
                workout.isPaused ? workout.resume() : workout.pause()
                WKInterfaceDevice.current().play(workout.isPaused ? .stop : .start)
            }
            .buttonStyle(.glass)
            Button("End") {
                workout.end { _ in
                    WKInterfaceDevice.current().play(.success)
                    ended = true
                }
            }
            .buttonStyle(.spark)
            Button("Discard") {
                workout.discard()
                onClose()
            }
            .font(.system(size: 13))
            .buttonStyle(.plain)
            .foregroundStyle(WatchInk.tertiary)
        }
    }
}

