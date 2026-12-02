import Charts
import SwiftUI

// The twin rework (owner, 2026-12-02: "Iron Man… the more you press the more you see"; research and rules in
// docs/TWIN-DESIGN-RESEARCH.md). Three depths: the page (the body as the twin's "suit" with four readings pinned to
// it, three boxes rotating through the biggest changes), a reading (the same data as a chart against the athlete's own
// usual band), and the evidence (every point behind a line, with its count). One aura, behind the body. Colour lights
// only past the engine's own line. Nothing loops except the boxes' rotation (owner's exception), which Reduce Motion
// stops.

// MARK: - Formatting

enum TwinFormat {
    /// A value in its unit: "7 h 40 min", "22:40", "52 bpm", "6.0 of 10".
    static func value(_ v: Double, _ unit: String) -> String {
        // A yes/no factor (a hard leg session before a game) has no unit.
        unit.isEmpty ? (v >= 0.5 ? "yes" : "no") : TwinChanges.value(v, unit)
    }

    static func day(_ date: Date) -> String { date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)) }
}

// MARK: - The band glyph (a small bullet graph)

/// The athlete's middle half as a soft bar, today as a dot. Drawn with Canvas: cheap on a scrolling page.
struct BandGlyph: View {
    let band: TwinBand?
    let value: Double?
    var lit = false
    var tone: Color = AuraTone.body.mark

    var body: some View {
        Canvas { context, size in
            let mid = size.height / 2
            context.fill(Path(roundedRect: CGRect(x: 0, y: mid - 1, width: size.width, height: 2), cornerRadius: 1),
                         with: .color(.white.opacity(0.12)))
            guard let band else { return }
            let values = [band.low, band.high, value].compactMap { $0 }
            let low = values.min() ?? band.low, high = values.max() ?? band.high
            let pad = max((high - low) * 0.35, abs(band.usual) * 0.02, 0.01)
            let domain = (low - pad)...(high + pad)
            func x(_ v: Double) -> CGFloat { CGFloat((v - domain.lowerBound) / (domain.upperBound - domain.lowerBound)) * size.width }
            let bandRect = CGRect(x: x(band.low), y: mid - 2.5, width: max(x(band.high) - x(band.low), 4), height: 5)
            context.fill(Path(roundedRect: bandRect, cornerRadius: 2.5), with: .color(.white.opacity(0.24)))
            if let value {
                let dot = CGRect(x: x(value) - 3, y: mid - 3, width: 6, height: 6)
                context.fill(Path(ellipseIn: dot), with: .color(lit ? tone : .white))
            }
        }
        .frame(width: 56, height: 8)
        .accessibilityHidden(true)
    }
}

// MARK: - Depth 0: the stage

/// The body, lit by this week's training, with the four readings pinned to it by thin lines. Tap a reading for its
/// chart; tap the body for this week's training (the This week reading, never the old week page).
struct TwinStage: View {
    let readings: [TwinReading]
    let heat: [String: WorkoutTagging.Band]
    let provenance: String
    let onReading: (TwinReading.Kind) -> Void
    let onBody: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    /// Where each reading sits and where its line meets the body (in the 100 × 200 anatomy space).
    private struct Pin {
        let kind: TwinReading.Kind
        let leading: Bool
        let top: CGFloat
        let anchor: CGPoint
    }

