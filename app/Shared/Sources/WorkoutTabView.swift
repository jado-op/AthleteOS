import SwiftData
import SwiftUI

/// Workout answers "what do I train?" (docs/CLARITY-PLAN.md): today's session
/// with one Start button, this week's gym days, then everything else in one
/// "More workouts" list, the athlete's own workouts and the plan's settings.
struct WorkoutTabView: View {
    let athlete: Athlete
    @State private var showingReason = false
    /// Counts Start taps, for the haptic as the workout begins.
    @State private var started = 0
    @State private var overrideTaps = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let apiClient: APIClient
    let week: GeneratedWeek?
    let onPlanInputsChanged: () -> Void

    @State private var catalogue = Catalogue()
    @State private var status: DayStatus = DayStatusStore.status()
    @State private var liveLaunch: LiveSessionLaunch?
    @State private var preview: PreviewBox?
    @State private var showingGym = false
    @State private var showingImprove = false
    @State private var showingLibrary = false
    /// The week as a timeline that bends when a day changes (owner, 2026-11-27).
    @State private var showingBend = false
    /// A day of the week strip opened as the calendar shows it.
    @State private var weekDay: ProgressTabView.DayBox?
    @ObservedObject private var navigation = WorkoutNavigation.shared
    /// The recommended session's exercises, opened from the card (details one tap away).
    @State private var showingContents = false
    @State private var detailItem: CatalogueItem?
    // Making it yours: edit any workout, the week's shape, own workouts, sharing.
    @State private var editing: EditorTarget?
    @State private var sharing: ShareTarget?
    @State private var showingPlanSettings = false
    @State private var importing = false
    @State private var startAfterImport: CustomWorkout?
    @State private var afterPreview: AfterPreview?
    @State private var myWorkouts = MyWorkoutsStore.load()
    @State private var custom = PlanCustomizationStore.load()
    @State private var showingWorkoutsPaywall = false
    /// "Train as planned instead": one choice for today, shared by Home and Workout.
    @AppStorage(ReadinessOverride.key) private var readinessOverrideDay = ""
    private var readinessOverridden: Bool {
        get { readinessOverrideDay == DayKey.of(.now) }
        nonmutating set { readinessOverrideDay = newValue ? DayKey.of(.now) : "" }
    }
    @AppStorage(PlanVariant.key) private var planVariant = 0

    private var calendar: Calendar { .current }
    private var sportInfo: SportInfo? { athlete.activeSport.flatMap { allSportsBySlug[$0.sportSlug] } }
    private var gameToday: Competition? { athlete.competitions.first { calendar.isDateInToday($0.date) } }
    private var practiceToday: Bool { PracticeSchedule.hasPractice(on: .now) }
    private var band: ReadinessBand? { readinessOverridden ? nil : DailyLoop.todayBand(athlete) }

    private var context: WorkoutModeContext {
        WorkoutModeContext(
            catalogue: catalogue, sport: sportInfo, positionSlug: athlete.activeSport?.positionSlug,
            formatSlug: athlete.activeSport?.formatSlug, equipment: Set(athlete.equipmentAvailable),
            trainsUnderCoach: athlete.trainsUnderCoach, age: PlanGenerator.ageInYears(birthDate: athlete.birthDate, now: .now),
            struggles: Struggles.selected,
            prepMoment: PrepMoment.at(.now, gameToday: gameToday != nil)
        )
    }

    /// Today's pain first (nothing that loads a sore area), then readiness.
    private func adjusted(_ session: GeneratedSession) -> GeneratedSession {
        if session.decision != nil { return session }
        let safe = calendar.isDateInToday(session.date) || session.slot == nil
            ? TodaysPain.apply(session, athlete: athlete, catalogue: catalogue) : session
        guard let band else { return safe }
        return ReadinessApplier.apply(to: safe, band: band).session
    }

    /// Today's gym session, or the next one this week.
    private var gymSession: (session: GeneratedSession, isToday: Bool)? {
        let sessions = week?.sessions ?? []
        if let today = sessions.first(where: { calendar.isDateInToday($0.date) }) {
            let own = today.slot.map { PlanCustomizationStore.load().workout(for: .gym($0)) != nil } ?? false
            if !own, let built = TodayEngine.session(nil, athlete: athlete, sessions: athlete.sessions, catalogue: catalogue, plannedGymDay: true) {
                return (built, true)
            }
            return (adjusted(today), true)
        }
        let start = calendar.startOfDay(for: .now)
        if let next = sessions.first(where: { $0.date > start }) ?? sessions.first { return (adjusted(next), false) }
        return nil
    }

