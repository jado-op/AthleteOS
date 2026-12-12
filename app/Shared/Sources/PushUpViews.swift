import Charts
import Combine
import SwiftUI

/// The Workout tab's push-up counter (owner, 2026-11-29): "+10" whenever you do ten, today's number, and one
/// chart of every day since the first. No goal, no streak — just the count.
///
/// Motion (owner, 2026-11-30: "make the design better… nice animation"): every movement answers a tap or shows
/// the data arriving, nothing loops. Today's number rolls and its ember glow breathes once, a "+10" rises from it,
/// today's bar grows; the bars rise once when the card first shows. Reduce Motion keeps the number change and
/// the haptic, without the rise, the glow pulse or the growing bars.
/// The card sits near the top of the Workout tab, so the one-time rise plays where it's seen.
struct PushUpCard: View {
    @State private var log = PushUpStore.load()
    @State private var added = 0
    @State private var takenBack = 0
    @State private var selected: Date?
    /// Bars start flat and rise once on first show.
    @State private var risen = false
    /// One rising "+10" per tap, each removing itself.
    @State private var floats: [Int] = []
    @State private var glow = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let today = PushUpStore.today()
        let count = log.count(on: today)
        let chart = log.bars(today: .now)
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(alignment: .top, spacing: Space.s) {
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text("Push-ups")
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    Text(subtitle)
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(AppTheme.secondaryText)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: Space.xs)
                todayFigure(count)
            }
            if !chart.bars.isEmpty {
                // The caption belongs to the chart's date labels: a text pair, 4 apart.
                VStack(alignment: .leading, spacing: Space.xxs) {
                    pushUpChart(chart.bars, weekly: chart.weekly)
                        .frame(height: 128)
                    Text(selectedLine(chart.bars, weekly: chart.weekly) ?? (chart.weekly ? "Per week" : "Per day"))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.quietText)
                        .contentTransition(.numericText())
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(chartSummary(chart.bars, weekly: chart.weekly))
            }
            buttons(count)
        }
        .padding(Layout.card)
        .background(alignment: .topTrailing) {
            // The aura sits behind the one number the eye should land on, and breathes once per tap.
            // V9: the lemon light of the training card (mustard reads muddy as a wash on the mist).
            RadialGradient(colors: [AppTheme.spark.opacity(glow ? 0.55 : 0.25), .clear],
                           center: .center, startRadius: 0, endRadius: glow ? 150 : 120)
                .frame(width: 300, height: 260)
                .offset(x: 70, y: -80)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .glassSurface()
        .sensoryFeedback(Haptics.up, trigger: added)
        .sensoryFeedback(Haptics.down, trigger: takenBack)
        .onAppear {
            log = PushUpStore.load()
            guard !risen else { return }
            if reduceMotion {
                risen = true
            } else {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.15)) { risen = true }
            }
        }
        // Back from the background (or another day): read again, so the count is today's and current.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { log = PushUpStore.load() }
        }
        // Open past midnight: today starts at 0.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            log = PushUpStore.load()
        }
    }

    // MARK: Today's number

    private func todayFigure(_ count: Int) -> some View {
        BigFigure("\(count)", unit: "today", size: 44)
            .animation(.smooth(duration: 0.25), value: count)
            .scaleEffect(glow && !reduceMotion ? 1.06 : 1, anchor: .trailing)
            .overlay(alignment: .topLeading) {
                ZStack {
                    ForEach(floats, id: \.self) { id in
                        RisingTen { floats.removeAll { $0 == id } }
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(tr("\(count) push-ups today"))
    }

    // MARK: Buttons

    private func buttons(_ count: Int) -> some View {
        HStack(spacing: Space.s) {
            Button {
                    withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) {
                        change { $0.remove(on: PushUpStore.today()) }
                    }
                    takenBack += 1
                } label: {
                    Text("\u{2212}10")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(AppTheme.ink)
                        // As tall as the primary pill beside it.
                        .frame(minWidth: 72, minHeight: 54)
                        .background(AppTheme.glass, in: Capsule())
                        .overlay(Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1))
                }
                .buttonStyle(.pressable)
                .opacity(count > 0 ? 1 : 0.35)
                .disabled(count == 0)
                .accessibilityLabel("Take back 10 push-ups")
                .accessibilityValue(tr("\(count) today"))
            Button(action: addTen) {
                HStack(spacing: Space.xs) {
                    Image(systemName: "plus")
                        .font(.headline.weight(.medium))
                        .symbolEffect(.bounce, value: added)
                    Text("10 push-ups")
                        .font(.headline)
                }
                .foregroundStyle(AppTheme.onAccent)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(AppTheme.accent, in: Capsule())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Add 10 push-ups")
            .accessibilityValue(tr("\(count) today"))
        }
    }

    private func addTen() {
        withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.75)) {
            change { $0.add(on: PushUpStore.today()) }
        }
        added += 1
        guard !reduceMotion else { return }
        floats.append(added)
        let tap = added
        withAnimation(.easeOut(duration: 0.18)) { glow = true }
        // Breathe out after the peak; a quicker next tap keeps it lit and lets its own pulse finish it.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(200))
            guard tap == added else { return }
            withAnimation(.easeInOut(duration: 0.6)) { glow = false }
        }
    }

    /// Read, change, save in one go, so counts a sync brought in meanwhile are never overwritten.
    private func change(_ edit: (inout PushUpLog) -> Void) {
        var fresh = PushUpStore.load()
        edit(&fresh)
        PushUpStore.save(fresh)
        log = fresh
    }

    // MARK: Chart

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
        return tr("\(log.total.formatted()) since \(date.formatted(.dateTime.day().month(.abbreviated)))")
    }

    private func pushUpChart(_ bars: [PushUpLog.Bar], weekly: Bool) -> some View {
        let unit: Calendar.Component = weekly ? .weekOfYear : .day
        let high = max(bars.map(\.count).max() ?? 0, 10)
        let current = bars.last?.start
        let picked = selected.flatMap { nearest(bars, to: $0) }?.start
        return Chart {
            ForEach(bars, id: \.start) { bar in
                BarMark(x: .value("Day", bar.start, unit: unit, calendar: Self.mondayFirst),
                        y: .value("Push-ups", risen ? bar.count : 0),
                        width: .ratio(0.72))
                    .foregroundStyle(barStyle(isCurrent: bar.start == current, isPicked: bar.start == picked,
                                              anyPicked: picked != nil))
                    .cornerRadius(3)   // drawing: a narrow bar, only its corners softened
            }
        }
        .chartXSelection(value: $selected)
        .chartXAxis {
            // Fixed labels away from the right edge, so none is cut to "…".
            AxisMarks(values: axisDates(bars)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated), anchor: .topLeading)
                    .foregroundStyle(AppTheme.quietText)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine().foregroundStyle(AppTheme.hairline)
                AxisValueLabel().foregroundStyle(AppTheme.quietText)
            }
        }
        .chartYScale(domain: 0...Double(high) * 1.12)
    }

    /// Today's bar (this week's, when weekly) is lit; the past is the same ember, quieter. A touched bar takes the light.
    private func barStyle(isCurrent: Bool, isPicked: Bool, anyPicked: Bool) -> AnyShapeStyle {
        let ember = AuraTone.training.mark
        if anyPicked {
            return AnyShapeStyle(isPicked ? ember : ember.opacity(0.3))
        }
        if isCurrent {
            // V9: today is the lit point — the lemon spark into the training mark.
            return AnyShapeStyle(LinearGradient(colors: [AppTheme.spark, ember], startPoint: .top, endPoint: .bottom))
        }
        return AnyShapeStyle(ember.opacity(0.5))
    }

    /// The first bar, a third and two thirds in: three labels that always fit.
    private func axisDates(_ bars: [PushUpLog.Bar]) -> [Date] {
        guard bars.count > 2 else { return bars.map(\.start).prefix(1).map { $0 } }
        let last = bars.count - 1
        let picks = [0, last / 3, (last * 2) / 3]
        var seen = Set<Int>()
        return picks.filter { seen.insert($0).inserted }.map { bars[$0].start }
    }

    /// The bar whose day (or week) holds the touched date: the last one starting at or before it.
    private func nearest(_ bars: [PushUpLog.Bar], to date: Date) -> PushUpLog.Bar? {
        bars.last { $0.start <= date } ?? bars.first
    }

    /// "Tue 25 Nov: 30" while a bar is touched.
    private func selectedLine(_ bars: [PushUpLog.Bar], weekly: Bool) -> String? {
        guard let selected, let bar = nearest(bars, to: selected) else { return nil }
        let when = bar.start.formatted(weekly ? .dateTime.day().month(.abbreviated) : .dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return weekly ? tr("Week of \(when): \(bar.count)") : "\(when): \(bar.count)"
    }

    private func chartSummary(_ bars: [PushUpLog.Bar], weekly: Bool) -> String {
        let best = bars.map(\.count).max() ?? 0
        return tr("Push-ups \(weekly ? "per week" : "per day") since you started. Most in one \(weekly ? "week" : "day"): \(best).")
    }
}

/// A "+10" that rises from today's number and fades, then asks to be removed.
private struct RisingTen: View {
    let done: () -> Void
    @State private var up = false

    var body: some View {
        Text("+10")
            .font(.headline.weight(.semibold).monospacedDigit())
            .foregroundStyle(AuraTone.training.mark)
            .offset(x: -8, y: up ? -34 : -4)
            .opacity(up ? 0 : 1)
            .scaleEffect(up ? 1.1 : 0.8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.75)) { up = true }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(800))
                    done()
                }
            }
    }
}
