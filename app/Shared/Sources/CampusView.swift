import SwiftUI

// MARK: - Answer tiles

/// Campus: a winding path of lessons per unit and a calm lesson player — a thin progress bar, "Check", and a quiet
/// answer sheet; a missed question comes back at the end.

/// An answer tile: glass; the picked one the brighter plate with an ink edge; green/coral once checked.
struct AnswerTile: View {
    enum State { case idle, selected, correct, wrong, done }
    let text: String
    let state: State

    var body: some View {
        let (fill, border, textColor): (Color, Color, Color) = {
            switch state {
            // V9: answers are glass; the picked one is the brighter plate with an ink edge.
            case .idle: (AppTheme.glass, AppTheme.glassEdge, AppTheme.ink)
            case .selected: (AppTheme.selectedPlate, AppTheme.ink.opacity(0.85), AppTheme.ink)
            case .correct: (AppTheme.green.opacity(0.14), AppTheme.green, AppTheme.ink)
            case .wrong: (AppTheme.coral.opacity(0.14), AppTheme.coral, AppTheme.ink)
            case .done: (AppTheme.glass, AppTheme.glassEdge, AppTheme.secondaryText)
            }
        }()
        let edgeWidth: CGFloat = (state == .idle || state == .done) ? 1 : 1.5
        let shape = RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous)
        Text(text)
            .font(.body.weight(.medium))
            .foregroundStyle(textColor)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.s)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(border, lineWidth: edgeWidth))
            .opacity(state == .done ? 0.6 : 1)
            .animation(.easeOut(duration: 0.18), value: state)
            .accessibilityAddTraits(state == .selected ? .isSelected : [])
    }
}

// MARK: - Progress (learned lessons)

/// What Campus remembers: which lessons are learned. No points, levels or
/// streaks — the lessons are the point (owner, 2026-11-18).
struct CampusProgress {
    static let learnedKey = "campus.learned"
    /// The lesson finished most recently ("Continue").
    static let lastLessonKey = "campus.lastLesson"

    static func learned(_ raw: String) -> Set<String> { Set(raw.split(separator: ",").map(String.init)) }

    /// When new lessons were finished (for the free daily allowance; replays
    /// and reviews don't count). The last few only.
    static let newLessonsKey = "campus.newLessonDates"

    static func newLessonDates(_ defaults: UserDefaults = .standard) -> [Date] {
        (defaults.array(forKey: newLessonsKey) as? [Double] ?? []).map(Date.init(timeIntervalSince1970:))
    }

    static func recordNewLesson(_ date: Date = .now, _ defaults: UserDefaults = .standard) {
        let kept = (newLessonDates(defaults) + [date]).suffix(10).map(\.timeIntervalSince1970)
        defaults.set(Array(kept), forKey: newLessonsKey)
        CampusLog.recordLesson(on: date, defaults: defaults)
    }

    /// New lessons left today on free; nil on Pro.
    @MainActor
    static func lessonsLeftToday(_ defaults: UserDefaults = .standard) -> Int? {
        ProGate.remainingLessonsToday(isPro: ProAccess.isPro, lessonDates: newLessonDates(defaults))
    }
}

/// A stable shuffle (the same order every time a question appears).
func stableOrder(_ count: Int, seed: String) -> [Int] {
    var hash: UInt64 = 5381
    for byte in seed.utf8 { hash = (hash &* 33) &+ UInt64(byte) }
    var generator = SeededGenerator(seed: String(hash))
    var order = Array(0..<count)
    for i in stride(from: count - 1, to: 0, by: -1) {
        let j = Int(generator.next() % UInt64(i + 1))
        order.swapAt(i, j)
    }
    return order
}

// MARK: - The library

/// Campus's ~100 short lessons, opened from the Academy as a sheet: what to
/// continue, reviews due, the nine areas, the athlete's sport. The Academy's
/// briefings are the main reading; these are the short follow-ups.
struct CampusView: View {
    let athlete: Athlete
    /// The Academy's Campus page (no close button; the page switcher on top).
    var embedded = false
    /// Shown above the lessons (the switcher, "Campus asks").
    var prelude: AnyView? = nil
    /// Shown under the lessons (long reads, mental skills).
    var extra: AnyView? = nil
    /// Embedded: "Campus asks" under the header, and what's read between the
    /// sport and the areas (redesign 2026-11-28: one order, less to scan).
    var asks: AnyView? = nil
    var middle: AnyView? = nil
    @AppStorage(CampusProgress.learnedKey) private var learnedRaw = ""
    @State private var playing: CampusLesson?
    /// Loaded once, the first time the recommendation needs today's plan.
    @State private var catalogue: Catalogue?
    /// Motion plan 1: the lesson grows out of the Continue card it was started from.
    @Namespace private var lessonZoom
    @State private var playingFromContinue = false
    @State private var reviewing: ReviewSession?
    @State private var showingGuide = false
    @State private var showingPaywall = false
    /// Bumped after a review so the due list redraws.
    @State private var revision = 0
    /// V10 "Read recommended": the twin's pick for this morning (nil: the path's next lesson).
    @State private var recommended: (lesson: CampusLesson, topic: CampusTopic, reason: String)?
    /// A lesson chosen from "Read next" at the end of the last one; it opens once the player has closed.
    @State private var queuedNext: CampusLesson?

