import SwiftData
import SwiftUI

extension DailyLoop {
    /// Today's readiness for this athlete: the morning check-in (against
    /// their own normal after a week), reported pain and last night's
    /// reflection. Nil before anything is known.
    @MainActor
    static func today(_ athlete: Athlete, now: Date = .now) -> (level: TodayReadiness, reason: String)? {
        let checkIn = AthleteStats.todaysCheckIn(athlete)
        let answers = checkIn.map {
            MorningAnswers(sleepQuality: $0.sleepQuality, sleepHours: $0.sleepHours, energy: $0.energy, soreness: $0.soreness, stress: $0.stress)
        }
        return readiness(answers: answers, personalBand: checkIn?.readinessBand, pain: PainStore.report(on: now),
                         yesterday: MindsetStore.yesterdaySignal(now: now),
                         painFollowUp: PainFollowUp.pending(reports: PainStore.all(), resolvedDays: PainFollowUp.resolvedDays(), today: now),
                         wearable: WearableLoad.reason(ExternalWorkoutStore.recent, now: now,
                                                       age: PlanGenerator.ageInYears(birthDate: athlete.birthDate, now: now),
                                                       practiceToday: PracticeSchedule.hasPractice(on: now) ? PracticeSchedule.time(on: now) : nil),
                         measuredSleep: MeasuredSleepStore.recent(now: now))
    }

    /// How today's training is adjusted (nil: as planned).
    @MainActor
    static func todayBand(_ athlete: Athlete) -> ReadinessBand? {
        guard let level = today(athlete)?.level, level > .normal else { return nil }
        return level.band
    }
}

/// The morning check-in (V3): about thirty seconds, one question at a time,
/// one tap each — what's on today, sleep, energy, soreness, pain, mood —
/// then today's readiness in words. Checking in again the same day edits
/// the day's answers (one check-in per day).
struct CheckInSheet: View {
    let athlete: Athlete

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    enum Step: Hashable { case loading, summary, context(Int), today, sleepHours, sleepQuality, energy, soreness, pain, painDetail, illness, whatsDifferent, mood, result }

    /// "What's different this morning?" (easier check-ins, 2026-11-28): with a
    /// usual to stand on, only what changed is asked; the rest is saved as the
    /// usual and marked so (`OneTapCheckIns.setItems`).
    enum Different: String, CaseIterable, Identifiable {
        case sleep, energy, soreness, mood, today
        var id: String { rawValue }
        var title: String {
            switch self {
            case .sleep: "Sleep"
            case .energy: "Energy"
            case .soreness: "Soreness"
            case .mood: "Mood or stress"
            case .today: "Today's plan"
            }
        }
    }
    /// The athlete's usual answers (median of the last 14 days' answered check-ins; nil: not enough yet).
    private let usual: (sleepQuality: Int, energy: Int, soreness: Int, stress: Int)?
    @State private var different: Set<Different> = []
    /// Items the athlete answered this morning (the others are their usual in quick mode).
    @State private var answeredItems: Set<String> = []
    private var quickMode: Bool { usual != nil }
    /// Either heart sign: energy is always asked (T12), never assumed.
    private var heartSign: Bool { (heart?.signs ?? 0) > 0 }

    @State private var step: Step = .loading
    @State private var sleepHours: CheckInOption?
    @State private var sleepQuality: CheckInOption?
    @State private var energy: CheckInOption?
    @State private var soreness: CheckInOption?
    @State private var hasPain: Bool?
    @State private var painAreas: Set<PainArea> = []
    @State private var painLevel: PainLevel?
    @State private var mood: CheckInOption?
    /// Ill or under a new restriction (yes / no / not sure).
    @State private var illness: IllnessAnswer? = IllnessStore.answer()
    /// "What's on today?": the athlete decides; starts from what the schedule says.
    @State private var dayAnswer: DayAnswer
    /// Hours slept from Apple Health, when connected: pre-selects the answer.
    @State private var healthHours: Double?
    /// Where `healthHours` came from, named in the sleep question's hint.
    /// Recovery signals from a watch or band, against the athlete's normal.
    @State private var energyFromWatch = false
    /// Resting heart rate read the careful way (two nights, own usual; `HeartSignals`).
    @State private var heart: HeartMorning?
    /// Confirmed on the summary with pain: ask where, then save.
    @State private var saveAfterPain = false
    /// The summary exists: the step-by-step flow can go back to it.
    @State private var hasSummary = false
    /// Apple Health filled in sleep or energy (the summary shows where from).
    @State private var fromWatch = false
    @State private var canConnectHealth = false
    @State private var dayStatus = DayStatusStore.status()
    @State private var showingSafety = false
    @State private var saveCount = 0
    /// Which way the last step went: Back slides in from the left.
    @State private var forward = true
    /// Follow-ups on what the athlete told ATHLE ("You said your legs were
    /// very tired. How do they feel this morning?"): only what can change today's plan.
    @State private var contextQuestions: [ContextQuestion] = AthleteContextStore.questions()
    @State private var contextAnswers: [UUID: ContextQuestion.Answer] = [:]

