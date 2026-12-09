import SwiftData
import SwiftUI

/// Me → Reminders: the morning check-in nudge, the evening reflection and
/// game-eve reminders.
struct RemindersSheet: View {
    let athlete: Athlete
    @Environment(\.dismiss) private var dismiss
    @State private var settings = ReminderScheduler.settings
    @State private var time = Date.now
    @State private var reflectionTime = Date.now
    @State private var denied = false
    @State private var teamUpdates = PushSettings.teamUpdatesOn
    @State private var healthNotes = PushSettings.healthNotesOn

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(onLeading: { dismiss() }) {
                ConfirmCircleButton(action: save)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    ScreenTitle("Reminders", subtitle: "A nudge at the right moment — never spam.")

                    VStack(alignment: .leading, spacing: Space.s) {
                    listCard {
                        toggleRow($settings.checkInEnabled, "Morning check-in", "Four taps to start the day", "sun.max.fill", AuraTone.body.mark)
                        if settings.checkInEnabled {
                            divider
                            timeRow($time)
                        }
                        divider
                        toggleRow($settings.reflectionEnabled, "Evening reflection", "Tomorrow's plan and 45 seconds on today", "moon.stars.fill", AuraTone.mind.mark)
                        if settings.reflectionEnabled {
                            divider
                            timeRow($reflectionTime)
                        }
                        divider
                        toggleRow($settings.gameRemindersEnabled, "Game eve", "The evening before each game", "sportscourt.fill", AuraTone.game.mark)
                        divider
                        toggleRow($settings.bedtimeEnabled, "Bedtime", "In the evening message, or a silent nudge before bed", "bed.double.fill", AuraTone.body.mark)
                        divider
                        toggleRow($settings.smartTiming, "Smart timing", "Check-in near when you usually do it, reflection after practice", "clock.arrow.circlepath", AppTheme.ink)
                    }

                    if PushSettings.hasTeam {
                        listCard {
                            toggleRow($teamUpdates, "Team updates", "A new workout, a note or a return-to-play step", "person.3.fill", AuraTone.game.mark)
                            if PushSettings.isStaff {
                                divider
                                toggleRow($healthNotes, "Pain reports", "When an athlete shares a new one — no names on the lock screen", "cross.case.fill", AppTheme.danger)
                            }
                        }
                    }

                    if denied {
                        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                            Image(systemName: "bell.slash")
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 28)
                                .accessibilityHidden(true)
                            Text("Notifications are turned off for ATHLE. Turn them on in the Settings app → Notifications.")
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Layout.tile)
                        .glassSurface()
                    }
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
        }
        .appScreen()
        .onAppear {
            time = Calendar.current.date(bySettingHour: settings.checkInHour, minute: settings.checkInMinute, second: 0, of: .now) ?? .now
            reflectionTime = Calendar.current.date(bySettingHour: settings.reflectionHour, minute: settings.reflectionMinute, second: 0, of: .now) ?? .now
        }
    }

    /// Glyph column (28) + gap (12): dividers and the time rows start where the text does.
    private static let textInset: CGFloat = 28 + Space.s

    private var divider: some View {
        Divider().overlay(AppTheme.hairline).padding(.leading, Self.textInset)
    }

    private func listCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) { content() }
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.xxs)
            .glassSurface()
    }

    private func toggleRow(_ isOn: Binding<Bool>, _ title: String, _ detail: String, _ icon: String, _ tint: Color) -> some View {
        HStack(spacing: Space.s) {
            // Unslop: one quiet icon colour; only a warning keeps its red.
            Image(systemName: icon)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(tint == AppTheme.danger ? AppTheme.danger : AppTheme.secondaryText)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(title)
                    .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                    .foregroundStyle(AppTheme.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Space.xs)
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .tint(AppTheme.accent)
        }
        .padding(.vertical, Space.s)
        .frame(minHeight: 56)
    }

    private func timeRow(_ selection: Binding<Date>) -> some View {
        DatePicker("Time", selection: selection, displayedComponents: .hourAndMinute)
            .foregroundStyle(AppTheme.ink)
            .tint(AppTheme.accent)
            .padding(.leading, Self.textInset)
            .padding(.vertical, Space.xs)
            .frame(minHeight: 56)
    }

    private func save() {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        settings.checkInHour = parts.hour ?? 7
        settings.checkInMinute = parts.minute ?? 15
        let evening = Calendar.current.dateComponents([.hour, .minute], from: reflectionTime)
        settings.reflectionHour = evening.hour ?? 20
        settings.reflectionMinute = evening.minute ?? 30
        ReminderScheduler.settings = settings
        PushSettings.teamUpdatesOn = teamUpdates
        PushSettings.healthNotesOn = healthNotes
        let games = AthleteStats.upcomingCompetitions(athlete).map { (date: $0.date, kind: $0.kind.rawValue.capitalized) }
        let wantsPush = PushSettings.hasTeam && (teamUpdates || (PushSettings.isStaff && healthNotes))
        let wantsAny = settings.anyEnabled || wantsPush
        let tomorrow = PlanStore.shared.eveningLines()
        Task {
            if wantsAny {
                let granted = await ReminderScheduler.requestAuthorization()
                if !granted {
                    denied = true
                    return
                }
            }
            await ReminderScheduler.reschedule(games: games, tomorrow: tomorrow)
            if wantsPush { await PushSettings.enable() } else { await PushSettings.syncIfNeeded() }
            dismiss()
        }
    }
}
