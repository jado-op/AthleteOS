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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Headline([.strong("Reminders."), .soft(" A nudge at the right moment — never spam.")], size: 32)

                    VStack(spacing: 0) {
                        Toggle(isOn: $settings.checkInEnabled) {
                            row("Morning check-in", "Four taps to start the day", "sun.max.fill", AuraTone.body.mark)
                        }
                        .tint(AppTheme.accent)
                        .padding(.vertical, 8)
                        if settings.checkInEnabled {
                            Divider().overlay(AppTheme.hairline)
                            DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                                .foregroundStyle(AppTheme.ink)
                                .tint(AppTheme.accent)
                                .padding(.vertical, 10)
                        }
                        Divider().overlay(AppTheme.hairline)
                        Toggle(isOn: $settings.reflectionEnabled) {
                            row("Evening reflection", "Tomorrow's plan and 45 seconds on today", "moon.stars.fill", AuraTone.mind.mark)
                        }
                        .tint(AppTheme.accent)
                        .padding(.vertical, 8)
                        if settings.reflectionEnabled {
                            Divider().overlay(AppTheme.hairline)
                            DatePicker("Time", selection: $reflectionTime, displayedComponents: .hourAndMinute)
                                .foregroundStyle(AppTheme.ink)
                                .tint(AppTheme.accent)
                                .padding(.vertical, 10)
                        }
                        Divider().overlay(AppTheme.hairline)
                        Toggle(isOn: $settings.gameRemindersEnabled) {
                            row("Game eve", "The evening before each game", "sportscourt.fill", AuraTone.game.mark)
                        }
                        .tint(AppTheme.accent)
                        .padding(.vertical, 8)
                        Divider().overlay(AppTheme.hairline)
                        Toggle(isOn: $settings.bedtimeEnabled) {
                            row("Bedtime", "In the evening message, or a silent nudge before bed", "bed.double.fill", AuraTone.body.mark)
                        }
                        .tint(AppTheme.accent)
                        .padding(.vertical, 8)
                        Divider().overlay(AppTheme.hairline)
                        Toggle(isOn: $settings.smartTiming) {
                            row("Smart timing", "Check-in near when you usually do it, reflection after practice", "wand.and.stars", AppTheme.ink)
                        }
                        .tint(AppTheme.accent)
                        .padding(.vertical, 8)
                    }
                    .cardStyle(padding: 16)

                    if PushSettings.hasTeam {
                        VStack(spacing: 0) {
                            Toggle(isOn: $teamUpdates) {
                                row("Team updates", "A new workout, a note or a return-to-play step", "person.3.fill", AuraTone.game.mark)
                            }
                            .tint(AppTheme.accent)
                            .padding(.vertical, 8)
                            if PushSettings.isStaff {
                                Divider().overlay(AppTheme.hairline)
                                Toggle(isOn: $healthNotes) {
                                    row("Pain reports", "When an athlete shares a new one — no names on the lock screen", "cross.case.fill", AppTheme.danger)
                                }
                                .tint(AppTheme.accent)
                                .padding(.vertical, 8)
                            }
                        }
                        .cardStyle(padding: 16)
                    }

                    if denied {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "bell.slash")
                                .foregroundStyle(AppTheme.secondaryText)
                                .accessibilityHidden(true)
                            Text("Notifications are turned off for AthleteOS. Turn them on in the Settings app → Notifications.")
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        .cardStyle(padding: 16)
                    }

                }
                .padding(20)
            }
            .appScreen()
            .toolbar {
                CloseToolbarItem { dismiss() }
                ConfirmToolbarItem(action: save)
            }
            .onAppear {
                time = Calendar.current.date(bySettingHour: settings.checkInHour, minute: settings.checkInMinute, second: 0, of: .now) ?? .now
                reflectionTime = Calendar.current.date(bySettingHour: settings.reflectionHour, minute: settings.reflectionMinute, second: 0, of: .now) ?? .now
            }
        }
    }

    private func row(_ title: String, _ detail: String, _ icon: String, _ tint: Color) -> some View {
        HStack(spacing: 14) {
            // V9 / unslop: one quiet icon colour on a glass tile; only a warning keeps its red.
            Image(systemName: icon)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(tint == AppTheme.danger ? AppTheme.danger : AppTheme.secondaryText)
                .frame(width: 34, height: 34)
                .background(AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundStyle(AppTheme.ink)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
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
