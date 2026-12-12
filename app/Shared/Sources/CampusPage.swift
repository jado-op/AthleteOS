import SwiftUI

// The Academy's Campus page (owner, 2026-11-19): Campus asks questions that
// form a picture of the athlete (the interview, one question at a time),
// shows what it knows, and holds the learning — the short lessons, the long
// reads (briefings), mental skills and the sport guide.

struct CampusPage: View {
    let athlete: Athlete

    var body: some View {
        // One order (redesign 2026-11-28): the header and the next question,
        // the next lesson, your sport, long reads, the areas, then what you've told it.
        let state = AcademyStore.load()
        let ids = AcademyContent.intake(forSport: athlete.activeSport?.sportSlug).map(\.id)
        let answered = AcademyStore.answeredCount(state.intake.merging(state.intakeDraft?.answers ?? [:]) { _, draft in draft }, of: ids)
        // An empty part takes no slot (no double gap on the page).
        return CampusView(
            athlete: athlete,
            embedded: true,
            prelude: AnyView(AcademyPageSwitcher(name: athlete.displayName, title: "Campus")),
            extra: answered > 0 ? AnyView(CampusAsksSection(athlete: athlete, part: .answers)) : nil,
            asks: answered < ids.count ? AnyView(CampusAsksSection(athlete: athlete, part: .ask)) : nil,
            middle: AnyView(CampusReadingSection(athlete: athlete))
        )
    }
}

/// "Campus asks": the next unanswered interview question, right on the page.
/// Answer it, skip it, or answer them all at once. Answers live where the
/// interview keeps them (AcademyStore) — only the athlete sees them.
struct CampusAsksSection: View {
    let athlete: Athlete
    /// The next question (under the header) or the answers so far (at the bottom).
    enum Part { case ask, answers }
    var part: Part = .ask

    @State private var state = AcademyState()
    @State private var skipped: Set<String> = []
    @State private var text = ""
    @State private var showingInterview = false
    @State private var interviewStart: String?
    @State private var showingAll = false

    private var sportSlug: String? { athlete.activeSport?.sportSlug }
    private var family: SportFamily { AcademyContent.family(forSport: sportSlug) }
    private var questions: [IntakeQuestion] { AcademyContent.intake(forSport: sportSlug) }

    /// Every answer so far: the finished interview's, or the draft's.
    private var answers: [String: String] {
        state.intake.merging(state.intakeDraft?.answers ?? [:]) { _, draft in draft }
    }

    private var next: IntakeQuestion? {
        questions.first { answers[$0.id] == nil && !skipped.contains($0.id) }
    }

    private var answeredCount: Int { AcademyStore.answeredCount(answers, of: questions.map(\.id)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch part {
            case .ask:
                if let next {
                    ZStack(alignment: .topLeading) { askCard(next) }
                } else if answeredCount < questions.count {
                    Button("Show the skipped questions") { withAnimation(.easeInOut(duration: 0.2)) { skipped = [] } }
                        .buttonStyle(.secondary)
                }
            case .answers:
                if answeredCount > 0 { knows }
            }
        }
        .onAppear(perform: load)
        // The question card and the answers below are two parts: one changing tells the other.
        .onReceive(NotificationCenter.default.publisher(for: Self.changed)) { _ in load() }
        .fullScreenCover(isPresented: $showingInterview, onDismiss: changedAnswers) {
            IntakeInterviewView(sportSummary: AthleteStats.sportName(athlete), sportSlug: sportSlug, startAt: interviewStart)
        }
    }

    static let changed = Notification.Name("ATHLE.campusAnswersChanged")

    private func load() {
        state = AcademyStore.load()
    }

    private func changedAnswers() {
        NotificationCenter.default.post(name: Self.changed, object: nil)
    }

    // MARK: Asking

    private func askCard(_ question: IntakeQuestion) -> some View {
        AuraCard(.mind, focus: UnitPoint(x: 0.85, y: 0.15), radius: 220) {
            VStack(alignment: .leading, spacing: Space.m) {
                HStack {
                    Text(tr("Campus asks · \(answeredCount + 1) of \(questions.count)"))
                        .font(.footnote.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.secondaryText)
                    Spacer()
                    Button("Skip") {
                        withAnimation(.easeInOut(duration: 0.2)) { _ = skipped.insert(question.id) }
                        text = ""
                    }
                    .buttonStyle(.quiet)
                }
                Text(family.fill(question.prompt))
                    .scaledFont(size: 22, weight: .regular, relativeTo: .title2)
                    .tracking(-0.4)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if question.freeText {
                    TextField(question.placeholder ?? "Your answer", text: $text, axis: .vertical)
                        .lineLimit(2...5)
                        .font(.body)
                        .foregroundStyle(AppTheme.ink)
                        .fieldSurface()
                    Button("Save") { answer(question, String(text.prefix(AcademyStore.freeTextLimit))) }
                        .buttonStyle(.primary)
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } else {
                    VStack(spacing: Space.xs) {
                        ForEach(question.options) { option in
                            Button { answer(question, option.id) } label: {
                                Text(family.fill(option.text))
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(AppTheme.ink)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, Layout.tile)
                                    .padding(.vertical, Space.s)
                                    .frame(minHeight: 48)
                                    .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous)
                                            .strokeBorder(AppTheme.glassEdge, lineWidth: 1)
                                    }
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                }
                Text("Only you see your answers. They shape your twin and what Campus suggests.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .id(question.id)
        .transition(.opacity)
    }

    private func answer(_ question: IntakeQuestion, _ value: String) {
        let before = AcademyStore.load()
        var all = before.intake.merging(before.intakeDraft?.answers ?? [:]) { _, draft in draft }
        all[question.id] = value
        let ids = questions.map(\.id)
        if before.intakeDoneAt != nil {
            AcademyStore.save(AcademyStore.answering([question.id: value], in: before, at: .now))
        } else if AcademyStore.answeredCount(all, of: ids) >= ids.count {
            AcademyStore.save(AcademyStore.answering(all, in: before, at: .now))
            AcademyEvent.log(.twinBorn)
        } else {
            let nextID = ids.first { all[$0] == nil }
            AcademyStore.save(AcademyStore.savingDraft(all, at: nextID, in: before, date: .now))
        }
        text = ""
        withAnimation(.easeInOut(duration: 0.25)) { changedAnswers() }
    }

    // MARK: What Campus knows

    private var knows: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel("What you've told Campus") {
                Button { withAnimation(.easeInOut(duration: 0.2)) { showingAll.toggle() } } label: {
                    Text(showingAll ? "Less" : "All")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.ink)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }
            let shown = questions.filter { showingAll || answers[$0.id] != nil }
            ForEach(showingAll ? shown : Array(shown.prefix(4))) { question in
                Button {
                    interviewStart = question.id
                    showingInterview = true
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                        Text(family.fill(question.label))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.ink)
                        Spacer(minLength: Space.s)
                        Text(summary(question) ?? "Add")
                            .font(.subheadline)
                            .foregroundStyle(summary(question) == nil ? AuraTone.mind.mark : AppTheme.secondaryText)
                            .multilineTextAlignment(.trailing)
                            .lineLimit(3)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, Space.s)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .accessibilityHint("Change this answer")
            }
        }
    }

