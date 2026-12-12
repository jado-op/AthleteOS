import SwiftUI

// The pieces of the Twin page's portrait (docs/TWIN-RESEARCH.md, TwinPage):
// a line the twin knows, an insight from the analysis, something still
// being learned, last month's letter. One look for all of them, so the
// athlete reads one portrait, not two analysts.

/// "In your plan: …" — what this line changes, said where the fact is.
struct PlanEffectNote: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
            Image(systemName: "calendar")
                .font(.footnote)
                .accessibilityHidden(true)
            Text("In your plan: " + text)
                .font(.subheadline.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(AuraTone.training.mark)
    }
}

/// A line the twin knows, with its basis and "Not right?" (T13; pain lines
/// can't be hidden — showing it to someone is the safety rule, T9).
struct KnowledgeRow: View {
    let line: KnowledgeLine
    let effect: String?
    var openEvidence: (() -> Void)? = nil
    /// "It read something wrong — fix it": where the data behind the line can be changed.
    var fix: LineFix? = nil
    let notRight: () -> Void

    var body: some View {
        if line.safety || effect != nil { card } else { plain }
    }

    /// A line as text (mockup: the portrait reads like a page, not a stack of cards); a tap opens its evidence.
    private var plain: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            if let openEvidence {
                Button(action: openEvidence) { lineText(chevron: true).contentShape(Rectangle()) }
                    .buttonStyle(.pressable)
                    .accessibilityHint("Shows the evidence")
            } else {
                lineText(chevron: false)
            }
            footerRow
        }
        // Starts on the page's edge, like the cards beside it (no 4 pt hang).
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lineText(chevron: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Text(line.text)
                .scaledFont(size: 17, relativeTo: .body)
                .lineSpacing(4)
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .accessibilityHidden(true)
            }
        }
    }

    /// A line that steers the plan, or a pain line (always in full, T9): a quiet card.
    private var card: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            if let effect {
                Text("In your plan")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AuraTone.training.mark)
            }
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                if line.safety {
                    // On the first line's baseline, not hanging above it.
                    Image(systemName: "cross.case.fill")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.danger)
                        .accessibilityHidden(true)
                }
                Text(line.text)
                    .scaledFont(size: 17, relativeTo: .body)
                    .lineSpacing(4)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            if let effect {
                Text(effect)
                    .font(.subheadline)
                    .foregroundStyle(AuraTone.training.mark)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let openEvidence, !line.safety {
                Button("See the evidence", action: openEvidence)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.ink.opacity(0.8))
                    .frame(minHeight: Layout.barButton)
                    .buttonStyle(.pressable)
            }
            footerRow
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        // The same card as an insight beside it: one inset, one radius for the whole portrait.
        .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }

    private var footerRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Text(line.basis)
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !line.safety {
                LineMenu(fix: fix, openEvidence: openEvidence, delete: notRight)
                    .lineMenuInline()
            }
        }
    }
}

/// Where a wrong line's data can be fixed: the logged workouts (each with its pencil) or the games.
struct LineFix {
    let title: String
    let action: () -> Void
}

/// One quiet "⋯" on a twin line (owner, 2026-12-03: "put it to the button and then get a menu of what's wrong and then
/// you can change it, delete it"): fix what it read, see the evidence, or delete the line. Never on a pain line (T9).
struct LineMenu: View {
    let fix: LineFix?
    let openEvidence: (() -> Void)?
    let delete: () -> Void

