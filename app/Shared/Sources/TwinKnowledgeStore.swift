import Foundation

/// Gathers what "What I know about you" reads (`TwinKnowledgeEngine`) from
/// the athlete's own data on the phone, keeps the athlete's corrections (T13)
/// and when each line was first known (the monthly letter), all inside the
/// twin's sealed state — "Delete twin" deletes them too.
@MainActor
enum TwinKnowledgeStore {
    private static var cache: (key: String, knowledge: TwinKnowledge)?

    /// The portrait for today, built at most once per change of the data.
    static func current(_ athlete: Athlete, state: AcademyState = AcademyStore.load(), now: Date = .now,
                        calendar: Calendar = .current) -> TwinKnowledge {
        // Counts alone miss edits (a changed rating, a check-in answered
        // again, a 60-day pain list that only rolls): a cheap fingerprint of
        // each source's content instead.
        let results = CompetitionStore.results().values.map { "\($0.id)\($0.rating)" }.sorted().joined()
            + CompetitionStore.evenings().values.map { "\($0.id)\($0.rating ?? 0)\($0.rpe ?? -1)\($0.played?.rawValue ?? "")" }.sorted().joined()
        let pains = PainStore.all().map { "\($0.day)\($0.areas.map(\.rawValue).joined())" }.joined()
        let practices = PracticeLogStore.logs.map { "\($0.day)\($0.hard)\($0.saidWent)\($0.rpe ?? -1)\($0.minutes ?? 0)" }.joined()
            + PracticeTimes.all.sorted { $0.key < $1.key }.map { "\($0.key):\($0.value.start)-\($0.value.end)" }.joined()
        let mornings = athlete.checkIns.map { "\($0.date.timeIntervalSince1970)\($0.soreness)\($0.energy)\($0.sleepHours ?? 0)" }.joined()
            + OneTapCheckIns.days.joined()
            + "\((UserDefaults.standard.dictionary(forKey: "safety.assumedItems") as? [String: [String]] ?? [:]).sorted { $0.key < $1.key }.map { $0.key + $0.value.joined() }.joined())"
        let efforts = athlete.sessions.reduce(0) { $0 + ($1.sessionRPE ?? 0) }
        let key = [DayKey.of(now, calendar: calendar), "\(mornings.hashValue)", "\(athlete.sessions.count)", "\(efforts)",
                   "\(athlete.competitions.count)", "\(results.hashValue)", "\(pains.hashValue)",
                   "\(practices.hashValue)", "\(HealthWorkoutInbox.revision)", "\(AthleteContextStore.revision)",
                   "\(HeartStore.resting.count)\(HeartStore.resting.last?.value ?? 0)", "\(MeasuredSleepStore.all().count)",
                   "\(HeartStore.variability.count)\(HeartStore.variability.last?.value ?? 0)",
                   "\(HeartStore.morning(now: now, calendar: calendar).signs)",
                   UserDefaults.standard.string(forKey: "sleep.backfilledDay") ?? "",
                   DistanceUnits.imperial ? "mi" : "km"].joined(separator: "|")
        if let cache, cache.key == key { return cache.knowledge }
        let knowledge = TwinKnowledgeEngine.build(input(athlete, state: state, now: now, calendar: calendar), calendar: calendar)
        cache = (key, knowledge)
        return knowledge
    }