    private let pins = [
        Pin(kind: .sleep, leading: true, top: 14, anchor: CGPoint(x: 42.4, y: 12.2)),
        Pin(kind: .recovery, leading: false, top: 70, anchor: CGPoint(x: 60, y: 44)),
        Pin(kind: .week, leading: true, top: 122, anchor: CGPoint(x: 44, y: 75)),
        Pin(kind: .legs, leading: false, top: 194, anchor: CGPoint(x: 61, y: 118)),
    ]
    /// The body is 170 × 340 at full size; on a narrower phone it shrinks a little so the readings stay beside it.
    private func bodySize(_ width: CGFloat) -> CGSize {
        let w = min(170, max(128, width - 2 * 90))
        return CGSize(width: w, height: w * 2)
    }
    private func height(_ body: CGSize) -> CGFloat { body.height + 46 }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                stackedLayout
            } else {
                // Always beside the body, like the mockup (a narrow phone shrinks the body, never drops the pins).
                pinnedLayout
            }
        }
        .background { stageBackground }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .onAppear {
            if reduceMotion { drawn = true } else { withAnimation(.easeOut(duration: 0.8).delay(0.2)) { drawn = true } }
        }
    }

    private var stageBackground: some View {
        ZStack {
            Color(rgb: 0x050608)
            RadialGradient(colors: [Color(rgb: 0x4F7DFF).opacity(0.26), Color(rgb: 0x1E40AF).opacity(0.08), .clear],
                           center: UnitPoint(x: 0.5, y: 0.46), startRadius: 0, endRadius: 210)
        }
        .accessibilityHidden(true)
    }

    private func bodyFigure(_ size: CGSize) -> some View {
        Button(action: onBody) {
            TrainingBodyView(brightness: [:], showsLabels: false, facing: .front, heat: heat)
                .frame(width: size.width, height: size.height)
                .opacity(drawn ? 1 : 0.35)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Your body this week")
        .accessibilityHint("Opens this week's training")
    }

    private var pinnedLayout: some View {
        GeometryReader { proxy in
            let size = bodySize(proxy.size.width)
            let scale = size.height / 340
            let origin = CGPoint(x: (proxy.size.width - size.width) / 2, y: 20)
            ZStack(alignment: .topLeading) {
                bodyFigure(size).offset(x: origin.x, y: origin.y)
                // The lines: from each reading's inner edge to its body part.
                Canvas { context, _ in
                    for pin in pins {
                        guard let reading = readings.first(where: { $0.kind == pin.kind }) else { continue }
                        let end = CGPoint(x: origin.x + pin.anchor.x / 100 * size.width, y: origin.y + pin.anchor.y / 200 * size.height)
                        let startX: CGFloat = pin.leading ? 116 : proxy.size.width - 116
                        let y = pin.top * scale + 30
                        var line = Path()
                        line.move(to: CGPoint(x: startX, y: y))
                        line.addLine(to: CGPoint(x: end.x, y: y))
                        line.addLine(to: end)
                        let color: Color = reading.lit ? AuraTone.body.mark : .white.opacity(0.35)
                        context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        context.fill(Path(ellipseIn: CGRect(x: end.x - 2.5, y: end.y - 2.5, width: 5, height: 5)), with: .color(reading.lit ? AuraTone.body.mark : .white))
                    }
                }
                .opacity(drawn ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                ForEach(pins, id: \.kind) { pin in
                    if let reading = readings.first(where: { $0.kind == pin.kind }) {
                        slot(reading, leading: pin.leading)
                            .frame(width: 112, alignment: pin.leading ? .leading : .trailing)
                            .offset(x: pin.leading ? 8 : proxy.size.width - 120, y: pin.top * scale)
                    }
                }
                Text(provenance)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 16)
                    .frame(width: proxy.size.width)
                    .offset(y: height(size) - 34)
            }
        }
        .frame(height: 386)
    }

    /// Very large text: the body, then the readings as a plain list.
    private var stackedLayout: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Spacer(); bodyFigure(CGSize(width: 170, height: 340)); Spacer() }
            ForEach(readings) { reading in slot(reading, leading: true) }
            Text(provenance).font(.caption).foregroundStyle(AppTheme.secondaryText)
        }
        .padding(18)
    }

    private func slot(_ reading: TwinReading, leading: Bool) -> some View {
        Button { onReading(reading.kind) } label: {
            VStack(alignment: leading ? .leading : .trailing, spacing: 3) {
                Text(reading.kind.label)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                Text(reading.slotValue)
                    .font(.system(size: 22, weight: .light))
                    .monospacedDigit()
                    .tracking(-0.4)
                    .foregroundStyle(reading.lit ? AuraTone.body.mark : AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                if let learning = reading.learning {
                    Text(learning).font(.caption2).foregroundStyle(AppTheme.mutedText)
                } else if reading.band != nil {
                    BandGlyph(band: reading.band, value: reading.latest, lit: reading.lit)
                }
            }
            .padding(.vertical, 6)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(reading.kind.label): \(reading.slotValue). \(reading.title)")
        .accessibilityHint("Opens the chart")
    }
}

// MARK: - Depth 0: three boxes rotating through the biggest changes

struct TwinDoors: View {
    let changes: [TwinChange]
    let onOpen: (TwinChange.Area) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var tick = 0

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(TwinChange.Area.allCases, id: \.self) { area in door(area) }
        }
        // The owner's one exception to "nothing loops" (2026-12-02); Reduce Motion stops it.
        .task(id: reduceMotion || voiceOver) {
            // Reduce Motion and VoiceOver: the boxes hold still (a label that changes by itself is lost).
            guard !reduceMotion, !voiceOver else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_800_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.6)) { tick += 1 }
            }
        }
    }

    private func door(_ area: TwinChange.Area) -> some View {
        let items = Array(TwinChanges.area(changes, area).prefix(4))
        let current = items.isEmpty ? nil : items[tick % items.count]
        return Button { onOpen(area) } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(area.title)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                ZStack(alignment: .topLeading) {
                    if items.isEmpty {
                        Text("Learning")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, change in
                        let on = index == tick % items.count
                        VStack(alignment: .leading, spacing: 1) {
                            Text(change.name)
                                .font(.caption)
                                .foregroundStyle(AppTheme.ink.opacity(0.75))
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(change.change)
                                .font(.system(size: 18, weight: .light))
                                .monospacedDigit()
                                .foregroundStyle(AppTheme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .opacity(on ? 1 : 0)
                        .offset(y: on ? 0 : 6)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 58, alignment: .topLeading)
                if items.count > 1 {
                    HStack(spacing: 4) {
                        ForEach(items.indices, id: \.self) { index in
                            Circle().fill(index == tick % items.count ? Color.white : Color.white.opacity(0.25)).frame(width: 4, height: 4)
                        }
                    }
                    .accessibilityHidden(true)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(current.map { "\(area.title): \($0.name) \($0.change)" } ?? "\(area.title): still learning")
        .accessibilityHint("Lists every change in \(area.title.lowercased())")
    }
}

// MARK: - Depth 1: every change in one area

struct TwinChangesView: View {
    let area: TwinChange.Area
    let changes: [TwinChange]
    /// Lines with evidence, by id ("What goes with it").
    let evidenceLines: Set<String>
    let openEvidence: (String) -> Void
    let moreTitle: String
    let openMore: () -> Void

    @State private var open: String?

    private var tone: Color {
        switch area {
        case .performing: AuraTone.training.mark
        case .changing: AuraTone.body.mark
        case .mind: AuraTone.mind.mark
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(title)
                    .font(.system(size: 26, weight: .semibold))
                    .tracking(-0.4)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Biggest change first, each against where you started. Tap one to see every step.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                if changes.isEmpty {
                    Text("Nothing has moved enough yet. Changes show up after about four weeks of your data.")
                        .font(.body)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(.top, 8)
                }
                ForEach(changes) { change in row(change) }
                Button(action: openMore) {
                    HStack {
                        Text(moreTitle)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(AppTheme.secondaryText)
                    }
                    .font(.body)
                    .foregroundStyle(AppTheme.ink)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 52)
                    .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.pressable)
                .padding(.top, 6)
                Text(area == .performing ? "Only against your own start." : "Only against your own start. A change in your body isn't good or bad by itself.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.mutedText)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
        .appScreen(.hero, sportSlug: nil)
        .navigationTitle(area.title)
        .navigationBarTitleDisplayModeInline()
    }

    private var title: String {
        switch area {
        case .performing: "Every change in how you perform."
        case .changing: "Every change in your body and training."
        case .mind: "Every change in how you feel."
        }
    }

    private func row(_ change: TwinChange) -> some View {
        let isOpen = open == change.id
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) { open = isOpen ? nil : change.id }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(change.name).font(.body).foregroundStyle(AppTheme.ink)
                        Text(change.fromTo).font(.footnote).monospacedDigit().foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer(minLength: 8)
                    TwinSparkline(points: change.points, tone: tone).frame(width: 64, height: 28)
                    Text(change.change)
                        .font(.system(size: 19, weight: .light))
                        .monospacedDigit()
                        .foregroundStyle(AppTheme.ink)
                        .frame(minWidth: 70, alignment: .trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: 68)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(change.name), \(change.fromTo), \(change.change)")
            .accessibilityHint(isOpen ? "Hides the steps" : "Shows every step")
            if isOpen {
                VStack(alignment: .leading, spacing: 12) {
                    SeriesChart(points: change.points, band: nil, bars: false, unit: change.unit, tone: tone, daily: false)
                        .frame(height: 140)
                    steps(change)
                    if let lineID = change.lineID, evidenceLines.contains(lineID) {
                        Button("What goes with it") { openEvidence(lineID) }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 44)
                            .background(Color.white.opacity(0.1), in: Capsule())
                            .buttonStyle(.pressable)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.opacity)
            }
        }
        .background(Color.white.opacity(isOpen ? 0.08 : 0.04), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// Every step the value changed, newest first, back to the start.
    private func steps(_ change: TwinChange) -> some View {
        let points = change.points
        var rows: [(date: Date, value: String, delta: String)] = []
        for index in stride(from: points.count - 1, to: 0, by: -1) {
            let delta = points[index].value - points[index - 1].value
            guard abs(delta) > 1e-9 else { continue }
            rows.append((points[index].date, TwinFormat.value(points[index].value, change.unit), TwinChanges.signed(delta, unit: change.unit)))
        }
        if let first = points.first { rows.append((first.date, TwinFormat.value(first.value, change.unit), "start")) }
        return VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack {
                    Text(row.date.formatted(.dateTime.day().month(.abbreviated))).foregroundStyle(AppTheme.secondaryText)
                    Spacer()
                    Text(row.value).foregroundStyle(AppTheme.ink)
                    Text(row.delta).foregroundStyle(AppTheme.secondaryText).frame(width: 96, alignment: .trailing)
                }
                .font(.subheadline)
                .monospacedDigit()
                .padding(.vertical, 9)
                .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1) }
            }
        }
    }
}