    init(athlete: Athlete) {
        self.athlete = athlete
        // A one-tap morning saved the athlete's usual, not answers: reopened,
        // the felt questions start empty (saving would turn the usual into answers).
        usual = QuickCheckIn.usual(athlete)
        let existing = OneTapCheckIns.isWholeDay(.now) ? nil : AthleteStats.todaysCheckIn(athlete)
        // Reopened: what was answered this morning stays answered; what was left as
        // the usual starts empty (never shown as if it were an answer).
        let assumedToday = existing == nil ? [] : OneTapCheckIns.items(on: .now)
        _answeredItems = State(initialValue: existing == nil ? [] : Set(OneTapCheckIns.itemNames).subtracting(assumedToday))
        func kept(_ item: String, _ value: Int?) -> Double? { assumedToday.contains(item) ? nil : value.map(Double.init) }
        _sleepHours = State(initialValue: CheckInOptions.nearest(existing?.sleepHours, in: CheckInOptions.sleepHours))
        _sleepQuality = State(initialValue: CheckInOptions.nearest(kept("sleepQuality", existing?.sleepQuality), in: CheckInOptions.sleepQuality))
        _energy = State(initialValue: CheckInOptions.nearest(kept("energy", existing?.energy), in: CheckInOptions.energy))
        _soreness = State(initialValue: CheckInOptions.nearest(kept("soreness", existing?.soreness), in: CheckInOptions.soreness))
        _mood = State(initialValue: CheckInOptions.nearest(kept("mood", existing?.stress), in: CheckInOptions.mood))
        let pain = PainStore.report()
        _hasPain = State(initialValue: existing == nil && pain == nil ? nil : pain != nil)
        _painAreas = State(initialValue: Set(pain?.areas ?? []))
        _painLevel = State(initialValue: pain?.level)
        _dayAnswer = State(initialValue: DayChoicePicker.startingAnswer(
            practiceToday: PracticeSchedule.hasPractice(on: .now),
            gameToday: athlete.competitions.contains { Calendar.current.isDateInToday($0.date) }))
    }

    private var steps: [Step] {
        if quickMode {
            // Safety first and always asked, then only what's different.
            var steps = contextQuestions.indices.map { Step.context($0) } + [.pain] + (hasPain == true ? [.painDetail] : []) + [.illness, .whatsDifferent]
            if different.contains(.today) { steps.append(.today) }
            if different.contains(.sleep) {
                if healthHours == nil { steps.append(.sleepHours) }
                steps.append(.sleepQuality)
            }
            if different.contains(.energy) || heartSign { steps.append(.energy) }
            if different.contains(.soreness), !legsAsked { steps.append(.soreness) }
            if different.contains(.mood) { steps.append(.mood) }
            return steps
        }
        // A legs follow-up already says how sore the athlete is: no second question about it.
        return contextQuestions.indices.map { Step.context($0) } + [.today, .sleepHours, .sleepQuality, .energy]
            + (legsAsked ? [] : [.soreness]) + [.pain] + (hasPain == true ? [.painDetail] : []) + [.illness, .mood]
    }

    /// A follow-up covers the legs, so its answer stands in for "How sore are you?".
    private var legsAsked: Bool { contextQuestions.contains { $0.covers.contains(.lower) } }

    private var contextAnswered: Bool { contextQuestions.allSatisfy { contextAnswers[$0.id] != nil } }

    private func answerContext(_ question: ContextQuestion, _ answer: ContextQuestion.Answer) {
        contextAnswers[question.id] = answer
        if question.covers.contains(.lower) {
            // The most tired legs answer sets soreness.
            let values = contextQuestions.filter { $0.covers.contains(.lower) }.compactMap { contextAnswers[$0.id] }
                .map { AthleteContext.soreness(for: $0) }
            soreness = CheckInOptions.nearest(Double(values.max() ?? 1), in: CheckInOptions.soreness)
        }
    }

    private var progress: Double {
        guard let index = steps.firstIndex(of: step) else { return 1 }
        return Double(index) / Double(steps.count)
    }

    var body: some View {
        ZStack {
            page
                .questionFlowPage(step)
                .id(step)
                .transition(.asymmetric(insertion: .moving(.move(edge: forward ? .trailing : .leading).combined(with: .opacity)), removal: .opacity))
        }
        // Only the question moves between steps; the bar and the button stay where they are.
        .questionFlowHost(step)
        .sensoryFeedback(trigger: saveCount) { _, _ in hasPain == true ? Haptics.attention : Haptics.done }
        .task {
            canConnectHealth = await HealthKitManager.shared.needsAuthorization()
            await loadHealth()
            // With a watch or band's data, or an earlier check-in to start
            // from: one screen to confirm or edit. The very first check-in
            // goes step by step (and the summary keeps that one tap away).
            fromWatch = healthHours != nil || energyFromWatch
            // One question at a time (easier check-ins): the long summary page is gone.
            hasSummary = false
            withAnimation(.easeInOut(duration: 0.2)) { step = steps.first ?? .today }
        }
        .sheet(isPresented: $showingSafety) { SafetyCenterView() }
    }