    /// A review: questions from the lessons that are due.
    struct ReviewSession: Identifiable {
        let id = UUID()
        let lessonIDs: [String]
        let steps: [CampusStep]
    }

    private var dueForReview: [String] {
        _ = revision
        return CampusReview.due(learned: learned)
    }

    private var learned: Set<String> { CampusProgress.learned(learnedRaw) }
    private var totalLessons: Int { campusTopics.reduce(0) { $0 + $1.lessons.count } }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Rhythm: the switcher → the title block 24, the title block → the first section 24, sections 32 apart.
                VStack(alignment: .leading, spacing: Space.xl) {
                    if let prelude { prelude }
                    header
                    VStack(alignment: .leading, spacing: Layout.section) {
                        if let asks { asks }
                        // The next lesson, the review and the allowance belong together: 12 apart.
                        VStack(alignment: .leading, spacing: Space.s) {
                            continueRow
                            if !dueForReview.isEmpty { reviewCard }
                            dailyAllowance
                        }
                        if embedded {
                            // V10 (owner's notebook): the four sections as a 2×2 grid, then your sport and the long reads.
                            growGrid
                            sportSection
                            if let middle { middle }
                        } else {
                            VStack(alignment: .leading, spacing: Space.s) {
                                SpaceSection(1, "Areas")
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(Array(campusTopics.enumerated()), id: \.element.id) { index, topic in
                                        NavigationLink(value: topic) { areaRow(topic, index: index) }
                                            .buttonStyle(.pressable)
                                    }
                                }
                            }
                            sportSection
                        }
                        if let extra { extra }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            .appScreen(.hero)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: CampusTopic.self) { topic in
                LearningAreaView(topic: topic, color: Self.color(for: topic)) { lesson in start(lesson) }
            }
            .navigationDestination(for: GrowArea.self) { area in
                GrowAreaView(area: area)
            }
        }
        .onAppear(perform: loadRecommendation)
        .onChange(of: learnedRaw) { loadRecommendation() }
        .fullScreenCover(item: $playing, onDismiss: {
            playingFromContinue = false
            // "Read next": the chosen lesson opens once this one has gone.
            if let next = queuedNext {
                queuedNext = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { start(next) }
            }
        }) { lesson in
            Group {
                // A full lesson from the evidence pack reads in the Campus reader; older lessons keep their player.
                #if os(iOS)
                if let rich = CampusPackStore.lesson(lesson.id) {
                    CampusReader(lesson: rich, learnedBefore: learned.contains(lesson.id),
                                 related: CampusLinks.next(after: lesson.id, learned: learned.union([lesson.id])),
                                 onRead: { next in queuedNext = next }) { finish(lesson) }
                } else {
                    CampusLessonPlayer(lesson: lesson, related: CampusLinks.next(after: lesson.id, learned: learned.union([lesson.id])),
                                       onRead: { next in queuedNext = next }) { finish(lesson) }
                }
                #else
                CampusLessonPlayer(lesson: lesson, related: CampusLinks.next(after: lesson.id, learned: learned.union([lesson.id])),
                                   onRead: { next in queuedNext = next }) { finish(lesson) }
                #endif
            }
            .zoomDestination("campus.continue", in: playingFromContinue ? lessonZoom : nil)
            // The zoom adds a swipe-to-close; a lesson ends through its own ✕ (progress is saved there).
            .interactiveDismissDisabled()
        }
        .fullScreenCover(item: $reviewing) { session in
            CampusLessonPlayer(
                lesson: CampusLesson(id: "review", title: "Review", minutes: 3, sections: [], takeaways: []),
                customSteps: session.steps,
                onMistakes: { wrong in
                    let wrongLessons = Set(wrong.compactMap { CampusReview.lesson(of: $0) })
                    CampusReview.record(reviewed: session.lessonIDs, wrong: wrongLessons)
                }
            ) { revision += 1 }
        }
        .proFeature(isPresented: $showingPaywall, athlete: athlete, feature: .unlimitedLessons)
        .sheet(isPresented: $showingGuide, onDismiss: { revision += 1 }) {
            SportGuideView(athlete: athlete)
        }
        // A lesson picked in search or from a briefing.
        .onAppear { openPendingLesson() }
        .onChange(of: CampusLaunch.shared.pendingLessonID) { openPendingLesson() }
    }

    private func openPendingLesson() {
        guard let id = CampusLaunch.shared.pendingLessonID else { return }
        CampusLaunch.shared.pendingLessonID = nil
        if let lesson = campusTopics.flatMap(\.lessons).first(where: { $0.id == id }) { start(lesson) }
    }

    /// Area colours, as accents only.
    static func color(for topic: CampusTopic) -> Color {
        switch topic.id {
        case "training-science": AppTheme.brand
        case "nutrition": AppTheme.green
        case "injury-anatomy": AppTheme.coral
        case "sleep": AppTheme.cyan
        case "psychology": AppTheme.purple
        case "technique": AppTheme.water
        case "tactics": AppTheme.orange
        case "tracking": AppTheme.yellow
        case "teamwork": Color(hex: "#FF86D0")
        case "supplements": AppTheme.yellow
        case "digital": AppTheme.water
        default: AppTheme.amber
        }
    }

    /// Plays a lesson: replays are always free; new lessons have a daily allowance on free.
    private func start(_ lesson: CampusLesson) {
        if learned.contains(lesson.id) || CampusProgress.lessonsLeftToday() != 0 {
            playing = lesson
        } else {
            showingPaywall = true
        }
    }

    // MARK: Header

    @ViewBuilder
    private var header: some View {
        if embedded {
            // The Academy's Campus: one sentence says what it is and how far you are.
            Headline([.strong("Keep growing."),
                      .soft(tr(" \(learned.count) of \(totalLessons) lessons learned."))], size: 30)
        } else {
            // V8: the count in one sentence; the next lesson is the card below.
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Short lessons")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .accessibilityAddTraits(.isHeader)
                Headline([.strong(tr("\(learned.count) of \(totalLessons)")), .soft(" learned. A few minutes each.")], size: 30)
            }
            .padding(.top, Space.xs)
            .padding(.trailing, Layout.barButton) // the sheet's close button
        }
    }

    /// The sport guide and the athlete's position lesson.
    private var sportSection: some View {
        let hasGuide = SportGuideCard.hasGuide(athlete)
        return VStack(alignment: .leading, spacing: Space.s) {
            SectionLabel("Your sport")
            // One list card: the guide and the position share one glyph column and one text edge.
            if hasGuide || positionLesson != nil {
                CampusListCard {
                    SportGuideCard(athlete: athlete) { showingGuide = true }
                    if let lesson = positionLesson {
                        if hasGuide { CampusRowDivider() }
                        Button { playing = lesson } label: {
                            ListRow(systemImage: "person.fill.viewfinder", color: AppTheme.secondaryText, title: "Know your position",
                                    detail: tr("\(lesson.minutes) min · your job in the \(AcademyContent.family(forSport: athlete.activeSport?.sportSlug).event)"))
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
        }
    }

    /// The athlete's position, as a lesson from their sport's guide.
    private var positionLesson: CampusLesson? {
        guard let sport = athlete.activeSport, let position = sport.positionSlug,
              let name = allSportsBySlug[sport.sportSlug]?.positions.first(where: { $0.slug == position })?.name,
              let guide = SportGuide.forSport(sport.sportSlug) else { return nil }
        return guide.positionLesson(positionSlug: position, positionName: name)
    }

    /// The next lesson in the area studied most recently, or the first not yet learned.
    private var next: (lesson: CampusLesson, topic: CampusTopic)? {
        let lastID = UserDefaults.standard.string(forKey: CampusProgress.lastLessonKey)
        if let topic = lastID.flatMap({ id in campusTopics.first { $0.lessons.contains { $0.id == id } } }),
           let lesson = topic.lessons.first(where: { !learned.contains($0.id) }) {
            return (lesson, topic)
        }
        for topic in campusTopics {
            if let lesson = topic.lessons.first(where: { !learned.contains($0.id) }) { return (lesson, topic) }
        }
        return nil
    }

    @ViewBuilder
    private var continueRow: some View {
        if embedded, let pick = recommended {
            // V10: the twin's pick for this morning, with the reading that chose it.
            Button { playingFromContinue = true; start(pick.lesson); if playing == nil { playingFromContinue = false } } label: {
                AuraCard(.mind, focus: UnitPoint(x: 0.2, y: 0.4), radius: 200) {
                    HStack(spacing: Space.m) {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text("Read recommended")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                            Text(pick.lesson.title)
                                .scaledFont(size: 24, weight: .regular, relativeTo: .title2)
                                .foregroundStyle(AppTheme.ink)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(pick.reason)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink.opacity(0.85))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(tr("\(GrowArea.of(lesson: pick.lesson.id)?.title ?? pick.topic.title) · \(pick.lesson.minutes) min"))
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "play.fill")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.onAccent)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(AppTheme.accent))
                            .accessibilityHidden(true)
                    }
                }
            }
            .buttonStyle(.pressable)
            .zoomSource("campus.continue", in: lessonZoom)
        } else if let next {
            Button { playingFromContinue = true; start(next.lesson); if playing == nil { playingFromContinue = false } } label: {
                // V8: the one place to look — the next lesson on the mind card.
                AuraCard(.mind, focus: UnitPoint(x: 0.2, y: 0.4), radius: 200) {
                    HStack(spacing: Space.m) {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text(learned.isEmpty ? "Start here" : "Continue")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                            Text(next.lesson.title)
                                .scaledFont(size: 24, weight: .regular, relativeTo: .title2)
                                .foregroundStyle(AppTheme.ink)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(tr("\(next.topic.title) · \(next.lesson.minutes) min"))
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "play.fill")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.onAccent)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(AppTheme.accent))
                            .accessibilityHidden(true)
                    }
                }
            }
            .buttonStyle(.pressable)
            .zoomSource("campus.continue", in: lessonZoom)
        } else {
            EmptyNote(systemImage: "checkmark", title: "Every lesson learned",
                      detail: "Reviews keep it fresh; replay any lesson from its area.")
                .glassSurface()
        }
    }

    // MARK: Keep growing (V10)

    /// The four sections as a 2×2 grid, each an aura tile in its own tone with how far you are.
    private var growGrid: some View {
        Grid(horizontalSpacing: Space.s, verticalSpacing: Space.s) {
            GridRow { growTile(.nutrition); growTile(.recovery) }
            GridRow { growTile(.mental); growTile(.training) }
        }
    }

    static func tone(for area: GrowArea) -> AuraTone {
        switch area {
        case .nutrition: .game
        case .recovery: .body
        case .mental: .mind
        case .training: .training
        }
    }

    private func growTile(_ area: GrowArea) -> some View {
        let lessons = area.lessons
        let done = lessons.filter { learned.contains($0.id) }.count
        let tone = Self.tone(for: area)
        return NavigationLink(value: area) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Image(systemName: area.symbol)
                    .scaledFont(size: 19, weight: .regular, relativeTo: .body)
                    .foregroundStyle(AppTheme.ink)
                    .accessibilityHidden(true)
                Spacer(minLength: Space.m)
                Text(area.title)
                    .scaledFont(size: 20, weight: .medium, relativeTo: .headline)
                    .foregroundStyle(AppTheme.ink)
                Text(area.line)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                DotProgressBar(value: lessons.isEmpty ? 0 : Double(done) / Double(lessons.count), height: 10)
                    .padding(.top, Space.xs)
            }
            .padding(Layout.tile)
            .frame(maxWidth: .infinity, minHeight: 150, maxHeight: .infinity, alignment: .topLeading)
            .environment(\.colorScheme, tone.isDark ? .dark : .light)
            .background(AuraBackground(tone, focus: UnitPoint(x: 0.85, y: 0.15), radius: 140))
            .clipShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(area.title)
        .accessibilityValue(tr("\(area.line). \(done) of \(lessons.count) lessons learned"))
        .accessibilityAddTraits(.isButton)
    }

    /// Today's plan's reasons, from the one decision everything reads (Campus only explains it).
    private func todaysPlanReasons() -> [String] {
        if catalogue == nil { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
        guard let catalogue, TodayEngine.isAvailable(catalogue) else { return [] }
        let planned = PlanStore.shared.record?.days.first.map { day in
            Calendar.current.isDateInToday(day.date) && day.items.contains { $0.kind == .workout }
        } ?? false
        return TodayEngine.decision(athlete: athlete, sessions: athlete.sessions, catalogue: catalogue, plannedGymDay: planned)?
            .0.reasons.map(\.rawValue) ?? []
    }

    /// The twin's reading for this morning, turned into one lesson to read (`CampusRecommend`).
    private func loadRecommendation() {
        guard embedded else { return }
        let calendar = Calendar.current
        let today = BodyScoresStore.today(athlete, history: nil)
        let heart = HeartStore.morning()
        let checkIn = athlete.checkIns.first { calendar.isDateInToday($0.date) }
        let body = CampusRecommend.Body(lastNight: today.sleepLast, usualNight: today.sleepUsual, hrvLow: heart.variabilityLow,
                                        restingRaised: heart.raised, recoveryPercent: today.recovery?.percent, strain: today.strain.value)
        let day = LessonPicker.Context(
            sleepHours: checkIn?.sleepHours, sleepQuality: checkIn?.sleepQuality, soreness: checkIn?.soreness, energy: checkIn?.energy,
            daysToGame: AthleteStats.upcomingCompetitions(athlete).first.map { AthleteStats.daysUntil($0.date) },
            pain: PainStore.report() != nil, gameYesterday: LessonSignals.gameYesterday(athlete),
            hardDayYesterday: LessonSignals.hardDayYesterday(), shortNights: LessonSignals.shortNights(athlete),
            lowConfidence: LessonSignals.lowConfidence(), inSeason: LessonSignals.inSeason(athlete), learned: learned,
            planReasons: todaysPlanReasons()
        )
        if let pick = CampusRecommend.pick(body: body, day: day), let found = LessonPicker.lesson(pick.id) {
            recommended = (found.lesson, found.topic, pick.reason)
        } else {
            recommended = nil
        }
    }

    // MARK: Learning areas

    private func areaRow(_ topic: CampusTopic, index: Int) -> some View {
        let done = topic.lessons.filter { learned.contains($0.id) }.count
        // V9: row icons are one quiet colour; the area's colour stays for its data (the lesson dots).
        let color = AppTheme.secondaryText
        return HStack(spacing: Space.s) {
            Image(systemName: topic.systemImage)
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(color)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(topic.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.leading)
                Text("\(done)/\(topic.lessons.count)")
                    .font(.telemetry(13))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer(minLength: Space.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Space.xs)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    private func finish(_ lesson: CampusLesson) {
        // Position lessons aren't part of the library count.
        guard !lesson.id.hasPrefix("position-") else { return }
        var set = learned
        let firstTime = !set.contains(lesson.id)
        if firstTime { CampusProgress.recordNewLesson() }
        set.insert(lesson.id)
        learnedRaw = set.sorted().joined(separator: ",")
        UserDefaults.standard.set(lesson.id, forKey: CampusProgress.lastLessonKey)
        if firstTime { CampusReview.schedule(lesson.id) }
    }

    /// On free: how many new lessons are left today — calm, never a pop-up.
    @ViewBuilder
    private var dailyAllowance: some View {
        let _ = revision
        if let left = CampusProgress.lessonsLeftToday(), next != nil {
            if left > 0 {
                Text((left == 1 ? tr("\(left) new lesson left today · replays are always free") : tr("\(left) new lessons left today · replays are always free")))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.quietText)
            } else {
                ProLockCard(feature: .unlimitedLessons, title: tr("That's today's \(ProLimits.freeLessonsPerDay) new lessons"),
                            message: "Come back tomorrow, replay any lesson now, or keep learning with Pro.")
            }
        }
    }

    /// "Review: 3 lessons" — spaced repetition keeps what was learned.
    private var reviewCard: some View {
        let due = dueForReview
        return Button {
            let ids = Array(due.prefix(CampusReview.lessonsPerReview))
            let steps = CampusReview.questions(for: ids).map { CampusStep.question($0) }
            if !steps.isEmpty { reviewing = ReviewSession(lessonIDs: ids, steps: steps) }
        } label: {
            // The same row card as the sport guide and the long reads.
            CampusListCard {
                ListRow(systemImage: "arrow.triangle.2.circlepath", color: AppTheme.secondaryText, title: "Review · 2 min",
                        detail: (due.count == 1 ? tr("\(due.count) lesson to refresh") : tr("\(due.count) lessons to refresh")))
            }
        }
        .buttonStyle(.pressable)
    }
}

/// V10: one of the four sections — its topics, each opening its lessons by level.
struct GrowAreaView: View {
    let area: GrowArea
    @AppStorage(CampusProgress.learnedKey) private var learnedRaw = ""

    private var learned: Set<String> { CampusProgress.learned(learnedRaw) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                ScreenTitle(area.title, subtitle: area.line)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(area.topics) { topic in
                        NavigationLink(value: topic) { row(topic) }
                            .buttonStyle(.pressable)
                    }
                }
                Text(CampusLibrary.reviewNote)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
        }
        .appScreen()
    }

    private func row(_ topic: CampusTopic) -> some View {
        let done = topic.lessons.filter { learned.contains($0.id) }.count
        return HStack(spacing: Space.s) {
            Image(systemName: topic.systemImage)
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(topic.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.leading)
                Text(topic.subtitle)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(tr("\(done) of \(topic.lessons.count) learned"))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(AppTheme.quietText)
            }
            Spacer(minLength: Space.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Space.s)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}