/// A word-sized line, no axes (Tufte): the shape of a change.
struct TwinSparkline: View {
    let points: [TwinPoint]
    let tone: Color

    var body: some View {
        Canvas { context, size in
            let values = points.map(\.value)
            guard values.count > 1, let low = values.min(), let high = values.max() else { return }
            let span = max(high - low, 1e-9)
            func point(_ index: Int) -> CGPoint {
                CGPoint(x: 2 + CGFloat(index) / CGFloat(values.count - 1) * (size.width - 4),
                        y: size.height - 2 - CGFloat((values[index] - low) / span) * (size.height - 4))
            }
            var path = Path()
            path.move(to: point(0))
            for index in 1..<values.count { path.addLine(to: point(index)) }
            context.stroke(path, with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            let last = point(values.count - 1)
            context.fill(Path(ellipseIn: CGRect(x: last.x - 2.5, y: last.y - 2.5, width: 5, height: 5)), with: .color(tone))
        }
        .accessibilityHidden(true)
    }
}

// MARK: - The chart every depth shares

/// One series against the athlete's own band: a line with dots, gaps left as gaps, the engine's line when it
/// has one, scrubbing with a light tick.
struct SeriesChart: View {
    let points: [TwinPoint]
    let band: TwinBand?
    let bars: Bool
    let unit: String
    let tone: Color
    let daily: Bool
    /// One point per day or per week; nil = one point per event. (`bars` is kept for callers; every chart is a line.)
    var bins: Calendar.Component? = nil

