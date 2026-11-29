import Charts
import Combine
import SwiftUI

/// The Workout tab's push-up counter (owner, 2026-11-29): "+10" whenever you do ten, today's number, and one
/// chart of every day since the first. No goal, no streak — just the count.
struct PushUpCard: View {
    @State private var log = PushUpStore.load()
    @State private var added = 0
    @State private var selected: Date?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let today = PushUpStore.today()
        let count = log.count(on: today)
        let chart = log.bars(today: .now)
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Push-ups")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 8)
                BigFigure("\(count)", unit: "today", size: 40)
                    .contentTransition(.numericText())
                    .animation(.snappy(duration: 0.2), value: count)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(count) push-ups today")
            }
            if !chart.bars.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    pushUpChart(chart.bars, weekly: chart.weekly)
                        .frame(height: 120)
                    Text(selectedLine(chart.bars, weekly: chart.weekly) ?? (chart.weekly ? "Per week" : "Per day"))
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(AppTheme.mutedText)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(chartSummary(chart.bars, weekly: chart.weekly))
            }
            HStack(spacing: 10) {
                if count > 0 {
                    Button {
                        change { $0.remove(on: PushUpStore.today()) }
                    } label: {
                        Text("\u{2212}10")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(AppTheme.ink)
                            .frame(width: 72, height: 52)
                            .background(Color.white.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Take back 10 push-ups")
                }
                Button {
                    change { $0.add(on: PushUpStore.today()) }
                    added += 1
                } label: {
                    Label("10 push-ups", systemImage: "plus")
                        .font(.headline)
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.white, in: Capsule())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Add 10 push-ups")
            }
        }
        .padding(18)
        .glassSurface()
        .sensoryFeedback(.increase, trigger: added)
        // Back from the background (or another day): read again, so the count is today's and current.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { log = PushUpStore.load() }
        }
        .onAppear { log = PushUpStore.load() }
        // Open past midnight: today starts at 0.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            log = PushUpStore.load()
        }
    }

    /// Read, change, save in one go, so counts a sync brought in meanwhile are never overwritten.
    private func change(_ edit: (inout PushUpLog) -> Void) {
        var fresh = PushUpStore.load()
        edit(&fresh)
        PushUpStore.save(fresh)
        log = fresh
    }

    /// Weeks start on Monday, like the bars' totals.
    private static let mondayFirst: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }()

    private var subtitle: String {
        guard let first = log.firstDay, let date = PushUpLog.date(first, calendar: .current) else {
            return "Tap after every ten."
        }
        return "\(log.total.formatted()) since \(date.formatted(.dateTime.day().month(.abbreviated)))"
    }

    private func pushUpChart(_ bars: [PushUpLog.Bar], weekly: Bool) -> some View {
        let unit: Calendar.Component = weekly ? .weekOfYear : .day
        let high = max(bars.map(\.count).max() ?? 0, 10)
        return Chart {
            ForEach(bars, id: \.start) { bar in
                BarMark(x: .value("Day", bar.start, unit: unit, calendar: Self.mondayFirst), y: .value("Push-ups", bar.count), width: .ratio(0.7))
                    .foregroundStyle(AuraTone.training.mark)
                    .cornerRadius(2)
            }
            if let selected, let bar = nearest(bars, to: selected) {
                RuleMark(x: .value("Day", bar.start, unit: unit, calendar: Self.mondayFirst))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
        }
        .chartXSelection(value: $selected)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated)).foregroundStyle(AppTheme.mutedText)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine().foregroundStyle(Color.white.opacity(0.08))
                AxisValueLabel().foregroundStyle(AppTheme.mutedText)
            }
        }
        .chartYScale(domain: 0...Double(high) * 1.1)
    }

    private func nearest(_ bars: [PushUpLog.Bar], to date: Date) -> PushUpLog.Bar? {
        bars.min { abs($0.start.timeIntervalSince(date)) < abs($1.start.timeIntervalSince(date)) }
    }

    /// "Tue 25 Nov: 30" while a bar is touched.
    private func selectedLine(_ bars: [PushUpLog.Bar], weekly: Bool) -> String? {
        guard let selected, let bar = nearest(bars, to: selected) else { return nil }
        let when = bar.start.formatted(weekly ? .dateTime.day().month(.abbreviated) : .dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return weekly ? "Week of \(when): \(bar.count)" : "\(when): \(bar.count)"
    }

    private func chartSummary(_ bars: [PushUpLog.Bar], weekly: Bool) -> String {
        let best = bars.map(\.count).max() ?? 0
        return "Push-ups \(weekly ? "per week" : "per day") since you started. Most in one \(weekly ? "week" : "day"): \(best)."
    }
}