/// One learning area: its lessons by level, all open. Done ones replay.
struct LearningAreaView: View {
    let topic: CampusTopic
    let color: Color
    let onPlay: (CampusLesson) -> Void
    @AppStorage(CampusProgress.learnedKey) private var learnedRaw = ""

    private var learned: Set<String> { CampusProgress.learned(learnedRaw) }

    private var byLevel: [(level: CampusLevel, lessons: [CampusLesson])] {
        CampusLevel.allCases.compactMap { level in
            let lessons = topic.lessons.filter { CampusLibrary.level(of: $0.id) == level }
            return lessons.isEmpty ? nil : (level, lessons)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                ScreenTitle(topic.title, subtitle: topic.subtitle)
                VStack(alignment: .leading, spacing: Layout.section) {
                    ForEach(byLevel, id: \.level) { group in
                        VStack(alignment: .leading, spacing: Space.s) {
                            // The level is the section: its title, a quiet line, then its lessons.
                            SectionHeader(group.level.title, subtitle: group.level.subtitle)
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(group.lessons, id: \.id) { lesson in row(lesson) }
                            }
                        }
                    }
                    Text(CampusLibrary.reviewNote)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Space.xs) // a footer: 40 above
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
        }
        .appScreen()
    }

    private func row(_ lesson: CampusLesson) -> some View {
        let done = learned.contains(lesson.id)
        // A learned lesson that has a newer full version since it was read (owner's Campus spec, 2026-12-09).
        let updated = CampusRevisionSeen.isUpdated(lesson.id, learned: done)
        return Button { onPlay(lesson) } label: {
            HStack(spacing: Space.s) {
                Circle()
                    .fill(done ? color : AppTheme.ink.opacity(0.15))
                    .frame(width: 10, height: 10)
                    .frame(width: 28) // the list's glyph column
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(lesson.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(AppTheme.ink)
                        .multilineTextAlignment(.leading)
                    Text(updated ? "Updated · read the new version" : done ? "Done · replay any time" : tr("\(lesson.minutes) min"))
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer(minLength: Space.xs)
                Image(systemName: updated ? "arrow.up.circle" : done ? "arrow.counterclockwise" : "play.fill")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(done ? AppTheme.secondaryText : AppTheme.ink)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Space.xs)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - The lesson player

struct CampusLessonPlayer: View {
    let lesson: CampusLesson
    /// A review plays questions from several lessons instead of one lesson's steps.
    var customSteps: [CampusStep]? = nil
    /// Called with the questions answered wrong at least once (for reviews).
    var onMistakes: (Set<CampusQuestion>) -> Void = { _ in }
    /// V10: lessons to read next (often from another section), shown when the lesson is done.
    var related: [CampusLesson] = []
    var onRead: ((CampusLesson) -> Void)? = nil
    /// Called when the lesson is finished.
    let onFinish: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var queue: [CampusStep] = []
    @State private var index = 0
    @State private var completed = 0
    @State private var mistakes = 0
    @State private var phase: Phase = .answering
    @State private var choice: Int?
    @State private var fillWord: String?
    @State private var match = MatchState()
    @State private var startedAt = Date.now
    @State private var finishedAt: Date?
    @State private var feedbackTrigger = 0
    @State private var confirmQuit = false
    @State private var wrong: Set<CampusQuestion> = []
    @StateObject private var speaker = LessonSpeaker()

    enum Phase { case answering, correct, wrong }

    private var allSteps: [CampusStep] { customSteps ?? lesson.steps }
    private var questionCount: Int {
        allSteps.filter { if case .question = $0 { return true } else { return false } }.count
    }
    private var total: Int { allSteps.count }
    private var step: CampusStep? { queue.indices.contains(index) ? queue[index] : nil }

    var body: some View {
        VStack(spacing: 0) {
            if finishedAt != nil {
                CampusComplete(accuracy: accuracy, seconds: Int((finishedAt ?? .now).timeIntervalSince(startedAt)),
                               related: onRead == nil ? [] : related, onRead: { next in
                                   onMistakes(wrong)
                                   onFinish()
                                   onRead?(next)
                                   dismiss()
                               }) {
                    onMistakes(wrong)
                    onFinish()
                    dismiss()
                }
            } else {
                header
                ScrollView {
                    Group {
                        if let step { stepView(step) }
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.top, Layout.titleTop)
                    .padding(.bottom, Space.xl)
                }
                .scrollIndicators(.hidden)
                footer
            }
        }
        .background(MistBackground().ignoresSafeArea())
        .onAppear { if queue.isEmpty { queue = allSteps } }
        .onDisappear { speaker.stop() }
        .sensoryFeedback(trigger: feedbackTrigger) { _, _ in phase == .wrong ? Haptics.wrong : Haptics.done }
        .confirmationDialog("Quit this lesson?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("Quit", role: .destructive) { dismiss() }
            Button("Keep learning", role: .cancel) {}
        } message: {
            Text("Your progress in this lesson will be lost.")
        }
    }

    private var accuracy: Int {
        let answered = questionCount + mistakes
        return answered == 0 ? 100 : Int((Double(questionCount) / Double(answered) * 100).rounded())
    }

    private var header: some View {
        // The app's flow bar: ✕ (asks before quitting), the lesson's progress, 🔊 to listen.
        SheetTopBar(leading: .close, progress: Double(completed) / Double(max(1, total)), leadingLabel: "Quit lesson", onLeading: { confirmQuit = true }) {
            if customSteps == nil {
                CircleIconButton(systemImage: speaker.isSpeaking ? "stop.fill" : "speaker.wave.2",
                                 accessibilityLabel: speaker.isSpeaking ? "Stop reading" : "Listen to this lesson") {
                    speaker.toggle(lesson)
                }
            }
        }
    }

    @ViewBuilder
    private func stepView(_ step: CampusStep) -> some View {
        switch step {
        case .teach(let section):
            // V10: the lesson's number, big, on the first card after the hook.
            TeachCard(section: section, lessonTitle: lesson.title,
                      fact: customSteps == nil && lesson.sections.count > 1 && section == lesson.sections[1] ? CampusFacts.fact(for: lesson.id) : nil)
        case .question(let question):
            QuestionView(question: question, phase: phase, choice: $choice, fillWord: $fillWord, match: $match) {
                // A matching exercise checks itself once every pair is found.
                phase = .correct
                feedbackTrigger += 1
            }
            .id(index)
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch phase {
        case .answering:
            footerButton
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.s)
                .padding(.bottom, Layout.actionBottom)
        case .correct:
            FeedbackPanel(correct: true, title: "Correct", detail: nil) { advance() }
        case .wrong:
            FeedbackPanel(correct: false, title: "Not quite. The answer:", detail: wrongDetail) { advance() }
        }
    }

    @ViewBuilder
    private var footerButton: some View {
        if let step {
            switch step {
            case .teach:
                Button("Continue") { advance() }
                    .buttonStyle(.primary)
            case .question(let q):
                if case .match = q {
                    // Matching needs no Check button: it checks itself.
                    Button("Check") {}.buttonStyle(.primary).disabled(true)
                } else {
                    Button("Check") { check(q) }
                        .buttonStyle(.primary)
                        .disabled(!answerReady(q))
                }
            }
        }
    }

    private var wrongDetail: String {
        guard let step, case .question(let q) = step else { return "" }
        switch q {
        case .choice(_, let options, let answer, let explain): return "\(options[answer])\n\(explain)"
        case .trueFalse(_, let answer, let explain): return "\(answer ? "True" : "False")\n\(explain)"
        case .fill(_, _, _, let answer, let explain): return "\(answer)\n\(explain)"
        case .match: return ""
        }
    }

    private func answerReady(_ q: CampusQuestion) -> Bool {
        switch q {
        case .choice, .trueFalse: choice != nil
        case .fill: fillWord != nil
        case .match: match.isComplete
        }
    }

    private func check(_ q: CampusQuestion) {
        let right: Bool
        switch q {
        case .choice(_, _, let answer, _): right = choice == answer
        case .trueFalse(_, let answer, _): right = choice == (answer ? 0 : 1)
        case .fill(_, _, _, let answer, _): right = fillWord == answer
        case .match: right = true
        }
        phase = right ? .correct : .wrong
        if !right {
            mistakes += 1
            wrong.insert(q)
            // A missed question comes back at the end of the lesson.
            queue.append(queue[index])
        }
        feedbackTrigger += 1
    }

    private func advance() {
        if phase != .wrong { completed = min(total, completed + 1) }
        phase = .answering
        choice = nil
        fillWord = nil
        match = MatchState()
        if index + 1 < queue.count {
            index += 1
        } else {
            completed = total
            finishedAt = .now
        }
    }
}

/// A teaching card: the coach explains one idea in a speech bubble.
private struct TeachCard: View {
    let section: CampusSection
    let lessonTitle: String
    var fact: CampusFact? = nil

    var body: some View {
        let forYou = section.heading == CampusLesson.meansForYouHeading
        let example = section.heading == CampusLesson.exampleHeading
        VStack(alignment: .leading, spacing: Space.m) {
            Text(lessonTitle)
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            if forYou || example {
                Label(section.heading, systemImage: forYou ? "person.fill.checkmark" : "figure.run")
                    .scaledFont(size: 26, weight: .regular, relativeTo: .title2)
                    .foregroundStyle(AppTheme.ink)
            } else {
                Text(section.heading)
                    .scaledFont(size: 26, weight: .regular, relativeTo: .title2)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(section.body)
                .scaledFont(size: 18, relativeTo: .body)
                .foregroundStyle(AppTheme.ink)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(forYou || example ? Layout.card : 0)
                .environment(\.colorScheme, forYou || example ? .dark : .light)
                .background {
                    if forYou || example {
                        AuraBackground(.mind, focus: UnitPoint(x: 0.1, y: 0), radius: 260)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                    }
                }
            if let fact { CampusFactCard(fact: fact) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A statistic as a picture: the number big and thin, what it means, a dotted bar when it's a share, the source.
struct CampusFactCard: View {
    let fact: CampusFact

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                Text(fact.value)
                    .scaledFont(size: 56, weight: .thin, relativeTo: .largeTitle)
                    .monospacedDigit()
                    .tracking(-1)
                if let unit = fact.unit {
                    Text(unit)
                        .font(.title3)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .foregroundStyle(AppTheme.ink)
            if let share = fact.share { DotProgressBar(value: share, height: 12) }
            Text(fact.label)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(fact.source)
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tr("\(fact.value)\(fact.unit.map { " \($0)" } ?? ""): \(fact.label). Source: \(fact.source)"))
    }
}

/// Matching state: which left/right tiles are picked, which pairs are found, and a brief wrong flash.
struct MatchState: Equatable {
    var left: Int?
    var right: Int?
    var matched: Set<Int> = []
    var wrong: [Int] = []
    var pairCount = 0
    var isComplete: Bool { pairCount > 0 && matched.count == pairCount }
}

private struct QuestionView: View {
    let question: CampusQuestion
    let phase: CampusLessonPlayer.Phase
    @Binding var choice: Int?
    @Binding var fillWord: String?
    @Binding var match: MatchState
    let onMatched: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            switch question {
            case .choice(let prompt, let options, let answer, _):
                // The eyebrow over the question, as in every one-question flow.
                VStack(alignment: .leading, spacing: Space.xs) {
                    title("Choose the right answer")
                    QuestionTitle(prompt)
                }
                let order = stableOrder(options.count, seed: prompt)
                VStack(spacing: Space.s) {
                    ForEach(order, id: \.self) { i in
                        tile(options[i], index: i, answer: answer)
                    }
                }
            case .trueFalse(let statement, let answer, _):
                VStack(alignment: .leading, spacing: Space.xs) {
                    title("True or false?")
                    QuestionTitle(statement)
                }
                HStack(spacing: Space.s) {
                    tile("True", index: 0, answer: answer ? 0 : 1)
                    tile("False", index: 1, answer: answer ? 0 : 1)
                }
            case .fill(let before, let after, let options, let answer, _):
                title("Fill in the blank")
                sentence(before: before, after: after)
                let order = stableOrder(options.count, seed: before)
                WrapRow(items: order.map { options[$0] }) { word in
                    Button {
                        guard phase == .answering else { return }
                        fillWord = fillWord == word ? nil : word
                    } label: {
                        AnswerTile(text: word, state: fillWord == word ? (phase == .answering ? .done : (word == answer ? .correct : .wrong)) : .idle)
                            .fixedSize()
                    }
                    .buttonStyle(.pressable)
                }
            case .match(let prompt, let pairs):
                QuestionTitle(prompt)
                matchGrid(pairs)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func title(_ text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.medium))
            .foregroundStyle(AppTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func tile(_ text: String, index: Int, answer: Int) -> some View {
        let state: AnswerTile.State = {
            if phase == .answering { return choice == index ? .selected : .idle }
            if index == answer { return .correct }
            return choice == index ? .wrong : .idle
        }()
        return Button {
            if phase == .answering { choice = index }
        } label: {
            AnswerTile(text: text, state: state)
        }
        .buttonStyle(.pressable)
    }

    private func sentence(before: String, after: String) -> some View {
        let blank = fillWord ?? "        "
        return (Text(before + " ") + Text(blank).underline().foregroundColor(AppTheme.ink).fontWeight(.medium) + Text(" " + after))
            .font(.title2)
            .foregroundStyle(AppTheme.ink)
            .lineSpacing(10)
            .fixedSize(horizontal: false, vertical: true)
            .padding(Layout.card)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: Radius.card)
    }

    private func matchGrid(_ pairs: [[String]]) -> some View {
        let rightOrder = stableOrder(pairs.count, seed: pairs.map { $0.first ?? "" }.joined())
        return HStack(alignment: .top, spacing: Space.s) {
            VStack(spacing: Space.s) {
                ForEach(0..<pairs.count, id: \.self) { i in
                    matchTile(pairs[i].first ?? "", pair: i, isLeft: true)
                }
            }
            VStack(spacing: Space.s) {
                ForEach(rightOrder, id: \.self) { i in
                    matchTile(pairs[i].last ?? "", pair: i, isLeft: false)
                }
            }
        }
        .onAppear { if match.pairCount == 0 { match.pairCount = pairs.count } }
    }

    private func matchTile(_ text: String, pair: Int, isLeft: Bool) -> some View {
        let picked = isLeft ? match.left == pair : match.right == pair
        let state: AnswerTile.State = match.matched.contains(pair) ? .done
            : (match.wrong.contains(pair) ? .wrong : (picked ? .selected : .idle))
        return Button {
            guard !match.matched.contains(pair) else { return }
            if isLeft { match.left = pair } else { match.right = pair }
            guard let l = match.left, let r = match.right else { return }
            if l == r {
                match.matched.insert(l)
                match.left = nil; match.right = nil
                if match.isComplete { onMatched() }
            } else {
                match.wrong = [l, r]
                match.left = nil; match.right = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { match.wrong = [] }
            }
        } label: {
            AnswerTile(text: text, state: state)
        }
        .buttonStyle(.pressable)
        .disabled(match.matched.contains(pair))
    }
}

/// A simple wrapping row for word-bank chips.
private struct WrapRow<Content: View>: View {
    let items: [String]
    let content: (String) -> Content

    var body: some View {
        WrapLayout(spacing: Space.xs) {
            ForEach(items, id: \.self) { content($0) }
        }
    }
}

struct WrapLayout: SwiftUI.Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { x = 0; y += rowHeight + spacing; rowHeight = 0 }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width == .infinity ? x : width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX { x = bounds.minX; y += rowHeight + spacing; rowHeight = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// The green or red sheet that slides up after "Check".
private struct FeedbackPanel: View {
    let correct: Bool
    let title: String
    let detail: String?
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.xs) {
                Image(systemName: correct ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill")
                    .scaledFont(size: 22, weight: .regular, relativeTo: .title2)
                    .foregroundStyle(correct ? AppTheme.green : AppTheme.coral)
                    .accessibilityHidden(true)
                Text(title)
                    .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    .foregroundStyle(AppTheme.ink)
            }
            if let detail, !detail.isEmpty {
                Text(detail)
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(correct ? "Continue" : "Got it", action: onContinue)
                .buttonStyle(.primary)
        }
        // The button lands where "Check" was: the page margin, the flow's bottom gap.
        .padding(.horizontal, Layout.page)
        .padding(.top, Layout.card)
        .padding(.bottom, Layout.actionBottom)
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.colorScheme, correct ? .dark : .light)
        // V8: the answer's own colour — green when right, the calm plate when not.
        .background(AuraBackground(correct ? .game : .calm, focus: UnitPoint(x: 0.1, y: 0), radius: 260).ignoresSafeArea(edges: .bottom))
        .transition(.moving(.move(edge: .bottom)))
    }
}

/// Lesson complete: what it earned, calmly.
private struct CampusComplete: View {
    let accuracy: Int
    let seconds: Int
    var related: [CampusLesson] = []
    var onRead: (CampusLesson) -> Void = { _ in }
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Space.xl) {
            Spacer()
            // V8: one magenta card, the sentence big, two light numbers.
            AuraCard(.mind, focus: UnitPoint(x: 0.25, y: 0.75), radius: 240) {
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.strong("Lesson complete. "), .soft("One more thing you know.")], size: 32)
                    HStack(alignment: .top, spacing: Space.s) {
                        FigureStat("\(accuracy)", unit: "%", label: "Right first time", size: 44)
                        FigureStat(String(format: "%d:%02d", seconds / 60, seconds % 60), label: "Time", size: 44)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared || Motion.reduced ? 0 : 16)
            .animation(.spring(response: 0.45, dampingFraction: 0.9), value: appeared)
            if !related.isEmpty {
                // V10: lessons link to each other — often into another section.
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text("Read next")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    CampusListCard {
                        ForEach(Array(related.enumerated()), id: \.element.id) { index, lesson in
                            if index > 0 { CampusRowDivider() }
                            Button { onRead(lesson) } label: {
                                ListRow(systemImage: GrowArea.of(lesson: lesson.id)?.symbol ?? "book", color: AppTheme.secondaryText,
                                        title: lesson.title,
                                        detail: tr("\(GrowArea.of(lesson: lesson.id)?.title ?? "Campus") · \(lesson.minutes) min"))
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                }
            }
            Spacer()
            Button("Continue", action: onContinue)
                .buttonStyle(.primary)
        }
        .padding(.horizontal, Layout.page)
        .padding(.top, Space.xl)
        .padding(.bottom, Layout.actionBottom)
        .onAppear { appeared = true }
        .sensoryFeedback(Haptics.done, trigger: appeared)
    }
}

// MARK: - Campus list cards

/// A list card on the Campus page (the review, the sport guide and position, the long reads): one glass card,
/// its rows 16 in from the edge, a hairline between rows from the text's edge.
struct CampusListCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: Radius.card)
    }
}

/// The hairline between two rows of a `CampusListCard`: it starts at the text, never under the glyph
/// (`ListRow`'s 28 pt glyph column + its 14 pt gap).
struct CampusRowDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppTheme.hairline)
            .frame(height: 1)
            .padding(.leading, 28 + Space.m)
    }
}
