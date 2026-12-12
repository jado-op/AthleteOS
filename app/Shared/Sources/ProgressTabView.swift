import SwiftData
import SwiftUI

/// The calendar's colours: four kinds, one colour each (V8 activity colours).
enum ProgressColors {
    /// A workout of any kind: gym, after practice, travel, the athlete's own.
    static let workout = AuraTone.training.mark
    /// Team practice.
    static let practice = AuraTone.body.mark
    /// The extra workout after practice is a workout too: same colour (owner, 2026-11-27: fewer colours).
    static let afterPractice = AuraTone.training.mark
    /// Stretching and mobility.
    static let mobility = AppTheme.cyan
    /// A game or competition.
    static let game = AuraTone.game.mark

    static func color(_ kind: TrainingCalendar.Item.Kind) -> Color {
        switch kind {
        case .workout: workout
        case .practice: practice
        case .game: game
        case .mobility: mobility
        case .off: AppTheme.mutedText
        }
    }
}

/// One mark under a day: filled when it happened, a ring when it's still to
/// come, half-filled for a practice from the schedule nobody logged, a short
/// dash for a day off.
struct CalendarMark: View {
    let item: TrainingCalendar.Item
    var size: CGFloat = 7

    var body: some View {
        let color = ProgressColors.color(item.kind)
        Group {
            if item.kind == .off {
                Capsule().fill(color).frame(width: size * 1.4, height: 2)
            } else {
                switch item.state {
                case .done: Circle().fill(color)
                case .planned: Circle().strokeBorder(color, lineWidth: max(1.4, size / 5))
                case .fromSchedule: Circle().fill(color.opacity(0.45))
                }
            }
        }
        .frame(width: item.kind == .off ? size * 1.4 : size, height: size)
        .accessibilityHidden(true)
    }
}

/// Everything the calendar needs, gathered once per draw and indexed by day.
@MainActor
struct CalendarSource {
    let calendar: Calendar
    let sessionsByDay: [String: [Session]]
    let practiceLogs: [String: PracticeLog]
    let games: [String: [Competition]]
    let planned: [String: GeneratedSession]
    let todayPlan: GeneratedSession?
    let practiceFrom: Date
    let event: String

    /// `ahead`: planned days beyond this week (the plan of record passes next
    /// week); by default only tomorrow from it, so Sunday's "tomorrow" isn't empty.
    init(athlete: Athlete, sessions: [Session], week: GeneratedWeek?, catalogue: Catalogue, calendar: Calendar,
         ahead: [GeneratedSession]? = nil) {
        self.calendar = calendar
        sessionsByDay = Dictionary(grouping: sessions.filter { $0.endedAt != nil || !$0.sets.isEmpty }) { DayKey.of($0.startedAt, calendar: calendar) }
        practiceLogs = Dictionary(PracticeLogStore.logs.map { ($0.day, $0) }, uniquingKeysWith: { first, _ in first })
        games = Dictionary(grouping: athlete.competitions) { DayKey.of($0.date, calendar: calendar) }
        // This week's plan (the calendar's rule), plus tomorrow from next week
        // so Sunday's "tomorrow" isn't empty; the rest of next week can still move.
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: .now) ?? .now
        let extra = ahead ?? (PlanStore.shared.planned(on: tomorrow, calendar: calendar).map { [$0] } ?? [])
        planned = Dictionary(((week?.sessions ?? []) + extra).map { (DayKey.of($0.date, calendar: calendar), $0) },
                             uniquingKeysWith: { first, _ in first })
        // Today: the one workout Home, Workout, the Watch and the widgets show.
        todayPlan = catalogue.itemsBySlug.isEmpty ? nil : TodayEngine.todaysPick(athlete: athlete, week: week, catalogue: catalogue)?.session
        practiceFrom = athlete.activeSport?.seasonStart ?? calendar.date(byAdding: .year, value: -1, to: .now) ?? .now
        event = AcademyContent.family(forSport: athlete.activeSport?.sportSlug).tokens["Event"] ?? "Game"
    }

    func items(on date: Date) -> [TrainingCalendar.Item] {
        TrainingCalendar.items(facts(on: date))
    }

    func facts(on date: Date) -> TrainingCalendar.Facts {
        let day = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: .now)
        var facts = TrainingCalendar.Facts(when: day < today ? .past : day == today ? .today : .future)
        let key = DayKey.of(date, calendar: calendar)
        let kinds = SessionKinds.all
        for session in sessionsByDay[key] ?? [] {
            let kind = kinds[session.clientId] ?? .gym
            facts.workoutsDone.append((title: Self.title(kind, session), detail: HealthWorkoutInbox.historyLine(session, effort: false),
                                       mobility: kind == .mobility))
        }
        if let log = practiceLogs[key] {
            facts.practiceLogged = Self.practiceSummary(log)
        } else if date >= practiceFrom, PracticeSchedule.hasPractice(on: date, calendar: calendar) {
            facts.practiceScheduled = PracticeSchedule.time(on: date, calendar: calendar)?.label ?? ""
        }
        for game in games[key] ?? [] {
            let title = game.kind == .game ? event : game.kind.rawValue.capitalized
            facts.games.append((title: title, detail: "\(game.date.formatted(date: .omitted, time: .shortened)) · \(game.isHome ? "home" : "away")"))
        }
        if facts.when == .today {
            facts.plannedWorkout = todayPlan.map { (title: $0.title, minutes: $0.estimatedMinutes) }
        } else if facts.when == .future, let session = planned[key] {
            facts.plannedWorkout = (title: session.title, minutes: session.estimatedMinutes)
        }
        if BusyDays.contains(date, calendar: calendar) {
            facts.off = PlanRecord.cantTrain
        } else {
            switch DayStatusStore.status(on: date, calendar: calendar) {
            case .sick: facts.off = "Sick"
            case .concussion: facts.off = "Training paused"
            case .travel: facts.off = facts.when == .past ? nil : "Away"
            case .holiday: facts.off = facts.when == .past ? nil : "Holiday"
            case .active: break
            }
        }
        return facts
    }

    static func title(_ kind: WorkoutKind, _ session: Session) -> String {
        switch kind {
        case .afterPractice: "After-practice workout"
        case .mobility: "Stretching & mobility"
        case .travel: "Travel workout"
        case .coach: "Workout from your coach"
        case .gym: HealthWorkoutInbox.isTold(session) || session.source != .phone ? "Workout" : "Gym workout"
        }
    }

    static func practiceSummary(_ log: PracticeLog) -> String {
        let types = log.types.isEmpty ? "" : log.types.joined(separator: ", ") + " · "
        let minutes = log.minutes.map { tr("\($0) min · ") } ?? ""
        return tr("\(types)\(minutes)effort \(log.hard)/5") + (log.saidWent > 0 ? tr(" · went \(log.saidWent)/5") : "")
    }
}

