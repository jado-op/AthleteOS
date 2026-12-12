import Charts
import SwiftUI
#if os(iOS)
import UIKit
#endif

// The Academy's Twin page (owner, 2026-11-27: shaped around the ecosystem;
// order and rules in TwinPage.swift): who this is and the one line that
// matters now, then "What I know about you" — one portrait, the lines that
// shape the plan saying how — then what it's still learning, then the
// evidence one level down (how you're performing, changing, and how your
// mind is evolving). The interview answers and the long reads live on Campus.

extension BriefingTopic {
    var color: Color {
        switch self {
        case .recovery: AppTheme.cyan
        case .strength: AppTheme.orange
        case .mind: AppTheme.purple
        case .fuel: AppTheme.yellow
        }
    }
}

extension TwinInsightKind {
    var topic: BriefingTopic? {
        switch self {
        case .sleepBeforeGames, .recoveryAfterGames, .sleepBase, .irregularSleep, .sleepAffectsPractice: .recovery
        case .strengthNotSpeed, .strengthRising, .consistentTraining, .loadSpike: .strength
        case .mistakeReplay, .pressureConfidence, .stressAndSleep: .mind
        case .gameDayFuel: .fuel
        }
    }
}

/// Reading serif (New York on iOS) for the coach's voice and the briefings.
/// Scales with the athlete's text size (Dynamic Type): the long reads are
/// the screens where it matters most.
extension Font {
    static func reading(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        #if os(iOS)
        let scaled = UIFontMetrics(forTextStyle: .body).scaledValue(for: size)
        #else
        let scaled = size
        #endif
        return .system(size: scaled, weight: weight, design: .serif)
    }
}

/// Where the Twin page goes one level down: the evidence behind the portrait.
enum TwinRoute: Hashable {
    case performing, body, mind, allHealth
    /// The twin rework (owner, 2026-12-02): a reading on the body, every change in one area, the evidence of a line.
    case reading(TwinReading.Kind)
    case changes(TwinChange.Area)
    case evidence(String)
    /// The owner's notebook (2026-12-08): a score's detail, and "Extra information" (everything under the widgets).
    case score(BodyScoreDetail.Kind)
    case extra
}

struct AcademyHomeView: View {
    let athlete: Athlete

    @State private var state = AcademyState()
    @State private var report: TwinReport?
    @State private var records: [PerformanceRecord] = []
    @State private var reading: ReadingTarget?
    @State private var showingInterview = false
    /// The question the interview opens on (an answer tapped to edit).
    @State private var interviewStart: String?
    @State private var showingSupport = false
    @State private var confirmingDelete = false
    @State private var liftTrends: [LiftTrend] = []
    @State private var weekLoads: [WeekLoad] = []
    @State private var sleepNights: [TwinPoint] = []
    @State private var readinessDays: [(date: Date, band: ReadinessBand?)] = []
    @State private var calmWeeks: [TwinPoint] = []
    @State private var feltWeeks: [TwinPoint] = []
    @State private var stressShift: Double?
    @State private var bodyReport: MuscleTraining.Report?
    @State private var recovering: [(region: GymRegion, days: Int)] = []
    /// "Your last 7 days": the body lit by this week only, and one line about it.
    @State private var weekGroups: [MuscleTraining.GroupWeek] = []
    @State private var showingWeek = false
    /// "What I know about you" shows three lines until "See all".
    @State private var showingAllKnown = false
    /// "What I know about you" (owner, 2026-11-27): the twin's portrait of the athlete.
    @State private var knowledge = TwinKnowledge(lines: [], learning: [], legRecoveryDays: nil)
    /// What the twin changes in the plan, said where the fact is (TwinPage).
    @State private var effects: [TwinPlanEffect] = []
    @State private var letter: TwinLetter?
    /// A line the athlete is about to say isn't right.
    /// "Got it": shown after a correction so the athlete sees it was used.
    @State private var correctedNote: String?
    /// "More insights into your health": everything Apple Health holds.
    @StateObject private var health = HealthInsightsViewModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [TwinRoute] = []
    /// A reading zooms out of its slot on the stage (iOS 18).
    @Namespace private var twinZoom
    /// A part of the page to bring into view ("know").
    @State private var scrollTarget: String?
    @State private var openLift: LiftTrend?
    @State private var showingTests = false
    /// The last 30 days, sleep and load over time: the twin's one Trends page.
    @State private var showingTrends = false
    @State private var showingExerciseProgress = false
    @State private var showingExerciseProgressPaywall = false
    @State private var showingCompetitions = false
    /// "It read a workout wrong — fix it": every logged workout, each with its pencil.
    @State private var showingHistory = false
    @State private var catalogue = Catalogue()
    @ObservedObject private var navigation = AcademyNavigation.shared
    @State private var addingPerformance = false
    @State private var openRecord: PerformanceRecord?
    /// The four readings pinned to the body, and every change for the three boxes (twin rework, 2026-12-02).
    @State private var readings: [TwinReading] = []
    @State private var changes: [TwinChange] = []
    @State private var provenance = ""
    /// Recovery %, Strain and muscle readiness (owner's notebook, 2026-12-08), worked out once per reload.
    @State private var bodyToday = BodyToday.empty
    @State private var hrvSeries: [TwinPoint] = []
    /// "Talk to ATHLE": the one door for telling ATHLE anything, here since the notebook (was Home's "Tell ATHLE").
    @State private var showingTell = false

    struct ReadingTarget: Identifiable {
        let briefing: Briefing
        let insight: TwinInsight?
        var id: String { briefing.id }
    }

    private var sportSlug: String? { athlete.activeSport?.sportSlug }
    private var athleteAge: Int { PlanGenerator.ageInYears(birthDate: athlete.birthDate, now: .now) }
    private var family: SportFamily { AcademyContent.family(forSport: sportSlug) }

