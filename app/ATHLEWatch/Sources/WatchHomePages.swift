import SwiftData
import SwiftUI
import WatchKit

// MARK: - Today

/// The message, like Home's first screen: the date and a greeting, today's plan on the lemon card with its why and
/// one action (Start), or the game / done / rest day; the morning check-in or the evening above it when due.
struct WatchTodayPage: View {
    let payload: WatchTodayPayload
    let doneToday: Bool
    let eventWord: String
    let askCheckIn: Bool
    let askReflection: Bool
    let onStart: () -> Void
    let onCheckIn: () -> Void
    let onReflect: () -> Void

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let part = hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"
        return payload.firstName.map { "\(part), \($0)" } ?? part
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(Date.now.formatted(.dateTime.day().month(.abbreviated)) + " · " + greeting)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(WatchInk.secondary)
                    .lineLimit(2)

                if askCheckIn {
                    Button(action: onCheckIn) {
                        Label("Morning check-in", systemImage: "sun.max.fill")
                    }
                    .buttonStyle(.glass)
                }
                if askReflection {
                    Button(action: onReflect) {
                        Label("How was today?", systemImage: "moon.stars.fill")
                    }
                    .buttonStyle(.glass)
                }

                plan

                if let next = payload.nextGameDate, next >= Calendar.current.startOfDay(for: .now), !(payload.isForToday && payload.isGameDay) {
                    let days = AthleteStats.daysUntil(next)
                    Label(days == 0 ? tr("\(eventWord) today") : days == 1 ? tr("\(eventWord) tomorrow") : tr("\(eventWord) in \(days) days"),
                          systemImage: "sportscourt.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(TrainingCalendar.Item.Kind.game.watchColor)
                }
            }
        }
    }

    @ViewBuilder
    private var plan: some View {
        let today = payload.isForToday
        if today && payload.isGameDay {
            big(tr("\(eventWord) day"), detail: "Warm-up only today. Play well.", icon: "sportscourt.fill")
        } else if today, doneToday {
            big("Done", detail: "Training done today. Recovery is part of the plan.", icon: "checkmark.circle.fill")
        } else if today, let title = payload.sessionTitle, !payload.items.isEmpty {
            WatchLemonCard {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("\(payload.sessionMinutes ?? 0)")
                            .font(.system(size: 40, weight: .thin, design: .rounded).monospacedDigit())
                        Text("min").font(.system(size: 12, weight: .medium)).opacity(0.7)
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(2)
                    Text(tr("\(payload.items.count) exercises"))
                        .font(.system(size: 12))
                        .opacity(0.7)
                    if let because = payload.because {
                        Text(because)
                            .font(.system(size: 12))
                            .opacity(0.8)
                            .lineLimit(3)
                    }
                    Button(action: onStart) {
                        Text("Start")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, minHeight: 38)
                            .background(Capsule().fill(Color(rgb: 0x16171A)))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
            }
        } else if today {
            big("Rest", detail: payload.because ?? "Recovery is part of the plan.", icon: "moon.zzz.fill")
        } else {
            big("—", detail: "Open ATHLE on your iPhone to refresh today's plan.", icon: "iphone")
        }
    }

    private func big(_ title: String, detail: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.spark)
            Text(title)
                .font(.system(size: 34, weight: .thin))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(detail)
                .font(.system(size: 13))
                .foregroundStyle(WatchInk.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Body

/// Sleep and Recovery with the dotted bars, Strain and muscle readiness (V10's scores, from the phone).
struct WatchBodyPage: View {
    let reading: WatchBody?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if let reading, reading.recoveryPercent != nil || reading.sleepLast != nil || reading.strainMinutes > 0 {
                    if let percent = reading.recoveryPercent {
                        NavigationLink {
                            WatchRecoveryDetail(reading: reading)
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                WatchEyebrow(text: tr("Recovery · \(reading.recoveryWord ?? "")"))
                                WatchFigure(value: "\(percent)", unit: "%", size: 44)
                                WatchDotBar(value: Double(percent) / 100)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    if let sleep = reading.sleepLast {
                        VStack(alignment: .leading, spacing: 2) {
                            WatchEyebrow(text: "Sleep")
                            Text(WatchFormat.hours(sleep))
                                .font(.system(size: 24, weight: .light, design: .rounded))
                            if let usual = reading.sleepUsual {
                                Text(tr("Your usual: \(WatchFormat.hours(usual))"))
                                    .font(.system(size: 12))
                                    .foregroundStyle(WatchInk.secondary)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        WatchEyebrow(text: tr("Strain · \(reading.strainWord)"))
                        WatchFigure(value: String(format: "%.1f", reading.strain), unit: "of 10", size: 30)
                        WatchDotBar(value: reading.strain / 10)
                    }
                    if !reading.muscles.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            WatchEyebrow(text: "Muscles")
                            ForEach(reading.muscles, id: \.self) { muscle in
                                HStack(spacing: 6) {
                                    Text(muscle.label).font(.system(size: 14, weight: .medium))
                                    Spacer(minLength: 4)
                                    HStack(spacing: 3) {
                                        ForEach(1...4, id: \.self) { step in
                                            Circle()
                                                .fill(step <= muscle.score ? (muscle.score >= 3 ? AppTheme.spark : Color.white) : Color.white.opacity(0.2))
                                                .frame(width: 6, height: 6)
                                        }
                                    }
                                    Text(muscle.word)
                                        .font(.system(size: 12))
                                        .foregroundStyle(WatchInk.secondary)
                                        .frame(width: 66, alignment: .trailing)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                } else {
                    WatchEyebrow(text: "Your body today")
                    Text("Wear your watch to sleep. Recovery shows after a few nights.")
                        .font(.system(size: 15))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct WatchRecoveryDetail: View {
    let reading: WatchBody

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                WatchFigure(value: "\(reading.recoveryPercent ?? 0)", unit: "%", size: 40)
                Text("Read against your own usual, never anyone else's.")
                    .font(.system(size: 12))
                    .foregroundStyle(WatchInk.secondary)
                ForEach(reading.recoveryParts, id: \.self) { part in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(part.name).font(.system(size: 12, weight: .semibold)).foregroundStyle(WatchInk.secondary)
                        Text(part.value).font(.system(size: 14))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Recovery")
        .containerBackground(for: .navigation) { WatchTone.body.page }
    }
}

// MARK: - Week

/// The plan of record: today and the next days, one colour per kind (the calendar's own).
struct WatchWeekPage: View {
    let days: [PlannedDay]
    let nextEvent: Date?
    let eventWord: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                WatchEyebrow(text: "Your next days")
                if days.isEmpty {
                    Text("Open ATHLE on your iPhone to see your week.")
                        .font(.system(size: 14))
                } else {
                    ForEach(days, id: \.date) { day in
                        HStack(spacing: 8) {
                            Circle()
                                .fill((day.kind ?? .off).watchColor)
                                .frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(WatchFormat.weekday(day.date))
                                    .font(.system(size: 11))
                                    .foregroundStyle(WatchInk.secondary)
                                Text(day.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                            if let minutes = day.minutes {
                                Text(tr("\(minutes) min"))
                                    .font(.system(size: 12).monospacedDigit())
                                    .foregroundStyle(WatchInk.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Push-ups

/// "+10 push-ups" on the wrist: the same counter as the phone's (no goal, no streak).
struct WatchPushUpPage: View {
    let count: Int
    let onChange: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 8) {
            WatchEyebrow(text: "Push-ups today")
            WatchFigure(value: "\(count)", size: 56)
                .animation(reduceMotion ? nil : .snappy, value: count)
            Button {
                WKInterfaceDevice.current().play(.click)
                onChange(PushUpLog.step)
            } label: {
                Text("+ \(PushUpLog.step)")
            }
            .buttonStyle(.spark)
            if count > 0 {
                Button("−\(PushUpLog.step)") { onChange(-PushUpLog.step) }
                    .font(.system(size: 13))
                    .buttonStyle(.plain)
                    .foregroundStyle(WatchInk.secondary)
            }
        }
    }
}

// MARK: - Learn

/// Today's Campus read, the one the phone recommends: why, the fact as a big number with its source, the takeaways.
struct WatchLearnPage: View {
    let lesson: WatchLesson?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                WatchEyebrow(text: "Read today")
                if let lesson {
                    Text(lesson.title)
                        .font(.system(size: 18, weight: .semibold))
                    if let reason = lesson.reason {
                        Text(reason).font(.system(size: 12)).foregroundStyle(WatchInk.secondary)
                    }
                    if let value = lesson.factValue {
                        VStack(alignment: .leading, spacing: 2) {
                            WatchFigure(value: value, unit: lesson.factUnit, size: 38)
                            if let label = lesson.factLabel { Text(label).font(.system(size: 13)) }
                            if let source = lesson.factSource {
                                Text(source).font(.system(size: 10)).foregroundStyle(WatchInk.tertiary)
                            }
                        }
                    }
                    ForEach(lesson.takeaways, id: \.self) { line in
                        HStack(alignment: .top, spacing: 6) {
                            Circle().fill(AppTheme.spark).frame(width: 5, height: 5).padding(.top, 6)
                            Text(line).font(.system(size: 14))
                        }
                    }
                    Text(tr("The full lesson (\(lesson.minutes) min) is in Campus on your iPhone."))
                        .font(.system(size: 11))
                        .foregroundStyle(WatchInk.tertiary)
                } else {
                    Text("Your next lesson shows here once your iPhone has picked one.")
                        .font(.system(size: 14))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Calm

struct WatchCalmPage: View {
    let onStart: (Int) -> Void

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "wind")
                .font(.system(size: 24))
                .foregroundStyle(WatchTone.mind.mark)
            Text("Breathe")
                .font(.system(size: 20, weight: .light))
            Text("Box breathing: in 4, hold 4, out 4, hold 4. Before a game, or any time.")
                .font(.system(size: 12))
                .foregroundStyle(WatchInk.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 6) {
                ForEach([1, 2, 3], id: \.self) { minutes in
                    Button(tr("\(minutes) min")) { onStart(minutes) }
                        .buttonStyle(.glass)
                }
            }
        }
    }
}

// MARK: - More

struct WatchMoreView: View {
    let payload: WatchTodayPayload
    let athlete: Athlete
    let checkedIn: Bool
    let reflected: Bool
    let onCheckIn: () -> Void
    let onReflect: () -> Void
    let onTrack: (WatchActivity) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var askingPain = false
    @State private var painArea: PainArea?

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Button { dismiss(); onCheckIn() } label: {
                    WatchRow(icon: "sun.max.fill", title: "Morning check-in", detail: checkedIn ? "Done today" : nil, tint: AppTheme.spark)
                }
                .buttonStyle(.plain)
                Button { dismiss(); onReflect() } label: {
                    WatchRow(icon: "moon.stars.fill", title: "How was today?", detail: reflected ? "Done today" : nil, tint: WatchTone.mind.mark)
                }
                .buttonStyle(.plain)
                NavigationLink {
                    WatchActivityPicker(sportName: payload.sportName, eventWord: payload.eventWord ?? "Game") { chosen in
                        dismiss()
                        onTrack(chosen)
                    }
                } label: {
                    WatchRow(icon: "stopwatch.fill", title: "Track an activity", detail: "Practice, run, ride…", tint: TrainingCalendar.Item.Kind.game.watchColor)
                }
                .buttonStyle(.plain)
                Button { askingPain = true } label: {
                    WatchRow(icon: "bandage.fill", title: "Something hurts", tint: Color(rgb: 0xFF6B6B))
                }
                .buttonStyle(.plain)
                if let card = payload.emergency {
                    NavigationLink {
                        ScrollView { WatchEmergencyView(card: card) }
                            .navigationTitle("Emergency")
                    } label: {
                        WatchRow(icon: "staroflife.fill", title: "Emergency card", tint: Color(rgb: 0xFF6B6B))
                    }
                    .buttonStyle(.plain)
                }
                let pending = athlete.sessions.filter { $0.syncedAt == nil }.count
                if pending > 0 {
                    Label(tr("\(pending) waiting to sync"), systemImage: "icloud.slash")
                        .font(.system(size: 12))
                        .foregroundStyle(WatchInk.secondary)
                }
            }
        }
        .navigationTitle("ATHLE")
        .containerBackground(for: .navigation) { WatchTone.calm.page }
        .sheet(isPresented: $askingPain) {
            NavigationStack {
                if let painArea {
                    WatchStopPrompt(area: painArea, headEnds: painArea == .head) {
                        askingPain = false
                        self.painArea = nil
                    }
                } else {
                    WatchPainAreaPicker(onPick: { area in
                        PhoneWatchBridge.shared.sendToPhone(day: DayKey.of(.now), pain: true, painAreas: [area], painLevel: .some)
                        WKInterfaceDevice.current().play(.notification)
                        painArea = area
                    }, onCancel: { askingPain = false })
                }
            }
        }
    }
}
