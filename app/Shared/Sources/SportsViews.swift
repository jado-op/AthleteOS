import SwiftData
import SwiftUI

/// The sport switcher on Home (and Plan and Improve): shows which sport the
/// app is set to, switches in one tap, and adds another sport. Plan, skills, drills and
/// suggestions all follow the active sport; games from every sport still
/// count, so the week never loads you up before any game.
/// When a free athlete changed sport (device-local), for the monthly allowance.
@MainActor
enum SportSwitchLedger {
    private static let key = "freeSportSwitchDates"

    static var dates: [Date] {
        (UserDefaults.standard.array(forKey: key) as? [Double] ?? []).map { Date(timeIntervalSince1970: $0) }
    }

    static var remaining: Int? { ProGate.remainingSportSwitches(isPro: ProAccess.isPro, switchDates: dates) }

    /// False when a free athlete has used this month's changes.
    static var canSwitch: Bool { (remaining ?? 1) > 0 }

    static func record() {
        guard !ProAccess.isPro else { return }
        let recent = dates.filter { $0 > .now.addingTimeInterval(-40 * 86_400) }.map(\.timeIntervalSince1970)
        UserDefaults.standard.set(recent + [Date.now.timeIntervalSince1970], forKey: key)
    }

    /// "2 of 3 sport changes left this month" (free only).
    static var summary: String? {
        remaining.map { "\($0) of \(ProLimits.freeSportSwitchesPerMonth) sport changes left this month" }
    }
}

struct SportSwitcher: View {
    let athlete: Athlete
    let onChanged: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var showingAdd = false
    @State private var showingManage = false
    @State private var showingPaywall = false
    @State private var showingChange = false

    private var canAdd: Bool { ProGate.canAddSport(isPro: ProAccess.isPro, currentSportCount: athlete.sports.count) }

    private var activeName: String {
        athlete.activeSport.map { allSportsBySlug[$0.sportSlug]?.name ?? displayName(forSlug: $0.sportSlug) } ?? "Pick a sport"
    }

    var body: some View {
        Group {
            #if os(iOS)
            Menu {
                Section("Switch sport") {
                    ForEach(athlete.sortedSports) { sport in
                        Button {
                            switchTo(sport)
                        } label: {
                            if sport.id == athlete.activeSport?.id {
                                Label(name(sport), systemImage: "checkmark")
                            } else {
                                Label(name(sport), systemImage: SportIcon.name(for: sport.sportSlug))
                            }
                        }
                    }
                }
                Button {
                    if SportSwitchLedger.canSwitch { showingChange = true } else { showingPaywall = true }
                } label: {
                    Label("Change sport", systemImage: "arrow.left.arrow.right")
                    Text(SportSwitchLedger.summary ?? "Replace \(activeName) with another sport")
                }
                Button {
                    if canAdd { showingAdd = true } else { showingPaywall = true }
                } label: {
                    Label("Add a sport", systemImage: "plus")
                }
                Button { showingManage = true } label: { Label("Manage sports", systemImage: "slider.horizontal.3") }
            } label: {
                label
            }
            #else
            Button { showingManage = true } label: { label }
                .buttonStyle(.plain)
            #endif
        }
        .accessibilityLabel("Sport: \(activeName). Double tap to switch or add a sport.")
        .sheet(isPresented: $showingAdd) {
            AddSportSheet(athlete: athlete, onSaved: onChanged)
        }
        .sheet(isPresented: $showingChange) {
            AddSportSheet(athlete: athlete, replacing: true, onSaved: onChanged)
        }
        .sheet(isPresented: $showingManage) {
            SportsManagerSheet(athlete: athlete, onChanged: onChanged)
        }
        .proFeature(isPresented: $showingPaywall, athlete: athlete, feature: .multipleSports)
    }

    private var label: some View {
        HStack(spacing: Space.xs) {
            Image(systemName: athlete.activeSport.map { SportIcon.name(for: $0.sportSlug) } ?? "sportscourt.fill")
                .font(.footnote)
                .accessibilityHidden(true)
            Text(activeName)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
            Image(systemName: "chevron.up.chevron.down")
                .font(.caption2.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
        }
        .foregroundStyle(AppTheme.ink)
        .padding(.horizontal, Space.s)
        .padding(.vertical, Space.xs)
        // V9: pressable = frosted glass with a bright edge.
        .glassCapsule()
    }

    private func name(_ sport: AthleteSport) -> String {
        allSportsBySlug[sport.sportSlug]?.name ?? displayName(forSlug: sport.sportSlug)
    }

    private func switchTo(_ sport: AthleteSport) {
        guard sport.id != athlete.activeSport?.id else { return }
        guard SportSwitchLedger.canSwitch else { showingPaywall = true; return }
        SportSwitchLedger.record()
        athlete.switchSport(to: sport)
        try? modelContext.save()
        onChanged()
    }
}

/// Me → Sports: every sport the athlete plays, which one is active, and
/// each one's own position and season.
struct SportsManagerSheet: View {
    let athlete: Athlete
    let onChanged: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAdd = false
    @State private var editing: AthleteSport?
    @State private var pendingRemoval: AthleteSport?
    @State private var showingPaywall = false
    @State private var showingChange = false