    @State private var selected: Date?

    /// One point per day or week when binned (a week's minutes summed, a day's longest night), else every point.
    private var plotted: [TwinPoint] {
        guard let bins else { return points }
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: points) { calendar.dateInterval(of: bins, for: $0.date)?.start ?? $0.date }
        return grouped.map { start, group in
            let values = group.map(\.value)
            return TwinPoint(date: start, value: bins == .day ? (values.max() ?? 0) : values.reduce(0, +),
                             marked: group.contains { $0.marked })
        }
        .sorted { $0.date < $1.date }
    }

    private var selectedPoint: TwinPoint? {
        guard let selected else { return nil }
        return plotted.min { abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected)) }
    }

    /// Runs of points without a gap of more than two days (weekly series: more than ten).
    private var runs: [(id: Int, point: TwinPoint)] {
        var out: [(Int, TwinPoint)] = []
        var run = 0
        let limit: TimeInterval = (daily ? 2 : 10) * 86_400 + 3_600
        let points = plotted
        for (index, point) in points.enumerated() {
            if index > 0, point.date.timeIntervalSince(points[index - 1].date) > limit { run += 1 }
            out.append((run, point))
        }
        return out
    }

    private func isLit(_ point: TwinPoint) -> Bool { band?.isLit(point.value) ?? false || point.marked }

    var body: some View {
        Chart {
            if let band, let first = points.first, let last = points.last, first.date < last.date {
                AreaMark(x: .value("Day", first.date), yStart: .value("Low", band.low), yEnd: .value("High", band.high))
                    .foregroundStyle(Color.white.opacity(0.07))
                AreaMark(x: .value("Day", last.date), yStart: .value("Low", band.low), yEnd: .value("High", band.high))
                    .foregroundStyle(Color.white.opacity(0.07))
                RuleMark(y: .value("Usual", band.usual))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("usual").font(.caption2).foregroundStyle(AppTheme.secondaryText)
                    }
                if let limit = band.limit, let label = band.limitLabel {
                    RuleMark(y: .value("Line", limit))
                        .foregroundStyle(tone.opacity(0.6))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [1, 3]))
                        .annotation(position: .bottom, alignment: .trailing) {
                            Text(label).font(.caption2).foregroundStyle(tone)
                        }
                }
            }
            // Always a plain line with its dots (owner, 2026-12-02: line charts like the mockup, not bars).
            ForEach(Array(runs.enumerated()), id: \.offset) { index, entry in
                LineMark(x: .value("Day", entry.point.date), y: .value("Value", entry.point.value), series: .value("Run", entry.id))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Day", entry.point.date), y: .value("Value", entry.point.value))
                    .foregroundStyle(isLit(entry.point) ? tone : Color.white.opacity(index == runs.count - 1 ? 1 : 0.85))
                    .symbolSize(isLit(entry.point) || index == runs.count - 1 ? 40 : (plotted.count > 40 ? 10 : 20))
            }
            if let point = selectedPoint {
                RuleMark(x: .value("Day", point.date))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .annotation(position: .top, overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                        Text("\(TwinFormat.day(point.date)) · \(TwinFormat.value(point.value, unit))")
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.ink)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(rgb: 0x1A1B20), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
            }
        }
        .chartXSelection(value: $selected)
        .sensoryFeedback(.selection, trigger: selectedPoint?.date)
        .chartYScale(domain: yDomain)
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                AxisValueLabel {
                    if let v = value.as(Double.self) { Text(TwinFormat.value(v, unit)).font(.caption2).foregroundStyle(AppTheme.mutedText) }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated)).foregroundStyle(AppTheme.mutedText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var yDomain: ClosedRange<Double> {
        var values = plotted.map(\.value)
        if let band { values += [band.low, band.high, band.usual] + [band.limit].compactMap { $0 } }
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        let pad = max((high - low) * 0.15, abs(high) * 0.02, 0.1)
        return (low - pad)...(high + pad)
    }

    private var accessibilitySummary: String {
        guard let first = points.first, let last = points.last else { return "No readings yet" }
        var text = "\(points.count) readings from \(TwinFormat.day(first.date)) to \(TwinFormat.day(last.date)). Latest \(TwinFormat.value(last.value, unit))."
        if let band { text += " Your usual \(TwinFormat.value(band.usual, unit))." }
        return text
    }
}