    /// "Central midfielder · Soccer · In season"
    private var meta: String {
        guard let sport = athlete.activeSport else { return "Add your sport in Me" }
        var parts: [String] = []
        if let position = sport.positionSlug,
           let name = allSportsBySlug[sport.sportSlug]?.positions.first(where: { $0.slug == position })?.name {
            parts.append(name)
        }
        parts.append(AthleteStats.sportName(athlete))
        parts.append(AthleteStats.phaseLabel(PhaseCalculator.phase(today: .now, seasonStart: sport.seasonStart, seasonEnd: sport.seasonEnd)))
        return parts.joined(separator: " · ")
    }

    private var visibleLines: [KnowledgeLine] { TwinKnowledgeStore.visible(knowledge, state: state) }
    private var portrait: [TwinPageArea] {
        // The hero's own line is said once, up there.
        let heroID = heroLine.lineID
        return TwinPage.portrait(lines: visibleLines.filter { $0.id != heroID }, known: Set(knowledge.lines.map(\.id)), insights: report?.insights ?? [],
                          strengths: report?.strengths ?? [], effects: effects)
    }
    private var hiddenCount: Int { knowledge.lines.filter { state.knowledgeHidden?[$0.id] != nil && !$0.safety }.count }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { scroller in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar.id("top")
                    // 1. Whose twin, the one line that matters now, the body.
                    identity.padding(.top, Layout.titleTop)
                    hero.padding(.top, Space.l)
                    // The twin itself (owner, 2026-12-02): the body with four readings pinned to it. Tap a reading
                    // for its chart, the body for the week muscle by muscle.
                    // The owner's notebook (2026-12-08): Sleep at the head, Recovery % at the chest, Strain at the core,
                    // Muscle readiness 1–4 at the hips. A score opens what it's read from.
                    TwinStage(readings: readings, heat: TwinHeat.map(weekGroups), provenance: provenance, zoom: twinZoom,
                              today: bodyToday,
                              onReading: { kind in
                                  switch kind {
                                  case .sleep: path.append(.reading(.sleep))
                                  case .recovery: path.append(.score(.recovery))
                                  case .week: path.append(.score(.strain))
                                  case .legs: path.append(.score(.muscles))
                                  }
                              }, onBody: { path.append(.score(.strain)) })
                        .padding(.top, Space.xl)
                    // Widgets: how the body is changing, Improvements rotating through the biggest changes.
                    TwinBodyWidgets(sleep: readings.first { $0.kind == .sleep }?.series ?? [],
                                    sleepUsual: readings.first { $0.kind == .sleep }?.band?.usual,
                                    hrv: hrvSeries, hrvUsual: HeartStore.morning().variabilityUsual,
                                    strength: strongestLift, changes: changes,
                                    onSleep: { path.append(.reading(.sleep)) },
                                    onHRV: { path.append(.reading(.recovery)) },
                                    onStrength: { path.append(.changes(.performing)) },
                                    onChange: { path.append(.changes($0)) })
                        .padding(.top, Space.s)
                    talkButton.padding(.top, Layout.section)
                    extraButton.padding(.top, Space.s).id("evidence")
                    Color.clear.frame(height: Space.xl)
                }
                .padding(.horizontal, Layout.page)
                .padding(.vertical, Space.xs)
            }
            .scrollIndicators(.hidden)
            .appScreen(.hero, sportSlug: sportSlug)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: TwinRoute.self) { route in destination(route) }
            // Screenshots: `-tab academy -sheet health|health2|healthAll|know|learning|evidence`.
            .onChange(of: health.phase) {
                guard DemoData.initialTab == .academy, health.phase == .ready else { return }
                switch DemoData.initialSheet {
                case "health", "health2": path = [.body]
                case "healthAll": path = [.body, .allHealth]
                default: break
                }
            }
            .onChange(of: scrollTarget) {
                guard let target = scrollTarget else { return }
                // After the tab switch settles.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation { scroller.scrollTo(target, anchor: .top) }
                    scrollTarget = nil
                }
            }
            .onAppear {
                guard DemoData.initialTab == .academy, let target = DemoData.initialSheet,
                      ["know", "learning", "evidence"].contains(target) else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { scroller.scrollTo(target, anchor: .top) }
            }
            }
        }
        .onAppear {
            reload()
            AcademyEvent.log(.twinViewed)
            // Screenshots: `-tab academy -sheet intake` opens the interview.
            if DemoData.initialTab == .academy, DemoData.initialSheet == "intake" { showingInterview = true }
            // Screenshots: `-tab academy -sheet week` opens "Your last 7 days".
            if DemoData.initialTab == .academy, DemoData.initialSheet == "week" { showingWeek = true }
            openPendingBriefing()
            openPendingInterview()
            openPendingTwinSheet()
        }
        .task { await health.load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { reload(); Task { await health.load() } }
        }
        // A workout from Health imported or answered while the twin is open.
        .onChange(of: athlete.sessions.count) { reload() }
        .onChange(of: navigation.pendingBriefingID) { openPendingBriefing() }
        .onChange(of: navigation.pendingInterview) { openPendingInterview() }
        .onChange(of: navigation.pendingTwinSheet) { openPendingTwinSheet() }
        .fullScreenCover(isPresented: $showingWeek) {
            TwinWeekView(weeks: weekGroups, recovering: recovering, health: health,
                         training: athlete.sessions.map { TwinWeek.Training(date: $0.startedAt, minutes: $0.minutes) })
        }
        .fullScreenCover(item: $reading, onDismiss: reload) { target in
            BriefingReaderView(briefing: target.briefing, insight: target.insight, alreadyRead: state.read[target.briefing.id] != nil,
                               familyID: AcademyContent.familyID(forSport: sportSlug))
        }
        .fullScreenCover(isPresented: $showingInterview, onDismiss: reload) {
            IntakeInterviewView(sportSummary: meta, sportSlug: sportSlug, startAt: interviewStart)
        }
        .sheet(isPresented: $showingSupport) { SupportSheet() }
        .sheet(isPresented: $showingTell, onDismiss: reload) {
            TellView(athlete: athlete, catalogue: catalogue,
                     plannedGymDay: PlanStore.shared.thisWeek?.sessions.contains { Calendar.current.isDateInToday($0.date) } ?? false,
                     onChanged: { NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil) })
        }
        .sheet(isPresented: $showingTrends) { TrendsSheet(athlete: athlete, sessions: athlete.sessions) }
        .sheet(isPresented: $showingTests, onDismiss: reload) {
            BenchmarksView(sportSlug: sportSlug)
        }
        .sheet(isPresented: $showingExerciseProgress) {
            ExerciseProgressListView(sessions: athlete.sessions.sorted { $0.startedAt > $1.startedAt }, catalogue: catalogue)
        }
        // "Rate your last game" from Still learning: the games' one home.
        .sheet(isPresented: $showingCompetitions, onDismiss: reload) {
            CompetitionHubView(athlete: athlete, onChanged: {
                NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
            })
        }
        .proFeature(isPresented: $showingExerciseProgressPaywall, athlete: athlete, feature: .exerciseProgress)
        .sheet(item: $openLift) { trend in
            NavigationStack {
                ExerciseProgressDetailView(slug: trend.slug, name: liftName(trend.slug),
                                           sessions: athlete.sessions.sorted { $0.startedAt > $1.startedAt },
                                           item: catalogue.item(trend.slug))
            }
        }
        .confirmationDialog("Delete your twin?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete twin", role: .destructive) {
                Task {
                    await CloudSync.deleteTwin()
                    reload()
                }
            }
        } message: {
            Text("Your interview answers, briefings read and added performances are deleted on this phone and from your backup. Your training data stays.")
        }
        .sheet(isPresented: $addingPerformance, onDismiss: reload) { AddPerformanceSheet() }
        .sheet(isPresented: $showingHistory, onDismiss: reload) { SessionHistoryView() }
        .sheet(item: $openRecord, onDismiss: reload) { record in PerformanceDetailSheet(record: record) }
    }

    /// Where a line's data can be changed: training lines read logged workouts (each with its edit pencil), game
    /// lines the games and their ratings. Body, sleep and mind lines come from Health and check-ins: delete only.
    private func fix(for line: KnowledgeLine) -> LineFix? {
        if line.area == .training || line.id == "body.legs" {
            return LineFix(title: "It read a workout wrong — fix it") { showingHistory = true }
        }
        if line.area == .games {
            return LineFix(title: tr("It read a \(family.event) wrong — fix it")) { showingCompetitions = true }
        }
        return nil
    }

    /// "Not right?": the line goes, and the plan stops using it now — the
    /// week is rebuilt (the gym planner's history reads hidden lines).
    private func hide(_ line: KnowledgeLine) {
        let usedInPlan = effects.contains { $0.id == line.id }
        TwinKnowledgeStore.hide(line.id)
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
        withAnimation { correctedNote = usedInPlan ? "Got it — I've hidden it and stopped using it in your plan." : "Got it — I've hidden it." }
        reload()
    }

    /// Search's Trends or Tests: open it here, in its one home.
    private func openPendingTwinSheet() {
        guard let sheet = navigation.pendingTwinSheet else { return }
        navigation.pendingTwinSheet = nil
        switch sheet {
        case "trends": showingTrends = true
        case "tests": showingTests = true
        // A "why" from the twin: the portrait, at the top of the screen.
        case "top":
            path = []
            scrollTarget = sheet
        // What it knows and is learning live under "Extra information" (owner's notebook, 2026-12-08).
        case "know", "learning", "evidence":
            path = [.extra]
        // A Campus lesson's "See yours in your twin" (owner's Campus spec, 2026-12-09): that reading, one level down.
        case "reading.sleep": path = [.reading(.sleep)]
        case "reading.recovery": path = [.reading(.recovery)]
        default: break
        }
    }

    private func openPendingInterview() {
        guard navigation.pendingInterview else { return }
        navigation.pendingInterview = false
        interviewStart = nil
        showingInterview = true
    }

    /// Home's "Next step · read": open that briefing, with the insight behind it.
    private func openPendingBriefing() {
        guard let id = navigation.pendingBriefingID, let briefing = AcademyContent.briefing(id) else { return }
        navigation.pendingBriefingID = nil
        reading = ReadingTarget(briefing: briefing, insight: report?.insights.first { $0.briefing?.id == id })
    }

    private func reload() {
        state = AcademyStore.load()
        knowledge = TwinKnowledgeStore.current(athlete, state: state)
        // First-seen dates are noted whenever the twin is open, not only on its page.
        state = TwinKnowledgeStore.noteFirstSeen(knowledge.lines)
        letter = TwinKnowledgeStore.weekOneLetter(knowledge, state: state, athlete: athlete)
            ?? TwinKnowledgeStore.letter(knowledge, state: state)
        let input = TwinInputBuilder.input(athlete: athlete, state: state)
        report = TwinAnalysis.report(input)
        records = Performances.records(lifts: input.lifts, tests: input.tests, custom: state.performances)
        let now = Date.now
        if catalogue.itemsBySlug.isEmpty { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
        liftTrends = TwinTrends.lifts(input.lifts, now: now)
        // Team practice is training too: its minutes × effort count with the workouts'.
        // (Only practices whose length is known: a minute is never made up.)
        weekLoads = TwinTrends.weeklyLoad(input.loads + input.practices.compactMap { practice in
            practice.minutes.map { TwinInput.Load(date: practice.date, minutes: $0, rpe: practice.rpe ?? practice.hard * 2) }
        }, now: now)
        sleepNights = TwinTrends.sleep(input.mornings, now: now)
        // How the mind evolves reads only mornings the athlete answered.
        let answered = input.mornings.filter { !$0.assumed && !$0.assumedItems.contains("mood") }
        calmWeeks = TwinTrends.weekly(answered.filter { $0.stress > 0 }.map { ($0.date, Double(6 - $0.stress)) }, now: now)
        feltWeeks = TwinTrends.weekly(input.reflections.compactMap { r in r.feeling.map { (r.date, Double($0)) } }, now: now)
        stressShift = TwinTrends.stressShift(answered, now: now)
        bodyReport = catalogue.itemsBySlug.isEmpty ? nil
            : MuscleTraining.report(MuscleTraining.loggedSets(athlete.sessions, catalogue: catalogue), now: now)
        let gym: GymHistory? = catalogue.itemsBySlug.isEmpty ? nil : GymHistoryBuilder.history(athlete, catalogue: catalogue, now: now)
        recovering = gym?.stillRecovering ?? []
        if !catalogue.itemsBySlug.isEmpty {
            weekGroups = MuscleTraining.week(MuscleTraining.loggedSets(athlete.sessions, catalogue: catalogue), now: now)
        }
        // One place works out what the twin changes (Home's Body tile reads the same).
        effects = TwinKnowledgeStore.planEffects(athlete, history: gym, now: now)
        bodyToday = BodyScoresStore.today(athlete, history: gym, now: now)
        hrvSeries = HeartSignals.oneSource(HeartStore.variability, now: now)
            .map { TwinPoint(date: Calendar.current.startOfDay(for: $0.date), value: $0.value) }
            .sorted { $0.date < $1.date }
        let calendar = Calendar.current
        // The four readings on the body (twin rework, 2026-12-02), each against the athlete's own usual.
        let knowledgeInput = TwinKnowledgeStore.input(athlete, state: state, now: now, calendar: calendar)
        var readingInput = ReadingsInput(now: now)
        readingInput.sleep = TwinKnowledgeEngine.sleepByDay(knowledgeInput, calendar)
        readingInput.restingHeart = HeartSignals.oneSource(HeartStore.resting, now: now, calendar: calendar)
            .map { TwinPoint(date: calendar.startOfDay(for: $0.date), value: $0.value) }
        readingInput.morning = HeartStore.morning(now: now, calendar: calendar)
        readingInput.checkInWord = athlete.checkIns.first { calendar.isDateInToday($0.date) }?.readinessBand.map(TwinTrends.readinessWord)
        readingInput.weeklyMinutes = weekLoads.map { TwinPoint(date: $0.start, value: Double($0.minutes)) }
        readingInput.legsReadyIn = recovering.first { $0.region == .lower }?.days ?? 0
        // A hidden "Not right?" legs line isn't used here either (as in the plan).
        let legsLine = visibleLines.first { $0.id == "body.legs" }
        readingInput.legRecoveryDays = legsLine == nil ? nil : knowledge.legRecoveryDays
        readingInput.legEpisodes = legsLine?.evidence?.points ?? []
        readings = TwinReadings.build(readingInput, calendar: calendar)
        changes = TwinKnowledgeStore.changes(knowledgeInput, records: records, now: now, calendar: calendar)
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let checkIns = athlete.checkIns.filter { $0.date >= weekStart }.count
        let watch = HeartStore.resting.contains { $0.date >= calendar.date(byAdding: .day, value: -2, to: now) ?? now }
        var sources: [String] = []
        if watch { sources.append("Watch") }
        if checkIns > 0 { sources.append(countedNoun(checkIns, "check-in")) }
        // Two short lines in the stage's narrow column: when, then from what.
        provenance = tr("Read \(now.formatted(date: .omitted, time: .shortened))") + (sources.isEmpty ? "" : "\n" + sources.joined(separator: "\n"))
        let today = calendar.startOfDay(for: now)
        readinessDays = (0..<7).reversed().compactMap { back -> (date: Date, band: ReadinessBand?)? in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            let band = athlete.checkIns.first { calendar.isDate($0.date, inSameDayAs: day) }?.readinessBand
            return (date: day, band: band)
        }
    }

    private func liftName(_ slug: String) -> String {
        catalogue.item(slug)?.name ?? displayName(forSlug: slug)
    }

    /// A lift's whole history: Pro, like Exercise progress.
    private func open(_ trend: LiftTrend) {
        if ProAccess.isPro { openLift = trend } else { showingExerciseProgressPaywall = true }
    }

    // MARK: 1. Who this twin is, and the one line that matters now

    private var topBar: some View {
        AcademyPageSwitcher(name: athlete.displayName, title: "Twin")
    }

    private var identity: some View {
        let name = athlete.displayName ?? ""
        return VStack(alignment: .leading, spacing: Space.xs) {
            // Whose twin, then one quiet line: the sport, the season, how much it has seen.
            Headline([.strong(name.isEmpty ? "Your twin" : name)], size: 36)
            Text(headerFacts.joined(separator: " · "))
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// "Skiing · Pre-season · season from 1 December · 1 week of your data".
    private var headerFacts: [String] {
        var facts = [meta]
        if let seasonNote { facts.append(seasonNote) }
        if let report { facts.append(countedNoun(report.counts.weeks, "week") + " of your data") }
        return facts
    }

    /// "season from 1 December" / "until 15 March" — the season, said once, up top.
    private var seasonNote: String? {
        guard let sport = athlete.activeSport else { return nil }
        let phase = PhaseCalculator.phase(today: .now, seasonStart: sport.seasonStart, seasonEnd: sport.seasonEnd)
        let date = { (d: Date) in d.formatted(.dateTime.day().month(.wide)) }
        if phase == .inSeason { return tr("until \(date(sport.seasonEnd))") }
        guard sport.seasonStart > .now else { return nil }
        return tr("season from \(date(sport.seasonStart))")
    }

    private var heroLine: TwinHero {
        TwinPage.hero(lines: visibleLines, firstSeen: state.knowledgeFirstSeen ?? [:], effects: effects,
                      insights: report?.insights ?? [], coachRead: report?.coachRead ?? "", now: .now)
    }

    /// The one line that leads (pain that came back → a plan change this
    /// week → something learned this week → what matters most → the coach's
    /// read), what it's read from, and the one thing to do about it.
    private var hero: some View {
        let line = heroLine
        // Only a safety line or a plan change keeps its small label: its colour has a job. Everything else is the
        // sentence alone, its numbers and days lit, the rest dimmed (V8 `Headline`); the body stays the hero.
        let eyebrowColor: Color? = line.kind == .safety ? AppTheme.danger : line.kind == .plan ? AuraTone.training.mark : nil
        return VStack(alignment: .leading, spacing: Space.s) {
            if let eyebrowColor {
                Text(line.eyebrow)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(eyebrowColor)
            }
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                // A pain line is read in full, never half dimmed (T9).
                Text(line.kind == .safety ? TwinHeroText.whole(line.text) : TwinHeroText.styled(line.text))
                    .scaledFont(size: 22, weight: .regular, relativeTo: .title2)
                    .tracking(-0.2)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // A line learned this week carries its own "⋯" beside it, not on a line of its own.
                heroMenu(line)
            }
            heroAction(line)
        }
        .padding(line.kind == .safety ? Layout.card : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            // One aura per screen, and it is the body's: the hero is the lit sentence, not a card (rework D3).
            if line.kind == .safety { AppTheme.tile }
        }
        .clipShape(RoundedRectangle(cornerRadius: line.kind == .safety ? AppTheme.cardCornerRadius : 0, style: .continuous))
        .overlay {
            if line.kind == .safety {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous).strokeBorder(AppTheme.danger.opacity(0.35), lineWidth: 1)
            }
        }
    }

    @ViewBuilder
    private func heroAction(_ line: TwinHero) -> some View {
        if line.kind == .plan, let url = URL(string: "athle://workout") {
            heroButton("See your week") { _ = IntentRoute.open(url) }
        } else if let briefing = line.insight?.briefing {
            heroButton(state.read[briefing.id] != nil ? "Read it again" : tr("Read \u{201C}\(briefing.title)\u{201D}")) {
                AcademyEvent.log(.insightOpened)
                reading = ReadingTarget(briefing: briefing, insight: line.insight)
            }
        } else if line.kind == .read, state.intakeDoneAt == nil {
            heroButton(interviewAnswered > 0 ? "Continue the interview" : "Create my twin") { openInterview() }
        }
    }

    @ViewBuilder
    private func heroMenu(_ line: TwinHero) -> some View {
        if line.kind == .learned, line.insight?.briefing == nil,
           let known = visibleLines.first(where: { $0.id == line.lineID }), !known.safety {
            // The line lives up here this week: so does its correction (T13).
            LineMenu(fix: fix(for: known),
                     openEvidence: known.evidence != nil && !known.safety ? { path.append(.evidence(known.id)) } : nil) { hide(known) }
                .lineMenuInline()
        }
    }

    private func heroButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .padding(.horizontal, Space.m)
                .padding(.vertical, Space.xs)
                .frame(minHeight: Layout.barButton)
                .background(AppTheme.glass, in: Capsule())
                .overlay(Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1))
        }
        .buttonStyle(.pressable)
    }

    // MARK: 2. What I know about you

    private var knowSection: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("What I know about you") {
                if TwinPage.entryCount(portrait) > 0 {
                    Text(countedNoun(TwinPage.entryCount(portrait), "thing"))
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            if let correctedNote {
                Label(correctedNote, systemImage: "checkmark")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.green)
                    .transition(.opacity)
            }
            if portrait.isEmpty {
                EmptyNote(systemImage: "text.magnifyingglass", title: "Nothing for sure yet — I'd rather wait than guess.")
            }
            let shown = showingAllKnown ? portrait : TwinPage.trimmed(portrait, limit: 3)
            ForEach(shown, id: \.area) { area in
                VStack(alignment: .leading, spacing: Space.s) {
                    // The first few read as one page; the areas name themselves only in the full list.
                    if showingAllKnown {
                        Text(area.area.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, Space.xs)
                            .accessibilityAddTraits(.isHeader)
                    }
                    ForEach(area.entries) { entry in portraitRow(entry) }
                }
            }
            let more = TwinPage.entryCount(portrait) - TwinPage.entryCount(shown)
            if more > 0 || (showingAllKnown && TwinPage.entryCount(portrait) > 3) {
                Button(showingAllKnown ? "Show less" : tr("See all \(TwinPage.entryCount(portrait))")) {
                    withAnimation(.easeInOut(duration: 0.2)) { showingAllKnown.toggle() }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.ink)
                .frame(minHeight: Layout.barButton)
                .buttonStyle(.pressable)
            }
            goalsLine
            if showsLearning { learningSection.padding(.top, Space.l).id("learning") }
            if hiddenCount > 0 {
                Button {
                    TwinKnowledgeStore.showHidden()
                    NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
                    correctedNote = nil
                    reload()
                } label: {
                    Text(tr("Show \(hiddenCount) hidden \(hiddenCount == 1 ? "line" : "lines") again"))
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity, minHeight: Layout.barButton)
                }
                .buttonStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func portraitRow(_ entry: TwinPageEntry) -> some View {
        let effect = effects.first { $0.id == entry.effectKey }?.text
        switch entry {
        case .line(let line):
            // A line already says what the plan does (legs: "Your plan gives
            // them that extra day"); the note adds only this week's day.
            let thisWeek = effects.first { $0.id == line.id }?.now ?? false
            // Every line with data behind it opens its evidence (never a pain line: its own safety path).
            KnowledgeRow(line: line, effect: thisWeek ? effect : nil,
                         openEvidence: line.evidence != nil && !line.safety ? { path.append(.evidence(line.id)) } : nil,
                         fix: fix(for: line)) { hide(line) }
        case .insight(let insight), .strength(let insight):
            TwinInsightRow(insight: insight, effect: effect,
                           read: insight.briefing.map { state.read[$0.id] != nil } ?? false) { briefing in
                reading = ReadingTarget(briefing: briefing, insight: insight)
            }
        }
    }

    /// The athlete's own goals, as one line (the season is in the header;
    /// the twin's own steers sit on their lines).
    @ViewBuilder
    private var goalsLine: some View {
        let goals = Struggles.selected.prefix(3).map(\.title)
        if !goals.isEmpty {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text("Your goals")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text("Workouts lean towards " + goals.joined(separator: ", ").lowercased() + ".")
                    .font(.body)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, Space.xs)
        }
    }

    // MARK: 3. Still learning

    private var interviewQuestions: [String] { AcademyContent.intake(forSport: sportSlug).map(\.id) }
    private var interviewAnswered: Int {
        state.intakeDraft.map { AcademyStore.answeredCount($0.answers, of: interviewQuestions) } ?? 0
    }

    /// Nothing to show once the interview is done and everything is known.
    private var showsLearning: Bool { state.intakeDoneAt == nil || !knowledge.learning.isEmpty }

    private var learningSection: some View {
        let interviewOpen = state.intakeDoneAt == nil
        let items = TwinPage.stillLearning(knowledge.learning, limit: interviewOpen ? 2 : 3)
        return VStack(alignment: .leading, spacing: Space.s) {
            Text("Learning next")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityAddTraits(.isHeader)
            if interviewOpen {
                let total = interviewQuestions.count
                LearningRow(question: "How you train, compete and think",
                            progress: interviewAnswered > 0
                                ? tr("\(interviewAnswered) of \(total) questions answered · your answers are kept")
                                : tr("\(countedNoun(total, "question")), about five minutes. Only you see the answers."),
                            fraction: interviewAnswered > 0 ? Double(interviewAnswered) / Double(max(total, 1)) : nil,
                            actionTitle: interviewAnswered > 0 ? "Continue the interview" : "Answer the questions") { openInterview() }
            }
            ForEach(items) { item in
                let action = learningAction(item)
                LearningRow(question: item.question, progress: item.progress,
                            fraction: item.checking ? nil : Double(min(item.have, item.need)) / Double(max(item.need, 1)),
                            actionTitle: action?.title) { action?.run() }
            }
        }
    }

    /// The one thing that adds what an item is missing, when there is one
    /// to do right now (nothing for what only time or a watch can add).
    private func learningAction(_ item: LearningItem) -> (title: String, run: () -> Void)? {
        switch item.id {
        case "habits.sleep", "training.sleep":
            let checkedIn = athlete.checkIns.contains { Calendar.current.isDateInToday($0.date) }
            guard !checkedIn, let url = URL(string: "athle://checkin") else { return nil }
            return ("Check in now", { _ = IntentRoute.open(url) })
        case "games.best":
            // Only the newest past game: the hub offers a result for that one.
            guard let last = athlete.competitions.filter({ $0.date < .now }).max(by: { $0.date < $1.date }),
                  CompetitionStore.rating(for: last.id) == nil else { return nil }
            return (tr("Rate your last \(family.event)"), { showingCompetitions = true })
        default:
            return nil
        }
    }

    @ViewBuilder
    private func destination(_ route: TwinRoute) -> some View {
        switch route {
        case .performing: evidencePage("How are you performing?") { performing }
        case .body: evidencePage("How are you changing?") { changing }
        case .mind: evidencePage("How is your mind evolving?") { mind }
        case .allHealth: MoreHealthInsightsView(model: health, age: athleteAge, readinessDays: readinessDays)
        case .reading(let kind):
            if let reading = readings.first(where: { $0.kind == kind }) {
                TwinReadingView(reading: reading, heat: TwinHeat.map(weekGroups),
                                lines: reading.lineIDs.compactMap { id in visibleLines.first { $0.id == id } }) { path.append(.evidence($0)) }
                    .zoomDestination(kind, in: twinZoom)
            } else {
                Text("Your twin is still reading your data.").font(.body).foregroundStyle(AppTheme.secondaryText).padding(Layout.page)
            }
        case .changes(let area):
            TwinChangesView(area: area, changes: TwinChanges.area(changes, area),
                            evidenceLines: Set(visibleLines.filter { $0.evidence != nil && !$0.safety }.map(\.id)),
                            openEvidence: { path.append(.evidence($0)) },
                            moreTitle: area == .performing ? "Performances and tests" : area == .changing ? "Your body, load, sleep and Health" : "Calm and how training felt",
                            openMore: { path.append(area == .performing ? .performing : area == .changing ? .body : .mind) })
                .zoomDestination(area, in: twinZoom)
        case .evidence(let id):
            if let line = knowledge.lines.first(where: { $0.id == id }) { TwinEvidenceView(line: line) }
        case .score(let kind):
            BodyScoreDetail(kind: kind, today: bodyToday,
                            moreTitle: kind == .recovery ? "Resting heart over time" : kind == .strain ? "Your training week by week" : "Your legs after hard sessions",
                            onMore: { path.append(.reading(kind == .recovery ? .recovery : kind == .strain ? .week : .legs)) })
                .zoomDestination(kind == .recovery ? TwinReading.Kind.recovery : kind == .strain ? .week : .legs, in: twinZoom)
        case .extra:
            extraPage
        }
    }

    /// The lift that moved most, for the Strength widget.
    private var strongestLift: (name: String, trend: LiftTrend)? {
        guard let best = liftTrends.filter({ $0.points.count >= 2 }).max(by: { abs($0.change) < abs($1.change) }) else { return nil }
        return (liftName(best.slug), best)
    }

    /// "Talk to ATHLE" (owner's notebook): body signs, schedule, workouts — the athlete's own words, read on the phone.
    private var talkButton: some View {
        Button { showingTell = true } label: {
            HStack(spacing: Space.s) {
                Image(systemName: "text.bubble")
                    .foregroundStyle(AppTheme.ink)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text("Talk to ATHLE").font(.body.weight(.medium)).foregroundStyle(AppTheme.ink)
                    Text("Your body, your schedule, your workouts").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.s)
            .frame(maxWidth: .infinity, minHeight: 56)
            .glassSurface(cornerRadius: 28)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Talk to ATHLE")
        .accessibilityHint("Tell ATHLE about your body, your schedule or your workouts")
    }

    /// Everything else the twin holds, one tap down: the letter, what it knows and is learning, the three areas, the footer.
    private var extraButton: some View {
        Button { path.append(.extra) } label: {
            HStack {
                Text("Extra information").font(.body).foregroundStyle(AppTheme.ink)
                Spacer(minLength: Space.s)
                if letter != nil {
                    Circle().fill(AppTheme.ink).frame(width: 6, height: 6).accessibilityHidden(true)
                }
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, Layout.tile)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
        .buttonStyle(.pressable)
        .accessibilityHint(letter != nil ? "A new letter from your twin is inside" : "What your twin knows about you, and more")
    }

    private var extraPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle("Extra information")
                if let letter {
                    TwinLetterCard(letter: letter) {
                        TwinKnowledgeStore.closeLetter(letter.month)
                        withAnimation { self.letter = nil }
                    }
                    .padding(.top, Layout.section)
                }
                // What it knows and, right under it, what it's learning next.
                knowSection.padding(.top, Layout.section).id("know")
                // The three areas, each listing every change and ending in its own page.
                VStack(alignment: .leading, spacing: Space.s) {
                    SectionHeader("Every change")
                    ForEach(TwinChange.Area.allCases, id: \.self) { area in
                        Button { path.append(.changes(area)) } label: {
                            HStack {
                                Text(area == .performing ? "How you're performing" : area == .changing ? "How you're changing" : "How your mind is evolving")
                                    .font(.body).foregroundStyle(AppTheme.ink)
                                Spacer(minLength: Space.s)
                                Text("\(TwinChanges.area(changes, area).count)")
                                    .font(.footnote.monospacedDigit()).foregroundStyle(AppTheme.secondaryText)
                                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                            }
                            .padding(.horizontal, Layout.tile)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                        }
                        .buttonStyle(.pressable)
                    }
                }
                .padding(.top, Layout.section)
                // One quiet footer: help, whose this is, the way out.
                footer.padding(.top, Space.xxxl)
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xxxl)
        }
        .scrollIndicators(.hidden)
        .appScreen()
        .navigationTitle("")
        .navigationBarTitleDisplayModeInline()
        .toolbar(.visible, for: .navigationBar)
    }

    private func evidencePage<Content: View>(_ title: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        ScrollViewReader { scroller in
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    ScreenTitle(title)
                        .fixedSize(horizontal: false, vertical: true)
                    content()
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xxxl)
            }
            .scrollIndicators(.hidden)
            .appScreen()
            .navigationTitle("")
            .navigationBarTitleDisplayModeInline()
            .toolbar(.visible, for: .navigationBar)
            .onAppear {
                // Screenshots: `-sheet health2` shows the health tiles.
                guard DemoData.initialTab == .academy, DemoData.initialSheet == "health2" else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { scroller.scrollTo("health-tiles", anchor: .top) }
            }
        }
    }

    private var performing: some View {
        VStack(alignment: .leading, spacing: Layout.section) {
            LiftTrendWidget(trends: liftTrends, name: liftName) { open($0) }
            performances
        }
    }

    private var changing: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            // Owner, 2026-11-19: Apple Health's data ("More insights into your health"; any watch, band or app).
            if health.phase == .ready || health.phase == .empty {
                HealthInsightsSection(model: health, age: athleteAge, readinessDays: readinessDays) { path.append(.allHealth) }
                    .padding(.bottom, Space.l)
            }
            BodyStatusWidget(report: bodyReport, recovering: recovering)
            LoadWidget(weeks: weekLoads)
            // With sleep from Health, sleep and the week's mornings live in the health insights.
            if !health.widgets.contains(.sleep) {
                SleepReadinessWidget(nights: sleepNights, days: readinessDays,
                                     fromWatch: UserDefaults.standard.bool(forKey: "sleep.fromHealth"))
            }
            Button { showingTrends = true } label: {
                ListRow(systemImage: "chart.xyaxis.line", color: AuraTone.body.mark, title: "Trends", detail: "The last 30 days, sleep and load")
            }
            .buttonStyle(.pressable)
        }
    }

    private var mind: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            MindWidget(calm: calmWeeks, felt: feltWeeks, shift: stressShift)
        }
    }

    // MARK: Performances

    private var performances: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Performances") {
                Button("Add") { addingPerformance = true }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .frame(minHeight: Layout.barButton)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                ForEach(records) { record in
                    Button { openRecord = record } label: { PerformanceTile(record: record) }
                        .buttonStyle(.pressable)
                }
                Button { addingPerformance = true } label: {
                    VStack(spacing: Space.xs) {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .light))
                            .accessibilityHidden(true)
                        Text(records.isEmpty ? "Add your first performance" : "Add a performance")
                            .font(.footnote.weight(.medium))
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(Layout.tile)
                    .frame(maxWidth: .infinity, minHeight: PerformanceTile.height)
                    // V9: pressable = glass, the same shape as the performance tiles beside it.
                    .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                            .strokeBorder(AppTheme.glassEdge, lineWidth: 1)
                    }
                }
                .buttonStyle(.pressable)
            }
            if records.isEmpty {
                Text("Your best lifts and tests appear here by themselves as you log them. Add anything else — a bench press from your school gym, a 5 km run, a beep test.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Where the numbers come from: the tests, and every logged exercise.
            VStack(spacing: 0) {
                Button { showingTests = true } label: {
                    ListRow(systemImage: "stopwatch", color: AuraTone.training.mark, title: "Tests", detail: "Sprint, jump and more · every 6–8 weeks")
                }
                .buttonStyle(.pressable)
                Button {
                    if ProAccess.isPro {
                        if catalogue.itemsBySlug.isEmpty { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
                        showingExerciseProgress = true
                    } else {
                        showingExerciseProgressPaywall = true
                    }
                } label: {
                    ListRow(systemImage: "chart.line.uptrend.xyaxis", color: AuraTone.training.mark, title: "Exercise progress", detail: "Each lift over time")
                }
                .buttonStyle(.pressable)
            }
        }
    }

    private func openInterview(at questionID: String? = nil) {
        interviewStart = questionID
        showingInterview = true
    }

    /// One quiet footer: help a tap away, how the twin reads you, whose it
    /// is, and the way out.
    private var footer: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Button { showingSupport = true } label: {
                Label("Need to talk to someone? Free, confidential help", systemImage: "bubble.left.and.bubble.right")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AuraTone.mind.mark)
                    .frame(minHeight: Layout.barButton, alignment: .leading)
            }
            .buttonStyle(.pressable)
            Text("Worked out on your phone, from your own data, compared only with you. It says what goes together, never what causes what. Your twin is yours alone — never shown to coaches, parents or teammates, and backed up encrypted to your own account.")
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
                .fixedSize(horizontal: false, vertical: true)
            if state.intakeDoneAt != nil || !state.read.isEmpty || !state.performances.isEmpty {
                Button(role: .destructive) { confirmingDelete = true } label: {
                    Text("Delete twin")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.danger)
                        .frame(minHeight: Layout.barButton)
                }
                .buttonStyle(.pressable)
            }
        }
    }
}

