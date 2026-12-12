import SwiftData
import SwiftUI

extension MuscleTraining {
    /// Every logged set of the athlete, resolved against the catalogue.
    /// Sets whose exercise isn't in the catalogue (removed, or still loading)
    /// can't be placed on the body and are left out.
    @MainActor
    static func loggedSets(_ sessions: [Session], catalogue: Catalogue) -> [LoggedSet] {
        let imported = HealthWorkoutInbox.imported
        return sessions.flatMap { session -> [LoggedSet] in
            // A workout from Apple Health: what the athlete said it trained.
            if imported[session.clientId] != nil { return HealthWorkoutInbox.bodyMapSets(session, catalogue: catalogue) }
            return session.sets.compactMap { set -> LoggedSet? in
                guard let item = catalogue.item(set.itemSlug) else { return nil }
                return LoggedSet(date: session.startedAt, exercise: item.name, muscles: item.muscles,
                                 effort: Double(session.sessionRPE ?? 5))
            }
        }
    }
}

/// The top of the Workout tab: the body map with what was trained most, and
/// a one-line summary under it. Tap to walk through every muscle group.
struct MuscleTrainingSection: View {
    let athlete: Athlete
    let catalogue: Catalogue

    @State private var report: MuscleTraining.Report?
    @State private var showingDetail = false

    /// Changes whenever a set is logged or the catalogue finishes loading.
    private var inputKey: String {
        "\(catalogue.itemsBySlug.count)-\(athlete.sessions.count)-\(athlete.sessions.reduce(0) { $0 + $1.sets.count })-\(HealthWorkoutInbox.revision)"
    }

