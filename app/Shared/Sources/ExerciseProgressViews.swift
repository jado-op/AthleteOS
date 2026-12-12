import Charts
import SwiftData
import SwiftUI

/// The original idea's "track your gym progress": every exercise you've
/// logged, with its best set, and a chart of that exercise over time.
struct ExerciseProgressListView: View {
    let sessions: [Session]
    let catalogue: Catalogue
    @Environment(\.dismiss) private var dismiss

    struct ExerciseSummary: Identifiable {
        let slug: String
        let name: String
        let sessionCount: Int
        let totalSets: Int
        /// nil when the sets carry no number (done, nothing measured).
        let best: String?
        var id: String { slug }
    }

    private var summaries: [ExerciseSummary] {
        var bySlug: [String: [SetLog]] = [:]
        for session in sessions {
            for set in session.sets {
                bySlug[set.itemSlug, default: []].append(set)
            }
        }
        return bySlug.map { slug, sets in
            ExerciseSummary(
                slug: slug,
                name: catalogue.item(slug)?.name ?? displayName(forSlug: slug),
                sessionCount: Set(sets.compactMap { $0.session?.id }).count,
                totalSets: sets.count,
                best: ExerciseProgress.bestLabel(sets)
            )
        }
        .sorted { $0.totalSets > $1.totalSets }
    }

    private var headline: [Headline.Part] {
        let count = summaries.count
        if count == 0 { return [.strong("Exercise progress."), .soft(" Your best sets, and how they've moved.")] }
        return [.strong(countedNoun(count, "exercise")), .soft(" logged. Your best set of each, and how it moved.")]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Space.s) {
                    // V8: one sentence carries it; each row opens the exercise's chart. Sentence → rows 24.
                    Headline(headline, size: 32)
                        .padding(.bottom, Space.s)
                    if summaries.isEmpty {
                        EmptyNote(systemImage: "chart.line.uptrend.xyaxis", title: "No exercises logged yet.",
                                  detail: "Log a session and every exercise you do shows up here with its own progress chart.")
                    }
                    ForEach(summaries) { summary in
                        NavigationLink {
                            ExerciseProgressDetailView(slug: summary.slug, name: summary.name, sessions: sessions, item: catalogue.item(summary.slug))
                        } label: {
                            HStack(spacing: Space.s) {
                                ItemThumbnail(item: catalogue.item(summary.slug), size: 56)
                                VStack(alignment: .leading, spacing: Space.xxs) {
                                    Text(summary.name)
                                        .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                                        .foregroundStyle(AppTheme.ink)
                                        .multilineTextAlignment(.leading)
                                    Text("\(countedNoun(summary.sessionCount, "session")) · \(countedNoun(summary.totalSets, "set"))")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                Spacer(minLength: 0)
                                if let best = summary.best {
                                    VStack(alignment: .trailing, spacing: Space.xxs) {
                                        Text(best)
                                            .font(.subheadline.weight(.medium).monospacedDigit())
                                            .foregroundStyle(AppTheme.ink)
                                        Text("best")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                    }
                                }
                            }
                            .cardStyle(padding: Layout.tile)
                        }
                        .buttonStyle(.pressable)
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
        }
    }
}

enum ExerciseProgress {
    /// The single number that best describes a set for this kind of dose.
    static func value(_ set: SetLog) -> Double {
        if let weight = set.weightKg, weight > 0 { return WeightUnit.current.value(kg: weight) }
        if let reps = set.reps { return Double(reps) }
        if let seconds = set.seconds { return Double(seconds) }
        if let distance = set.distanceM { return distance }
        return Double(set.contacts ?? 0)
    }

    static func unit(_ sets: [SetLog]) -> String {
        if sets.contains(where: { ($0.weightKg ?? 0) > 0 }) { return WeightUnit.current.rawValue }
        if sets.contains(where: { $0.reps != nil }) { return "reps" }
        if sets.contains(where: { $0.seconds != nil }) { return "s" }
        if sets.contains(where: { $0.distanceM != nil }) { return "m" }
        return "contacts"
    }

