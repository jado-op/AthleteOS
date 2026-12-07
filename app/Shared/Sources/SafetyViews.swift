import SwiftUI

/// Head knocks and concussion: what to do right away, the emergency signs,
/// and the step-by-step return to sport. Explains — never clears anyone.
struct ConcussionGuideContent: View {
    @State private var step = ConcussionGuide.currentStep
    @State private var status = DayStatusStore.status()
    /// The step the athletic trainer recorded, when there is one.
    @State private var recorded: APIClient.RtpEntry?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                SafetyTitle("Head injury", subtitle: "What to do, and how athletes come back safely.")
                VStack(alignment: .leading, spacing: Layout.section) {
                    VStack(alignment: .leading, spacing: Space.s) {
                        if let recorded {
                            Label("Your athletic trainer recorded step \(recorded.step)\(recorded.note.map { ": \($0)" } ?? "")", systemImage: "checkmark.seal.fill")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .cardStyle(padding: Layout.tile)
                        }

                        list("If you think you have a concussion", ConcussionGuide.rightAway, icon: "hand.raised.fill", color: AppTheme.accent)

                        VStack(alignment: .leading, spacing: Space.s) {
                            Label("Get emergency help now if…", systemImage: "cross.case.fill")
                                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                                .foregroundStyle(AppTheme.danger)
                            ForEach(ConcussionGuide.emergency, id: \.self) { sign in
                                Label(sign, systemImage: "exclamationmark.triangle.fill")
                                    .font(.body)
                                    .foregroundStyle(AppTheme.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Layout.card)
                        // V9: a glass card that keeps its red edge (a warning keeps its red).
                        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).strokeBorder(AppTheme.danger, lineWidth: 1.5))
                    }

                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionHeader("Coming back, step by step", subtitle: "Tap the step your doctor or athletic trainer says you're on.")
                        ForEach(ConcussionGuide.steps, id: \.number) { item in
                            Button {
                                step = item.number
                                ConcussionGuide.currentStep = item.number
                            } label: {
                                HStack(alignment: .top, spacing: Space.s) {
                                    Text("\(item.number)")
                                        .font(.headline)
                                        .foregroundStyle(step == item.number ? AppTheme.onAccent : AppTheme.ink)
                                        .frame(width: 36, height: 36)
                                        .background(step == item.number ? AppTheme.accent : AppTheme.glass, in: Circle())
                                        .overlay { Circle().strokeBorder(step == item.number ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
                                    VStack(alignment: .leading, spacing: Space.xxs) {
                                        Text(item.title)
                                            .font(.headline)
                                            .foregroundStyle(AppTheme.ink)
                                        Text(item.what)
                                            .font(.subheadline)
                                            .foregroundStyle(AppTheme.ink)
                                        Text("Goal: \(item.goal)")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                    }
                                    .multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                }
                                .cardStyle(padding: Layout.tile)
                                .overlay {
                                    if step == item.number {
                                        // V9: the chosen plate's ink edge.
                                        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                                            .strokeBorder(AppTheme.ink.opacity(0.85), lineWidth: 1.5)
                                    }
                                }
                            }
                            .buttonStyle(.pressable)
                            .accessibilityAddTraits(step == item.number ? .isSelected : [])
                        }
                    }

                    VStack(alignment: .leading, spacing: Space.s) {
                        list("The rules", ConcussionGuide.rules, icon: "checkmark.shield", color: AppTheme.secondaryText)

                        TrainingPauseControl(status: $status)
                    }
                }
                Text(ConcussionGuide.source)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.xxxl - Space.xl)
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
            .containerRelativeFrame(.horizontal)
        }
        .appScreen()
        .task {
            guard let token = try? KeychainTokenStore().read(),
                  let entries = try? await APIClient(baseURL: AppConfig.backendBaseURL).myRtp(sessionToken: token),
                  let latest = entries.first else { return }
            recorded = latest
            step = latest.step
            ConcussionGuide.currentStep = latest.step
        }
    }

    private func list(_ title: String, _ lines: [String], icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(title)
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
            ForEach(lines, id: \.self) { line in
                Label(line, systemImage: icon)
                    .font(.body)
                    .foregroundStyle(AppTheme.ink)
                    .labelStyle(TintedIconLabelStyle(color: color))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// V8, kept calm: the title big and plain, the line under it its own quiet text (no colour, no card).
private struct SafetyTitle: View {
    let title: String
    let subtitle: String

    init(_ title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        // One page title everywhere (`ScreenTitle`): the safety pages look like every other page.
        ScreenTitle(title, subtitle: subtitle)
    }
}

/// A label whose icon is coloured and the text isn't.
private struct TintedIconLabelStyle: LabelStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: Space.s) {
            configuration.icon.foregroundStyle(color)
            configuration.title
        }
    }
}