    @ViewBuilder
    private var page: some View {
        switch step {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .appScreen()
        case .summary:
            summaryPage
        case .context(let index):
            contextPage(index)
        case .today:
            QuestionPage(progress: progress, question: "What's on today?", hint: todayHint,
                         buttonTitle: "Next", buttonEnabled: !dayAnswer.choices.isEmpty,
                         onClose: { dismiss() }, onBack: todayBack, onButton: { next(from: .today) }, tone: .body) {
                DayChoicePicker(answer: $dayAnswer, gameWord: gameWord)
            }
        case .sleepHours:
            question("How long did you sleep?", hint: healthHours.map { tr("Apple Health: \(SleepMath.label($0))") },
                     options: CheckInOptions.sleepHours, selection: $sleepHours) {
                if canConnectHealth {
                    Button {
                        Task {
                            _ = await HealthKitManager.shared.requestAuthorization()
                            canConnectHealth = false
                            await loadHealth()
                        }
                    } label: {
                        Label("Fill in from Apple Health", systemImage: "heart")
                    }
                    // V9: a small glass action, not bare text.
                    .buttonStyle(.quiet)
                }
            }
        case .sleepQuality:
            question("How well did you sleep?", options: CheckInOptions.sleepQuality, selection: $sleepQuality,
                     usual: usual.map { $0.sleepQuality }, item: "sleepQuality")
        case .energy:
            question("How is your energy?", hint: heart?.note, options: CheckInOptions.energy, selection: $energy,
                     usual: usual.map { $0.energy }, item: "energy")
        case .soreness:
            question("How sore are you?", hint: "Normal muscle soreness from training.", options: CheckInOptions.soreness, selection: $soreness,
                     usual: usual.map { $0.soreness }, item: "soreness")
        case .whatsDifferent:
            whatsDifferentPage
        case .pain:
            QuestionPage(progress: progress, question: "Any pain or discomfort?", hint: "Something that hurts — not normal soreness.",
                         buttonTitle: hasPain == nil ? nil : "Next", onClose: { dismiss() }, onBack: steps.first == .pain ? nil : { back() },
                         onButton: { next(from: .pain) },
                         tone: .body) {
                // One answer from a few: a column of answer rows, like every scale in the check-in.
                AnswerList([false, true], title: { (answer: Bool) -> String in answer ? "Yes" : "No" },
                           isSelected: { (answer: Bool) -> Bool in answer == hasPain }) { (answer: Bool) in
                    hasPain = answer
                    if !answer {
                        painAreas = []
                        painLevel = nil
                    }
                    advance(from: .pain)
                }
            }
        case .painDetail:
            QuestionPage(progress: progress, question: "Where does it hurt?", hint: "Tap every place, then how much.",
                         buttonEnabled: !painAreas.isEmpty && painLevel != nil,
                         onClose: { dismiss() }, onBack: { back() }, onButton: { next(from: .painDetail) }) {
                ChoiceGrid(PainArea.allCases, title: { (area: PainArea) -> String in area.title },
                           isSelected: { (area: PainArea) -> Bool in painAreas.contains(area) }) { (area: PainArea) in
                    if painAreas.contains(area) { painAreas.remove(area) } else { painAreas.insert(area) }
                }
                QuestionSubtitle("How much?")
                ChoiceGrid(PainLevel.allCases, title: { (level: PainLevel) -> String in level.title },
                           isSelected: { (level: PainLevel) -> Bool in level == painLevel }) { (level: PainLevel) in painLevel = level }
                if painAreas.contains(.head) {
                    HeadKnockNote()
                }
            }
        case .illness:
            QuestionPage(progress: progress, question: "Are you ill, or told to hold back?",
                         hint: "By a doctor, athletic trainer or coach. Not sure is a fine answer.",
                         buttonTitle: illness == nil ? nil : "Next", onClose: { dismiss() }, onBack: { back() }, onButton: { next(from: .illness) },
                         tone: .body) {
                AnswerList(IllnessAnswer.allCases, title: { (answer: IllnessAnswer) -> String in answer.title },
                           isSelected: { (answer: IllnessAnswer) -> Bool in answer == illness }) { (answer: IllnessAnswer) in
                    illness = answer
                    advance(from: .illness)
                }
            }
        case .mood:
            question("How do you feel today?", hint: "Mood and stress — school, home, anything.", options: CheckInOptions.mood, selection: $mood,
                     usual: usual.map { $0.stress }, item: "mood")
        case .result:
            resultPage
        }
    }