// MARK: - Depth 1: a reading

struct TwinReadingView: View {
    let reading: TwinReading
    let heat: [String: WorkoutTagging.Band]
    let lines: [KnowledgeLine]
    let openEvidence: (String) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var zoomed = false
    @State private var range = 28

    private var tone: Color { reading.kind == .week || reading.kind == .legs ? AuraTone.training.mark : AuraTone.body.mark }

    /// The body zooms to the part this reading is about.
    private var zoom: (scale: CGFloat, y: CGFloat) {
        switch reading.kind {
        case .sleep: (2.4, 150 * 2.4)
        case .recovery: (2.2, 95 * 2.2)
        case .week: (1.8, 42 * 1.8)
        case .legs: (1.6, -45 * 1.6)
        }
    }

    private var shown: [TwinPoint] {
        guard reading.daily, let last = reading.series.last?.date,
              let from = Calendar.current.date(byAdding: .day, value: -range, to: last) else { return reading.series }
        return reading.series.filter { $0.date > from }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                bodyZoom
                Text(reading.title)
                    .font(.system(size: 22, weight: .regular))
                    .tracking(-0.2)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(reading.figure)
                        .font(.system(size: 56, weight: .thin))
                        .monospacedDigit()
                        .tracking(-1.5)
                        .foregroundStyle(reading.lit ? tone : AppTheme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(reading.figureNote)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if reading.daily, reading.series.count > 7 {
                    Picker("Range", selection: $range) {
                        Text("7 d").tag(7)
                        Text("4 wk").tag(28)
                        Text("3 mo").tag(91)
                    }
                    #if os(iOS)
                    .pickerStyle(.segmented)
                    #endif
                    .frame(maxWidth: 240)
                }
                if shown.isEmpty {
                    Text(reading.learning.map { "Still learning: \($0)." } ?? "No readings yet.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    SeriesChart(points: shown, band: reading.band, bars: reading.bars, unit: reading.unit, tone: tone, daily: reading.daily,
                                bins: reading.kind == .sleep ? .day : reading.kind == .week ? .weekOfYear : nil)
                        .frame(height: 200)
                }
                if !reading.stats.isEmpty {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: min(reading.stats.count, 3)), spacing: 8) {
                        ForEach(reading.stats, id: \.label) { stat in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(stat.value)
                                    .font(.system(size: 20, weight: .light))
                                    .monospacedDigit()
                                    .foregroundStyle(AppTheme.ink)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                Text(stat.label)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
                if !reading.factors.isEmpty { factors }
                if !lines.isEmpty { reads }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .appScreen(.hero, sportSlug: nil)
        .navigationTitle(reading.kind.label)
        .navigationBarTitleDisplayModeInline()
        .onAppear {
            if reduceMotion { zoomed = true } else { withAnimation(.spring(duration: 0.6, bounce: 0)) { zoomed = true } }
        }
    }

    private var bodyZoom: some View {
        ZStack {
            RadialGradient(colors: [Color(rgb: 0x4F7DFF).opacity(0.22), .clear], center: .center, startRadius: 0, endRadius: 170)
            TrainingBodyView(brightness: [:], showsLabels: false, facing: .front, heat: heat)
                .frame(width: 170, height: 340)
                .scaleEffect(zoomed ? zoom.scale : 1)
                .offset(y: zoomed ? zoom.y : 0)
        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
        .background(Color(rgb: 0x050608))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityHidden(true)
    }

    private var factors: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("The signs behind the word")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.bottom, 6)
            ForEach(reading.factors, id: \.name) { factor in
                HStack(spacing: 12) {
                    Circle().fill(factor.outside ? tone : Color.white.opacity(0.25)).frame(width: 6, height: 6)
                    Text(factor.name).font(.body).foregroundStyle(AppTheme.ink)
                    Spacer()
                    Text(factor.value).font(.subheadline).monospacedDigit().foregroundStyle(AppTheme.secondaryText)
                }
                .frame(minHeight: 44)
                .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1) }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var reads: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What the twin reads here")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
            ForEach(lines) { line in
                let hasEvidence = line.evidence != nil && !line.safety
                Button { if hasEvidence { openEvidence(line.id) } } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Text(line.text)
                            .font(.body)
                            .foregroundStyle(AppTheme.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        if hasEvidence {
                            Text("Evidence").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(hasEvidence ? 0.07 : 0.03), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(.pressable)
                .disabled(!hasEvidence)
            }
        }
    }
}

// MARK: - Depth 2: the evidence

struct TwinEvidenceView: View {
    let line: KnowledgeLine