    static func input(_ athlete: Athlete, state: AcademyState, now: Date, calendar: Calendar) -> KnowledgeInput {
        let base = TwinInputBuilder.input(athlete: athlete, state: state, now: now, calendar: calendar)
        // The athlete's own rating of their game, never the result (research §1).
        let rated = athlete.competitions.compactMap { game -> KnowledgeInput.RatedGame? in
            // The hub's rating, else the evening's "How did you play?".
            guard game.date < now, let rating = CompetitionStore.rating(for: game.id) else { return nil }
            return KnowledgeInput.RatedGame(date: game.date, rating: rating)
        }
        let pains = PainStore.all().compactMap { report -> KnowledgeInput.Pain? in
            guard let day = TwinInputBuilder.day(report.day, calendar: calendar) else { return nil }
            return KnowledgeInput.Pain(date: day, areas: report.areas.map(\.rawValue))
        }
        var knowledge = KnowledgeInput(base: base, ratedGames: rated, pains: pains, efforts: legEfforts(athlete),
                                       excludedDays: excludedDays(now: now, calendar: calendar), restingHeart: HeartStore.resting)
        knowledge.variability = HeartStore.variability
        // Flat days (research F): the body signs this morning and the athlete's own answered energy.
        let energies = athlete.checkIns
            .filter { !OneTapCheckIns.isWholeDay($0.date, calendar: calendar) && !OneTapCheckIns.items(on: $0.date, calendar: calendar).contains("energy") }
            .map { (date: $0.date, value: $0.energy) }
        knowledge.bodyFlat = HeartSignals.flat(HeartStore.morning(now: now, calendar: calendar), energies: energies, now: now, calendar: calendar)
        // Step 3 (research G–I): bedtimes, steps per day, runs and rides — all from Health, phone only.
        func byDay(_ values: [String: Double]) -> [Date: Double] {
            Dictionary(values.compactMap { key, value in TwinInputBuilder.day(key, calendar: calendar).map { ($0, value) } },
                       uniquingKeysWith: { first, _ in first })
        }
        knowledge.bedtimes = byDay(MeasuredSleepStore.bedtimes())
        knowledge.steps = byDay(MeasuredSleepStore.steps())
        // Only workouts still in the athlete's training (not removed, not turned into practice).
        let live = Set(athlete.sessions.map(\.clientId))
        knowledge.imperial = DistanceUnits.imperial
        knowledge.cardio = HealthWorkoutInbox.cardioLog.filter { live.contains($0.session) }.map {
            KnowledgeInput.Cardio(date: $0.date, activity: $0.activity, minutes: $0.minutes, km: $0.km, averageHeartRate: $0.averageHeartRate,
                                  source: $0.source, seconds: $0.seconds)
        }
        knowledge.measuredSleep = Dictionary(MeasuredSleepStore.all().compactMap { key, hours in
            TwinInputBuilder.day(key, calendar: calendar).map { ($0, hours) }
        }, uniquingKeysWith: { first, _ in first })
        return knowledge
    }

    /// Every change in the athlete's own data for the three boxes under the twin's body (owner, 2026-12-02).
    static func changes(_ knowledge: KnowledgeInput, records: [PerformanceRecord], now: Date = .now,
                        calendar: Calendar = .current) -> [TwinChange] {
        let base = knowledge.base
        var changes = ChangesInput(now: now)
        // Lifts in the athlete's own unit (stored in kg): "+10 lb", never "+4.5 kg" for a pounds athlete.
        changes.performances = WeightUnit.current == .lb ? records.map(Self.inPounds) : records
        changes.restingHeart = knowledge.restingHeart
        changes.variability = knowledge.variability
        // Whole weeks only: this week's half-done total isn't a change.
        let loads = base.loads + base.practices.compactMap { practice in
            practice.minutes.map { TwinInput.Load(date: practice.date, minutes: $0, rpe: practice.rpe ?? practice.hard * 2) }
        }
        changes.weeklyMinutes = TwinTrends.weeklyLoad(loads, now: now, weeks: 27, calendar: calendar).dropLast()
            .map { TwinPoint(date: $0.start, value: Double($0.minutes)) }
        changes.sleep = TwinKnowledgeEngine.sleepByDay(knowledge, calendar)
        changes.bedtimes = knowledge.bedtimes
        // The mind reads only what the athlete answered.
        let answered = base.mornings.filter { !$0.assumed && !$0.assumedItems.contains("mood") }
        changes.calm = TwinTrends.weekly(answered.filter { $0.stress > 0 }.map { ($0.date, Double(6 - $0.stress)) }, now: now, weeks: 26, calendar: calendar)
        changes.felt = TwinTrends.weekly(base.reflections.compactMap { r in r.feeling.map { (r.date, Double($0)) } }, now: now, weeks: 26, calendar: calendar)
        return TwinChanges.build(changes, calendar: calendar)
    }

