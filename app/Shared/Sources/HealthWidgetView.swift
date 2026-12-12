import Charts
import MapKit
import SwiftUI

// The health insights widgets (owner, 2026-11-19). V8: a dark plate per
// measurement with its colour's aura behind the number, the athlete's own
// line under it, one plain sentence, tap for the whole story. Every value is
// from Apple Health; a widget only exists when its data does
// (`HealthWidgetRegistry`).

extension HealthMetric: Identifiable {
    public var id: String { rawValue }

    /// The colour of its kind: heart ember, variability magenta, activity
    /// green, sleep and breathing blue, body calm white.
    var tint: Color {
        if self == .heartRateVariability { return AuraTone.mind.mark }
        if self == .respiratoryRate || self == .bloodOxygen { return AuraTone.body.mark }
        switch category {
        case .heart, .recovery: return AuraTone.training.mark
        case .activity: return AuraTone.game.mark
        case .sleep: return AuraTone.body.mark
        // V9: on the mist the old pale "calm white" was unreadable; body measurements read in the quiet ink.
        case .body: return AppTheme.secondaryText
        }
    }

    /// Shown as a big card with a chart; the rest are tiles.
    var isFeatured: Bool { [.restingHeartRate, .heartRateVariability, .exerciseMinutes, .steps, .heartRate].contains(self) }
}

/// "Updated 08:12" / "Updated yesterday".
enum HealthTime {
    static func updated(_ date: Date?, prefix: String = "Updated", now: Date = .now) -> String? {
        guard let date else { return nil }
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: now) { return prefix + " " + date.formatted(date: .omitted, time: .shortened) }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: yesterday) {
            return prefix + " yesterday"
        }
        return prefix + " " + date.formatted(.dateTime.month(.abbreviated).day())
    }
}

/// The frosted plate every health widget sits on (V9: glass on the mist; the colour stays in the label and the line,
/// never a wash behind it). `tint` is kept for callers.
struct HealthPlate<Content: View>: View {
    let tint: Color
    var padding: CGFloat = Layout.card
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface()
    }
}

/// A widget's label row: symbol and name in its colour, "updated" on the right.
struct HealthLabel: View {
    let title: String
    let symbol: String
    let tint: Color
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: Space.xs) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: Space.xs)
            if let trailing {
                Text(trailing)
                    .font(.caption)
                    .foregroundStyle(AppTheme.quietText)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - One measurement

/// A featured measurement: the number, four weeks of the athlete's own line
/// (touch to read any day), and what it means against their usual.
struct HealthMetricCard: View {
    let summary: HealthSummary
    let series: HealthSeries
    let open: () -> Void

    @State private var selected: Date?
    private var metric: HealthMetric { summary.metric }

    private var selectedDay: HealthDay? {
        guard let selected else { return nil }
        return series.days.min { abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected)) }
    }

    var body: some View {
        HealthPlate(tint: metric.tint) {
            VStack(alignment: .leading, spacing: Space.s) {
                HealthLabel(title: metric.title, symbol: metric.symbol, tint: metric.tint,
                            trailing: selectedDay.map { $0.date.formatted(.dateTime.weekday(.abbreviated).day()) }
                                ?? HealthTime.updated(summary.currentDate))
                HStack(alignment: .center, spacing: Space.s) {
                    if let value = selectedDay?.value ?? summary.shownValue {
                        BigFigure(metric.format(value), unit: metric.unit(), size: 46)
                            .animation(.smooth(duration: 0.2), value: selectedDay?.date)
                    }
                    Spacer(minLength: 0)
                }
                HealthChart(series: series, usual: summary.usual, goal: nil, tint: metric.tint, selected: $selected)
                    .frame(height: 96)
                Text(summary.line())
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: open)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(metric.title): \(summary.shownValue.map { "\(metric.format($0)) \(metric.unit())" } ?? "no reading"). \(summary.line())")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: "More") { open() }
    }
}

