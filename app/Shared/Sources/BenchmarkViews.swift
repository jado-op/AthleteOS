import Charts
import SwiftData
import SwiftUI
#if os(iOS)
import StoreKit
import UIKit
#endif

/// "Tests": the same few tests every 6–8 weeks, and how much better the
/// athlete got since the last time.
struct BenchmarksView: View {
    let sportSlug: String?

    @Environment(\.dismiss) private var dismiss
    @State private var results = BenchmarkStore.results
    @State private var running: BenchmarkTest?
    @State private var detail: BenchmarkTest?

    private var tests: [BenchmarkTest] { BenchmarkCatalog.tests(for: sportSlug) }
    private var status: BenchmarkSchedule.Status { BenchmarkSchedule.status(lastTest: BenchmarkStore.lastTestDate(results)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → 24 → the cards (12 apart); sections 32 apart; the note 40 below the last one.
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.strong("Tests."), .soft(" The same few every 6–8 weeks show how far you've come.")], size: 32)
                    VStack(alignment: .leading, spacing: Layout.section) {
                        VStack(alignment: .leading, spacing: Space.s) {
                            statusCard
                            seasonChart
                        }
                        VStack(alignment: .leading, spacing: Space.s) {
                            SectionHeader("Body", subtitle: "Power, speed, strength.")
                            ForEach(tests.filter { $0.level == .body }) { testRow($0) }
                        }
                        if let sportTest = tests.first(where: { $0.level == .sport }) {
                            VStack(alignment: .leading, spacing: Space.s) {
                                SectionHeader("Your sport", subtitle: "One test of a skill that matters in your sport.")
                                testRow(sportTest)
                            }
                        }
                        Text("Test on a fresh day — not after a hard workout or a game — after a proper warm-up.")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, Space.xxxl - Layout.section)
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
                .containerRelativeFrame(.horizontal)
            }
            .scrollIndicators(.hidden)
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .sheet(item: $running, onDismiss: { results = BenchmarkStore.results }) { test in
                BenchmarkRunView(test: test)
            }
            .sheet(item: $detail, onDismiss: { results = BenchmarkStore.results }) { test in
                BenchmarkHistoryView(test: test)
            }
        }
    }

    private var statusCard: some View {
        let (title, text, _): (String, String, Color) = {
            switch status {
            case .firstTime: return ("Your first tests", "These results are your starting point. In 6 weeks you test again and see what changed.", AppTheme.accent)
            case .notYet(let days): return (tr("Next tests in \(days) days"), "Keep training — you'll see the difference.", AppTheme.green)
            case .due: return ("Test week", "It's been 6 weeks: time to see how much you've improved.", AppTheme.accent)
            case .overdue: return ("Tests are overdue", "It's been over 8 weeks. Test this week to keep your progress honest.", AppTheme.red)
            }
        }()
        // V8: the training (ember) card, the days until the next tests big when there's a count.
        return AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.45), radius: 200) {
            VStack(alignment: .leading, spacing: Space.xs) {
                if case .notYet(let days) = status {
                    BigFigure("\(days)", unit: days == 1 ? "day to your next tests" : "days to your next tests", size: 72)
                        .accessibilityLabel(title)
                } else {
                    Text(title)
                        .scaledFont(size: 32, weight: .regular, relativeTo: .largeTitle)
                        .tracking(-0.7)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                if let headline = BenchmarkMath.headline(results, tests: tests) {
                    Label(headline, systemImage: "arrow.up.right")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    /// Jump, sprint and strength over the season on one chart: each test's
    /// change since its first result, better always up.
    @ViewBuilder
    private var seasonChart: some View {
        let series = BenchmarkMath.seasonSeries(results, tests: tests)
        if Set(series.map(\.test)).count >= 1 {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Your season").scaledFont(size: 20, weight: .medium, relativeTo: .title3).foregroundStyle(AppTheme.ink)
                Chart(series) { point in
                    LineMark(x: .value("Date", point.date), y: .value("Change", point.percent))
                        .foregroundStyle(by: .value("Test", point.test))
                    PointMark(x: .value("Date", point.date), y: .value("Change", point.percent))
                        .foregroundStyle(by: .value("Test", point.test))
                }
                .chartYAxis { AxisMarks { value in
                    AxisGridLine().foregroundStyle(AppTheme.hairline)
                    AxisValueLabel { if let v = value.as(Double.self) { Text("\(Int(v))%") } }
                        .foregroundStyle(AppTheme.quietText)
                } }
                .frame(height: 180)
                .drawIn()
                Text("Change since your first test. Up is better for every test.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .cardStyle()
        }
    }

    private func testRow(_ test: BenchmarkTest) -> some View {
        let change = BenchmarkMath.change(results, test: test)
        return HStack(spacing: Space.s) {
            Button { detail = test } label: {
                HStack(alignment: .top, spacing: Space.s) {
                    // V9: the glyph on its own, no tinted tile (the rows' 28 pt glyph column), on the name's line.
                    Image(systemName: test.systemImage)
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(width: 28, height: 22)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(test.name)
                            .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                            .foregroundStyle(AppTheme.ink)
                        if let change {
                            BigFigure(test.unit.format(change.latest.value), size: 30)
                            if let delta = change.delta, let improved = change.improved {
                                Text(test.unit.formatChange(delta, higherIsBetter: test.higherIsBetter) + " than last time")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(improved ? AppTheme.green : AppTheme.secondaryText)
                            }
                            if let goal = BenchmarkGoals.goal(for: test.id) {
                                let progress = goal.progress(best: BenchmarkMath.best(results, test: test)?.value, higherIsBetter: test.higherIsBetter)
                                Text(progress.reached ? "Goal reached" : tr("Goal: \(test.unit.format(progress.toGo)) to go"))
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        } else {
                            Text("Not tested yet")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            // One row each: a glass pill, so the list isn't a column of charcoal actions.
            Button("Test") { running = test }
                .buttonStyle(.secondaryCompact)
                .accessibilityLabel(tr("Test \(test.name)"))
        }
        .cardStyle(padding: Layout.tile)
    }
}

// MARK: - One test's history

struct BenchmarkHistoryView: View {
    let test: BenchmarkTest

    @Environment(\.dismiss) private var dismiss
    @State private var results: [BenchmarkResult] = []
    @State private var pendingDelete: BenchmarkResult?
    @State private var goal: BenchmarkGoal?
    @State private var editingGoal = false
    @State private var target: Double = 0
    @State private var targetDate = Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now

    private var best: Double? { BenchmarkMath.best(results, test: test)?.value }

    /// A measurable goal: a number and a date, tracked from the tests.
    @ViewBuilder
    private var goalCard: some View {
        if editingGoal {
            VStack(alignment: .leading, spacing: Space.m) {
                Text("Your goal").scaledFont(size: 20, weight: .medium, relativeTo: .title3).foregroundStyle(AppTheme.ink)
                BigStepper(label: "Target", value: test.unit.format(target),
                           onMinus: { target = max(test.unit.goalStep(near: target), target - test.unit.goalStep(near: target)) },
                           onPlus: { target += test.unit.goalStep(near: target) })
                DatePicker("By", selection: $targetDate, in: Date.now..., displayedComponents: .date)
                    .font(.headline)
                ButtonRow {
                    Button("Cancel") { editingGoal = false }.buttonStyle(.secondary)
                    Button("Save goal") {
                        let saved = BenchmarkGoal(testID: test.id, target: target, by: targetDate, start: best)
                        BenchmarkGoals.set(saved, for: test.id)
                        goal = saved
                        editingGoal = false
                    }
                    .buttonStyle(.primary)
                }
            }
            .cardStyle()
        } else if let goal {
            let progress = goal.progress(best: best, higherIsBetter: test.higherIsBetter)
            VStack(alignment: .leading, spacing: Space.s) {
                HStack {
                    Label(tr("Goal: \(test.unit.format(goal.target)) by \(goal.by.formatted(.dateTime.month(.abbreviated).day()))"), systemImage: "flag")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                    Spacer()
                    Button("Remove") {
                        BenchmarkGoals.set(nil, for: test.id)
                        self.goal = nil
                    }
                    .buttonStyle(.quiet)
                }
                ProgressView(value: progress.fraction)
                    .tint(progress.reached ? AppTheme.green : AppTheme.accent)
                Text(progress.reached ? "Reached. Set a new one when you're ready." : tr("\(test.unit.format(progress.toGo)) to go"))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .cardStyle()
        } else if let best {
            Button {
                target = BenchmarkGoals.suggestedTarget(best: best, test: test)
                editingGoal = true
            } label: {
                Label("Set a goal", systemImage: "flag")
            }
            .buttonStyle(.secondary)
        }
    }

    private func chartValue(_ value: Double) -> Double {
        test.unit == .centimeters && Measure.imperial ? value / 2.54 : value
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → 24 → the cards (12 apart) → 32 → How to do it.
                VStack(alignment: .leading, spacing: Space.s) {
                    Headline([.strong(test.name), .soft(test.higherIsBetter ? ". Higher is better." : ". Lower is better.")], size: 32)
                        .padding(.bottom, Space.s)
                    if let best = BenchmarkMath.best(results, test: test) {
                        // V8: the best, big on the training card.
                        AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.5), radius: 190) {
                            VStack(alignment: .leading, spacing: Space.xs) {
                                Text("Your best")
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(AppTheme.secondaryText)
                                BigFigure(test.unit.format(best.value), size: 64)
                                Text(best.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if results.count >= 2 {
                        Chart(results) { result in
                            LineMark(x: .value("Date", result.date), y: .value(test.name, chartValue(result.value)))
                                .foregroundStyle(AuraTone.training.mark)
                            PointMark(x: .value("Date", result.date), y: .value(test.name, chartValue(result.value)))
                                .foregroundStyle(AuraTone.training.mark)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(height: 200)
                        .drawIn()
                        .cardStyle()
                    }
                    goalCard
                    // One list card of results, hairlines between.
                    VStack(spacing: 0) {
                        ForEach(Array(results.reversed().enumerated()), id: \.element.id) { index, result in
                            if index > 0 { Divider().overlay(AppTheme.hairline) }
                            HStack {
                                Text(result.date.formatted(date: .abbreviated, time: .omitted))
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Text(test.unit.format(result.value))
                                    .font(.headline.monospacedDigit())
                                    .foregroundStyle(AppTheme.ink)
                                Button { pendingDelete = result } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(AppTheme.secondaryText)
                                        .frame(width: 44, height: 44)
                                }
                                .buttonStyle(.pressable)
                                .accessibilityLabel("Delete this result")
                            }
                            .frame(minHeight: 56)
                        }
                    }
                    .scheduleRowCard()
                    SectionHeader("How to do it")
                        .padding(.top, Layout.section - Space.s)
                    HowToSteps(steps: test.howTo)
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
                .containerRelativeFrame(.horizontal)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .task {
                results = BenchmarkStore.results.filter { $0.testID == test.id }
                goal = BenchmarkGoals.goal(for: test.id)
            }
            .confirmationDialog("Delete this result?", isPresented: Binding(
                get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }
            ), titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let result = pendingDelete { BenchmarkStore.delete(result) }
                    results = BenchmarkStore.results.filter { $0.testID == test.id }
                    pendingDelete = nil
                }
                Button("Cancel", role: .cancel) { pendingDelete = nil }
            }
        }
    }
}

/// Numbered how-to steps, big and plain.
struct HowToSteps: View {
    let steps: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: Space.s) {
                    // V9: a glass step number (charcoal stays for the action).
                    Text("\(index + 1)")
                        .font(.subheadline.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 28, height: 28)
                        .background(AppTheme.glass, in: Circle())
                        .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                        .accessibilityHidden(true)
                    Text(step)
                        .font(.body)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// MARK: - Doing a test

/// How-to first, then the right tool: camera, stopwatch, counter or typing it in.
struct BenchmarkRunView: View {
    let test: BenchmarkTest

    @Environment(\.dismiss) private var dismiss
    @State private var typing = false
    @State private var typed = ""
    @State private var saved: Double?
    /// The test the saved result belongs to (the sprint saves 10 m and 30 m).
    @State private var savedTest: BenchmarkTest?
    @State private var newBest = false
    @Environment(\.modelContext) private var modelContext
    #if os(iOS)
    @Environment(\.requestReview) private var requestReview
    #endif

    /// A low check-in today or a game rated poorly today or yesterday: no
    /// good moment to ask for a rating, even after a new best.
    private func roughDay(now: Date = .now) -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return true }
        let checkIns = (try? modelContext.fetch(FetchDescriptor<CheckIn>(predicate: #Predicate { $0.date >= today }))) ?? []
        let games = (try? modelContext.fetch(FetchDescriptor<Competition>(predicate: #Predicate { $0.date >= yesterday && $0.date <= now }))) ?? []
        let ratedToday = CompetitionStore.results().values.filter { calendar.isDate($0.savedAt, inSameDayAs: now) }.map(\.rating)
        let ratings = games.compactMap { CompetitionStore.rating(for: $0.id) } + ratedToday
        return RatingMoment.roughDay(gameRatings: ratings, bands: checkIns.map(\.readinessBand))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → 24 → the steps and the tool, 12 apart.
                VStack(alignment: .leading, spacing: Space.s) {
                    Headline([.strong(test.name), .soft(test.higherIsBetter ? ". Do your best — higher is better." : ". Do your best — faster is better.")], size: 32)
                        .padding(.bottom, Space.s)
                    if let saved {
                        savedCard(saved, test: savedTest ?? test)
                    } else {
                        HowToSteps(steps: test.howTo)
                        if typing || test.runner == .entry {
                            entry
                        } else {
                            tool
                            Button("I measured it another way — type it in") { typing = true }
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
                .containerRelativeFrame(.horizontal)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
        }
    }

    @ViewBuilder
    private var tool: some View {
        switch test.runner {
        case .jumpVideo:
            #if os(iOS) && !APP_EXTENSION
            if ProAccess.isPro {
                JumpVideoTest { centimeters in save(centimeters) }
            } else {
                // Free: type the result in; the camera measurement is Pro.
                ProLockCard(feature: .videoJumpTest, title: "Measure it with the camera",
                            message: "Film your jump in slow motion, or type in a result.")
                entry
            }
            #else
            entry
            #endif
        case .sprintStopwatch:
            SprintStopwatch { tenMetres, thirtyMetres in
                if let tenMetres { BenchmarkStore.record(tenMetres, for: BenchmarkCatalog.sprint10) }
                save(thirtyMetres, as: BenchmarkCatalog.sprint30)
            }
        case .stopwatch:
            TestStopwatch { seconds in save(seconds) }
        case .counter:
            TestCounter(maximum: test.unit == .outOf10 ? 10 : nil, timeLimit: test.timeLimit) { count in save(Double(count)) }
        case .entry:
            entry
        }
    }

    private var unitLabel: String {
        switch test.unit {
        case .centimeters: Measure.imperial ? "inches" : "cm"
        case .seconds: "seconds"
        case .reps: "reps"
        case .outOf10: "out of 10"
        }
    }

    private var entry: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(tr("Your result (\(unitLabel))"))
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
            TextField(unitLabel, text: $typed)
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
                .scaledFont(size: 34, weight: .light, relativeTo: .largeTitle, monospacedDigit: true)
                .fieldSurface()
            if test.unit == .seconds {
                Text("For longer runs you can type minutes and seconds, like 6:12.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Button("Save") {
                if let value = Self.parse(typed, unit: test.unit) {
                    save(test.unit == .centimeters ? Measure.centimetres(fromTyped: value) : value)
                }
            }
            .buttonStyle(.primary)
            .disabled(Self.parse(typed, unit: test.unit) == nil)
        }
    }

    /// "33", "4,52", "6:12" (minutes:seconds).
    nonisolated static func parse(_ text: String, unit: BenchmarkUnit) -> Double? {
        let cleaned = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        if unit == .seconds, cleaned.contains(":") {
            let parts = cleaned.split(separator: ":")
            guard parts.count == 2, let minutes = Double(parts[0]), let seconds = Double(parts[1]), seconds < 60 else { return nil }
            return minutes * 60 + seconds
        }
        guard let value = Double(cleaned), value > 0 else { return nil }
        if unit == .outOf10, value > 10 { return nil }
        return value
    }

    private func save(_ value: Double, as target: BenchmarkTest? = nil) {
        newBest = BenchmarkMath.isPersonalBest(value, test: target ?? test, before: BenchmarkStore.results)
        BenchmarkStore.record(value, for: target ?? test)
        savedTest = target ?? test
        saved = value
    }

    private func savedCard(_ value: Double, test: BenchmarkTest) -> some View {
        let change = BenchmarkMath.change(BenchmarkStore.results, test: test)
        let goal = BenchmarkGoals.goal(for: test.id)
        let goalReached = goal.map { $0.progress(best: value, higherIsBetter: test.higherIsBetter).reached } ?? false
        // V8: the result, big on the training card.
        return AuraCard(.training, focus: UnitPoint(x: 0.5, y: 0.4), radius: 220) {
            VStack(spacing: Space.s) {
                Image(systemName: newBest ? "trophy.fill" : "checkmark.circle.fill")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(AppTheme.ink)
                    .accessibilityHidden(true)
                    .sensoryFeedback(.success, trigger: newBest)
                if newBest {
                    Text(goalReached ? "New personal best. Goal reached" : "New personal best")
                        .font(.title3)
                        .foregroundStyle(AppTheme.ink)
                }
                Text(test.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.secondaryText)
                BigFigure(test.unit.format(value), size: 72)
                if let delta = change?.delta, let improved = change?.improved {
                    Text(test.unit.formatChange(delta, higherIsBetter: test.higherIsBetter) + " than last time")
                        .font(.title3.monospacedDigit())
                        .foregroundStyle(improved ? AppTheme.ink : AppTheme.secondaryText)
                    if !improved {
                        Text("Look at the trend over months, not one day.")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    Text("Saved. This is your starting point.")
                        .font(.title3)
                        .foregroundStyle(AppTheme.ink)
                }
                ConfirmCircleButton {
                    #if os(iOS)
                    // A good moment (a new best, not on a rough day) is the only time we ask for a rating.
                    if newBest, RatingMoment.consume(firstUse: RatingMoment.firstUse, roughDay: roughDay()) {
                        requestReview()
                    }
                    #endif
                    dismiss()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Tools

/// A partner's stopwatch for the sprint: Go, 10 m, Stop.
struct SprintStopwatch: View {
    let onDone: (_ tenMetres: Double?, _ thirtyMetres: Double) -> Void

    @State private var startedAt: Date?
    @State private var split: Double?
    @State private var finished: Double?

    var body: some View {
        VStack(spacing: Space.m) {
            TimelineView(.animation(minimumInterval: 0.02, paused: startedAt == nil || finished != nil)) { context in
                let elapsed = finished ?? startedAt.map { context.date.timeIntervalSince($0) } ?? 0
                Text(String(format: "%.2f s", elapsed))
                    .font(.system(size: 64, weight: .light).monospacedDigit())
                    .foregroundStyle(AppTheme.ink)
                    .frame(maxWidth: .infinity)
            }
            if let split {
                Text(String(format: "10 m: %.2f s", split))
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }
            if let finished {
                Button("Save") { onDone(split, finished) }
                    .buttonStyle(.primary)
                Button("Run again") { reset() }
                    .buttonStyle(.secondary)
            } else if let startedAt {
                if split == nil {
                    bigButton("10 m", primary: false) { split = Date.now.timeIntervalSince(startedAt) }
                }
                bigButton("Stop at 30 m") { finished = Date.now.timeIntervalSince(startedAt) }
            } else {
                bigButton("Go") { startedAt = .now }
            }
        }
        .cardStyle()
    }

    private func reset() {
        startedAt = nil
        split = nil
        finished = nil
    }
}

/// A stopwatch: start, stop, save.
struct TestStopwatch: View {
    let onDone: (Double) -> Void

    @State private var startedAt: Date?
    @State private var finished: Double?

    var body: some View {
        VStack(spacing: Space.m) {
            TimelineView(.animation(minimumInterval: 0.05, paused: startedAt == nil || finished != nil)) { context in
                let elapsed = finished ?? startedAt.map { context.date.timeIntervalSince($0) } ?? 0
                Text(elapsed >= 100 ? BenchmarkUnit.seconds.format(elapsed) : String(format: "%.1f s", elapsed))
                    .font(.system(size: 64, weight: .light).monospacedDigit())
                    .foregroundStyle(AppTheme.ink)
                    .frame(maxWidth: .infinity)
            }
            if let finished {
                Button("Save") { onDone((finished * 100).rounded() / 100) }
                    .buttonStyle(.primary)
                Button("Start over") { startedAt = nil; self.finished = nil }
                    .buttonStyle(.secondary)
            } else if let startedAt {
                bigButton("Stop") { finished = Date.now.timeIntervalSince(startedAt) }
            } else {
                bigButton("Start") { startedAt = .now }
            }
        }
        .cardStyle()
    }
}

/// A huge tap counter, with an optional countdown for "in 60 s" tests.
struct TestCounter: View {
    let maximum: Int?
    let timeLimit: Int?
    let onDone: (Int) -> Void

    @State private var count = 0
    @State private var timerStart: Date?
    @State private var timeUp = false

    var body: some View {
        VStack(spacing: Space.m) {
            if let timeLimit {
                TimelineView(.animation(minimumInterval: 0.2, paused: timerStart == nil || timeUp)) { context in
                    let left = timerStart.map { max(0, Double(timeLimit) - context.date.timeIntervalSince($0)) } ?? Double(timeLimit)
                    Text(timeUp ? "Time" : "\(Int(left.rounded(.up))) s")
                        .scaledFont(size: 34, weight: .light, relativeTo: .title, monospacedDigit: true)
                        .foregroundStyle(timeUp ? AppTheme.ink : AppTheme.secondaryText)
                }
                if timerStart == nil {
                    Button { timerStart = .now } label: { Label(tr("Start the \(timeLimit) s timer"), systemImage: "timer") }
                        .buttonStyle(.secondary)
                }
            }
            Button {
                guard !timeUp, maximum.map({ count < $0 }) ?? true else { return }
                count += 1
                #if os(iOS)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                #endif
            } label: {
                Text("\(count)")
                    .font(.system(size: 80, weight: .thin).monospacedDigit())
                    .foregroundStyle(AppTheme.onAccent)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .background(timeUp ? AppTheme.secondaryText : AppTheme.accent, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(tr("Count: \(count). Tap to add one."))
            ButtonRow {
                Button { count = max(0, count - 1) } label: { Label("One less", systemImage: "minus") }
                    .buttonStyle(.secondary)
                Button("Save") { onDone(count) }
                    .buttonStyle(.primary)
            }
        }
        .task(id: timerStart) {
            guard let timerStart, let timeLimit else { return }
            let wait = Double(timeLimit) - Date.now.timeIntervalSince(timerStart)
            try? await Task.sleep(nanoseconds: UInt64(max(0, wait) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            timeUp = true
            #if os(iOS)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            #endif
        }
        .cardStyle()
    }
}

/// The big start/stop buttons: charcoal for the one tap that matters now, glass for the extra split.
@MainActor
private func bigButton(_ title: String, primary: Bool = true, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(title)
            .font(.title.weight(.medium))
            .foregroundStyle(primary ? AppTheme.onAccent : AppTheme.ink)
            .frame(maxWidth: .infinity, minHeight: 88)
            // Nested in a card: the tile radius (card 28 → tile 20).
            .background(primary ? AppTheme.accent : AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .strokeBorder(primary ? Color.clear : AppTheme.glassEdge, lineWidth: 1)
            }
    }
    .buttonStyle(.pressable)
}