/// The evidence behind an insight: the athlete's own days, the ones that
/// matter highlighted; or two lines to compare.
struct TwinEvidenceChart: View {
    let evidence: TwinEvidence
    /// The insight's topic colour: the days that matter in full, the rest faint.
    var tint: Color = AuraTone.mind.mark

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Chart {
                // The twin's charts are lines with dots, never bars (owner): the days that matter are the full dots.
                if evidence.style == .bars {
                    ForEach(Array(evidence.points.enumerated()), id: \.offset) { _, point in
                        LineMark(x: .value("Day", point.date, unit: .day), y: .value("Value", point.value), series: .value("Series", "days"))
                            .foregroundStyle(tint.opacity(0.35))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                        PointMark(x: .value("Day", point.date, unit: .day), y: .value("Value", point.value))
                            .foregroundStyle(point.marked ? tint : tint.opacity(0.32))
                            .symbolSize(point.marked ? 42 : 22)
                    }
                } else {
                    ForEach(Array(evidence.points.enumerated()), id: \.offset) { _, point in
                        LineMark(x: .value("Day", point.date), y: .value("Change", point.value), series: .value("Series", "main"))
                            .foregroundStyle(tint)
                            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        PointMark(x: .value("Day", point.date), y: .value("Change", point.value))
                            .foregroundStyle(tint)
                            .symbolSize(18)
                    }
                    ForEach(Array((evidence.comparison ?? []).enumerated()), id: \.offset) { _, point in
                        LineMark(x: .value("Day", point.date), y: .value("Change", point.value), series: .value("Series", "comparison"))
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineStyle(StrokeStyle(lineWidth: 1, lineCap: .round, dash: [2, 3]))
                    }
                }
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            Text(evidence.caption)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(evidence.caption)
    }
}