    private var evidence: TwinEvidence? { line.evidence }
    private var tone: Color { line.area == .games ? AuraTone.game.mark : line.area == .training ? AuraTone.training.mark : AuraTone.body.mark }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(line.text)
                    .font(.system(size: 24, weight: .regular))
                    .tracking(-0.3)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let evidence {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(evidence.caption).font(.footnote).foregroundStyle(AppTheme.secondaryText)
                        if let groups = evidence.groups, groups.count == 2 {
                            PairedDots(groups: groups, unit: evidence.unit, tone: tone).frame(height: 220)
                        } else if !evidence.points.isEmpty {
                            // No band here: the line's own sentence says the usual, by its own rule.
                            SeriesChart(points: evidence.points, band: nil,
                                        bars: evidence.style == .bars, unit: evidence.unit, tone: tone, daily: true)
                                .frame(height: 200)
                        }
                    }
                    .padding(14)
                    .background(Color(rgb: 0x0B0C10), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    basis(evidence)
                }
                Text(line.basis)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Text("This goes with it, it doesn't cause it. Read only against your own usual, on this phone.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                if let evidence { readings(evidence) }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .appScreen(.hero, sportSlug: nil)
        .navigationTitle("Evidence")
        .navigationBarTitleDisplayModeInline()
    }