    /// A kg record shown in pounds (values only; the record itself stays in kg everywhere else).
    static func inPounds(_ record: PerformanceRecord) -> PerformanceRecord {
        guard record.unit == "kg" else { return record }
        var shown = record
        shown.unit = "lb"
        shown.history = record.history.map { TwinPoint(date: $0.date, value: WeightUnit.lb.value(kg: $0.value), marked: $0.marked) }
        return shown
    }

    /// How hard each session worked the legs (CR-10): the athlete's own
    /// answer for a workout from Health or told, else a logged gym session's
    /// effort when it had leg strength work.
    static func legEfforts(_ athlete: Athlete) -> [KnowledgeInput.RegionEffort] {
        let catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory())
        return athlete.sessions.compactMap { session -> KnowledgeInput.RegionEffort? in
            if let answer = HealthWorkoutInbox.answer(for: session) {
                guard let band = WorkoutTagging.effectiveBands(answer, minutes: session.minutes)[.lower] else { return nil }
                let effort = band == .veryHard ? max(7, answer.rating ?? 7) : band == .solid ? 5 : 2
                return KnowledgeInput.RegionEffort(date: session.startedAt, region: "legs", effort: effort)
            }
            guard let rpe = session.sessionRPE else { return nil }
            let legs = session.sets.contains { set in
                guard let profile = catalogue.item(set.itemSlug)?.planProfile else { return false }
                return profile.isLower && (profile.role == "primary" || profile.role == "secondary")
            }
            return legs ? KnowledgeInput.RegionEffort(date: session.startedAt, region: "legs", effort: rpe) : nil
        }
    }

    /// Sick, travel and exam days of the last four months: they shorten sleep
    /// and lower practice alike, so the sleep comparisons leave them out.
    static func excludedDays(now: Date, calendar: Calendar) -> Set<Date> {
        let today = calendar.startOfDay(for: now)
        var days: Set<Date> = []
        var examWeeks: [Date: Bool] = [:]
        for back in 0..<120 {
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { continue }
            let status = DayStatusStore.status(on: day, calendar: calendar)
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
            // One look per week: the imported calendar is read once per week, not per day.
            let exam = examWeeks[weekStart] ?? ScheduleStore.isExamWeek(weekStart, calendar: calendar)
            examWeeks[weekStart] = exam
            if status == .sick || status == .travel || status == .concussion || exam { days.insert(day) }
        }
        return days
    }

    // MARK: Corrections and the monthly letter

    /// The leg recovery the planner may use: not when the athlete said that
    /// line wasn't right (T13 — never ignore what they told us).
    static func legRecoveryDays(_ athlete: Athlete, now: Date = .now, calendar: Calendar = .current) -> Int? {
        let state = AcademyStore.load()
        guard state.knowledgeHidden?["body.legs"] == nil else { return nil }
        return current(athlete, state: state, now: now, calendar: calendar).legRecoveryDays
    }

    /// What the twin changes in the plan right now, worked out once for
    /// every screen (the Twin page, Home's Body tile): only what the planner
    /// really does — the gym planner's leg rest, the session planner's steers.
    static func planEffects(_ athlete: Athlete, history: GymHistory?, now: Date = .now, calendar: Calendar = .current) -> [TwinPlanEffect] {
        let state = AcademyStore.load()
        let legDays = state.knowledgeHidden?["body.legs"] == nil ? current(athlete, state: state, now: now, calendar: calendar).legRecoveryDays : nil
        let event = AcademyContent.family(forSport: athlete.activeSport?.sportSlug).event
        return TwinPage.effects(legRecoveryDays: legDays, legsReadyIn: legDays == nil ? nil : history?.legsHeldByTwin,
                                steers: TodayEngine.twinSteers(athlete, date: now, calendar: calendar),
                                games: athlete.competitions.map(\.date), event: event, now: now, calendar: calendar)
    }

    /// Lines the athlete hasn't said were wrong.
    static func visible(_ knowledge: TwinKnowledge, state: AcademyState) -> [KnowledgeLine] {
        let hidden = state.knowledgeHidden ?? [:]
        return knowledge.lines.filter { hidden[$0.id] == nil || $0.safety }
    }

    /// "That's not right": the line goes and stays gone (pain lines can't be
    /// hidden — showing it to someone is the safety rule, T9).
    static func hide(_ id: String, now: Date = .now) {
        var state = AcademyStore.load()
        var hidden = state.knowledgeHidden ?? [:]
        hidden[id] = now
        state.knowledgeHidden = hidden
        AcademyStore.save(state)
    }

    /// Bring back every hidden line.
    static func showHidden() {
        var state = AcademyStore.load()
        state.knowledgeHidden = nil
        AcademyStore.save(state)
    }

    /// Notes when lines were first known; returns the updated state. The
    /// very first time, everything already known counts as known from
    /// before — so the first letter doesn't call months of data "new".
    @discardableResult
    static func noteFirstSeen(_ lines: [KnowledgeLine], now: Date = .now) -> AcademyState {
        var state = AcademyStore.load()
        let baseline = state.knowledgeFirstSeen == nil
        var seen = state.knowledgeFirstSeen ?? [:]
        var changed = baseline
        for line in lines where seen[line.id] == nil {
            seen[line.id] = baseline ? .distantPast : now
            changed = true
        }
        if changed {
            state.knowledgeFirstSeen = seen
            AcademyStore.save(state)
        }
        return state
    }

    /// Last month's letter (T15), shown in the first ten days of a month:
    /// what the twin learned that month, what it's still unsure about.
    static func letter(_ knowledge: TwinKnowledge, state: AcademyState, now: Date = .now, calendar: Calendar = .current) -> TwinLetter? {
        guard calendar.component(.day, from: now) <= 10,
              let thisMonth = calendar.dateInterval(of: .month, for: now),
              let last = calendar.dateInterval(of: .month, for: thisMonth.start.addingTimeInterval(-1)) else { return nil }
        let monthKey = DayKey.of(last.start, calendar: calendar).prefix(7)
        guard state.letterClosed != String(monthKey) else { return nil }
        let seen = state.knowledgeFirstSeen ?? [:]
        let learned = visible(knowledge, state: state).filter { seen[$0.id].map { last.contains($0) } ?? false }
        guard !learned.isEmpty || !knowledge.learning.isEmpty else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMMM"
        return TwinLetter(month: String(monthKey), monthName: formatter.string(from: last.start),
                          learned: learned, unsure: Array(knowledge.learning.prefix(3)))
    }

    /// The first week's letter (first-two-weeks plan): from day 7 to day 13,
    /// what the week held and what the twin already knows or is close to.
    static func weekOneLetter(_ knowledge: TwinKnowledge, state: AcademyState, athlete: Athlete,
                              now: Date = .now, calendar: Calendar = .current) -> TwinLetter? {
        let start = calendar.startOfDay(for: athlete.createdAt)
        let days = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: now)).day ?? 0
        guard (7...13).contains(days), state.letterClosed != "week1",
              let weekEnd = calendar.date(byAdding: .day, value: 7, to: start) else { return nil }
        let inWeek = { (date: Date) in date >= start && date < weekEnd }
        let checkIns = athlete.checkIns.filter { inWeek($0.date) }.count
        let workouts = athlete.sessions.filter { inWeek($0.startedAt) }.count
        let practices = PracticeLogStore.logs.compactMap { TwinInputBuilder.day($0.day, calendar: calendar) }.filter(inWeek).count
        let games = athlete.competitions.filter { inWeek($0.date) && $0.date < now }.count
        var parts = [countedNoun(checkIns, "check-in"), countedNoun(workouts, "workout")]
        if practices > 0 { parts.append(countedNoun(practices, "practice")) }
        if games > 0 { parts.append(countedNoun(games, "competition")) }
        let summary = "Your first week: " + PlanExplanation.list(parts) + "."
        let learned = visible(knowledge, state: state)
        return TwinLetter(month: "week1", monthName: "Your first week", learned: Array(learned.prefix(3)),
                          unsure: Array(TwinPage.stillLearning(knowledge.learning, limit: 3)), summary: summary)
    }

    static func closeLetter(_ month: String) {
        var state = AcademyStore.load()
        state.letterClosed = month
        AcademyStore.save(state)
    }
}

struct TwinLetter: Equatable {
    let month: String
    let monthName: String
    let learned: [KnowledgeLine]
    let unsure: [LearningItem]
    /// The first week's letter: what the week held, in counts.
    var summary: String? = nil
}