    @ViewBuilder
    private func contextPage(_ index: Int) -> some View {
        if contextQuestions.indices.contains(index) {
            let question = contextQuestions[index]
            let current = Step.context(index)
            let chosen = contextAnswers[question.id]
            let backAction: (() -> Void)? = hasSummary || index > 0 ? { back() } : nil
            QuestionPage(progress: progress, question: question.question,
                         hint: [question.eyebrow, question.context].compactMap { $0 }.joined(separator: " · "),
                         buttonTitle: chosen == nil ? nil : "Next", onClose: { dismiss() },
                         onBack: backAction, onButton: { next(from: current) }, tone: .body) {
                AnswerList(question.options.map(\.answer), title: { (answer: ContextQuestion.Answer) -> String in
                    question.options.first { $0.answer == answer }?.title ?? ""
                }, isSelected: { (answer: ContextQuestion.Answer) -> Bool in answer == chosen }) { (answer: ContextQuestion.Answer) in
                    answerContext(question, answer)
                    if answer != .worse { advance(from: current) }
                }
                if chosen == .worse {
                    // Worse can mean pain: the next questions ask, and pain is never trained through.
                    Text("If it hurts rather than feels tired, say yes when it asks about pain.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// The follow-ups on the summary page: the question, its context, the answers as chips.
    @ViewBuilder
    private var contextSummary: some View {
        ForEach(contextQuestions) { question in
            VStack(alignment: .leading, spacing: Space.xs) {
                if let context = question.context {
                    Text("\(question.eyebrow) · \(context)")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(question.question).font(.headline).foregroundStyle(AppTheme.ink)
                WrapLayout(spacing: Space.xs) {
                    ForEach(question.options, id: \.self) { option in
                        Button { answerContext(question, option.answer) } label: {
                            Chip(option.title, isSelected: contextAnswers[question.id] == option.answer)
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
        }
    }

    private var gameWord: String {
        AcademyContent.family(forSport: athlete.activeSport?.sportSlug).tokens["Event"] ?? "Game"
    }

    private var todayHint: String {
        DayChoicePicker.scheduleHint(practiceToday: PracticeSchedule.hasPractice(on: .now), practiceTime: PracticeSchedule.time(on: .now),
                                     game: athlete.competitions.first(where: { Calendar.current.isDateInToday($0.date) })?.date,
                                     gameWord: gameWord)
    }

    /// The first question goes back to the summary when there is one.
    private var todayBack: (() -> Void)? {
        guard steps.first != .today else { return nil }
        return { back() }
    }

    private func question(
        _ text: String, hint: String? = nil, options: [CheckInOption], selection: Binding<CheckInOption?>,
        usual: Int? = nil, item: String? = nil
    ) -> some View {
        question(text, hint: hint, options: options, selection: selection, usual: usual, item: item) { EmptyView() }
    }

    private func question<Extra: View>(
        _ text: String, hint: String? = nil, options: [CheckInOption], selection: Binding<CheckInOption?>,
        usual: Int? = nil, item: String? = nil, @ViewBuilder extra: () -> Extra
    ) -> some View {
        let current = step
        let backAction: (() -> Void)? = current == steps.first ? nil : { back() }
        let buttonTitle: String? = selection.wrappedValue == nil ? nil : (current == steps.last ? "Save" : "Next")
        // The usual as a marker, never preselected (preloaded answers get confirmed without a look).
        let marker = quickMode ? usual.flatMap { CheckInOptions.nearest(Double($0), in: options) } : nil
        return QuestionPage(progress: progress, question: text, hint: hint, buttonTitle: buttonTitle,
                            onClose: { dismiss() }, onBack: backAction, onButton: {
                                // Confirming what's shown with Next is an answer too.
                                if let item, selection.wrappedValue != nil { answeredItems.insert(item) }
                                next(from: current)
                            }, tone: .body) {
            ScaleList(options: options, selected: selection.wrappedValue, usual: marker) { option in
                selection.wrappedValue = option
                if let item { answeredItems.insert(item) }
                advance(from: current)
            }
            extra()
        }
    }

    /// "What's different this morning?" — tap what changed; the rest is your usual.
    private var whatsDifferentPage: some View {
        QuestionPage(progress: progress, question: "What's different this morning?",
                     hint: "Tap what changed. Everything else stays as your usual.",
                     buttonTitle: different.isEmpty && !heartSign ? "Nothing else — save" : "Next",
                     onClose: { dismiss() }, onBack: { back() }, onButton: { next(from: .whatsDifferent) }, tone: .body) {
            ChoiceGrid(Different.allCases.filter { !($0 == .soreness && legsAsked) },
                       title: { (item: Different) -> String in item.title },
                       isSelected: { (item: Different) -> Bool in different.contains(item) || (item == .energy && heartSign) }) { (item: Different) in
                if different.contains(item) { different.remove(item) } else { different.insert(item) }
            }
            if heartSign {
                Text("Energy is asked today — your heart was a little off its usual.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Moving through

    /// After a tap: a moment to see the choice, then the next question.
    private func advance(from current: Step) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(220))
            next(from: current)
        }
    }

    private func next(from current: Step) {
        forward = true
        if current == .painDetail, saveAfterPain, step == .painDetail {
            save()
            return
        }
        guard step == current, let index = steps.firstIndex(of: current) else { return }
        if index + 1 < steps.count {
            forward = true; withAnimation(.easeInOut(duration: 0.25)) { step = steps[index + 1] }
        } else {
            save()
        }
    }

    private func back() {
        forward = false
        if hasSummary, step == steps.first || step == .today || step == .sleepHours || (saveAfterPain && step == .painDetail) {
            saveAfterPain = false
            withAnimation(.easeInOut(duration: 0.2)) { step = .summary }
            return
        }
        guard let index = steps.firstIndex(of: step), index > 0 else { return }
        withAnimation(.easeInOut(duration: 0.2)) { step = steps[index - 1] }
    }

    private func loadHealth() async {
        healthHours = await HealthKitManager.shared.sleepHours()
        if let healthHours { MeasuredSleepStore.save(healthHours) }
        // The heart, read one way everywhere (`HeartSignals`): one device, two
        // nights, the athlete's own 28-night usual.
        await HeartStore.refresh()
        heart = HeartStore.morning()
        if sleepHours == nil, let healthHours {
            sleepHours = CheckInOptions.nearest(healthHours, in: CheckInOptions.sleepHours)
        }
        // How well you slept isn't how long (research: separate signals): it
        // starts as the last answer, never worked out from hours.
        if sleepQuality == nil, !quickMode, let last = lastCheckIn {
            sleepQuality = CheckInOptions.nearest(Double(last.sleepQuality), in: CheckInOptions.sleepQuality)
        }
        // One morning is noise (research T3): energy is guessed from the heart
        // only against 14+ nights of the athlete's own usual, and never when
        // it has been raised two nights — then the athlete is asked (T12).
        if let heart, let level = HeartSignals.energyPrefill(heart) {
            energyFromWatch = true
            // Step by step only: with a usual, energy shows the usual as a marker, never a guess preselected.
            if energy == nil, !quickMode { energy = CheckInOptions.nearest(Double(level), in: CheckInOptions.energy) }
        }
        // What can't be measured starts as yesterday's answer (the summary says so).
        // Step by step (no usual yet) starts from yesterday; with a usual, nothing
        // is preselected — the usual shows as a marker on each scale.
        if let last = lastCheckIn, !quickMode {
            if soreness == nil { soreness = CheckInOptions.nearest(Double(last.soreness), in: CheckInOptions.soreness) }
            if mood == nil { mood = CheckInOptions.nearest(Double(last.stress), in: CheckInOptions.mood) }
        }
    }

    /// The most recent check-in before today the athlete answered (a one-tap
    /// day only repeats their usual).
    private var lastCheckIn: CheckIn? {
        let today = Calendar.current.startOfDay(for: .now)
        return athlete.checkIns.filter { $0.date < today && !OneTapCheckIns.contains($0.date) }.max { $0.date < $1.date }
    }

    // MARK: Summary (a watch or band filled it in)

    private var energyDetail: String? {
        guard let heart, let usual = heart.usual, let latest = heart.lastTwo.last else { return nil }
        return tr("Resting heart rate \(Int(latest.rounded())) (usually \(Int(usual.rounded())))")
    }

    private var summaryPage: some View {
        QuestionPage(progress: 0, question: "Your morning",
                     hint: fromWatch ? "Filled in from Apple Health. Confirm, or change anything." : "Tap what's true this morning, then confirm.",
                     buttonTitle: "Confirm", buttonEnabled: sleepQuality != nil && energy != nil && soreness != nil && mood != nil && hasPain != nil && illness != nil
                        && !dayAnswer.choices.isEmpty && contextAnswered,
                     onClose: { dismiss() }, onButton: { confirm() }, tone: .body) {
            contextSummary
            if !fromWatch {
                // Nothing measured: this morning's sleep and energy as taps, right here.
                compactRow("Sleep", hint: nil, CheckInOptions.sleepHours, selection: $sleepHours)
                compactRow("Sleep quality", hint: lastCheckIn == nil ? nil : "like yesterday — tap to change", CheckInOptions.sleepQuality, selection: $sleepQuality)
                if let note = heart?.note { heartNote(note) }
                compactRow("Energy", hint: nil, CheckInOptions.energy, selection: $energy)
            } else {
            if let note = heart?.note { heartNote(note) }
            VStack(spacing: 0) {
                Button { edit(from: .sleepHours) } label: {
                    ListRow(systemImage: "moon", color: AppTheme.secondaryText,
                            title: healthHours.map { tr("Sleep · \(SleepMath.label($0))") } ?? "Sleep · not recorded",
                            detail: sleepQuality.map { tr("Quality: \($0.title.lowercased())") + (lastCheckIn == nil ? "" : " · like yesterday") } ?? "Tap to answer") { editMark }
                }
                .buttonStyle(.pressable)
                // The divider starts at the text: ListRow's 28 pt glyph column + its 14 pt gap.
                Rectangle().fill(AppTheme.hairline).frame(height: 1).padding(.leading, 28 + Space.m)
                Button { edit(from: .energy) } label: {
                    ListRow(systemImage: "bolt", color: AppTheme.secondaryText,
                            title: energy.map { tr("Energy · \($0.title)") } ?? "Energy",
                            detail: heart?.note != nil ? "Tap to answer" : (energyFromWatch ? energyDetail : "Tap to answer")) { editMark }
                }
                .buttonStyle(.pressable)
            }
            .cardStyle(padding: Layout.tile)
            }
            compactRow("Soreness", hint: legsAsked && contextAnswered ? "from your answer above" : lastCheckIn == nil ? nil : "like yesterday — tap to change",
                       CheckInOptions.soreness, selection: $soreness)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Any pain or discomfort?").font(.headline).foregroundStyle(AppTheme.ink)
                WrapLayout(spacing: Space.xs) {
                    ForEach([false, true], id: \.self) { answer in
                        Button {
                            hasPain = answer
                            if !answer { painAreas = []; painLevel = nil }
                        } label: { Chip(answer ? "Yes" : "No", isSelected: hasPain == answer) }
                        .buttonStyle(.pressable)
                    }
                }
            }
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Ill, or told to hold back?").font(.headline).foregroundStyle(AppTheme.ink)
                WrapLayout(spacing: Space.xs) {
                    ForEach(IllnessAnswer.allCases, id: \.self) { answer in
                        Button { illness = answer } label: { Chip(answer.title, isSelected: illness == answer) }
                            .buttonStyle(.pressable)
                    }
                }
            }
            compactRow("Mood", hint: lastCheckIn == nil ? nil : "like yesterday — tap to change", CheckInOptions.mood, selection: $mood)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("What's on today?").font(.headline).foregroundStyle(AppTheme.ink)
                WrapLayout(spacing: Space.xs) {
                    ForEach(DayChoice.order) { choice in
                        Button { dayAnswer = dayAnswer.toggling(choice) } label: {
                            Chip(choice == .game ? gameWord : choice.title, isSelected: dayAnswer.choices.contains(choice))
                        }
                        .buttonStyle(.pressable)
                    }
                }
                if dayAnswer.choices.contains(.practice) {
                    WrapLayout(spacing: Space.xs) {
                        ForEach(PracticeIntensity.choices, id: \.self) { level in
                            Button { dayAnswer = DayAnswer(choices: dayAnswer.choices, practice: level) } label: {
                                Chip(tr("Practice: \(level.choiceTitle.lowercased())"), isSelected: dayAnswer.practice == level)
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                }
            }
            Button("Edit step by step") { edit(from: .today) }
                .buttonStyle(.quiet)
                .frame(maxWidth: .infinity)
        }
    }

    private var editMark: some View {
        Text("Edit")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(AppTheme.secondaryText)
    }

    /// The heart's two signs, said where the athlete answers how they feel:
    /// a sentence to read, not fine print next to a title.
    private func heartNote(_ note: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Image(systemName: "heart.fill")
                .font(.subheadline)
                .foregroundStyle(AuraTone.body.mark)
                .accessibilityHidden(true)
            Text(note)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Layout.tile)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface()
    }

    private func compactRow(_ title: String, hint: String?, _ options: [CheckInOption], selection: Binding<CheckInOption?>) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                Text(title).font(.headline).foregroundStyle(AppTheme.ink)
                if let hint {
                    Text(hint).font(.caption).foregroundStyle(AppTheme.secondaryText)
                }
            }
            WrapLayout(spacing: Space.xs) {
                ForEach(options, id: \.self) { option in
                    Button { selection.wrappedValue = option } label: {
                        Chip(option.title, isSelected: selection.wrappedValue == option)
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
    }

    private func edit(from start: Step) {
        saveAfterPain = false
        forward = true; withAnimation(.easeInOut(duration: 0.25)) { step = start }
    }

    /// Confirm: saves straight away — or first asks where it hurts.
    private func confirm() {
        if hasPain == true {
            saveAfterPain = true
            forward = true; withAnimation(.easeInOut(duration: 0.25)) { step = .painDetail }
        } else {
            save()
        }
    }

    private func save() {
        // "Something's different": what wasn't opened is the athlete's usual, marked so.
        var assumed: Set<String> = []
        var quality = sleepQuality, felt = energy, sore = soreness, feeling = mood
        if quickMode, let usual {
            if !answeredItems.contains("sleepQuality") {
                assumed.insert("sleepQuality")
                quality = quality ?? CheckInOptions.nearest(Double(usual.sleepQuality), in: CheckInOptions.sleepQuality)
            }
            if !answeredItems.contains("energy") {
                assumed.insert("energy")
                felt = felt ?? CheckInOptions.nearest(Double(usual.energy), in: CheckInOptions.energy)
            }
            if !answeredItems.contains("soreness"), !(legsAsked && contextAnswered) {
                assumed.insert("soreness")
                sore = sore ?? CheckInOptions.nearest(Double(usual.soreness), in: CheckInOptions.soreness)
            }
            if !answeredItems.contains("mood") {
                assumed.insert("mood")
                feeling = feeling ?? CheckInOptions.nearest(Double(usual.stress), in: CheckInOptions.mood)
            }
        }
        guard let sleepQuality = quality, let energy = felt, let soreness = sore, let mood = feeling else { return }
        OneTapCheckIns.setItems(assumed, on: .now)
        ReminderScheduler.markDone(checkIn: true)
        let twinBefore = TwinPulse.before(athlete)
        let day = DayKey.of(.now)
        // The follow-ups: back to normal closes them; anything else keeps them open for tomorrow.
        for question in contextQuestions {
            if let answer = contextAnswers[question.id] { AthleteContextStore.answer(answer, to: question) }
        }
        // The athlete's word on today wins over the schedule (and sets the
        // day's practice override only when it differs from it).
        DayChoiceStore.set(dayAnswer)
        // The exact hours from Apple Health when the answer agrees with them.
        let hours = healthHours.flatMap { CheckInOptions.nearest($0, in: CheckInOptions.sleepHours) == sleepHours ? $0 : nil }
            ?? sleepHours.flatMap { $0.value > 0 ? $0.value : nil }
        OneTapCheckIns.set(false, on: .now)
        _ = try? CheckInStore(modelContext: modelContext).submit(
            athlete: athlete, sleepQuality: sleepQuality.scale, sleepHours: hours,
            soreness: soreness.scale, energy: energy.scale, stress: mood.scale
        )
        let areas = PainArea.allCases.filter { painAreas.contains($0) }
        let hadPain = PainStore.report() != nil
        PainStore.set(hasPain == true && !areas.isEmpty ? PainReport(day: day, areas: areas, level: painLevel ?? .little) : nil)
        if hasPain == true, !areas.isEmpty {
            HealthShare.send(kind: "pain", areas: areas, level: painLevel ?? .little)
        } else if hadPain {
            HealthShare.send(kind: "painGone")
        }
        IllnessStore.set(illness)
        // "No pain" today: a pain reported on an earlier day is gone.
        if hasPain == false { PainFollowUp.markResolved() }
        // Pain has its own path and words: no twin line next to it.
        if hasPain != true { TwinPulse.after(athlete, before: twinBefore, input: .checkIn) }
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
        saveCount += 1
        forward = true; withAnimation(.easeInOut(duration: 0.25)) { step = .result }
    }

    // MARK: Result

    private var resultPage: some View {
        QuestionPage(progress: 1, question: "Today's readiness", buttonTitle: "Done", onClose: { dismiss() },
                     onButton: { dismiss() }, tone: .body) {
            if let readiness = DailyLoop.today(athlete) {
                ReadinessBlock(level: readiness.level, reason: readiness.reason)
            }
            // What the rules decided (illness, a game tomorrow…), in words.
            let planning = PlanningRules.today(athlete, sessions: athlete.sessions)
            if planning.decision > .modifyOptionalWork, let explanation = planning.explanation {
                Label(explanation, systemImage: "hand.raised")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let pain = PainStore.report() {
                PainNote(report: pain, paused: dayStatus == .concussion, onPause: {
                    DayStatusStore.set(.concussion, days: nil)
                    HealthShare.send(kind: "paused")
                    dayStatus = .concussion
                }, onSafety: { showingSafety = true })
            }
        }
    }
}

/// Today's readiness in words — never a score. V8: the word big on a blue
/// (body) card with the aura behind it, the three-step scale, the reason.
struct ReadinessBlock: View {
    let level: TodayReadiness
    let reason: String

    var body: some View {
        AuraCard(.body, focus: UnitPoint(x: 0.25, y: 0.3), radius: 200) {
            VStack(alignment: .leading, spacing: Space.m) {
                Text(level.title)
                    // V9: the big word is light, like the app's big figures.
                    .font(.system(size: 44, weight: .light))
                    .tracking(-1)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                ReadinessScale(level: level)
                Text(reason)
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Decided before you look (owner, 2026-11-27)

/// The plan is already made from the calendar, the watch and what the
/// athlete told ATHLE; the morning check-in can be one tap: "feeling
/// like my usual self, no pain, not sick". That answer is saved as the
/// athlete's own usual (the middle of their last two weeks), never as an
/// invented "good" day. Only offered when nothing needs asking: no open
/// follow-up, no pain still open, a normal day, and a few check-ins to know
/// what "usual" is.
@MainActor
enum QuickCheckIn {
    static func isOffered(_ athlete: Athlete, now: Date = .now) -> Bool {
        DayStatusStore.status() == .active
            && PainStore.report() == nil
            && AthleteContextStore.questions().isEmpty
            // Any body sign (resting HR, HRV, breathing; temperature only with another): ask, don't assume "normal".
            && HeartStore.morning(now: now).signs == 0
            && usual(athlete, now: now) != nil
    }

    /// The middle answer of the last 14 days' answered check-ins, per question
    /// (at least 3). One-tap days don't count: they'd repeat the median forever.
    static func usual(_ athlete: Athlete, now: Date = .now) -> (sleepQuality: Int, energy: Int, soreness: Int, stress: Int)? {
        let since = Calendar.current.date(byAdding: .day, value: -14, to: Calendar.current.startOfDay(for: now)) ?? now
        // Answered days only (a whole one-tap day repeats the usual); per item, the
        // values the athlete gave — "Something's different" days still count for
        // what they answered, so the usual never fades out.
        let recent = athlete.checkIns.filter {
            $0.date >= since && !Calendar.current.isDate($0.date, inSameDayAs: now) && !OneTapCheckIns.isWholeDay($0.date)
        }
        guard recent.count >= 3 else { return nil }
        func middle(_ item: String, _ value: (CheckIn) -> Int) -> Int {
            let said = recent.filter { !OneTapCheckIns.items(on: $0.date).contains(item) }.map(value)
            let values = (said.count >= 3 ? said : recent.map(value)).sorted()
            return values[values.count / 2]
        }
        return (middle("sleepQuality") { $0.sleepQuality }, middle("energy") { $0.energy },
                middle("soreness") { $0.soreness }, middle("mood") { $0.stress })
    }

    /// Saves "usual, no pain, not sick" with last night's measured sleep when the watch has it.
    static func save(_ athlete: Athlete, context: ModelContext) {
        guard let values = usual(athlete) else { return }
        ReminderScheduler.markDone(checkIn: true)
        let twinBefore = TwinPulse.before(athlete)
        OneTapCheckIns.set(true, on: .now)
        _ = try? CheckInStore(modelContext: context).submit(
            athlete: athlete, sleepQuality: values.sleepQuality, sleepHours: MeasuredSleepStore.recent()?.lastNight,
            soreness: values.soreness, energy: values.energy, stress: values.stress
        )
        IllnessStore.set(.no)
        PainFollowUp.markResolved()
        TwinPulse.after(athlete, before: twinBefore, input: .checkIn)
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
    }
}



/// An ordered scale as one column of full-width rows (easier check-ins: in
/// thumb reach, read top to bottom, low to high). Each row shows where it sits
/// on the scale (small level bars, in ink); the pick gets the brighter plate and
/// the check puck. The usual shows as a small marker, never as a preselected
/// answer. An `unscaled` answer ("Didn't go") is no step on the scale: its bars stay empty.
struct ScaleList: View {
    let options: [CheckInOption]
    let selected: CheckInOption?
    var usual: CheckInOption? = nil
    var unscaled: CheckInOption? = nil
    let pick: (CheckInOption) -> Void

    var body: some View {
        let scaled = options.filter { $0 != unscaled }
        VStack(spacing: Space.s) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selected
                Button { pick(option) } label: {
                    AnswerRow(title: option.title, note: option == usual ? "your usual" : nil, isSelected: isSelected) {
                        LevelBars(level: (scaled.firstIndex(of: option) ?? -1) + 1, of: scaled.count)
                    }
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(option.title + (option == usual ? ", your usual" : ""))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .sensoryFeedback(Haptics.pick, trigger: selected)
    }
}

/// One answer from a few (yes / no, not sure…): the same rows as `ScaleList`, without the level bars.
/// Many answers, or several at once, stay a `ChoiceGrid`.
struct AnswerList<Option: Hashable>: View {
    let options: [Option]
    let title: (Option) -> String
    let isSelected: (Option) -> Bool
    let pick: (Option) -> Void

    init(_ options: [Option], title: @escaping (Option) -> String, isSelected: @escaping (Option) -> Bool,
         pick: @escaping (Option) -> Void) {
        self.options = options
        self.title = title
        self.isSelected = isSelected
        self.pick = pick
    }

    var body: some View {
        VStack(spacing: Space.s) {
            ForEach(options, id: \.self) { option in
                let selected = isSelected(option)
                Button { pick(option) } label: {
                    AnswerRow(title: title(option), isSelected: selected) { EmptyView() }
                }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .sensoryFeedback(Haptics.pick, trigger: options.firstIndex(where: isSelected))
    }
}

/// An answer row of a question flow: an optional glyph, the answer, an optional quiet note, the check puck.
struct AnswerRow<Leading: View>: View {
    let title: String
    var note: String? = nil
    let isSelected: Bool
    @ViewBuilder var leading: () -> Leading

    var body: some View {
        HStack(spacing: Space.m) {
            leading()
            Text(title)
                .scaledFont(size: 18, weight: .medium, relativeTo: .body)
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: Space.xs)
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            // V9: an answer is glass; the chosen one gets the brighter plate, an ink edge and a check puck.
            CheckPuck(on: isSelected)
        }
        .padding(.horizontal, Layout.tile)
        .padding(.vertical, Space.s)
        .frame(maxWidth: .infinity, minHeight: 56)
        .selectableSurface(isSelected, shape: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .contentShape(Rectangle())
        .animation(.easeOut(duration: 0.15), value: isSelected)
    }
}

/// A second question on a question page ("How much?" under "Where does it hurt?"): card-title size, so it
/// reads as part of the page, under the page's own question. The same in every flow.
struct QuestionSubtitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
            .foregroundStyle(AppTheme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Where a row sits on its scale: small bars in ink, the first `level` filled (0: none — an answer off the scale).
struct LevelBars: View {
    let level: Int
    let of: Int

    var body: some View {
        // Drawing geometry: 4 pt bars, 3 pt apart, each 4 pt taller.
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(0..<max(of, 1), id: \.self) { bar in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(bar < level ? AppTheme.ink : AppTheme.ink.opacity(0.16))
                    .frame(width: 4, height: CGFloat(8 + bar * 4))
            }
        }
        .frame(width: CGFloat(max(of, 1)) * 7, alignment: .leading)
        .accessibilityHidden(true)
    }
}