    private func basis(_ evidence: TwinEvidence) -> some View {
        let count = evidence.groups.map { $0.reduce(0) { $0 + $1.values.count } } ?? evidence.points.count
        let span: Int? = {
            guard let first = evidence.points.first?.date, let last = evidence.points.last?.date else { return nil }
            return max(1, Int((last.timeIntervalSince(first) / (7 * 86_400)).rounded()))
        }()
        var cells: [(String, String)] = [("\(count)", "readings")]
        if let span { cells.append(("\(span) wk", "of your data")) }
        if evidence.halvesAgree == true { cells.append(("2 of 2", "halves agree")) }
        return HStack(spacing: 8) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                VStack(alignment: .leading, spacing: 2) {
                    Text(cell.0).font(.system(size: 22, weight: .light)).monospacedDigit().foregroundStyle(AppTheme.ink)
                    Text(cell.1).font(.caption).foregroundStyle(AppTheme.secondaryText)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    /// The raw readings: newest first for a series, each group's values for a comparison.
    @ViewBuilder
    private func readings(_ evidence: TwinEvidence) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("The readings").font(.footnote).foregroundStyle(AppTheme.secondaryText).padding(.bottom, 6)
            if let groups = evidence.groups {
                ForEach(groups, id: \.label) { group in
                    HStack(alignment: .top) {
                        Text(group.label).foregroundStyle(AppTheme.secondaryText)
                        Spacer()
                        Text(group.values.map { TwinFormat.value($0, evidence.unit) }.joined(separator: ", "))
                            .foregroundStyle(AppTheme.ink)
                            .multilineTextAlignment(.trailing)
                    }
                    .font(.subheadline)
                    .monospacedDigit()
                    .padding(.vertical, 10)
                    .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1) }
                }
            } else {
                ForEach(Array(evidence.points.reversed().prefix(40).enumerated()), id: \.offset) { _, point in
                    HStack {
                        Text(TwinFormat.day(point.date)).foregroundStyle(AppTheme.secondaryText)
                        Spacer()
                        Text(TwinFormat.value(point.value, evidence.unit)).foregroundStyle(point.marked ? tone : AppTheme.ink)
                    }
                    .font(.subheadline)
                    .monospacedDigit()
                    .padding(.vertical, 10)
                    .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1) }
                }
            }
        }
    }
}