    private var canAdd: Bool { ProGate.canAddSport(isPro: ProAccess.isPro, currentSportCount: athlete.sports.count) }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Rhythm: the title → the sports 24, the sport cards 12 apart, the actions 24 below them.
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.strong("Your sports."), .soft(" The app follows the active one. Switch any time from the top of Home.")], size: 32)
                    VStack(alignment: .leading, spacing: Space.s) {
                        ForEach(athlete.sortedSports) { sport in
                            sportCard(sport)
                        }
                    }
                    VStack(alignment: .leading, spacing: Space.s) {
                        Button {
                            if SportSwitchLedger.canSwitch { showingChange = true } else { showingPaywall = true }
                        } label: {
                            Label("Change sport", systemImage: "arrow.left.arrow.right")
                        }
                        .buttonStyle(.primary)
                        Button {
                            if canAdd { showingAdd = true } else { showingPaywall = true }
                        } label: { Label("Add a sport", systemImage: "plus") }
                        .buttonStyle(.secondary)
                        if !canAdd {
                            Text("Free covers one sport, and you can change it \(ProLimits.freeSportSwitchesPerMonth) times a month\(SportSwitchLedger.remaining.map { " (\($0) left)" } ?? ""). Pro adds every sport you play.")
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                                .padding(.top, Space.xxs)
                        }
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            .appScreen()
            .toolbar {
                CloseToolbarItem { dismiss() }
            }
            .sheet(isPresented: $showingAdd) {
                AddSportSheet(athlete: athlete, onSaved: onChanged)
            }
            .sheet(isPresented: $showingChange) {
                AddSportSheet(athlete: athlete, replacing: true, onSaved: onChanged)
            }
            .proFeature(isPresented: $showingPaywall, athlete: athlete, feature: .multipleSports)
            .sheet(item: $editing) { sport in
                SportSettingsSheet(sport: sport, onSaved: onChanged)
            }
            .confirmationDialog(
                "Remove this sport?", isPresented: Binding(
                    get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }
                ), titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) { remove() }
                Button("Cancel", role: .cancel) { pendingRemoval = nil }
            } message: {
                Text("Your logged workouts stay. Games for this sport are removed.")
            }
        }
    }

    private func sportCard(_ sport: AthleteSport) -> some View {
        let info = allSportsBySlug[sport.sportSlug]
        let isActive = sport.id == athlete.activeSport?.id
        let position = sport.positionSlug.flatMap { slug in info?.positions.first { $0.slug == slug }?.name }
        return VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.m) {
                // V9: a thin glyph in a glass circle; the green card already says which sport is active.
                Image(systemName: SportIcon.name(for: sport.sportSlug))
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.glass, in: Circle())
                    .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    HStack(spacing: Space.xs) {
                        Text(info?.name ?? displayName(forSlug: sport.sportSlug))
                            .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                            .foregroundStyle(AppTheme.ink)
                        if isActive {
                            Tag("Active", color: AppTheme.ink)
                        }
                    }
                    Text(position ?? "No specific position")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                    Text("Season \(sport.seasonStart.formatted(.dateTime.month(.abbreviated).day())) – \(sport.seasonEnd.formatted(.dateTime.month(.abbreviated).day()))")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer(minLength: 0)
            }
            ButtonRow(spacing: Space.s) {
                if !isActive {
                    Button("Switch to it") {
                        guard SportSwitchLedger.canSwitch else { showingPaywall = true; return }
                        SportSwitchLedger.record()
                        athlete.switchSport(to: sport)
                        try? modelContext.save()
                        onChanged()
                    }
                    // Glass: "Change sport" below is the page's one charcoal action.
                    .buttonStyle(.secondary)
                }
                Button("Edit") { editing = sport }
                    .buttonStyle(.secondary)
                if athlete.sports.count > 1 {
                    Button {
                        pendingRemoval = sport
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(AppTheme.danger)
                            // As tall as the buttons beside it (the button styles' 54).
                            .frame(width: 54, height: 54)
                            .background(AppTheme.glass, in: Circle())
                            .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Remove sport")
                }
            }
        }
        .padding(Layout.card)
        .environment(\.colorScheme, isActive ? .dark : .light)
        // V8: the active sport on the games (green) card; the others quiet plates.
        .background(AuraBackground(isActive ? .game : .calm, focus: UnitPoint(x: 0.15, y: 0.3), radius: 180))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(AppTheme.glassEdge, lineWidth: 1)
        }
    }

    private func remove() {
        guard let sport = pendingRemoval else { return }
        let wasActive = sport.id == athlete.activeSport?.id
        for game in athlete.competitions where game.sportSlug == sport.sportSlug {
            modelContext.delete(game)
        }
        modelContext.delete(sport)
        pendingRemoval = nil
        if wasActive, let next = athlete.sports.first(where: { $0.id != sport.id }) {
            athlete.switchSport(to: next)
        }
        try? modelContext.save()
        onChanged()
    }
}