    /// What to do today, and why.
    private var recommendation: (mode: WorkoutMode?, reason: String) {
        // The rules decide first: no added training when they say so. A
        // light mobility option stays available unless training is held.
        let planning = PlanningRules.today(athlete, sessions: athlete.sessions)
        if !planning.decision.allowsAddedTraining, status == .active, gameToday == nil {
            let mode: WorkoutMode? = planning.decision == .holdForProfessionalReview ? nil : .mobility
            return (mode, planning.explanation ?? "No added training today.")
        }
        switch status {
        case .sick: return (nil, "You're resting today, so there's no training.")
        case .concussion: return (nil, "Training is paused until a doctor clears you.")
        case .travel, .holiday: return (.travel, "A short workout you can do anywhere, only if you feel like it.")
        case .active:
            // Already trained today (logged here or recorded by a watch): no second workout.
            if TodayEngine.workoutDone(athlete) {
                return (.mobility, "Training's done for today. If you want more, keep it to a few easy minutes of mobility.")
            }
            // The same decision Home, the Watch and the widgets show.
            if let pick { return (pick.mode, pickReason(for: pick)) }
            if TodayEngine.said(on: .now)?.choices.contains(.rest) == true { return (nil, "You chose a rest day. Rest is part of the plan.") }
            if BusyDays.contains(.now) { return (nil, "You said you can't train today. Rest is part of the plan.") }
            if TodayEngine.gameOn(athlete, date: .now) { return (.mobility, tr("\(eventWord) day: just loosen up and save your energy.")) }
            return (.mobility, "A rest day: a few minutes of movement keeps you fresh.")
        }
    }

    /// Today's main workout: the one decision every screen shows.
    private var pick: (mode: WorkoutMode, session: GeneratedSession)? {
        TodayEngine.todaysPick(athlete: athlete, week: week, catalogue: catalogue)
    }

    private func pickReason(for pick: (mode: WorkoutMode, session: GeneratedSession)) -> String {
        if let summary = pick.session.explanation?.summary { return summary }
        switch pick.mode {
        case .afterPractice: return "You have practice today, so the gym work is short."
        case .mobility: return "You asked for something light today."
        case .travel: return "A short workout you can do anywhere, only if you feel like it."
        case .gymDay: return "No team practice today, so this is your main session."
        }
    }

