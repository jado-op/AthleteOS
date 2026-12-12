import SwiftUI

// V6 workout presentation (docs/VERSION-6.md §2, §9): one hero, flat rows,
// one information panel. Not every block in a card.

/// The session's hero: what it is, how long, and the one-sentence why.
struct PlanHero: View {
    let session: GeneratedSession
    let explanation: PlanExplanation

    /// V8: the training (ember) card — the title, the minutes big, the one-sentence why.
    var body: some View {
        AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.5), radius: 210) {
            VStack(alignment: .leading, spacing: Space.s) {
                Text(session.title)
                    .scaledFont(size: 30, weight: .regular, relativeTo: .largeTitle)
                    .tracking(-0.6)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                BigFigure("\(session.estimatedMinutes)", unit: "min", size: 64)
                if let type = typeTitle {
                    Text(type)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Text(explanation.summary)
                    .font(.body)
                    .foregroundStyle(AppTheme.ink.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var typeTitle: String? {
        guard let type = session.decision?.sessionType, type.title != session.title else { return nil }
        return type.title
    }

}

/// Exercises grouped by block, as flat rows.
struct BlockedSessionList: View {
    let session: GeneratedSession
    let catalogue: Catalogue
    let onOpen: (CatalogueItem) -> Void

    private var groups: [(block: SessionBlock, items: [GeneratedPlannedItem])] {
        var out: [(SessionBlock, [GeneratedPlannedItem])] = []
        for item in session.items {
            let block = item.block ?? .primaryStrength
            if let last = out.indices.last, out[last].0 == block { out[last].1.append(item) } else { out.append((block, [item])) }
        }
        return out.map { (block: $0.0, items: $0.1) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                VStack(alignment: .leading, spacing: Space.xxs) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(group.block.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                        Spacer()
                        Text(minutes(group.items))
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(AppTheme.quietText)
                    }
                    if let why = group.items.first?.rationale, !why.isEmpty {
                        Text(why)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, Space.xxs)
                    }
                    ForEach(group.items, id: \.order) { item in row(item) }
                }
            }
        }
    }

    private func minutes(_ items: [GeneratedPlannedItem]) -> String {
        let seconds = items.reduce(0) { $0 + SessionBuilder.seconds($1) }
        return tr("~\(max(1, Int((Double(seconds) / 60).rounded()))) min")
    }

    private func row(_ item: GeneratedPlannedItem) -> some View {
        let catalogueItem = catalogue.item(item.itemSlug)
        return Button { if let catalogueItem { onOpen(catalogueItem) } } label: {
            HStack(spacing: Space.s) {
                ItemThumbnail(item: catalogueItem)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(catalogueItem?.name ?? displayName(forSlug: item.itemSlug))
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                        .multilineTextAlignment(.leading)
                    Text(item.block == .conditioning ? conditioningText(item) : DoseFormatter.text(item.dose))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, Space.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .disabled(catalogueItem == nil)
    }

    /// Conditioning reads as its protocol ("12 × 30 s, 15 s easy between").
    private func conditioningText(_ item: GeneratedPlannedItem) -> String {
        let work = item.dose.seconds ?? 30
        if item.dose.sets <= 1 { return tr("\(work / 60) min, easy and steady") }
        let w = work >= 60 ? tr("\(work / 60) min") : "\(work) s"
        let r = item.restSec >= 60 ? tr("\(item.restSec / 60) min") : "\(item.restSec) s"
        return tr("\(item.dose.sets) × \(w), \(r) easy between")
    }
}

/// "More about this plan": the ten answers, in one glass panel.
/// What the twin changed in this workout, on the workout itself (owner, 2026-12-08: "workout workflow improvement
/// based on twin"): not hidden in "Why this plan?" — one quiet card before the exercises, in the athlete's own data,
/// a tap opens the twin. Only when the twin really changed today's session.
struct TwinShapedNote: View {
    let explanation: PlanExplanation
    var openTwin: (() -> Void)? = nil

    private var text: String? {
        guard let answer = explanation.parts.first(where: { $0.question == PlanExplanation.twinQuestion })?.answer else { return nil }
        let body = answer.replacingOccurrences(of: "From your own data: ", with: "")
        return body.prefix(1).uppercased() + body.dropFirst()
    }

    var body: some View {
        if let text {
            Button { openTwin?() } label: {
                HStack(alignment: .top, spacing: Space.s) {
                    Circle()
                        .fill(AuraTone.body.mark)
                        .frame(width: 8, height: 8)
                        .padding(.top, 7)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text("Your twin shaped this")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text(text)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    if openTwin != nil {
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, 4)
                            .accessibilityHidden(true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
            .buttonStyle(.pressable)
            .disabled(openTwin == nil)
            .accessibilityHint(openTwin == nil ? "" : "Opens your twin")
        }
    }
}

struct WhyThisPlanPanel: View {
    let explanation: PlanExplanation
    /// Opens the Twin page at what it knows (the answer from the twin links there).
    var openTwin: (() -> Void)? = nil
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.easeInOut(duration: 0.25)) { open.toggle() } } label: {
                HStack {
                    Text("Why this plan?")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                        .rotationEffect(.degrees(open ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            if open {
                VStack(alignment: .leading, spacing: Space.m) {
                    ForEach(explanation.parts, id: \.question) { part in
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            Text(part.question)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.ink)
                            Text(part.answer)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                            if part.question == PlanExplanation.twinQuestion, let openTwin {
                                Button(action: openTwin) {
                                    HStack(spacing: Space.xs) {
                                        Text("See what your twin knows")
                                        Image(systemName: "arrow.right")
                                            .accessibilityHidden(true)
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AuraTone.mind.mark)
                                    .frame(minHeight: 44)
                                }
                                .buttonStyle(.pressable)
                            }
                        }
                    }
                }
                .padding(.top, Space.m)
            }
        }
        .padding(Layout.card)
        .glassSurface()
    }
}