/// The training calendar (owner, 2026-11-27: reworked to be clear): this
/// week in three numbers, the next seven days in words, the month with one
/// mark per kind of thing on each day — done filled, still to come as a
/// ring — then the practice log, what you practised, and the history.
struct ProgressTabView: View {
    let athlete: Athlete
    let week: GeneratedWeek?
    let onPlanInputsChanged: () -> Void

    @Query(sort: \Session.startedAt, order: .reverse) private var sessions: [Session]
    @State private var zoom: Zoom = .month
    @State private var month = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now)) ?? .now
    @State private var selectedDay: DayBox?
    @State private var loggingPractice: DayBox?
    @State private var sheet: ProgressSheet?
    @State private var statsPeriod: StatsPeriod = ProAccess.isPro ? .season : .month
    @State private var revision = 0
    @State private var tracking = ProAccess.isPro ? TrackingLevel.current : .easy
    @State private var paywall: ProFeature?
    @State private var catalogue = Catalogue()
    @Environment(\.dismiss) private var dismiss

    enum Zoom: String, CaseIterable, Identifiable {
        case month = "Month", season = "Season", year = "Year"
        var id: String { rawValue }
    }

    enum StatsPeriod: String, CaseIterable, Identifiable {
        case month = "30 days", season = "This season", all = "All time"
        var id: String { rawValue }
    }

    enum ProgressSheet: String, Identifiable {
        case history, checkIns, seasonReview
        var id: String { rawValue }
    }

    /// A date for `.sheet(item:)`.
    struct DayBox: Identifiable {
        let date: Date
        var id: Double { date.timeIntervalSince1970 }
    }

    private var calendar: Calendar {
        var cal = Calendar.current
        cal.firstWeekday = 2
        return cal
    }

    private var sportSlug: String? { athlete.activeSport?.sportSlug }

    private var source: CalendarSource {
        _ = revision
        return CalendarSource(athlete: athlete, sessions: Array(sessions), week: week, catalogue: catalogue, calendar: calendar)
    }

    // MARK: Body

    var body: some View {
        let source = source
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Layout.section) {
                    // The week lives once, in the Workout tab's strip (owner, 2026-11-27).
                    calendarCard(source)
                    practiceSection
                    statsSection
                    workoutsSection
                }
                .pageMargins()
                .padding(.top, Space.xl)
                .padding(.bottom, Space.xl)
                .containerRelativeFrame(.horizontal)
            }
            .scrollIndicators(.hidden)
            .appScreen(.hero)
            .navigationTitle("Training calendar")
            .navigationBarTitleDisplayModeInline()
            .sheetBar("Training calendar", onClose: { dismiss() })
            .onAppear {
                revision += 1
                if IntentRoute.take([.logPractice]) != nil { loggingPractice = DayBox(date: .now) }
            }
            .task { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
            .sheet(item: $selectedDay, onDismiss: { revision += 1 }) { box in
                DayDetailSheet(athlete: athlete, date: box.date, items: source.items(on: box.date)) {
                    let date = box.date
                    selectedDay = nil
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        loggingPractice = DayBox(date: date)
                    }
                }
            }
            .sheet(item: $loggingPractice, onDismiss: { revision += 1; tracking = ProAccess.isPro ? TrackingLevel.current : .easy }) { box in
                PracticeLogSheet(athlete: athlete, date: box.date)
            }
            .sheet(item: $sheet, onDismiss: { revision += 1 }) { sheet in
                switch sheet {
                case .history: SessionHistoryView()
                case .checkIns: CheckInHistoryView(checkIns: athlete.checkIns)
                case .seasonReview: SeasonReviewSheet(athlete: athlete, sessions: sessions, catalogue: catalogue)
                }
            }
            .proFeature(item: $paywall, athlete: athlete)
        }
    }

    // MARK: Calendar

    private func calendarCard(_ source: CalendarSource) -> some View {
        VStack(alignment: .leading, spacing: Space.m) {
            // The app's one segmented switch. Month is free; the whole season and year are Pro.
            SegmentSwitch(options: Zoom.allCases, selection: Binding(get: { zoom }, set: { value in
                if value != .month && !ProAccess.isPro { paywall = .fullSeasonCalendar } else { zoom = value }
            })) { $0.rawValue }
            .frame(maxWidth: .infinity)
            switch zoom {
            case .month: monthView(source)
            case .season: overview(months: seasonMonths, source)
            case .year: overview(months: yearMonths, source)
            }
            legend
        }
        .cardStyle()
    }

    /// The sport's own words on the legend ("Race", "Training").
    private var words: SportLanguage { SportLanguage.of(athlete.activeSport?.sportSlug, format: athlete.activeSport?.formatSlug) }

    private var legend: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            HStack(spacing: Space.s) {
                ForEach([TrainingCalendar.Item.Kind.workout, .practice, .game, .mobility], id: \.self) { kind in
                    HStack(spacing: Space.xxs) {
                        Circle().fill(ProgressColors.color(kind)).frame(width: 8, height: 8)
                        Text(kind == .workout ? "Workout" : kind == .practice ? words.Practice : kind == .game ? words.Event : "Mobility")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }
                }
            }
            HStack(spacing: Space.s) {
                HStack(spacing: Space.xxs) { Circle().fill(AppTheme.ink).frame(width: 8, height: 8); Text("Done") }
                HStack(spacing: Space.xxs) { Circle().strokeBorder(AppTheme.ink, lineWidth: 1.5).frame(width: 8, height: 8); Text("Coming up") }
                HStack(spacing: Space.xxs) { Capsule().fill(AppTheme.mutedText).frame(width: 11, height: 2); Text("Day off") }
            }
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        return Array(symbols[1...]) + [symbols[0]]
    }

    /// Leading blanks so the 1st lands on its weekday (Monday first).
    private func leadingBlanks(_ monthStart: Date) -> Int {
        (calendar.component(.weekday, from: monthStart) + 5) % 7
    }

    private func days(in monthStart: Date) -> [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: monthStart) }
    }

    private func monthView(_ source: CalendarSource) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Space.xxs), count: 7)
        let blanks = leadingBlanks(month)
        let monthDays = days(in: month)
        return VStack(spacing: Space.s) {
            HStack {
                CircleIconButton(systemImage: "chevron.left", accessibilityLabel: "Previous month") {
                    month = calendar.date(byAdding: .month, value: -1, to: month) ?? month
                }
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    .foregroundStyle(AppTheme.ink)
                Spacer()
                CircleIconButton(systemImage: "chevron.right", accessibilityLabel: "Next month") {
                    month = calendar.date(byAdding: .month, value: 1, to: month) ?? month
                }
            }
            .foregroundStyle(AppTheme.ink)
            LazyVGrid(columns: columns, spacing: Space.xs) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(.caption.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                }
                ForEach(0..<blanks, id: \.self) { _ in Color.clear.frame(height: 48) }
                ForEach(monthDays, id: \.self) { day in
                    let isToday = calendar.isDateInToday(day)
                    let items = source.items(on: day)
                    Button { selectedDay = DayBox(date: day) } label: {
                        VStack(spacing: Space.xxs) {
                            Text("\(calendar.component(.day, from: day))")
                                .font(.subheadline.weight(isToday ? .semibold : .regular).monospacedDigit())
                                .foregroundStyle(isToday ? AppTheme.onAccent : AppTheme.ink)
                                .frame(width: 30, height: 26)
                                .background(isToday ? AppTheme.accent : Color.clear, in: Capsule())
                            HStack(spacing: 2) {
                                ForEach(TrainingCalendar.marks(items)) { CalendarMark(item: $0, size: 7) }
                            }
                            .frame(height: 8)
                        }
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(day.formatted(date: .complete, time: .omitted) + ". " + TrainingCalendar.line(items))
                }
            }
            .gesture(DragGesture(minimumDistance: 30).onEnded { value in
                if value.translation.width < -60 { month = calendar.date(byAdding: .month, value: 1, to: month) ?? month }
                if value.translation.width > 60 { month = calendar.date(byAdding: .month, value: -1, to: month) ?? month }
            })
        }
    }

    private var seasonMonths: [Date] {
        guard let sport = athlete.activeSport else { return yearMonths }
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: sport.seasonStart)) ?? sport.seasonStart
        var months: [Date] = []
        var cursor = start
        while cursor <= sport.seasonEnd, months.count < 12 {
            months.append(cursor)
            cursor = calendar.date(byAdding: .month, value: 1, to: cursor) ?? sport.seasonEnd.addingTimeInterval(1)
        }
        return months.isEmpty ? yearMonths : months
    }

    private var yearMonths: [Date] {
        let year = calendar.component(.year, from: month)
        return (1...12).compactMap { calendar.date(from: DateComponents(year: year, month: $0, day: 1)) }
    }

    /// Zoomed out: every month as a small grid, one mark per day (its most important thing).
    private func overview(months: [Date], _ source: CalendarSource) -> some View {
        let columns = [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)]
        return VStack(alignment: .leading, spacing: Space.s) {
            if zoom == .year {
                HStack {
                    CircleIconButton(systemImage: "chevron.left", accessibilityLabel: "Previous year") {
                        month = calendar.date(byAdding: .year, value: -1, to: month) ?? month
                    }
                    Spacer()
                    Text(String(calendar.component(.year, from: month))).scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    Spacer()
                    CircleIconButton(systemImage: "chevron.right", accessibilityLabel: "Next year") {
                        month = calendar.date(byAdding: .year, value: 1, to: month) ?? month
                    }
                }
                .foregroundStyle(AppTheme.ink)
            } else {
                Text("Your season").scaledFont(size: 20, weight: .medium, relativeTo: .title3).foregroundStyle(AppTheme.ink)
            }
            LazyVGrid(columns: columns, spacing: Space.m) {
                ForEach(months, id: \.self) { monthStart in
                    Button {
                        month = monthStart
                        withAnimation { zoom = .month }
                    } label: {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text(monthStart.formatted(.dateTime.month(.abbreviated)))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(calendar.isDate(monthStart, equalTo: .now, toGranularity: .month) ? AppTheme.brand : AppTheme.ink)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: Space.xxs) {
                                ForEach(0..<leadingBlanks(monthStart), id: \.self) { _ in Color.clear.frame(height: 10) }
                                ForEach(days(in: monthStart), id: \.self) { day in
                                    if let first = TrainingCalendar.marks(source.items(on: day)).first {
                                        CalendarMark(item: first, size: 8).frame(height: 10)
                                    } else {
                                        Circle().fill(AppTheme.fill).frame(width: 4, height: 4).frame(height: 10)
                                    }
                                }
                            }
                        }
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
    }

    // MARK: Team practice

    private var practiceSection: some View {
        let todayKey = DayKey.of(.now, calendar: calendar)
        let loggedToday = PracticeLogStore.log(on: todayKey, sportSlug: sportSlug) != nil
        let practiceToday = PracticeSchedule.hasPractice(on: .now, calendar: calendar)
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Practice log")
            // The app's one segmented switch and one line, not two boxes.
            VStack(alignment: .leading, spacing: Space.xs) {
                SegmentSwitch(options: TrackingLevel.allCases, selection: trackingSelection) { $0.title }
                Text(tracking == .easy ? "Time, effort, mood and result." : "Plus each part of your sport.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            if loggedToday {
                Label("Today's practice is logged", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(AppTheme.green)
            }
            Button { loggingPractice = DayBox(date: .now) } label: {
                Label(loggedToday ? "Edit today's practice" : (practiceToday ? "Log today's practice" : "Log a practice"), systemImage: "square.and.pencil")
            }
            .buttonStyle(.primary)
        }
    }

    /// Quick Log is free; Detailed Log is Pro (a locked pick opens the paywall and keeps the switch where it was).
    private var trackingSelection: Binding<TrackingLevel> {
        Binding(get: { tracking }, set: { level in
            if level == .exact && !ProAccess.isPro {
                paywall = .detailedTracking
            } else {
                tracking = level
                TrackingLevel.current = level
            }
        })
    }

    private var statsSince: String? {
        switch statsPeriod {
        case .month: return DayKey.of(calendar.date(byAdding: .day, value: -30, to: .now) ?? .now, calendar: calendar)
        case .season: return athlete.activeSport.map { DayKey.of($0.seasonStart, calendar: calendar) }
        case .all: return nil
        }
    }

    private var statsSection: some View {
        _ = revision
        let logs = PracticeLogStore.logs.filter { sportSlug == nil || $0.sportSlug == sportSlug }
        let counts = PracticeStats.counts(logs, since: statsSince)
        let ratings = PracticeStats.ratings(logs, since: statsSince)
        let top = counts.first?.count ?? 1
        let insight = PracticeStats.insight(counts, allTypes: SportPractice.types(for: sportSlug))
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("What you practised")
            // The last 30 days are free; longer is Pro.
            SegmentSwitch(options: StatsPeriod.allCases, selection: Binding(get: { statsPeriod }, set: { period in
                if period != .month && !ProAccess.isPro { paywall = .fullHistory } else { statsPeriod = period }
            })) { $0.rawValue }
            if counts.isEmpty {
                EmptyNote(systemImage: "list.bullet.clipboard", title: "Nothing logged yet.",
                          detail: "Log a practice and pick what you worked on.")
            } else {
                VStack(alignment: .leading, spacing: Space.s) {
                    ForEach(counts, id: \.type) { entry in
                        HStack(spacing: Space.s) {
                            Text(entry.type)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.ink)
                                .frame(width: 130, alignment: .leading)
                            GeometryReader { proxy in
                                Capsule().fill(ProgressColors.practice)
                                    .frame(width: max(8, proxy.size.width * Double(entry.count) / Double(top)))
                            }
                            .frame(height: 12)
                            Text("\(entry.count)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(AppTheme.ink)
                                .frame(width: 34, alignment: .trailing)
                        }
                    }
                    if let insight {
                        if ProAccess.isPro {
                            Label(insight, systemImage: "lightbulb")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink)
                                .padding(.top, Space.xxs)
                        } else {
                            Button { paywall = .detailedTracking } label: {
                                Label("See what you practise least", systemImage: "lightbulb")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppTheme.ink)
                            }
                            .buttonStyle(.pressable)
                            .padding(.top, Space.xxs)
                        }
                    }
                }
                .cardStyle()
            }
            if !ratings.isEmpty, ProAccess.isPro {
                VStack(alignment: .leading, spacing: Space.s) {
                    Text(SportPractice.components(for: sportSlug).title)
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    ForEach(ratings, id: \.item) { entry in
                        HStack {
                            Text(entry.item).font(.subheadline.weight(.semibold)).foregroundStyle(AppTheme.ink)
                            Spacer()
                            Text("\(SportPractice.ratingWords[max(0, min(3, Int(entry.average.rounded()) - 1))]) · \(entry.times)×")
                                .font(.subheadline)
                                .foregroundStyle(entry.average >= 3 ? AppTheme.green : (entry.average < 2 ? AppTheme.amber : AppTheme.secondaryText))
                        }
                    }
                }
                .cardStyle()
            }
        }
    }

    // MARK: Workouts

    private var workoutsSection: some View {
        let kinds = SessionKinds.all
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Training history", subtitle: tr("\(countedNoun(sessions.count, "workout")) so far."))
            // One list card: the last three workouts, then every look back (docs/CLARITY-PLAN.md). Every row shares
            // ListRow's glyph column (28) and text edge; dividers start at the text.
            VStack(spacing: 0) {
                ForEach(sessions.prefix(3)) { session in
                    let kind = kinds[session.clientId] ?? .gym
                    HStack(spacing: Self.rowGap) {
                        Circle().fill(color(kind)).frame(width: 10, height: 10).frame(width: 28).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            Text(label(kind)).scaledFont(size: 17, weight: .medium, relativeTo: .body).foregroundStyle(AppTheme.ink)
                            Text(session.startedAt.formatted(.dateTime.weekday(.abbreviated).month().day()) + " · " + HealthWorkoutInbox.historyLine(session, effort: false))
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 56)
                    .accessibilityElement(children: .combine)
                    historyDivider
                }
                Button { sheet = .history } label: {
                    ListRow(systemImage: "clock.arrow.circlepath", color: AppTheme.secondaryText, title: "All workouts", detail: "\(sessions.count)")
                }
                .buttonStyle(.pressable)
                historyDivider
                Button { sheet = .checkIns } label: {
                    ListRow(systemImage: "sun.max", color: AppTheme.secondaryText, title: "Past check-ins", detail: "\(athlete.checkIns.count)")
                }
                .buttonStyle(.pressable)
                historyDivider
                Button { sheet = .seasonReview } label: {
                    ListRow(systemImage: "flag.checkered", color: AppTheme.secondaryText, title: "Season review", detail: "Your season, PDF, recruiting")
                }
                .buttonStyle(.pressable)
            }
            .scheduleRowCard()
        }
    }

    /// ListRow's gap between its glyph column and its text (14, set by the shared row).
    private static let rowGap: CGFloat = Space.m

    /// A hairline that starts at the rows' text edge (glyph column 28 + the row's gap), never under the glyph.
    private var historyDivider: some View {
        Rectangle().fill(AppTheme.hairline).frame(height: 1).padding(.leading, 28 + Self.rowGap)
    }

    private func color(_ kind: WorkoutKind) -> Color {
        switch kind {
        case .afterPractice: ProgressColors.afterPractice
        case .mobility: ProgressColors.mobility
        default: ProgressColors.workout
        }
    }

    private func label(_ kind: WorkoutKind) -> String {
        switch kind {
        case .gym: "Gym workout"
        case .afterPractice: "After practice"
        case .mobility: "Stretching & mobility"
        case .travel: "Travel workout"
        case .coach: "From your coach"
        }
    }
}