/// A smaller measurement: number, two weeks as a line, one short note.
struct HealthMetricTile: View {
    let summary: HealthSummary
    let series: HealthSeries
    let open: () -> Void

    private var metric: HealthMetric { summary.metric }

    var body: some View {
        Button(action: open) {
            HealthPlate(tint: metric.tint, padding: Layout.tile) {
                VStack(alignment: .leading, spacing: Space.xs) {
                    Label(metric.title, systemImage: metric.symbol)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(metric.tint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    if let value = summary.shownValue {
                        BigFigure((metric.showsDeviation && value > 0 ? "+" : "") + metric.format(value), unit: metric.unit(), size: 30)
                    }
                    // Tiles side by side are one height: the line and its note sit at the foot of each.
                    Spacer(minLength: 0)
                    Sparkline(points: Array(series.days.suffix(14)), tint: metric.tint, bars: metric.aggregation == .sum)
                        .frame(height: 30)
                    Text(HealthNotes.short(summary) ?? HealthTime.updated(summary.currentDate) ?? "")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("\(metric.title): \(summary.shownValue.map { "\(metric.format($0)) \(metric.unit())" } ?? "no reading"). \(summary.line())")
    }
}

enum HealthNotes {
    /// "3 above usual", "+12 % vs last week", "Your usual".
    static func short(_ summary: HealthSummary) -> String? {
        let metric = summary.metric
        if metric.showsDeviation { return "vs your usual" }
        switch metric.aggregation {
        case .sum:
            guard let week = summary.week, let before = summary.previousWeek, before > 0 else { return nil }
            let change = (week - before) / before
            if abs(change) < 0.05 { return "Like last week" }
            return tr("\(change > 0 ? "+" : "−")\(Int((abs(change) * 100).rounded())) % vs last week")
        case .average:
            guard let current = summary.current, let usual = summary.usual, usual != 0 else { return nil }
            if abs(current - usual) / abs(usual) < 0.03 { return "Your usual" }
            return tr("\(metric.format(abs(current - usual))) \(current > usual ? "above" : "below") usual")
        }
    }
}

/// Four weeks (or more) of one measurement: bars for daily totals, a line
/// with its daily range for readings, the usual dashed, touch to read a day.
struct HealthChart: View {
    let series: HealthSeries
    let usual: Double?
    let goal: Double?
    let tint: Color
    @Binding var selected: Date?

    private var metric: HealthMetric { series.metric }
    private var days: [HealthDay] { series.days }
    /// The day the finger is on, for one selection tick per day passed.
    private var selectedDate: Date? {
        guard let selected else { return nil }
        return days.min { abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected)) }?.date
    }

    var body: some View {
        Chart {
            if let reference = goal ?? usual {
                RuleMark(y: .value("Usual", reference))
                    .foregroundStyle(AppTheme.ink.opacity(0.28))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
            }
            // The twin's charts are lines with dots, straight segments (owner); daily totals too, today's dot in full.
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                if metric.aggregation == .sum {
                    LineMark(x: .value("Day", day.date, unit: .day), y: .value(metric.title, day.value))
                        .foregroundStyle(tint.opacity(0.45))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    PointMark(x: .value("Day", day.date, unit: .day), y: .value(metric.title, day.value))
                        .foregroundStyle(index == days.count - 1 ? tint : tint.opacity(0.5))
                        .symbolSize(index == days.count - 1 ? 36 : 14)
                } else {
                    if let low = day.low, let high = day.high, high > low {
                        AreaMark(x: .value("Day", day.date), yStart: .value("Low", low), yEnd: .value("High", high))
                            .foregroundStyle(tint.opacity(0.12))
                    }
                    LineMark(x: .value("Day", day.date), y: .value(metric.title, day.value))
                        .foregroundStyle(tint)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
            }
            if let selected, let day = days.min(by: { abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected)) }) {
                if metric.aggregation == .sum {
                    RuleMark(x: .value("Day", day.date, unit: .day))
                        .foregroundStyle(AppTheme.ink.opacity(0.35))
                        .lineStyle(StrokeStyle(lineWidth: 1))
                } else {
                    RuleMark(x: .value("Day", day.date))
                        .foregroundStyle(AppTheme.ink.opacity(0.35))
                        .lineStyle(StrokeStyle(lineWidth: 1))
                    PointMark(x: .value("Day", day.date), y: .value(metric.title, day.value))
                        .foregroundStyle(AppTheme.ink)
                        .symbolSize(40)
                }
            } else if metric.aggregation == .average, let last = days.last {
                PointMark(x: .value("Day", last.date), y: .value(metric.title, last.value))
                    .foregroundStyle(AppTheme.ink)
                    .symbolSize(28)
            }
        }
        .chartXSelection(value: $selected)
        .sensoryFeedback(Haptics.pick, trigger: selectedDate)
        .drawIn()
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated)).foregroundStyle(AppTheme.quietText)
            }
        }
        .chartYAxis(.hidden)
        .chartYScale(domain: yDomain)
        .accessibilityHidden(true)
    }

    private var yDomain: ClosedRange<Double> {
        var values = days.map(\.value) + days.compactMap(\.low) + days.compactMap(\.high)
        if let reference = goal ?? usual { values.append(reference) }
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        if metric.aggregation == .sum { return 0...max(high * 1.1, 1) }
        let pad = max((high - low) * 0.2, abs(high) * 0.01, 0.1)
        return (low - pad)...(high + pad)
    }
}