/// "You've felt drained a lot while training hard" — kind, clear, and with
/// what to do about it.
struct LowEnergyCard: View {
    let warning: LowEnergyWarning
    var onHide: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("Low energy while training hard", systemImage: "battery.25")
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
            Text("You've felt drained on \(warning.lowDays) of your last \(warning.checkIns) check-ins, while training on \(warning.trainingDays) of the last 14 days. That can mean your body isn't getting enough food or sleep for the training. Worth talking about with a parent, coach or doctor.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(LowEnergyCheck.advice, id: \.self) { line in
                HStack(alignment: .top, spacing: Space.s) {
                    Image(systemName: "checkmark").foregroundStyle(AppTheme.secondaryText).accessibilityHidden(true)
                    Text(line)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let onHide {
                Button("Hide for a week", action: onHide)
                    .buttonStyle(.quiet)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Layout.card)
        // V9: a calm glass notice — kind, not alarming.
        .glassSurface()
    }
}

extension LowEnergyCheck {
    /// The warning for this athlete now: check-ins, plus days with a logged
    /// workout or team practice.
    @MainActor
    static func current(for athlete: Athlete, now: Date = .now, calendar: Calendar = .current) -> LowEnergyWarning? {
        let today = calendar.startOfDay(for: now)
        var trained = Set(athlete.sessions.map { calendar.startOfDay(for: $0.startedAt) })
        for offset in 0..<windowDays {
            if let day = calendar.date(byAdding: .day, value: -offset, to: today), PracticeSchedule.hasPractice(on: day, calendar: calendar) {
                trained.insert(day)
            }
        }
        // Only energy the athlete gave: not a one-tap day, not left as the usual.
        return evaluate(energies: athlete.checkIns.filter {
            !OneTapCheckIns.isWholeDay($0.date, calendar: calendar) && !OneTapCheckIns.items(on: $0.date, calendar: calendar).contains("energy")
        }.map { (date: $0.date, energy: $0.energy) },
                        trainingDays: trained, now: now, calendar: calendar)
    }
}

/// Pausing all training after a head knock, and resuming once a doctor has
/// cleared the athlete.
struct TrainingPauseControl: View {
    @Binding var status: DayStatus

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(status == .concussion ? "Training is paused." : "Hit your head? Pause all training until a doctor clears you.")
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if status == .concussion {
                Button("A doctor has cleared me") {
                    DayStatusStore.set(.active, days: nil)
                    HealthShare.send(kind: "cleared")
                    status = .active
                }
                .buttonStyle(.secondary)
            } else {
                Button("Pause training") {
                    DayStatusStore.set(.concussion, days: nil)
                    HealthShare.send(kind: "paused")
                    status = .concussion
                }
                .buttonStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// "Hit your head?" — always the same short advice.
struct HeadKnockNote: View {
    var body: some View {
        Label("Hit your head? Stop training today and tell an adult. A possible concussion needs a doctor's check.", systemImage: "exclamationmark.triangle.fill")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(AppTheme.ink)
            .labelStyle(TintedIconLabelStyle(color: AppTheme.danger))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Layout.tile)
            .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(AppTheme.danger, lineWidth: 1.5))
    }
}

/// After pain is reported: what the plan does and when to get help. No diagnosis.
struct PainNote: View {
    let report: PainReport
    var paused = false
    var onPause: (() -> Void)?
    let onSafety: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("Pain: \(report.areas.map(\.title).joined(separator: ", ").lowercased())", systemImage: "bandage.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
                .labelStyle(TintedIconLabelStyle(color: AppTheme.danger))
            Text("Skip anything that hurts. If it's sharp, swollen or getting worse, stop and tell a coach, athletic trainer or parent.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            if report.involvesHead {
                HeadKnockNote()
                if !paused, let onPause {
                    Button("Pause training", action: onPause)
                        .buttonStyle(.secondary)
                }
            }
            Button("Safety Center", action: onSafety)
                .buttonStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// Safety Center: the topics, the pause after a head knock, today's pain
/// report, and the one disclaimer.
struct SafetyCenterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var status = DayStatusStore.status()
    @State private var pain = PainStore.report()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s) {
                    SafetyTitle("Safety Center", subtitle: "When something doesn't feel right.")
                        .padding(.bottom, Space.xl - Space.s)
                    if status == .concussion {
                        TrainingPauseControl(status: $status)
                    }
                    if let pain {
                        VStack(alignment: .leading, spacing: Space.s) {
                            Label("You reported pain today: \(pain.areas.map(\.title).joined(separator: ", ").lowercased())", systemImage: "bandage.fill")
                                .font(.headline)
                                .foregroundStyle(AppTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Today's training is lighter because of it.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                            Button("It's gone") {
                                PainStore.set(nil)
                                HealthShare.send(kind: "painGone")
                                self.pain = nil
                            }
                            .buttonStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardStyle()
                    }
                    VStack(spacing: 0) {
                        ForEach(SafetyTopic.allCases) { topic in
                            NavigationLink {
                                if topic == .headInjury {
                                    ConcussionGuideContent()
                                } else {
                                    SafetyTopicView(topic: topic)
                                }
                            } label: {
                                ListRow(systemImage: topic.systemImage, color: topic == .headInjury || topic == .whenToStop ? AppTheme.danger : AppTheme.ink,
                                        title: topic.title, detail: topic.summary)
                            }
                            .buttonStyle(.pressable)
                            if topic != SafetyTopic.allCases.last {
                                // Starts at the row's text: ListRow's 28 pt glyph column + its 14 pt gap.
                                Rectangle().fill(AppTheme.hairline).frame(height: 1).padding(.leading, 28 + Space.m)
                            }
                        }
                    }
                    // Rows carry their own vertical room (ListRow, 56 pt); the card adds the tile inset at the sides.
                    .padding(.horizontal, Layout.tile)
                    .padding(.vertical, Space.xs)
                    .glassSurface()
                    Text(SafetyTopic.disclaimer)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Space.xxxl - Space.s)
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .toolbar {
                CloseToolbarItem { dismiss() }
            }
            .onAppear {
                status = DayStatusStore.status()
                pain = PainStore.report()
            }
        }
    }
}

struct SafetyTopicView: View {
    let topic: SafetyTopic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                SafetyTitle(topic.title, subtitle: topic.summary)
                VStack(alignment: .leading, spacing: Space.s) {
                    ForEach(topic.points, id: \.self) { point in
                        HStack(alignment: .top, spacing: Space.s) {
                            // A bullet optically centred on the first line of body text.
                            Circle()
                                .fill(topic == .whenToStop ? AppTheme.danger : AppTheme.ink)
                                .frame(width: 6, height: 6)
                                .padding(.top, Space.xs)
                            Text(point)
                                .font(.body)
                                .foregroundStyle(AppTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
        }
        .appScreen()
    }
}