    var body: some View {
        #if os(iOS)
        Menu {
            Section("What's wrong?") {
                if let fix {
                    Button(action: fix.action) { Label(fix.title, systemImage: "pencil") }
                }
                Button(role: .destructive, action: delete) { Label("It's not true for me — delete it", systemImage: "trash") }
            }
            if let openEvidence {
                Button(action: openEvidence) { Label("See the evidence", systemImage: "chart.dots.scatter") }
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Not right? Fix or delete this line")
        #else
        Button("Not right?", action: delete).font(.footnote)
        #endif
    }
}

extension View {
    /// The "⋯" set into a line of text: its 44 pt target stays, but it takes no more height than the line, and its
    /// glyph ends on the text's right edge (where a row's chevron sits) instead of 13 pt inside it.
    func lineMenuInline() -> some View {
        padding(.vertical, -Space.s).padding(.trailing, -Space.s)
    }
}

/// Something the analysis found: the sentence, how it moved, what it changes
/// in the plan, the athlete's own chart and numbers on a tap, and the
/// briefing the coach assigned. Something that works has no briefing.
struct TwinInsightRow: View {
    let insight: TwinInsight
    let effect: String?
    let read: Bool
    let openBriefing: (Briefing) -> Void

    @State private var open = false

    private var tint: Color { insight.positive ? AppTheme.green : insight.kind.topic?.color ?? AuraTone.mind.mark }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                Circle().fill(tint).frame(width: 6, height: 6).accessibilityHidden(true)
                Text(insight.positive ? "Working for you" : insight.strength == .strong ? "Strong pattern" : "Emerging")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(tint)
                Spacer(minLength: Space.xs)
                if let trend = insight.trend, trend != .steady {
                    Text(trend.label)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            Text(insight.headline)
                .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                .lineSpacing(4)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if insight.positive, !insight.detail.isEmpty {
                Text(insight.detail)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let effect { PlanEffectNote(text: effect) }
            if !insight.positive {
                Button { withAnimation(.easeInOut(duration: 0.25)) { open.toggle() } } label: {
                    HStack(spacing: Space.xxs) {
                        Text(open ? "Hide the numbers" : "The numbers")
                        Image(systemName: open ? "chevron.up" : "chevron.down")
                            .font(.caption.weight(.medium))
                            .accessibilityHidden(true)
                    }
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(minHeight: Layout.barButton)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                if open {
                    VStack(alignment: .leading, spacing: Space.xs) {
                        if let evidence = insight.evidence {
                            TwinEvidenceChart(evidence: evidence, tint: tint).frame(height: 110)
                        }
                        Text(insight.detail)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(tr("From \(insight.basis)"))
                            .font(.footnote)
                            .foregroundStyle(AppTheme.quietText)
                    }
                    .transition(.opacity)
                }
            }
            if let briefing = insight.briefing {
                Button {
                    AcademyEvent.log(.insightOpened)
                    openBriefing(briefing)
                } label: {
                    HStack(spacing: Space.s) {
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            Text(read ? tr("Read again: \(briefing.title)") : tr("Read \u{201C}\(briefing.title)\u{201D}"))
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .multilineTextAlignment(.leading)
                            Text(read ? "You read it · the coach's pick" : tr("The coach's pick · \(briefing.minutes) min"))
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer(minLength: Space.xs)
                        Image(systemName: read ? "checkmark" : "arrow.right")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.ink)
                            .accessibilityHidden(true)
                    }
                    .padding(Layout.tile)
                    // V9: pressable = glass (no tinted wash); the insight's colour stays in its dot and label.
                    // A tile inside the card: card 28 → tile 20.
                    .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                            .strokeBorder(AppTheme.glassEdge, lineWidth: 1)
                    }
                }
                .buttonStyle(.pressable)
                .padding(.top, Space.xs)
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        // The same quiet card as a plan-steering line: the glass is kept for the briefing you press inside it.
        .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}

/// Something the twin can't say yet: the question, a real count (never a
/// head start, never a %), and the one thing that adds what's missing.
struct LearningRow: View {
    let question: String
    let progress: String
    /// nil for a pattern being checked (no bar: it's waiting, not filling).
    let fraction: Double?
    let actionTitle: String?
    let action: () -> Void

    /// One slim line (redesign 2026-11-28: the page was busy): the question,
    /// how far, a thin bar, and the one thing to do as a text link.
    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(question)
                .font(.body.weight(.medium))
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let fraction {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(AppTheme.ink.opacity(0.08))
                        Capsule().fill(AuraTone.mind.mark).frame(width: max(4, geo.size.width * min(1, max(0, fraction))))
                    }
                }
                .frame(height: 4)
                .accessibilityHidden(true)
            }
            Text(progress)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle {
                Button(action: action) {
                    HStack(spacing: Space.xxs) {
                        Text(actionTitle)
                        Image(systemName: "arrow.right").accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AuraTone.mind.mark)
                    .frame(minHeight: Layout.barButton)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }
        }
        .padding(.vertical, Space.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Last month's letter (T15), on the Twin page in the first ten days of a month.
struct TwinLetterCard: View {
    let letter: TwinLetter
    let close: () -> Void

    var body: some View {
        AuraCard(.mind, focus: UnitPoint(x: 0.85, y: 0.15), radius: 200) {
            VStack(alignment: .leading, spacing: Space.s) {
                HStack(alignment: .center, spacing: Space.s) {
                    Text(tr("\(letter.monthName): what I learned about you"))
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    CircleIconButton(systemImage: "xmark", accessibilityLabel: "Close the letter", action: close)
                }
                if let summary = letter.summary {
                    Text(summary)
                        .font(.body)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if letter.learned.isEmpty {
                    Text(letter.summary == nil ? "Nothing new I can say for sure yet — I'd rather wait than guess."
                                               : "Nothing for sure yet — the closest ones are below.")
                        .font(.body)
                        .foregroundStyle(AppTheme.ink)
                } else {
                    ForEach(letter.learned) { line in
                        Text("· \(line.text)")
                            .font(.body)
                            .foregroundStyle(AppTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !letter.unsure.isEmpty {
                    Text("Still unsure: " + letter.unsure.map { $0.question.lowercased() }.joined(separator: "; ") + ".")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text("Anything wrong? Tap ⋯ on that line below.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