    var body: some View {
        Button { if report != nil { showingDetail = true } } label: {
            VStack(alignment: .leading, spacing: Space.s) {
                SectionHeader("Your body")
                TrainingBodyView(brightness: report?.brightness ?? [:], showsLabels: false)
                    .frame(maxWidth: 340)
                    .frame(height: 250)
                    .frame(maxWidth: .infinity)
                HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                    Text(report?.summary ?? " ")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if report?.hasHistory == true {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .accessibilityHidden(true)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tr("Your training by muscle group. \(report?.summary ?? "")"))
        .accessibilityHint(report?.hasHistory == true ? "Opens each muscle group in turn" : "")
        .task(id: inputKey) { recompute() }
        .fullScreenCover(isPresented: $showingDetail) {
            if let report { MuscleTrainingDetailView(report: report) }
        }
    }

    private func recompute() {
        // Until the catalogue has loaded, no set can be placed: show nothing yet
        // rather than "no workouts logged".
        guard !catalogue.itemsBySlug.isEmpty else { report = nil; return }
        report = MuscleTraining.report(MuscleTraining.loggedSets(athlete.sessions, catalogue: catalogue), now: .now)
    }
}

/// The walkthrough: an overview, then one muscle group per page — most
/// trained first — with Back and Next, like the twin interview.
struct MuscleTrainingDetailView: View {
    let report: MuscleTraining.Report

    @Environment(\.dismiss) private var dismiss
    /// 0 = overview, 1… = the groups in report order.
    @State private var page = 0

    private var pages: Int { report.groups.count + 1 }
    private var isLast: Bool { page == pages - 1 }
    private var group: MuscleTraining.GroupStats? { page > 0 && page <= report.groups.count ? report.groups[page - 1] : nil }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                Group {
                    if let group { groupPage(group).id(group.group) } else { overview }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            footer
        }
        .background { MistBackground().ignoresSafeArea() }
        .animation(.easeInOut(duration: 0.25), value: page)
    }

    // MARK: Header and footer

    /// The app's popup bar: ✕ left (it always closes the walkthrough), the progress through the groups.
    private var header: some View {
        SheetTopBar(leading: .close, progress: Double(page + 1) / Double(max(pages, 1)), onLeading: { dismiss() })
    }

    private var footer: some View {
        HStack(spacing: Space.s) {
            if page > 0 {
                Button { page -= 1 } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .regular))
                        // As tall as the primary button beside it (54).
                        .frame(width: 54, height: 54)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .foregroundStyle(AppTheme.ink)
                .glassCapsule()
                .accessibilityLabel("Previous")
            }
            Button { if isLast { dismiss() } else { page += 1 } } label: {
                HeroCTALabel(nextTitle)
            }
            .buttonStyle(.primary)
        }
        .padding(.horizontal, Layout.page)
        .padding(.top, Space.s)
        .padding(.bottom, Layout.actionBottom)
    }

    private var nextTitle: String {
        if isLast { return "Done" }
        return tr("Next: \(report.groups[page].group.title)")
    }

    // MARK: Overview

    private var overview: some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            Headline([.strong("Your training"), .soft(" over the last four weeks.")], size: 34)
            TrainingBodyView(brightness: report.brightness)
                .frame(height: 300)
            Text(report.summary)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: Space.s) {
                FigureStat("\(report.workouts)", label: "workouts")
                FigureStat("\(report.totalSets)", label: "sets")
                FigureStat(String(format: "%.1f", report.weeks), label: "weeks")
            }
            ranking
            howItsCounted
        }
    }

    /// Every group as a bar, most trained first.
    private var ranking: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("By muscle group") { quiet("share") }
            ForEach(report.groups) { stats in
                HStack(spacing: Space.s) {
                    Text(stats.group.title)
                        .font(.subheadline)
                        .foregroundStyle(stats.sets > 0 ? AppTheme.ink : AppTheme.quietText)
                        .frame(width: 118, alignment: .leading)
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(AppTheme.fill)
                            Capsule().fill(AuraTone.training.mark.opacity(0.35 + 0.6 * relative(stats)))
                                .frame(width: max(stats.sets > 0 ? 4 : 0, proxy.size.width * relative(stats)))
                        }
                    }
                    .frame(height: 6)
                    Text(percent(stats.share))
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(width: 40, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var howItsCounted: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text("How it's counted")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text("Each logged set counts for the muscles that do the work — fully for the main mover, partly for helpers, not at all for muscles that only stabilise. Brighter means more work; recent sets count more.")
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: One group

    private func groupPage(_ stats: MuscleTraining.GroupStats) -> some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            Text(tr("\(stats.rank) of \(report.groups.count) · \(rankWord(stats))"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Headline([.strong(stats.group.title)], size: 34)
            TrainingBodyView(brightness: report.brightness, focus: stats.group)
                .frame(height: 300)
            Text(line(stats))
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], alignment: .leading, spacing: Space.s) {
                FigureStat(setsPerWeek(stats), label: "sets a week")
                FigureStat(stats.daysTrained == 0 ? "0" : String(format: "%.1f×", stats.timesPerWeek), label: "a week")
                FigureStat(stats.daysSince.map { $0 == 0 ? "Today" : "\($0) d" } ?? "—", label: "since last")
                FigureStat(percent(stats.share), label: "of training")
            }
            if !stats.topExercises.isEmpty {
                VStack(alignment: .leading, spacing: Space.s) {
                    SectionHeader("Trained by") { quiet("sets") }
                    ForEach(stats.topExercises, id: \.name) { exercise in
                        HStack {
                            Text(exercise.name)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink)
                            Spacer(minLength: Space.s)
                            Text(String(format: "%.1f", exercise.sets))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    /// A section's quiet unit beside its title ("share", "sets").
    private func quiet(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(AppTheme.secondaryText)
    }

    // MARK: Wording

    /// One factual line per group, from the numbers alone.
    private func line(_ stats: MuscleTraining.GroupStats) -> String {
        let name = stats.group.title
        guard stats.sets > 0 else {
            if let days = stats.daysSince {
                return tr("\(name): not trained in the last four weeks. Last worked \(MuscleTraining.ago(days)).")
            }
            return tr("\(name): not trained since you started logging.")
        }
        let last = stats.daysSince.map { tr(" Last worked \(MuscleTraining.ago($0)).") } ?? ""
        if stats.daysTrained == 0 {
            return tr("\(name) \(stats.group.plural ? "only get" : "only gets") a little work, as a helper in other exercises.\(last)")
        }
        return "\(name): \(MuscleTraining.frequency(stats.timesPerWeek)).\(last)"
    }

    private func rankWord(_ stats: MuscleTraining.GroupStats) -> String {
        if stats.sets == 0 { return "Not trained lately" }
        if stats.rank == 1 { return "Most trained" }
        if stats.rank == report.groups.filter({ $0.sets > 0 }).count { return "Least trained" }
        return "Trained"
    }

    private func setsPerWeek(_ stats: MuscleTraining.GroupStats) -> String {
        if stats.sets == 0 { return "0" }
        if stats.setsPerWeek < 1 { return "<1" }
        return "\(Int(stats.setsPerWeek.rounded()))"
    }

    private func percent(_ share: Double) -> String {
        share > 0 && share < 0.01 ? "<1%" : "\(Int((share * 100).rounded()))%"
    }

    private func relative(_ stats: MuscleTraining.GroupStats) -> Double {
        let top = report.groups.first?.sets ?? 0
        return top > 0 ? stats.sets / top : 0
    }
}