/// A tile's two weeks: a quiet line with its newest day as a dot (daily totals too — never bars).
struct Sparkline: View {
    let points: [HealthDay]
    let tint: Color
    let bars: Bool

    var body: some View {
        Chart {
            ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                LineMark(x: .value("Day", point.date, unit: .day), y: .value("Value", point.value))
                    .foregroundStyle(bars ? tint.opacity(0.5) : tint)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                if index == points.count - 1 {
                    PointMark(x: .value("Day", point.date, unit: .day), y: .value("Value", point.value))
                        .foregroundStyle(tint)
                        .symbolSize(18)
                }
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: domain)
        .accessibilityHidden(true)
    }

    private var domain: ClosedRange<Double> {
        let values = points.map(\.value)
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        if bars { return 0...max(high, 1) }
        let pad = max((high - low) * 0.25, abs(high) * 0.005, 0.05)
        return (low - pad)...(high + pad)
    }
}

// MARK: - Recovery

/// The morning in one word, from resting heart rate and HRV against the
/// usual. Not a medical or validated score; the numbers sit under it.
struct HealthRecoveryWidget: View {
    let reading: HealthRecovery.Reading
    let readinessDays: [(date: Date, band: ReadinessBand?)]

    var body: some View {
        AuraCard(.body, focus: UnitPoint(x: 0.85, y: 0.15), radius: 230) {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("This morning")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text((reading.recovery ?? .learning).word)
                    .font(.system(size: 44, weight: .light))
                    .tracking(-1.2)
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    ForEach(reading.lines, id: \.self) { line in
                        Text(line)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.ink.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if readinessDays.contains(where: { $0.band != nil }) {
                    VStack(alignment: .leading, spacing: Space.xs) {
                        Text("How you felt this week")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AppTheme.ink.opacity(0.7))
                        HStack(spacing: Space.xs) {
                            ForEach(Array(readinessDays.enumerated()), id: \.offset) { _, day in
                                VStack(spacing: Space.xs) {
                                    Capsule()
                                        .fill(day.band.map(TwinTrends.readinessColor) ?? AppTheme.ink.opacity(0.15))
                                        .frame(height: 6)
                                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(AppTheme.ink.opacity(0.7))
                                }
                                .frame(maxWidth: .infinity)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(day.band.map(TwinTrends.readinessWord) ?? "no check-in")")
                            }
                        }
                    }
                    .padding(.top, Space.xxs)
                }
                Text("Against your own usual, not a medical score.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.ink.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Sleep

/// Last night big, its stages, and two weeks of nights.
struct HealthSleepWidget: View {
    let nights: [HealthNight]

    private var now: Date { .now }
    private var lastNight: HealthNight? { nights.last { Calendar.current.isDate($0.morning, inSameDayAs: now) } }
    /// The athlete's own average of the shown nights: bars at or above it are brighter (no population line).
    private var ownAverage: Double {
        let shown = nights.suffix(14).map(\.asleepHours)
        return shown.isEmpty ? 0 : shown.reduce(0, +) / Double(shown.count)
    }

    private var sleepDomain: ClosedRange<Double> {
        let hours = nights.suffix(14).map(\.asleepHours)
        guard let low = hours.min(), let high = hours.max() else { return 0...11 }
        return max(0, low.rounded(.down) - 1)...(high.rounded(.up) + 1)
    }

    var body: some View {
        AuraCard(.calm) {
            VStack(alignment: .leading, spacing: Space.s) {
                HealthLabel(title: "Sleep", symbol: "moon.zzz.fill", tint: AuraTone.body.mark,
                            trailing: lastNight == nil ? "Last measured" : "Last night")
                if let shown = lastNight ?? nights.last {
                    let minutes = Int((shown.asleepHours * 60).rounded())
                    HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                        BigFigure("\(minutes / 60)", unit: "h", size: 56)
                        BigFigure(String(format: "%02d", minutes % 60), unit: "min", size: 56)
                    }
                    if let stages = shown.stages {
                        SleepStagesBar(stages: stages).padding(.bottom, Space.xs)
                    }
                }
                Chart {
                    // A line with its dots (owner: never bars): last night in full, nights at or above their own average
                    // brighter than the rest.
                    ForEach(Array(nights.suffix(14).enumerated()), id: \.offset) { index, night in
                        let last = index == min(nights.count, 14) - 1
                        LineMark(x: .value("Night", night.morning, unit: .day), y: .value("Hours", night.asleepHours))
                            .foregroundStyle(AuraTone.body.mark.opacity(0.45))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                        PointMark(x: .value("Night", night.morning, unit: .day), y: .value("Hours", night.asleepHours))
                            .foregroundStyle(last ? AuraTone.body.mark : AuraTone.body.mark.opacity(night.asleepHours >= ownAverage ? 0.7 : 0.38))
                            .symbolSize(last ? 40 : 20)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated)).foregroundStyle(AppTheme.quietText)
                    }
                }
                .chartYAxis(.hidden)
                // Fitted to the athlete's own nights (an hour either side), so the line fills the plot instead of
                // hugging its top edge over an empty band.
                .chartYScale(domain: sleepDomain)
                .frame(height: 110)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Sleep each night, the last two weeks")
                if let line = WearableRead.ownSleepLine(nights.suffix(14).map { TwinPoint(date: $0.morning, value: $0.asleepHours) }) {
                    Text(line)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// When sleep starts and ends, night by night: each night a bar from
/// falling asleep to waking, the average times big.
struct HealthSleepScheduleWidget: View {
    let nights: [HealthNight]
    let summary: SleepSchedule.Summary

    private func minutes(_ date: Date, _ morning: Date) -> Double {
        date.timeIntervalSince(Calendar.current.startOfDay(for: morning)) / 60
    }

    var body: some View {
        HealthPlate(tint: AuraTone.body.mark) {
            VStack(alignment: .leading, spacing: Space.s) {
                HealthLabel(title: "Sleep rhythm", symbol: "bed.double.fill", tint: AuraTone.body.mark, trailing: tr("\(summary.nights) nights"))
                HStack(alignment: .top, spacing: Space.xl) {
                    FigureStat(SleepSchedule.clock(summary.bedtime), label: "Asleep", size: 30)
                    FigureStat(SleepSchedule.clock(summary.wake), label: "Awake", size: 30)
                }
                Chart {
                    // Each night a thin line from falling asleep to waking, a dot at each end (lines with dots, never bars).
                    ForEach(Array(nights.suffix(14).enumerated()), id: \.offset) { _, night in
                        RuleMark(xStart: .value("Asleep", minutes(night.fellAsleep, night.morning)),
                                 xEnd: .value("Awake", minutes(night.wokeUp, night.morning)),
                                 y: .value("Night", night.morning, unit: .day))
                            .foregroundStyle(AuraTone.body.mark.opacity(0.4))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round))
                        PointMark(x: .value("Asleep", minutes(night.fellAsleep, night.morning)), y: .value("Night", night.morning, unit: .day))
                            .foregroundStyle(AuraTone.body.mark)
                            .symbolSize(16)
                        PointMark(x: .value("Awake", minutes(night.wokeUp, night.morning)), y: .value("Night", night.morning, unit: .day))
                            .foregroundStyle(AuraTone.body.mark.opacity(0.6))
                            .symbolSize(16)
                    }
                    RuleMark(x: .value("Average", summary.bedtime))
                        .foregroundStyle(AppTheme.ink.opacity(0.3))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                }
                .chartXAxis {
                    AxisMarks(values: [-180.0, 0.0, 180.0, 360.0, 540.0]) { value in
                        AxisValueLabel {
                            Text(SleepSchedule.clock(value.as(Double.self) ?? 0))
                        }
                        .foregroundStyle(AppTheme.quietText)
                    }
                }
                .chartYAxis(.hidden)
                .frame(height: 130)
                .accessibilityHidden(true)
                Text(SleepSchedule.line(summary))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Last night split by stage: one bar, deep → core → REM, and the minutes
/// under it. Deep is where the body rebuilds; REM where the day's skills settle.
struct SleepStagesBar: View {
    let stages: SleepStages

    private struct Part: Identifiable {
        let label: String
        let minutes: Double
        let color: Color
        var id: String { label }
    }

    private var parts: [Part] {
        // V9: one hue in steps (the body's violet), not the old V8 blues.
        [Part(label: "Deep", minutes: stages.deep, color: AuraTone.body.mark),
         Part(label: "Core", minutes: stages.core, color: AuraTone.body.mark.opacity(0.55)),
         Part(label: "REM", minutes: stages.rem, color: AuraTone.body.mark.opacity(0.3)),
         Part(label: "Awake", minutes: stages.awake, color: AppTheme.ink.opacity(0.2))]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            GeometryReader { proxy in
                let shown = parts.filter { $0.minutes > 0 }
                let total = max(1, shown.reduce(0) { $0 + $1.minutes })
                let gaps = CGFloat(max(0, shown.count - 1)) * 3
                HStack(spacing: 3) {
                    ForEach(shown) { part in
                        Capsule()
                            .fill(part.color)
                            .frame(width: max(6, (proxy.size.width - gaps) * part.minutes / total))
                    }
                }
            }
            .frame(height: 10)
            HStack(alignment: .top, spacing: 0) {
                ForEach(parts.filter { $0.minutes > 0 }) { part in
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        HStack(spacing: Space.xs) {
                            Circle().fill(part.color).frame(width: 6, height: 6)
                            Text(part.label)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Text(SleepMath.label(part.minutes / 60))
                            .font(.subheadline.weight(.light).monospacedDigit())
                            .foregroundStyle(AppTheme.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tr("Last night by stage: deep \(SleepMath.label(stages.deep / 60)), core \(SleepMath.label(stages.core / 60)), REM \(SleepMath.label(stages.rem / 60)), awake \(SleepMath.label(stages.awake / 60))"))
    }
}

// MARK: - Workouts

/// Workouts from every app and device in Health, counted once, with an
/// effort word and the route where one was recorded.
struct HealthWorkoutsWidget: View {
    let workouts: [HealthWorkout]
    let age: Int
    let openRoute: (HealthWorkout) -> Void

    private var recent: [HealthWorkout] {
        let start = Calendar.current.date(byAdding: .day, value: -13, to: Calendar.current.startOfDay(for: .now)) ?? .now
        return workouts.filter { $0.start >= start }
    }

    private var weekMinutes: Int {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .now
        return workouts.filter { $0.start >= start }.reduce(0) { $0 + $1.minutes }
    }

    var body: some View {
        AuraCard(.training, focus: UnitPoint(x: 0.15, y: 0.1), radius: 200) {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Workout minutes, last 7 days")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                BigFigure("\(weekMinutes)", unit: "min", size: 52)
                VStack(spacing: 0) {
                    ForEach(Array(recent.prefix(6).enumerated()), id: \.element.id) { index, workout in
                        if index > 0 { Rectangle().fill(AppTheme.ink.opacity(0.12)).frame(height: 1) }
                        row(workout)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ workout: HealthWorkout) -> some View {
        let effort = WearableLoad.effort(averageHeartRate: workout.averageHeartRate, minutes: workout.minutes, age: age)
        var details = [workout.start.formatted(.dateTime.weekday(.wide)), tr("\(workout.minutes) min")]
        if let km = workout.distanceKm { details.append("\(HealthMetric.distance.format(km)) \(HealthMetric.distance.unit())") }
        if let bpm = workout.averageHeartRate { details.append(tr("\(Int(bpm.rounded())) bpm")) }
        return HStack(spacing: Space.s) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(workout.activity)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                Text(details.joined(separator: " · "))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(AppTheme.ink.opacity(0.75))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            Spacer(minLength: Space.xs)
            if workout.hasRoute {
                Button { openRoute(workout) } label: {
                    // V9: a round glass button, thin glyph, in a 44 pt target.
                    Image(systemName: "map")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 36, height: 36)
                        .background(AppTheme.glass, in: Circle())
                        .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(tr("Route of the \(workout.activity.lowercased())"))
            }
            Text(Self.effortWord(effort))
                .font(.caption.weight(.medium))
                .foregroundStyle(effort >= 7 ? AppTheme.onAccent : AppTheme.ink)
                .padding(.horizontal, Space.xs)
                .padding(.vertical, Space.xxs)
                .background(effort >= 7 ? AppTheme.ink : AppTheme.ink.opacity(0.16), in: Capsule())
        }
        .padding(.vertical, Space.s)
    }

    static func effortWord(_ effort: Int) -> String {
        switch effort {
        case ..<5: "Easy"
        case 5...6: "Steady"
        case 7...8: "Hard"
        default: "Very hard"
        }
    }
}

/// One workout's GPS route on a map.
struct HealthRouteSheet: View {
    let workout: HealthWorkout
    @Environment(\.dismiss) private var dismiss
    @State private var points: [RoutePoint]?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Space.l) {
                Headline([.strong(workout.activity + "."),
                          .soft(" " + workout.start.formatted(.dateTime.weekday(.wide).hour().minute()))], size: 34)
                HStack(spacing: Space.xl) {
                    FigureStat("\(workout.minutes)", unit: "min", label: "Time", size: 30)
                    if let km = workout.distanceKm {
                        FigureStat(HealthMetric.distance.format(km), unit: HealthMetric.distance.unit(), label: "Distance", size: 30)
                    }
                    if let bpm = workout.averageHeartRate {
                        FigureStat("\(Int(bpm.rounded()))", unit: "bpm", label: "Average", size: 30)
                    }
                }
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(AppTheme.tile)
                    if let points, points.count > 1 {
                        Map(initialPosition: .automatic) {
                            MapPolyline(coordinates: points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) })
                                .stroke(AuraTone.training.mark, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                        }
                        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
                        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                        .transition(.opacity)
                    } else if points != nil {
                        EmptyNote(systemImage: "map", title: "No route could be read for this workout.")
                    } else {
                        ProgressView().tint(AppTheme.ink)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.easeOut(duration: 0.3), value: points?.count)
                Text(tr("Recorded by \(workout.source). Your route stays on your phone."))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.quietText)
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Layout.actionBottom)
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .task {
                if DemoData.isEnabled {
                    points = HealthDemo.route()
                } else {
                    points = await HealthKitManager.shared.route(forWorkout: workout.id)
                }
            }
        }
    }
}

// MARK: - The whole story of one measurement

struct HealthMetricDetail: View {
    let summary: HealthSummary
    let series: HealthSeries
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Date?

    private var metric: HealthMetric { summary.metric }
    /// The day under the finger while the chart is dragged (as on the card): its value and date replace today's.
    private var selectedDay: HealthDay? {
        guard let selected else { return nil }
        return series.days.min { abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected)) }
    }
    private var lowest: Double? { series.days.suffix(28).map { $0.low ?? $0.value }.min() }
    private var highest: Double? { series.days.suffix(28).map { $0.high ?? $0.value }.max() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.icon(metric.symbol), .strong(" " + metric.title + ".")], size: 34)
                    if let value = selectedDay?.value ?? summary.shownValue {
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            BigFigure((metric.showsDeviation && value > 0 ? "+" : "") + metric.format(value), unit: metric.unit(), size: 64)
                                .animation(.smooth(duration: 0.2), value: selectedDay?.date)
                            Text(selectedDay.map { $0.date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)) }
                                 ?? HealthTime.updated(summary.currentDate) ?? " ")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    HealthPlate(tint: metric.tint) {
                        HealthChart(series: series, usual: summary.usual, goal: nil, tint: metric.tint, selected: $selected)
                            .frame(height: 180)
                    }
                    Text(summary.line())
                        .scaledFont(size: 20, weight: .regular, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                        if metric.showsDeviation {
                            // Wrist temperature is only ever a difference from the usual.
                            if let week = summary.week, let usual = summary.usual { stat("This week", week - usual, signed: true) }
                            if let before = summary.previousWeek, let usual = summary.usual { stat("Week before", before - usual, signed: true) }
                        } else {
                            if metric.aggregation == .sum, let today = summary.today { stat("Today so far", today) }
                            if let week = summary.week { stat(metric.aggregation == .sum ? "Daily, last 7 days" : "This week", week) }
                            if let before = summary.previousWeek { stat("Week before", before) }
                            if let usual = summary.usual { stat("Your usual", usual) }
                            if let lowest, metric.aggregation == .average { stat("Lowest, 4 weeks", lowest) }
                            if let highest, metric.aggregation == .average { stat("Highest, 4 weeks", highest) }
                        }
                    }
                    VStack(alignment: .leading, spacing: Space.xs) {
                        Text("What it is")
                            .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                            .foregroundStyle(AppTheme.ink)
                        Text(metric.meaning)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .cardStyle()
                    Text(([series.latestSource.map { tr("Recorded by \($0)") }, HealthTime.updated(summary.currentDate)].compactMap { $0 }
                           + ["From Apple Health, compared only with your own usual, never a diagnosis."]).joined(separator: " · "))
                        .font(.footnote)
                        .foregroundStyle(AppTheme.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xxxl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
        }
    }

    private func stat(_ label: String, _ value: Double, signed: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            HStack(alignment: .firstTextBaseline, spacing: Space.xxs) {
                Text((signed && metric.format(value) != metric.format(0) && value > 0 ? "+" : "") + metric.format(value))
                    .font(.title2.weight(.light).monospacedDigit())
                    .foregroundStyle(AppTheme.ink)
                Text(metric.unit())
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(Layout.tile)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