/// "Need to talk to someone?" — the helpline for the phone's country
/// (SupportResources), a trusted adult, and the emergency number.
struct SupportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    private let resource = SupportResources.resource(region: Locale.current.region?.identifier)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    Text("You don't have to sort it out alone. Talking helps — to a parent, a coach, a teacher, or someone at a helpline.")
                        .font(.body)
                        .foregroundStyle(AppTheme.secondaryText)
                    VStack(alignment: .leading, spacing: Space.xs) {
                        Text(resource.name)
                            .font(.title3.weight(.medium))
                            .foregroundStyle(AppTheme.ink)
                        if let display = resource.display {
                            Text(display)
                                .font(.system(size: 40, weight: .light).monospacedDigit())
                                .foregroundStyle(AppTheme.ink)
                        }
                        Text(resource.detail)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        if let phone = resource.phone, let url = URL(string: "tel:\(phone)") {
                            Button { openURL(url) } label: { HeroCTALabel(tr("Call \(resource.display ?? phone)")) }
                                .buttonStyle(.primary)
                                .padding(.top, Space.xs)
                        }
                        if let website = resource.website, let url = URL(string: website) {
                            Button("Website") { openURL(url) }
                                .buttonStyle(.secondary)
                        }
                    }
                    .cardStyle()
                    Text(tr("In an emergency, or if you think about hurting yourself, call \(resource.emergency) now."))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.danger)
                    Text("Briefings about the mind teach mental skills for sport. They are not therapy.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.horizontal, Layout.page)
                .padding(.vertical, Space.xl)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Need to talk?")
            .sheetBar("Need to talk?", onClose: { dismiss() })
        }
    }
}

/// The hero sentence in two tones: its key words (numbers, days) white, the words between them dimmed.
enum TwinHeroText {
    static func whole(_ text: String) -> AttributedString {
        var out = AttributedString(text)
        out.foregroundColor = AppTheme.ink
        return out
    }

    static func styled(_ text: String) -> AttributedString {
        var out = AttributedString(text)
        out.foregroundColor = AppTheme.quietText
        for range in TwinPage.keyRanges(text) {
            guard let lower = AttributedString.Index(range.lowerBound, within: out),
                  let upper = AttributedString.Index(range.upperBound, within: out) else { continue }
            out[lower..<upper].foregroundColor = AppTheme.ink
        }
        return out
    }
}