/// Add another sport: pick it, the position, the season — and it becomes
/// the active sport straight away.
struct AddSportSheet: View {
    let athlete: Athlete
    /// Free: the new sport replaces the current one (one of the month's changes).
    var replacing = false
    let onSaved: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var sportSlug: String?
    @State private var positionSlug: String?
    @State private var formatSlug: String?
    @State private var seasonStart = Date.now
    @State private var seasonEnd = Date.now

    private var sport: SportInfo? { sportSlug.flatMap { allSportsBySlug[$0] } }
    private var alreadyPlays: Bool { athlete.sports.contains { $0.sportSlug == sportSlug } }

    var body: some View {
        switch step {
        case 0:
            StepScaffold(
                progress: 0.33, title: replacing ? "Change sport" : "Add a sport",
                subtitle: alreadyPlays ? "You already have this sport." : (replacing ? (SportSwitchLedger.summary.map { "Your plan switches to the new sport. \($0)." } ?? "Your plan switches to the new sport.") : "Which other sport do you play?"),
                buttonTitle: "Next", buttonEnabled: sport != nil && !alreadyPlays, onClose: { dismiss() }, onContinue: {
                    guard let sport else { return }
                    let defaults = SeasonDefaults.dates(for: sport)
                    seasonStart = defaults.start
                    seasonEnd = defaults.end
                    positionSlug = nil
                    formatSlug = nil
                    step = sport.hasRoleChoice ? 1 : 2
                }
            ) {
                SportChooser(selection: $sportSlug)
            }
        case 1:
            if let sport {
                StepScaffold(progress: 0.66, title: sport.positions.isEmpty ? "How you play" : SportLanguage.of(sport.slug).positionLabel, subtitle: sport.name, buttonTitle: "Next",
                             onBack: { step = 0 }, onContinue: { step = 2 }) {
                    PositionChooser(sport: sport, selection: $positionSlug, format: $formatSlug)
                }
            }
        default:
            StepScaffold(progress: 1, title: "Season dates", subtitle: "When does your \(sport?.name.lowercased() ?? "") season run? Your plan's phases hang off these.",
                         buttonTitle: replacing ? "Change sport" : "Add sport", onBack: { step = sport?.hasRoleChoice == true ? 1 : 0 }, onContinue: save) {
                SeasonEditor(start: $seasonStart, end: $seasonEnd)
            }
        }
    }

    private func save() {
        guard let sport, !alreadyPlays else { return }
        let added = AthleteSport(
            sportSlug: sport.slug, positionSlug: positionSlug, formatSlug: formatSlug,
            seasonStart: seasonStart, seasonEnd: max(seasonStart, seasonEnd), isPrimary: true, athlete: athlete
        )
        modelContext.insert(added)
        if replacing {
            SportSwitchLedger.record()
            for old in athlete.sports where old.id != added.id { modelContext.delete(old) }
        }
        athlete.switchSport(to: added)
        try? modelContext.save()
        let slug = sport.slug
        Task { await SportPackInstaller.install(slug: slug, context: modelContext) }
        onSaved()
        dismiss()
    }
}

/// One sport's own settings: position and season.
struct SportSettingsSheet: View {
    let sport: AthleteSport
    let onSaved: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var positionSlug: String?
    @State private var formatSlug: String?
    @State private var start = Date.now
    @State private var end = Date.now

    private var info: SportInfo? { allSportsBySlug[sport.sportSlug] }

    var body: some View {
        StepScaffold(title: info?.name ?? displayName(forSlug: sport.sportSlug), subtitle: "\(info.map { SportLanguage.of($0.slug).positionLabel } ?? "Position") and season for this sport.",
                     onClose: { dismiss() }, onConfirm: save) {
            if let info, info.hasRoleChoice {
                VStack(alignment: .leading, spacing: Space.s) {
                    if info.formatList.isEmpty {
                        Text(SportLanguage.of(info.slug).positionLabel)
                            .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                            .foregroundStyle(AppTheme.ink)
                    }
                    PositionChooser(sport: info, selection: $positionSlug, format: $formatSlug)
                }
            }
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Season")
                    .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                    .foregroundStyle(AppTheme.ink)
                SeasonEditor(start: $start, end: $end)
            }
        }
        .onAppear {
            positionSlug = sport.positionSlug
            formatSlug = sport.formatSlug
            start = sport.seasonStart
            end = sport.seasonEnd
        }
    }

    private func save() {
        sport.positionSlug = positionSlug
        sport.formatSlug = formatSlug
        sport.seasonStart = start
        sport.seasonEnd = max(start, end)
        try? modelContext.save()
        onSaved()
        dismiss()
    }
}