    /// nil when no set has a number above zero — "0 contacts best" says nothing.
    static func bestLabel(_ sets: [SetLog]) -> String? {
        let best = sets.map(value).max() ?? 0
        guard best > 0 else { return nil }
        return "\(best.formatted(.number.precision(.fractionLength(0...1)))) \(unit(sets))"
    }
}

struct ExerciseProgressDetailView: View {
    let slug: String
    let name: String
    let sessions: [Session]
    let item: CatalogueItem?

    struct Point: Identifiable {
        let date: Date
        let value: Double
        let sets: Int
        var id: Date { date }
    }

    private var sets: [SetLog] {
        sessions.flatMap(\.sets).filter { $0.itemSlug == slug }
    }

    private var points: [Point] {
        sessions
            .filter { session in session.sets.contains { $0.itemSlug == slug } }
            .map { session in
                let mine = session.sets.filter { $0.itemSlug == slug }
                return Point(date: session.startedAt, value: mine.map(ExerciseProgress.value).max() ?? 0, sets: mine.count)
            }
            .sorted { $0.date < $1.date }
    }

    private var unit: String { ExerciseProgress.unit(sets) }

    private var change: Double? {
        guard let first = points.first?.value, let last = points.last?.value, points.count >= 2, first > 0 else { return nil }
        return last / first - 1
    }

    /// V8: the latest best, big on the training card, with how far it moved.
    private var latestCard: some View {
        AuraCard(.training, focus: UnitPoint(x: 0.25, y: 0.55), radius: 200) {
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Last session")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                BigFigure((points.last?.value ?? 0).formatted(.number.precision(.fractionLength(0...1))), unit: unit, size: 64)
                Text(changeLine)
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private var changeLine: String {
        let best = ExerciseProgress.bestLabel(sets).map { tr("Best \($0)") } ?? "Nothing measured yet"
        guard let change else { return best }
        return tr("\(change >= 0 ? "+" : "")\(Int((change * 100).rounded()))% since your first · ") + best.lowercased()
    }

    var body: some View {
        ScrollView {
            // Title → 24 → the cards (12 apart) → 32 → History.
            VStack(alignment: .leading, spacing: Space.s) {
                Headline([.strong(name), .soft(" · \(countedNoun(points.count, "session"))")], size: 32)
                    .padding(.bottom, Space.s)
                latestCard
                VStack(alignment: .leading, spacing: Space.s) {
                    Text("Best set each session")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    Chart(points) { point in
                        LineMark(x: .value("Date", point.date), y: .value("Best", point.value))
                            .foregroundStyle(AppTheme.ink)
                            .interpolationMethod(.catmullRom)
                        PointMark(x: .value("Date", point.date), y: .value("Best", point.value))
                            .foregroundStyle(AuraTone.training.mark)
                        AreaMark(x: .value("Date", point.date), y: .value("Best", point.value))
                            .foregroundStyle(AuraTone.training.mark.opacity(0.1).gradient)
                            .interpolationMethod(.catmullRom)
                    }
                    .frame(height: 200)
                    .drawIn()
                }
                .cardStyle()

                if let item {
                    NavigationLink {
                        ItemDetailView(item: item)
                    } label: {
                        ListRow(systemImage: "play.circle", color: AppTheme.secondaryText, title: "How to do it")
                            .scheduleRowCard()
                    }
                    .buttonStyle(.pressable)
                }

                SectionHeader("History")
                    .padding(.top, Layout.section - Space.s)
                // One list card, one row per session, hairlines between.
                VStack(spacing: 0) {
                    ForEach(Array(points.reversed().enumerated()), id: \.element.id) { index, point in
                        if index > 0 { Divider().overlay(AppTheme.hairline) }
                        HStack {
                            VStack(alignment: .leading, spacing: Space.xxs) {
                                Text(point.date.formatted(.dateTime.weekday(.abbreviated).month().day()))
                                    .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                                    .foregroundStyle(AppTheme.ink)
                                Text(countedNoun(point.sets, "set"))
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            Spacer()
                            Text("\(point.value.formatted(.number.precision(.fractionLength(0...1)))) \(unit)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(AppTheme.ink)
                        }
                        .padding(.vertical, Space.xs)
                        .frame(minHeight: 56)
                    }
                }
                .scheduleRowCard()
            }
            .pageMargins()
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
        }
        .appScreen()
    }
}