    private func summary(_ question: IntakeQuestion) -> String? {
        guard let answer = answers[question.id] else { return nil }
        if question.freeText { return answer }
        return question.options.first { $0.id == answer }.map { family.fill($0.summary) }
    }
}

/// The long reads (briefings, the ones the coach assigned first) and mental
/// skills, under the short lessons.
struct CampusReadingSection: View {
    let athlete: Athlete

    @State private var state = AcademyState()
    @State private var report: TwinReport?
    @State private var reading: AcademyHomeView.ReadingTarget?
    @State private var showingMentalSkills = false
    @State private var showingAll = false

    private var sportSlug: String? { athlete.activeSport?.sportSlug }

    var body: some View {
        // A section: its title, then the long reads as one list card, then mental skills — 12 apart.
        VStack(alignment: .leading, spacing: Space.s) {
            SectionLabel("Long reads") {
                Button { withAnimation(.easeInOut(duration: 0.2)) { showingAll.toggle() } } label: {
                    Text(showingAll ? "Less" : tr("All \(AcademyContent.briefings.count)"))
                        .font(.subheadline.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.ink)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }
            let assigned = Set(report?.assigned.map(\.id) ?? [])
            let ordered = AcademyContent.briefings.sorted { (assigned.contains($0.id) ? 0 : 1) < (assigned.contains($1.id) ? 0 : 1) }
            let shown = showingAll ? ordered : Array(ordered.prefix(3))
            CampusListCard {
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, briefing in
                    if index > 0 { CampusRowDivider() }
                    Button {
                        reading = AcademyHomeView.ReadingTarget(briefing: briefing, insight: report?.insights.first { $0.kind == briefing.insight })
                    } label: {
                        HStack(spacing: Space.m) {
                            // The topic's colour as a short bar in the list's glyph column (ListRow's 28 pt + 14 gap).
                            RoundedRectangle(cornerRadius: 2).fill(briefing.topic.color).frame(width: 3, height: 24)
                                .frame(width: 28)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Space.xxs) {
                                Text(briefing.title)
                                    .scaledFont(size: 18, weight: .medium, relativeTo: .body)
                                    .foregroundStyle(AppTheme.ink)
                                    .multilineTextAlignment(.leading)
                                Text(tr("\(briefing.topic.title) · \(briefing.minutes) min\(assigned.contains(briefing.id) ? " · picked for you" : "")"))
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .multilineTextAlignment(.leading)
                            }
                            Spacer(minLength: Space.xs)
                            if state.read[briefing.id] != nil {
                                Image(systemName: "checkmark").font(.footnote.weight(.medium)).foregroundStyle(AppTheme.green)
                                    .accessibilityLabel("Read")
                            } else {
                                Image(systemName: "chevron.right").font(.footnote.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                                    .accessibilityHidden(true)
                            }
                        }
                        // The same row as ListRow: room above and below, at least 56 tall.
                        .padding(.vertical, Space.xs)
                        .frame(minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.pressable)
                }
            }
            CampusListCard {
                Button { showingMentalSkills = true } label: {
                    ListRow(systemImage: "brain.head.profile", color: AppTheme.secondaryText, title: "Mental skills",
                            detail: "Confidence, focus, talking it through")
                }
                .buttonStyle(.pressable)
            }
        }
        .onAppear(perform: load)
        .fullScreenCover(item: $reading, onDismiss: load) { target in
            BriefingReaderView(briefing: target.briefing, insight: target.insight, alreadyRead: state.read[target.briefing.id] != nil,
                               familyID: AcademyContent.familyID(forSport: sportSlug))
        }
        .sheet(isPresented: $showingMentalSkills) { MentalSkillsView() }
    }

    private func load() {
        state = AcademyStore.load()
        report = TwinAnalysis.report(TwinInputBuilder.input(athlete: athlete, state: state))
    }
}