    /// The athlete's own word for a competition ("match", "race", "meet"…).
    private var eventWord: String { AcademyContent.family(forSport: athlete.activeSport?.sportSlug).tokens["Event"] ?? "Game" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ProfileButtonBar(name: athlete.displayName, title: "Workout")
                    // Rhythm: the bar → the first section 24, then 32 between sections.
                    VStack(alignment: .leading, spacing: Layout.section) {
                        // Sport first: today's training, then the drills of the athlete's skill plans.
                        VStack(alignment: .leading, spacing: Space.s) {
                            recommendedCard
                            skillDrillsToday
                        }
                        // Owner, 2026-11-29: the push-up counter sits above "This week", one scroll from the top.
                        PushUpCard()
                        VStack(alignment: .leading, spacing: Space.s) {
                            weekSection
                            calendarRow
                        }
                        moreWorkouts
                        // What the athlete's training has done to their body so far (gym second).
                        MuscleTrainingSection(athlete: athlete, catalogue: catalogue)
                        myWorkoutsSection
                        customizeSection
                    }
                    .padding(.top, Space.xl)
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xxl)
                .containerRelativeFrame(.horizontal)
            }
            .scrollIndicators(.hidden)
            .appScreen(.hero)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory())
                status = DayStatusStore.status()
                // Screenshots: `-tab workout -sheet gym|live`.
                if DemoData.initialTab == .workout {
                    switch DemoData.initialSheet {
                    case "gym": showingGym = true
                    case "live":
                        if let session = TodayEngine.session(.gymDevelopment, athlete: athlete, sessions: athlete.sessions,
                                                             catalogue: catalogue, plannedGymDay: true) {
                            liveLaunch = LiveSessionLaunch(planned: session, kind: .gym)
                        }
                    default: break
                    }
                }
            }
            // Workouts added from a link, or restored from the backup, show up.
            .onAppear {
                myWorkouts = MyWorkoutsStore.load()
                custom = PlanCustomizationStore.load()
            }
            .sheet(isPresented: $showingGym) {
                GymSetupView(athlete: athlete, catalogue: catalogue,
                             onStart: { session in liveLaunch = LiveSessionLaunch(planned: session, kind: .gym) },
                             onPreview: { session in
                                 DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { preview = PreviewBox(session: session, kind: .gym) }
                             })
            }
            .sheet(item: $preview, onDismiss: { runAfterPreview() }) { box in
                SessionPreviewSheet(
                    session: box.session, catalogue: catalogue,
                    onEdit: editAction(for: box),
                    onShare: {
                        afterPreview = .share(box)
                        preview = nil
                    },
                    onStart: { session in
                        preview = nil
                        liveLaunch = LiveSessionLaunch(planned: session, kind: box.kind)
                    }
                )
            }
            .sheet(item: $editing) { target in
                // Editing any workout is free, for good (owner, 2026-12-08).
                WorkoutEditorView(heading: target.heading, workout: target.workout, sportSlug: athlete.activeSport?.sportSlug,
                                  fullAccess: true,
                                  onReset: resetAction(for: target)) { saved in
                    save(saved, for: target)
                }
            }
            .sheet(item: $sharing) { target in
                ShareWorkoutSheet(workout: target.workout, athlete: athlete) { code in
                    guard let id = target.myWorkoutID, var mine = myWorkouts.first(where: { $0.id == id }) else { return }
                    mine.shareCode = code
                    MyWorkoutsStore.upsert(mine)
                    myWorkouts = MyWorkoutsStore.load()
                }
            }
            .proFeature(isPresented: $showingWorkoutsPaywall, athlete: athlete, feature: .myWorkouts)
            .sheet(isPresented: $showingPlanSettings) {
                PlanSettingsSheet {
                    custom = PlanCustomizationStore.load()
                    onPlanInputsChanged()
                }
            }
            .sheet(isPresented: $importing, onDismiss: {
                if let workout = startAfterImport {
                    startAfterImport = nil
                    liveLaunch = LiveSessionLaunch(planned: workout.session(date: .now, catalogue: catalogue), kind: .gym)
                }
            }) {
                SharedWorkoutSheet(onSaved: { workout in
                    MyWorkoutsStore.upsert(workout)
                    myWorkouts = MyWorkoutsStore.load()
                }, onStart: { workout in
                    startAfterImport = workout
                })
            }
            .sheet(isPresented: $showingImprove) {
                ImproveView(athlete: athlete, apiClient: apiClient, onPlanInputsChanged: onPlanInputsChanged)
            }
            .sheet(item: $detailItem) { item in
                NavigationStack { ItemDetailView(item: item, closes: true) }
            }
            .fullScreenCover(item: $liveLaunch) { launch in
                LiveSessionView(athlete: athlete, apiClient: apiClient, planned: launch.planned, kind: launch.kind)
            }
        }
    }

    // MARK: - Today

    /// The recommended workout for today (nil: rest).
    private var recommendedSession: GeneratedSession? {
        guard let mode = recommendation.mode else { return nil }
        return session(for: mode)
    }

    /// A workout of this kind for today: today's pick when it is this kind,
    /// otherwise the kind built on its own (the "Other workouts" tiles).
    private func session(for mode: WorkoutMode) -> GeneratedSession? {
        if let pick, pick.mode == mode { return pick.session }
        switch mode {
        case .gymDay: return gymSession?.session
        case .afterPractice:
            return TodayEngine.workout(.afterPractice, athlete: athlete, sessions: athlete.sessions, catalogue: catalogue, context: context,
                                       plannedGymDay: gymSession?.isToday == true).map { adjusted($0) }
        case .mobility, .travel:
            return TodayEngine.workout(mode, athlete: athlete, sessions: athlete.sessions, catalogue: catalogue, context: context,
                                       plannedGymDay: gymSession?.isToday == true).map { $0.decision != nil ? $0 : TodaysPain.apply($0, athlete: athlete, catalogue: catalogue) }
        }
    }

    private var daysToNextGame: Int? {
        AthleteStats.upcomingCompetitions(athlete).first.map { AthleteStats.daysUntil($0.date) }
    }

    /// Why this workout, in one sentence.
    private var reason: String {
        let rec = recommendation
        if rec.mode == .mobility, status == .active, gameToday == nil, !practiceToday, gymSession?.isToday != true {
            return rec.reason
        }
        return DailyLoop.whyThisPlan(status: status, mode: rec.mode, practiceToday: practiceToday, gameToday: gameToday != nil,
                                     daysToNextGame: daysToNextGame, readiness: readinessOverridden ? nil : DailyLoop.today(athlete), eventWord: eventWord)
    }

    /// Short tags: what today's workout is shaped around.
    private var focusTags: [String] {
        var tags: [String] = []
        if gameToday != nil {
            tags.append(tr("\(eventWord) day"))
        } else if let days = daysToNextGame, days >= 1, days <= 3 {
            tags.append(days == 1 ? tr("\(eventWord) tomorrow") : tr("\(eventWord) in \(days) days"))
        }
        if band != nil { tags.append("Lighter today") }
        if ScheduleStore.isExamWeek(.now) { tags.append("Busy school week") }
        tags += Struggles.selected.prefix(2).map(\.title)
        return tags
    }

    private func purpose(_ mode: WorkoutMode) -> String {
        switch mode {
        case .afterPractice: "Strength and injury prevention, short enough to recover."
        case .gymDay: "Your main strength and power session."
        case .mobility: "Loosen up before training, or calm down after."
        case .travel: "No equipment: hotel room, bus, holiday."
        }
    }

    /// The session at a glance: its name, three numbers, Start. The reasoning
    /// is one tap away. The list below stays practical.
    private var recommendedCard: some View {
        let rec = recommendation
        // V8: the training card is ember; its aura sits on the minutes.
        return AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.42), radius: 210) {
        VStack(alignment: .leading, spacing: Space.m) {
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Today's training")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .accessibilityAddTraits(.isHeader)
                Text(status == .active && TodayEngine.workoutDone(athlete) ? "Training done"
                     : recommendedSession?.decision != nil ? (recommendedSession?.title ?? "Rest today")
                     : (rec.mode.map { $0 == .gymDay ? (recommendedSession?.title ?? gymSession?.session.title ?? $0.title) : $0.title } ?? "Rest today"))
                    .scaledFont(size: 38, weight: .regular, relativeTo: .largeTitle)
                    .tracking(-1)
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            if let session = recommendedSession, session.decision?.gymFocus != nil {
                // A gym day: why this focus, and one tap to change focus or length.
                Button { showingGym = true } label: {
                    HStack(spacing: Space.xs) {
                        Text(session.decision?.gymNote ?? "Change what you train")
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Image(systemName: "slider.horizontal.3").font(.caption.weight(.medium))
                            .accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.ink.opacity(0.9))
                    .frame(minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.pressable)
                .accessibilityHint("Change focus or length")
            }
            if let session = recommendedSession {
                // What it builds, in one short line (docs/TRAINING-RESEARCH.md §2).
                let builds = SessionTrains.builds(session.items, catalogue: catalogue)
                if !builds.isEmpty {
                    Headline([.soft("Builds "), .strong(PlanExplanation.list(builds))], size: 22)
                        .accessibilityRemoveTraits(.isHeader)
                }
                HStack(alignment: .lastTextBaseline, spacing: Space.m) {
                    BigFigure("\(session.estimatedMinutes)", unit: "min", size: 68)
                    Spacer(minLength: Space.xs)
                    VStack(alignment: .trailing, spacing: Space.xxs) {
                        Text(band == nil ? "Normal" : "Lighter")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text("load")
                            .font(.caption)
                            .foregroundStyle(AppTheme.ink.opacity(0.7))
                    }
                }
            } else {
                Text(rec.mode.map(purpose) ?? "Recovery is part of the plan.")
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // What's in it and why: two quiet taps on one line, not two paragraphs.
            HStack(spacing: Space.l) {
                if let session = recommendedSession, !session.items.isEmpty {
                    disclosure(tr("\(session.items.count) exercises"), open: showingContents) {
                        showingContents.toggle()
                        if showingContents { showingReason = false }
                    }
                }
                disclosure("Why this?", open: showingReason) {
                    showingReason.toggle()
                    if showingReason { showingContents = false }
                }
                Spacer(minLength: 0)
            }
            if showingContents, let session = recommendedSession {
                sessionContents(session)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -Space.xs)))
            }
            if showingReason {
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(recommendedSession?.explanation?.summary ?? reason)
                    if !focusTags.isEmpty { Text(focusTags.joined(separator: " · ")).font(.footnote) }
                }
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -Space.xs)))
            }
            if let mode = rec.mode, let session = recommendedSession {
                ButtonRow {
                    Button {
                        started += 1
                        liveLaunch = LiveSessionLaunch(planned: session, kind: kind(mode))
                    } label: {
                        HeroCTALabel("Start")
                    }
                    .buttonStyle(.primary)
                    // A firm tap as the workout begins.
                    .sensoryFeedback(Haptics.start, trigger: started)
                    Button("Preview") {
                        preview = PreviewBox(session: session, kind: kind(mode), slot: slot(for: mode, session: session))
                    }
                    .buttonStyle(.secondary)
                    .accessibilityLabel("View workout")
                }
                .padding(.top, Space.xs)
            } else if rec.mode != nil {
                Text(catalogue.itemsBySlug.isEmpty ? "Loading your exercises…" : "Nothing fits your equipment yet. Add some in Me → Equipment.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            if band != nil || readinessOverridden {
                Button(readinessOverridden ? "Use the lighter version" : "Train as planned instead") {
                    // The card changes in place: minutes roll, the words cross-fade.
                    withAnimation(reduceMotion ? nil : .smooth(duration: 0.35)) { readinessOverridden.toggle() }
                    overrideTaps += 1
                }
                // Only on the tap (the choice also lapses by itself at midnight — no buzz then).
                .sensoryFeedback(Haptics.pick, trigger: overrideTaps)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.ink.opacity(0.8))
                // A secondary text action sits centred under the button pair, 44 pt tall.
                .frame(maxWidth: .infinity, minHeight: 44)
                // The card's 16 between groups would leave it floating; it belongs to the buttons above.
                .padding(.top, -Space.xs)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func disclosure(_ title: String, open: Bool, toggle: @escaping () -> Void) -> some View {
        Button { withAnimation(.easeInOut(duration: 0.22)) { toggle() } } label: {
            HStack(spacing: Space.xxs) {
                Text(title)
                Image(systemName: "chevron.down")
                    .font(.caption2.weight(.medium))
                    .accessibilityHidden(true)
                    .rotationEffect(.degrees(open ? 180 : 0))
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(AppTheme.ink.opacity(open ? 0.95 : 0.75))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityValue(open ? "Shown" : "Hidden")
    }

    /// Each exercise with what it trains ("Power · glutes, quads") and how
    /// much; tap one for how it's done. Warm-up and cool-down stay one line each.
    private func sessionContents(_ session: GeneratedSession) -> some View {
        let warmUp = session.items.filter { $0.block == .prep }
        let coolDown = session.items.filter { $0.block == .cooldown || $0.block == .mobility }
        let main = session.items.filter { item in !warmUp.contains(item) && !coolDown.contains(item) }
        return VStack(alignment: .leading, spacing: 0) {
            if !warmUp.isEmpty {
                summaryRow("Warm-up", warmUp)
            }
            ForEach(Array(main.enumerated()), id: \.offset) { _, planned in
                if let item = catalogue.item(planned.itemSlug) {
                    Button { detailItem = item } label: { exerciseRow(item, planned) }
                        .buttonStyle(.pressable)
                }
            }
            if !coolDown.isEmpty {
                summaryRow(session.items.contains { $0.block == .cooldown } ? "Cool-down" : "Mobility", coolDown)
            }
        }
        .padding(.vertical, Space.xxs)
    }

    private func exerciseRow(_ item: CatalogueItem, _ planned: GeneratedPlannedItem) -> some View {
        let profile = item.planProfile
        let trains = planned.block == .skill ? tr("Your sport · \(profile.trains.title.lowercased())") : profile.trainsLabel
        return HStack(alignment: .top, spacing: Space.s) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(item.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.leading)
                Text(trains)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text(DoseFormatter.text(planned.dose))
                    .font(.telemetry(12))
                    .foregroundStyle(AppTheme.quietText)
                // How hard matters most where intensity is the point: fast work and the main lifts.
                if let effort = planned.effort, planned.block == .power || planned.block == .primaryStrength {
                    Text(effort)
                        .font(.caption)
                        .foregroundStyle(AppTheme.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: Space.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, Space.xxs)   // optically on the name's line
                .accessibilityHidden(true)
        }
        .padding(.vertical, Space.s)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows how it's done")
    }

    private func summaryRow(_ title: String, _ items: [GeneratedPlannedItem]) -> some View {
        let names = items.compactMap { catalogue.item($0.itemSlug)?.name }
        return VStack(alignment: .leading, spacing: Space.xxs) {
            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
            Text(names.joined(separator: ", "))
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Space.s)
        .accessibilityElement(children: .combine)
    }

    private func detail(_ mode: WorkoutMode, _ session: GeneratedSession?) -> String {
        guard let session else { return "Nothing fits your equipment yet" }
        if mode == .gymDay, let gym = gymSession, !gym.isToday {
            return tr("\(session.estimatedMinutes) min · next on \(gym.session.date.formatted(.dateTime.weekday(.wide)))")
        }
        return tr("\(session.estimatedMinutes) min · \(session.items.count) exercises")
    }

    private func icon(_ mode: WorkoutMode) -> String {
        switch mode {
        case .afterPractice: "bolt.fill"
        case .gymDay: "dumbbell.fill"
        case .mobility: "figure.flexibility"
        case .travel: "suitcase.fill"
        }
    }

    private func kind(_ mode: WorkoutMode) -> WorkoutKind {
        switch mode {
        case .afterPractice: .afterPractice
        case .gymDay: .gym
        case .mobility: .mobility
        case .travel: .travel
        }
    }

    private func color(_ mode: WorkoutMode) -> Color {
        switch mode {
        case .afterPractice: ProgressColors.afterPractice
        case .gymDay: ProgressColors.workout
        case .mobility: ProgressColors.mobility
        case .travel: AppTheme.purple
        }
    }

    // MARK: - Week, more

    /// What was done, next to what to do: the month, season and year, practice
    /// logged, every workout (moved here from the Academy, owner 2026-11-26).
    private var calendarRow: some View {
        let calendar = Calendar.current
        let month = athlete.sessions.filter { calendar.isDate($0.startedAt, equalTo: .now, toGranularity: .month) }.count
        return Button { navigation.showingCalendar = true } label: {
            ListRow(systemImage: "calendar", color: AppTheme.secondaryText, title: "Training calendar",
                    detail: month == 0 ? "Practice, workouts and games" : tr("\(countedNoun(month, "workout")) this month"))
        }
        .buttonStyle(.pressable)
    }

    /// The week as a strip of seven tiles, Monday to Sunday, read from the
    /// same per-day model as the training calendar (owner, 2026-11-27: "make
    /// the week strip match the calendar"): the same marks — filled done, ring
    /// coming up, dash day off — the same words, and today's tile is the
    /// workout on the card above. A workout day opens that workout; any other
    /// day opens the day as the calendar shows it.
    private var weekSection: some View {
        var mondayFirst = Calendar.current
        mondayFirst.firstWeekday = 2
        let source = CalendarSource(athlete: athlete, sessions: athlete.sessions, week: week, catalogue: catalogue, calendar: mondayFirst)
        let start = mondayFirst.dateInterval(of: .weekOfYear, for: .now)?.start ?? mondayFirst.startOfDay(for: .now)
        let days = (0..<7).compactMap { mondayFirst.date(byAdding: .day, value: $0, to: start) }
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("This week", subtitle: week.map { isDeloadWeek($0) } == true
                          ? "Deload week: lighter on purpose, so you come back stronger." : nil)
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: Space.s) {
                        ForEach(Array(days.enumerated()), id: \.element) { position, day in
                            weekTile(day, items: source.items(on: day))
                                .riseIn(position)
                                .id(DayKey.of(day))
                        }
                    }
                    .pageMargins()
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -Layout.page)
                .onAppear { proxy.scrollTo(DayKey.of(.now), anchor: .center) }
            }
            // One week, one place to change it (owner, 2026-11-27): a game moved,
            // a day you can't train — the plan rebuilds in front of you.
            Button { showingBend = true } label: {
                Label("Edit week", systemImage: "pencil")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.secondary)
        }
        .sheet(isPresented: $showingBend) { WeekBendView(athlete: athlete) }
        .sheet(item: $weekDay) { box in
            DayDetailSheet(athlete: athlete, date: box.date, items: source.items(on: box.date)) {
                weekDay = nil
                WorkoutNavigation.shared.showingCalendar = true
            }
        }
    }

    private func weekTile(_ day: Date, items: [TrainingCalendar.Item]) -> some View {
        let isToday = calendar.isDateInToday(day)
        let isPast = calendar.startOfDay(for: day) < calendar.startOfDay(for: .now)
        let workout = tileWorkout(day, items: items)
        let main = items.first
        return Button {
            if let workout {
                preview = PreviewBox(session: workout.session, kind: workout.kind, slot: workout.slot)
            } else {
                weekDay = ProgressTabView.DayBox(date: day)
            }
        } label: {
            VStack(alignment: .leading, spacing: Space.xs) {
                HStack(spacing: Space.xxs) {
                    Text(isToday ? "Today" : day.formatted(.dateTime.weekday(.abbreviated).day()))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(isToday ? AppTheme.ink : AppTheme.secondaryText)
                    if workout?.yours == true {
                        Text("· yours").font(.subheadline.weight(.semibold)).foregroundStyle(AppTheme.secondaryText)
                    }
                }
                HStack(spacing: Space.xxs) {
                    ForEach(TrainingCalendar.marks(items)) { CalendarMark(item: $0, size: 8) }
                }
                .frame(height: 8)
                Spacer(minLength: 0)
                Text(main?.title ?? "Rest")
                    .scaledFont(size: 18, weight: .medium, relativeTo: .body)
                    .tracking(-0.3)
                    .foregroundStyle(main == nil || isPast ? AppTheme.secondaryText : AppTheme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                if let workout, main?.kind == .workout, main?.state == .planned {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(workout.session.estimatedMinutes)")
                            .scaledFont(size: 26, weight: .light, relativeTo: .title2, monospacedDigit: true)
                        Text(tr("min · \(workout.session.items.count) exercises"))
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .foregroundStyle(AppTheme.ink)
                } else {
                    Text(items.count > 1 ? TrainingCalendar.line(Array(items.dropFirst())) : (main?.detail ?? (isPast ? "Nothing logged" : "Recovery is part of the plan")))
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(width: 152, alignment: .topLeading)
            .frame(minHeight: 140, alignment: .topLeading)
            .padding(Layout.tile)
            // V9: glass tiles; today is the selected plate with an ink edge (the past keeps full contrast,
            // its title just steps back).
            .background(isToday ? AppTheme.selectedPlate : AppTheme.tile)
            .clipShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .strokeBorder(isToday ? AppTheme.ink.opacity(0.85) : AppTheme.glassEdge, lineWidth: isToday ? 1.5 : 1)
            }
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("\(isToday ? "Today" : day.formatted(.dateTime.weekday(.wide))): \(TrainingCalendar.line(items))")
        .accessibilityAddTraits(isToday ? .isSelected : [])
    }

    /// The workout a tile opens: today's is the card's own; another day's, the
    /// week plan's (never on a past day). Nil: the tile opens the day instead.
    private func tileWorkout(_ day: Date, items: [TrainingCalendar.Item]) -> (session: GeneratedSession, kind: WorkoutKind, slot: PlanSlot?, yours: Bool)? {
        guard items.contains(where: { $0.kind == .workout && $0.state == .planned }) else { return nil }
        if calendar.isDateInToday(day), let mode = recommendation.mode, let session = recommendedSession {
            return (session, kind(mode), slot(for: mode, session: session), false)
        }
        guard let planned = week?.sessions.first(where: { calendar.isDate($0.date, inSameDayAs: day) }) else { return nil }
        let yours = planned.slot.map { custom.workout(for: .gym($0)) != nil } ?? false
        return (adjusted(planned), .gym, planned.slot.map { PlanSlot.gym($0) }, yours)
    }

    private func isDeloadWeek(_ week: GeneratedWeek) -> Bool {
        Deload.isDeloadWeek(weekStart: week.weekStart, anchor: athlete.createdAt, phase: week.phase)
    }

    /// Everything that isn't today's session, in one list: the other modes,
    /// a skill or chosen muscles, the exercise library.
    /// Today's drills from saved skill plans.
    private var skillPlanDays: [SkillPlanDay] {
        guard !catalogue.itemsBySlug.isEmpty, status != .sick, status != .concussion else { return [] }
        return SavedSkillPlans.days(on: .now, athlete: athlete, catalogue: catalogue)
    }

    @ViewBuilder
    private var skillDrillsToday: some View {
        let days = skillPlanDays
        if !days.isEmpty {
            VStack(spacing: 0) {
                ForEach(days, id: \.block.id) { day in
                    Button { preview = PreviewBox(session: day.session) } label: {
                        ListRow(systemImage: "target", color: AppTheme.secondaryText, title: tr("\(day.skillName) drills"),
                                detail: tr("\(day.session.items.count) drills · \(day.session.estimatedMinutes) min · skill plan"))
                    }
                    .buttonStyle(.pressable)
                }
            }
            // A list card: rows 16 from the card's edge, their own 8 above and below.
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.xs)
            .glassSurface()
        }
    }

    private var moreWorkouts: some View {
        let recommended = recommendation.mode
        let all: [WorkoutMode] = [.afterPractice, .gymDay, .mobility, .travel]
        let others: [WorkoutMode] = all.filter { mode in mode != recommended }
        return VStack(alignment: .leading, spacing: Layout.section) {
            VStack(alignment: .leading, spacing: Space.s) {
                SectionHeader("Other workouts")
                // V8: one small tile per workout, lit in its activity colour.
                LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                    ForEach(others, id: \.self) { mode in
                        let modeSession = session(for: mode)
                        Button {
                            // The gym: pick what to train and for how long.
                            if mode == .gymDay { showingGym = true }
                            else if let modeSession { preview = PreviewBox(session: modeSession, kind: kind(mode), slot: slot(for: mode, session: modeSession)) }
                        } label: {
                            workoutTile(mode, modeSession)
                        }
                        .buttonStyle(.pressable)
                        .disabled(modeSession == nil && mode != .gymDay)
                    }
                }
            }
            VStack(alignment: .leading, spacing: Space.s) {
                SectionHeader("Build and explore")
                VStack(spacing: 0) {
                    Button { showingImprove = true } label: {
                        ListRow(systemImage: "target", color: AppTheme.secondaryText, title: "Skill plans")
                    }
                    .buttonStyle(.pressable)
                    Button { showingLibrary = true } label: {
                        ListRow(systemImage: "books.vertical", color: AppTheme.secondaryText, title: "Exercise library")
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
        .sheet(isPresented: $navigation.showingCalendar) {
            ProgressTabView(athlete: athlete, week: week, onPlanInputsChanged: onPlanInputsChanged)
        }
        .sheet(isPresented: $showingLibrary) {
            LibraryView(athlete: athlete)
        }
    }

    /// A workout tile: a glass tile, the glyph in its activity colour, the
    /// name, and the length as a big light number.
    private func workoutTile(_ mode: WorkoutMode, _ session: GeneratedSession?) -> some View {
        let tint = color(mode)
        return VStack(alignment: .leading, spacing: Space.xs) {
            Image(systemName: icon(mode))
                .scaledFont(size: 20, weight: .regular, relativeTo: .title3)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            Text(mode.title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let session {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(session.estimatedMinutes)")
                        .scaledFont(size: 30, weight: .light, relativeTo: .largeTitle, monospacedDigit: true)
                        .foregroundStyle(AppTheme.ink)
                    Text("min")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            } else {
                Text(detail(mode, session))
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
        .padding(Layout.tile)
        // V9: a glass tile like the week strip's; colour stays in the glyph (no tone wash on the mist).
        .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                .strokeBorder(AppTheme.glassEdge, lineWidth: 1)
        }
        .opacity(session == nil ? 0.5 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(mode.title), \(detail(mode, session))")
    }

    // MARK: - Making it yours

    /// A workout being changed: a planned one (its slot) or one of the athlete's own.
    struct EditorTarget: Identifiable {
        let id = UUID()
        let heading: String
        let workout: CustomWorkout
        var slot: PlanSlot? = nil
    }

    struct ShareTarget: Identifiable {
        let id = UUID()
        let workout: CustomWorkout
        var myWorkoutID: UUID? = nil
    }

    /// What to open once the preview sheet has gone.
    enum AfterPreview {
        case edit(PreviewBox)
        case share(PreviewBox)
    }

    private func slot(for mode: WorkoutMode, session: GeneratedSession) -> PlanSlot? {
        mode == .gymDay ? session.slot.map { PlanSlot.gym($0) } : PlanSlot.mode(mode)
    }

    private func editAction(for box: PreviewBox) -> (() -> Void)? {
        guard box.slot != nil || box.myWorkoutID != nil else { return nil }
        return {
            afterPreview = .edit(box)
            preview = nil
        }
    }

    private func resetAction(for target: EditorTarget) -> (() -> Void)? {
        guard let slot = target.slot else { return nil }
        return { resetEdits(slot) }
    }

    private func runAfterPreview() {
        guard let next = afterPreview else { return }
        afterPreview = nil
        switch next {
        case .edit(let box):
            if let id = box.myWorkoutID, let mine = myWorkouts.first(where: { $0.id == id }) {
                editing = EditorTarget(heading: "Change workout", workout: mine)
            } else if let slot = box.slot {
                editSlot(slot)
            }
        case .share(let box):
            if let id = box.myWorkoutID, let mine = myWorkouts.first(where: { $0.id == id }) {
                sharing = ShareTarget(workout: mine, myWorkoutID: id)
            } else {
                sharing = ShareTarget(workout: CustomWorkout(session: box.session))
            }
        }
    }

    /// Opens the editor on the athlete's version of a planned workout (or the app's, to start from).
    private func editSlot(_ slot: PlanSlot) {
        let heading: String
        let base: GeneratedSession?
        switch slot {
        case .gym(let index):
            heading = tr("Gym day \(index + 1)")
            base = week?.sessions.first { $0.slot == index }
        case .mode(let mode):
            heading = mode.title
            base = WorkoutModeBuilder.build(mode, context)
        }
        let workout = custom.workout(for: slot) ?? base.map { CustomWorkout(session: $0) }
        guard let workout else { return }
        editing = EditorTarget(heading: heading, workout: workout, slot: slot)
    }

    private func save(_ workout: CustomWorkout, for target: EditorTarget) {
        if let slot = target.slot {
            PlanCustomizationStore.setWorkout(workout, for: slot)
            custom = PlanCustomizationStore.load()
            onPlanInputsChanged()
        } else {
            MyWorkoutsStore.upsert(workout)
            myWorkouts = MyWorkoutsStore.load()
        }
    }

    private func resetEdits(_ slot: PlanSlot) {
        PlanCustomizationStore.setWorkout(nil, for: slot)
        custom = PlanCustomizationStore.load()
        onPlanInputsChanged()
    }

    /// The plan's settings in one place: the week's shape and the workouts the athlete changed.
    private var customizeSection: some View {
        let settings = custom.settings
        let dayNames = Calendar.current.shortWeekdaySymbols
        let days = settings.weekdays.sorted { ($0 + 5) % 7 < ($1 + 5) % 7 }.map { dayNames[$0 - 1] }.joined(separator: ", ")
        let summary = [
            settings.weekdays.isEmpty ? (settings.sessionsPerWeek.map { tr("\($0) gym days a week") } ?? "Gym days picked for you") : days,
            settings.effectiveMinutesPerSession.map { tr("\($0) min each") } ?? "length picked for you",
        ].joined(separator: " · ")
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Your plan")
            VStack(spacing: 0) {
                Button { showingPlanSettings = true } label: {
                    ListRow(systemImage: "calendar", color: AppTheme.secondaryText, title: "Gym days and length", detail: summary)
                }
                .buttonStyle(.pressable)
                // Only for athletes who built a new plan before that sheet was cut (focus cut).
                if planVariant > 0 {
                    // The hairline starts at the row's text: glyph column 28 + 16.
                    Divider().padding(.leading, 28 + Space.m)
                    Button {
                        PlanVariant.backToOriginal()
                        onPlanInputsChanged()
                    } label: {
                        ListRow(systemImage: "arrow.uturn.backward", color: AppTheme.secondaryText, title: "Back to my first plan")
                    }
                    .buttonStyle(.pressable)
                }
            }
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.xs)
            .glassSurface()
            let edited = custom.sessions.keys.sorted()
            if !edited.isEmpty {
                VStack(alignment: .leading, spacing: Space.s) {
                    Text("Workouts you changed").font(.subheadline.weight(.semibold)).foregroundStyle(AppTheme.secondaryText)
                    ForEach(edited, id: \.self) { key in
                        if let slot = slotFromKey(key), let workout = custom.sessions[key] {
                            HStack(spacing: Space.s) {
                                Text(label(slot)).font(.headline).foregroundStyle(AppTheme.ink)
                                Text(workout.title).font(.subheadline).foregroundStyle(AppTheme.secondaryText).lineLimit(1)
                                Spacer()
                                Button("Change") { editSlot(slot) }
                                    .buttonStyle(.secondaryCompact)
                            }
                        }
                    }
                }
                .cardStyle()
            }
        }
    }

    private func slotFromKey(_ key: String) -> PlanSlot? {
        if key.hasPrefix("gym-"), let index = Int(key.dropFirst(4)) { return .gym(index) }
        if key.hasPrefix("mode-"), let mode = WorkoutMode(rawValue: String(key.dropFirst(5))) { return .mode(mode) }
        return nil
    }

    private func label(_ slot: PlanSlot) -> String {
        switch slot {
        case .gym(let index): tr("Gym day \(index + 1)")
        case .mode(let mode): mode.title
        }
    }

    /// Workouts the athlete built, or added with a code.
    private var myWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("My workouts")
            ForEach(myWorkouts) { workout in
                myWorkoutCard(workout)
            }
            ButtonRow {
                Button {
                    if ProGate.canKeepAnotherWorkout(isPro: ProAccess.isPro, myWorkoutCount: myWorkouts.count) {
                        editing = EditorTarget(heading: "New workout", workout: CustomWorkout(title: "My workout", items: []))
                    } else {
                        showingWorkoutsPaywall = true
                    }
                } label: { Label("New workout", systemImage: "plus") }
                .buttonStyle(.secondary)
                Button { importing = true } label: { Label("Add with a code", systemImage: "qrcode.viewfinder") }
                    .buttonStyle(.secondary)
            }
        }
    }

    private func myWorkoutCard(_ workout: CustomWorkout) -> some View {
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.s) {
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(workout.title)
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    Text(tr("\(workout.items.count) exercises · about \(workout.estimatedMinutes) min\(workout.shareCode.map { " · shared as \($0)" } ?? "")"))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer(minLength: 0)
                #if os(iOS)
                Menu {
                    Button { editing = EditorTarget(heading: "Change workout", workout: workout) } label: { Label("Change it", systemImage: "slider.horizontal.3") }
                    Button { sharing = ShareTarget(workout: workout, myWorkoutID: workout.id) } label: { Label("Share", systemImage: "qrcode") }
                    Button(role: .destructive) {
                        MyWorkoutsStore.delete(workout.id)
                        myWorkouts = MyWorkoutsStore.load()
                    } label: { Label("Delete", systemImage: "trash") }
                } label: {
                    CircleIconFace(systemImage: "ellipsis")
                }
                .accessibilityLabel(tr("More for \(workout.title)"))
                #endif
            }
            ButtonRow {
                Button {
                    preview = PreviewBox(session: workout.session(date: .now, catalogue: catalogue), kind: .gym, myWorkoutID: workout.id)
                } label: { Label("View", systemImage: "list.bullet") }
                .buttonStyle(.secondary)
                Button {
                    liveLaunch = LiveSessionLaunch(planned: workout.session(date: .now, catalogue: catalogue), kind: .gym)
                } label: { Label("Start", systemImage: "play.fill") }
                .buttonStyle(.secondary)
            }
        }
        .cardStyle()
    }
}