// MARK: - A day

/// One day, in the calendar's own words: what happened, what's coming, the
/// check-in. Never a plan on a past day.
struct DayDetailSheet: View {
    let athlete: Athlete
    let date: Date
    let items: [TrainingCalendar.Item]
    let onLogPractice: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var calendar: Calendar { .current }
    private var isFuture: Bool { calendar.startOfDay(for: date) > calendar.startOfDay(for: .now) }
    private var done: [TrainingCalendar.Item] { items.filter { $0.state != .planned } }
    private var coming: [TrainingCalendar.Item] { items.filter { $0.state == .planned } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    ScreenTitle(date.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                                subtitle: calendar.isDateInToday(date) ? "Today" : isFuture ? "Coming up" : nil)
                    if items.isEmpty {
                        EmptyNote(systemImage: isFuture ? "moon" : "calendar",
                                  title: isFuture ? "Nothing on this day yet." : "Nothing on this day.",
                                  detail: isFuture ? "Rest is part of the plan." : nil)
                    }
                    if !done.isEmpty {
                        group(isFuture ? "" : "What happened", done)
                    }
                    if !coming.isEmpty {
                        group(calendar.isDateInToday(date) ? "Still to come" : "Planned", coming)
                    }
                    if let checkIn = athlete.checkIns.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
                        row(TrainingCalendar.Item(kind: .off, state: .done, title: "Check-in", detail: checkInSummary(checkIn)), mark: false)
                    }
                    if !isFuture {
                        Button { onLogPractice() } label: {
                            Label(PracticeLogStore.log(on: DayKey.of(date)) == nil ? "Log a team practice on this day" : "Edit this practice",
                                  systemImage: "square.and.pencil")
                        }
                        .buttonStyle(.secondary)
                    }
                }
                .pageMargins()
                .padding(.vertical, Space.l)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
        }
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder
    private func group(_ title: String, _ items: [TrainingCalendar.Item]) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            if !title.isEmpty {
                Text(title).font(.footnote.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
            }
            ForEach(items) { row($0, mark: true) }
        }
    }

    private func row(_ item: TrainingCalendar.Item, mark: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            // The mark sits optically centred on the title's first line.
            Group {
                if mark {
                    CalendarMark(item: item, size: 12)
                } else {
                    Image(systemName: "sun.max").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: 16)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 5 }
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(item.title).scaledFont(size: 17, weight: .medium, relativeTo: .body).foregroundStyle(AppTheme.ink)
                if let detail = item.detail {
                    Text(detail).font(.subheadline).foregroundStyle(AppTheme.secondaryText).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle(padding: Layout.tile)
        .accessibilityElement(children: .combine)
    }

    private func checkInSummary(_ checkIn: CheckIn) -> String {
        var parts: [String] = []
        if let hours = checkIn.sleepHours { parts.append(tr("Sleep \(SleepMath.label(hours))")) }
        if let energy = CheckInOptions.nearest(Double(checkIn.energy), in: CheckInOptions.energy) { parts.append(tr("energy \(energy.title.lowercased())")) }
        if let soreness = CheckInOptions.nearest(Double(checkIn.soreness), in: CheckInOptions.soreness) { parts.append(tr("soreness \(soreness.title.lowercased())")) }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Logging a practice

struct PracticeLogSheet: View {
    let athlete: Athlete
    let date: Date

    @Environment(\.dismiss) private var dismiss
    @State private var sportSlug: String
    @State private var level = ProAccess.isPro ? TrackingLevel.current : .easy
    @State private var showingPaywall = false
    @State private var types: Set<String> = []
    @State private var hard = 3
    /// 0 = not said: nothing is preset, so an untouched answer stays unsaid.
    @State private var went = 0
    @State private var mood = 0
    @State private var minutes = 90
    @State private var tiredMuscles: Set<String> = []
    @State private var ratings: [String: Int] = [:]
    @State private var note = ""
    @State private var intent: String?
    @State private var enjoyment: Int?
    @State private var existing: PracticeLog?

    init(athlete: Athlete, date: Date) {
        self.athlete = athlete
        self.date = date
        let sport = athlete.activeSport?.sportSlug ?? athlete.sports.first?.sportSlug ?? ""
        _sportSlug = State(initialValue: sport)
        let log = PracticeLogStore.log(on: DayKey.of(date), sportSlug: sport)
        _existing = State(initialValue: log)
        if let log {
            _types = State(initialValue: Set(log.types))
            _hard = State(initialValue: log.hard)
            _went = State(initialValue: log.saidWent)
            _mood = State(initialValue: log.saidWent > 0 || log.went == 0 ? log.mood : 0)
            _minutes = State(initialValue: log.minutes ?? 90)
            _tiredMuscles = State(initialValue: Set(log.tiredMuscles))
            _ratings = State(initialValue: log.ratings)
            _note = State(initialValue: log.note ?? "")
            _intent = State(initialValue: log.intent)
            _enjoyment = State(initialValue: log.enjoyment)
            if !log.tiredMuscles.isEmpty || !log.ratings.isEmpty { _level = State(initialValue: .exact) }
        } else if let time = PracticeSchedule.time(on: date) {
            _minutes = State(initialValue: max(15, time.end - time.start))
        }
    }

    var body: some View {
        StepScaffold(
            title: "Team practice",
            subtitle: date.formatted(.dateTime.weekday(.wide).month().day()),
            onClose: { dismiss() },
            onConfirm: save
        ) {
            if athlete.sports.count > 1 {
                WrapLayout(spacing: Space.xs) {
                    ForEach(athlete.sports, id: \.id) { sport in
                        Button { sportSlug = sport.sportSlug; types = [] } label: {
                            Chip(allSportsBySlug[sport.sportSlug]?.name ?? sport.sportSlug, isSelected: sportSlug == sport.sportSlug)
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
            // The same switch as the calendar's practice log; Detailed Log is Pro.
            SegmentSwitch(options: TrackingLevel.allCases, selection: Binding(get: { level }, set: { value in
                if value == .exact && !ProAccess.isPro {
                    showingPaywall = true
                } else {
                    level = value
                    TrackingLevel.current = value
                }
            })) { $0.title }

            section(tr("How long? \(minutes) min")) {
                // V9: the app's round − / + (glass minus, charcoal plus), 15 min a step.
                HStack(spacing: Space.s) {
                    StepCircle(kind: .minus, label: "Decrease minutes") { minutes = max(15, minutes - 15) }
                        .disabled(minutes <= 15)
                    StepCircle(kind: .plus, label: "Increase minutes") { minutes = min(300, minutes + 15) }
                        .disabled(minutes >= 300)
                }
            }
            scale("Effort", low: "Easy", high: "Max", value: $hard)
            section("Mood afterwards") {
                HStack(spacing: Space.xs) {
                    ForEach(1...5, id: \.self) { value in
                        let faces = ["😣", "😕", "😐", "🙂", "😄"]
                        // Selected: a solid ring, the others faded — a
                        // tinted fill alone looked the same as unselected
                        // on black and white.
                        let selected = mood == value
                        Button { mood = value } label: {
                            Text(faces[value - 1])
                                .scaledFont(size: 30, relativeTo: .largeTitle)
                                .opacity(selected ? 1 : 0.45)
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .selectableSurface(selected, shape: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.pressable)
                        .accessibilityLabel(tr("Mood \(value) of 5"))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
            scale("Result: how did it go?", low: "Badly", high: "Great", value: $went)
            section("What kind of practice?") {
                WrapLayout(spacing: Space.xs) {
                    ForEach(PracticeIntent.keys, id: \.self) { key in
                        Button { intent = intent == key ? nil : key } label: { Chip(PracticeIntent.title(key), isSelected: intent == key) }
                            .buttonStyle(.pressable)
                    }
                }
            }
            section("Enjoyed it? (optional)") {
                WrapLayout(spacing: Space.xs) {
                    ForEach([1, 2, 3], id: \.self) { value in
                        Button { enjoyment = enjoyment == value ? nil : value } label: {
                            Chip(value == 1 ? "Not much" : (value == 2 ? "It was OK" : "A lot"), isSelected: enjoyment == value)
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
            section("Worked on (optional)") {
                WrapLayout(spacing: Space.xs) {
                    ForEach(SportPractice.types(for: sportSlug), id: \.self) { type in
                        Button {
                            if types.contains(type) { types.remove(type) } else { types.insert(type) }
                        } label: { Chip(type, isSelected: types.contains(type)) }
                            .buttonStyle(.pressable)
                    }
                }
            }

            if level == .exact {
                section("What feels worked?") {
                    WrapLayout(spacing: Space.xs) {
                        ForEach(MuscleRegion.allCases, id: \.self) { region in
                            Button {
                                if tiredMuscles.contains(region.rawValue) { tiredMuscles.remove(region.rawValue) } else { tiredMuscles.insert(region.rawValue) }
                            } label: { Chip(region.displayName, isSelected: tiredMuscles.contains(region.rawValue)) }
                                .buttonStyle(.pressable)
                        }
                    }
                }
                let components = SportPractice.components(for: sportSlug)
                section(components.title) {
                    VStack(alignment: .leading, spacing: Space.m) {
                        ForEach(components.items, id: \.self) { component in
                            VStack(alignment: .leading, spacing: Space.xs) {
                                Text(component).font(.subheadline.weight(.semibold)).foregroundStyle(AppTheme.ink)
                                HStack(spacing: Space.xs) {
                                    ForEach(1...4, id: \.self) { value in
                                        Button {
                                            ratings[component] = ratings[component] == value ? nil : value
                                        } label: {
                                            Text(SportPractice.ratingWords[value - 1])
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(ratings[component] == value ? AppTheme.onAccent : AppTheme.ink)
                                                .frame(maxWidth: .infinity, minHeight: 44)
                                                .background(ratings[component] == value ? AppTheme.accent : AppTheme.glass, in: Capsule())
                                                .overlay { Capsule().strokeBorder(ratings[component] == value ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
                                        }
                                        .buttonStyle(.pressable)
                                        .accessibilityAddTraits(ratings[component] == value ? .isSelected : [])
                                    }
                                }
                            }
                        }
                    }
                }
                section("Note (optional)") {
                    TextField("Anything to remember?", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                        .fieldSurface()
                }
            }
            if let existing {
                Button("Delete this log", role: .destructive) {
                    PracticeLogStore.delete(existing)
                    dismiss()
                }
                .font(.headline)
                .foregroundStyle(AppTheme.danger)
                .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .proFeature(isPresented: $showingPaywall, athlete: athlete, feature: .detailedTracking)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(title).font(.headline).foregroundStyle(AppTheme.ink)
            content()
        }
    }

    private func scale(_ title: String, low: String, high: String, value: Binding<Int>) -> some View {
        section(title) {
            VStack(spacing: Space.xs) {
                HStack(spacing: Space.xs) {
                    ForEach(1...5, id: \.self) { option in
                        Button { value.wrappedValue = option } label: {
                            // V9: a compact value grid — charcoal for the pick, glass for the rest.
                            Text("\(option)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(value.wrappedValue == option ? AppTheme.onAccent : AppTheme.ink)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(value.wrappedValue == option ? AppTheme.accent : AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                                        .strokeBorder(value.wrappedValue == option ? Color.clear : AppTheme.glassEdge, lineWidth: 1)
                                }
                        }
                        .buttonStyle(.pressable)
                        .accessibilityLabel(tr("\(title): \(option) of 5"))
                        .accessibilityAddTraits(value.wrappedValue == option ? .isSelected : [])
                    }
                }
                HStack { Text(low); Spacer(); Text(high) }
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
    }

    private func save() {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let order = SportPractice.types(for: sportSlug)
        PracticeLogStore.save(PracticeLog(
            id: existing?.id ?? UUID().uuidString, day: DayKey.of(date), sportSlug: sportSlug,
            types: order.filter { types.contains($0) } + types.subtracting(order).sorted(),
            hard: hard, went: went, mood: mood, minutes: minutes,
            tiredMuscles: level == .exact ? tiredMuscles.sorted() : [],
            ratings: level == .exact ? ratings : [:],
            note: level == .exact && !trimmed.isEmpty ? trimmed : nil,
            intent: intent, enjoyment: enjoyment,
            // The evening's 0–10 effort stays while the 1–5 effort is unchanged.
            rpe: existing.flatMap { $0.hard == hard ? $0.rpe : nil }
        ))
        dismiss()
    }
}