/// Two groups side by side: every real value as a dot, each group's median as a tick, each group's count.
struct PairedDots: View {
    let groups: [TwinEvidenceGroup]
    let unit: String
    let tone: Color

    var body: some View {
        VStack(spacing: 8) {
            Canvas { context, size in
                let all = groups.flatMap(\.values)
                guard let low = all.min(), let high = all.max() else { return }
                let pad = max((high - low) * 0.15, 0.5)
                let domain = (low - pad)...(high + pad)
                func y(_ v: Double) -> CGFloat {
                    size.height - 8 - CGFloat((v - domain.lowerBound) / (domain.upperBound - domain.lowerBound)) * (size.height - 16)
                }
                for k in 0..<4 {
                    let gy = 8 + CGFloat(k) * (size.height - 16) / 3
                    context.stroke(Path { $0.move(to: CGPoint(x: 0, y: gy)); $0.addLine(to: CGPoint(x: size.width, y: gy)) },
                                   with: .color(.white.opacity(0.06)), lineWidth: 1)
                }
                for (index, group) in groups.enumerated() {
                    let center = size.width * (index == 0 ? 0.27 : 0.73)
                    var seen: [Double: Int] = [:]
                    for value in group.values {
                        let key = (value * 100).rounded() / 100
                        let count = (seen[key] ?? 0) + 1
                        seen[key] = count
                        let offset = CGFloat(count % 2 == 1 ? 1 : -1) * CGFloat(count / 2) * 9
                        let dot = CGRect(x: center + offset - 3.6, y: y(value) - 3.6, width: 7.2, height: 7.2)
                        context.fill(Path(ellipseIn: dot), with: .color(index == 0 ? tone : .white.opacity(0.55)))
                    }
                    if let median = TwinKnowledgeEngine.median(group.values) {
                        let my = y(median)
                        context.stroke(Path { $0.move(to: CGPoint(x: center - 40, y: my)); $0.addLine(to: CGPoint(x: center + 40, y: my)) },
                                       with: .color(.white), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        context.draw(Text(TwinFormat.value(median, unit)).font(.caption2).foregroundColor(.white),
                                     at: CGPoint(x: center + 46, y: my), anchor: .leading)
                    }
                }
            }
            HStack {
                ForEach(groups, id: \.label) { group in
                    VStack(spacing: 2) {
                        Text(group.label).font(.footnote).foregroundStyle(AppTheme.ink).multilineTextAlignment(.center)
                        Text(countedNoun(group.values.count, "time")).font(.caption).foregroundStyle(AppTheme.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(groups.map { group in
            "\(group.label): middle value \(TwinKnowledgeEngine.median(group.values).map { TwinFormat.value($0, unit) } ?? "none"), \(countedNoun(group.values.count, "time"))"
        }.joined(separator: ". "))
    }
}
