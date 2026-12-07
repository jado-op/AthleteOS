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

    /// A chart's scale label, short: "8 h", "48", "5 h" (minutes), "3 d".
    static func short(_ v: Double, _ unit: String) -> String {
        switch unit {
        case "h": "\(Int(v.rounded())) h"
        case "min": v >= 60 ? "\(Int((v / 60).rounded())) h" : "\(Int(v.rounded())) min"
        case "bpm": "\(Int(v.rounded()))"
        case "days": "\(Int(v.rounded())) d"
        default: value(v, unit)
        }
    }
}

// MARK: - The band glyph (a small bullet graph)

/// The athlete's middle half as a soft bar with three ticks (low, usual, high), today as a dot. A fixed span around the
/// usual keeps the same gap the same size from day to day. Drawn with Canvas: cheap on a scrolling page.
struct BandGlyph: View {
    let band: TwinBand?
    let value: Double?
    var lit = false
    var tone: Color = AuraTone.body.mark
    /// Half the glyph's width in the reading's unit, around the usual (nil: fitted to the band and the value).
    var span: Double? = nil
    /// A value still growing (this week so far): a ring, not a dot.
    var hollow = false

    var body: some View {
        Canvas { context, size in
            let mid = size.height / 2
            context.fill(Path(roundedRect: CGRect(x: 0, y: mid - 0.5, width: size.width, height: 1), cornerRadius: 0.5),
                         with: .color(AppTheme.ink.opacity(0.14)))
            guard let band else { return }
            let domain: ClosedRange<Double> = {
                if let span, span > 0 { return (band.usual - span)...(band.usual + span) }
                let values = [band.low, band.high, value].compactMap { $0 }
                let low = values.min() ?? band.low, high = values.max() ?? band.high
                let pad = max((high - low) * 0.35, abs(band.usual) * 0.02, 0.01)
                return (low - pad)...(high + pad)
            }()
            func x(_ v: Double) -> CGFloat {
                let raw = CGFloat((v - domain.lowerBound) / (domain.upperBound - domain.lowerBound)) * size.width
                return min(max(raw, 3), size.width - 3)
            }
            let bandRect = CGRect(x: x(band.low), y: mid - 2.5, width: max(x(band.high) - x(band.low), 4), height: 5)
            context.fill(Path(roundedRect: bandRect, cornerRadius: 2.5), with: .color(AppTheme.ink.opacity(0.2)))
            // Ticks at real values: the edges of the middle half and the usual (a ruler, not decoration).
            for (tick, tall) in [(band.low, false), (band.usual, true), (band.high, false)] {
                let h: CGFloat = tall ? size.height : 5
                context.fill(Path(CGRect(x: x(tick) - 0.5, y: mid - h / 2, width: 1, height: h)), with: .color(AppTheme.ink.opacity(0.4)))
            }
            if let value {
                let dot = CGRect(x: x(value) - 3, y: mid - 3, width: 6, height: 6)
                if hollow {
                    context.fill(Path(ellipseIn: dot), with: .color(AppTheme.background))
                    context.stroke(Path(ellipseIn: dot.insetBy(dx: 0.6, dy: 0.6)), with: .color(AppTheme.ink), lineWidth: 1.25)
                } else {
                    if lit {
                        context.stroke(Path(ellipseIn: dot.insetBy(dx: -2.5, dy: -2.5)), with: .color(tone.opacity(0.35)), lineWidth: 1)
                    }
                    context.fill(Path(ellipseIn: dot), with: .color(lit ? tone : AppTheme.ink))
                }
            }
        }
        .frame(width: 56, height: 10)
        .accessibilityHidden(true)
    }
}

/// Days or nights as a row of cells: filled = so far, faint = still to come. A twin still learning its usual shows
/// how many nights it has; the legs show how many of their recovery days are gone (all filled = ready).
struct DayRuler: View {
    let progress: TwinReading.Progress
    var leading = true

    var body: some View {
        Canvas { context, size in
            let count = max(progress.need, 1)
            let gap: CGFloat = count > 8 ? 2 : 3
            let cell = min(10, (size.width - CGFloat(count - 1) * gap) / CGFloat(count))
            let total = CGFloat(count) * cell + CGFloat(count - 1) * gap
            let start = leading ? 0 : size.width - total
            for index in 0..<count {
                let rect = CGRect(x: start + CGFloat(index) * (cell + gap), y: size.height / 2 - 2, width: cell, height: 4)
                context.fill(Path(roundedRect: rect, cornerRadius: 1),
                             with: .color(AppTheme.ink.opacity(index < progress.have ? 0.75 : 0.15)))
            }
        }
        .frame(width: 56, height: 10)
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
    var zoom: Namespace.ID? = nil
    let onReading: (TwinReading.Kind) -> Void
    let onBody: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false
    /// The reveal plays once per new reading, not on every visit (research §8: at most once per new data).
    @AppStorage("ui.twinStageRevealed") private var revealed = ""
    /// Follows the body's size, so a narrower phone has no empty band under the provenance line.
    @State private var stageHeight: CGFloat = 426

    /// Where each reading sits and where its line meets the body (in the 100 × 200 anatomy space).
    private struct Pin {
        let kind: TwinReading.Kind
        let leading: Bool
        let anchor: CGPoint
    }

    private let pins = [
        Pin(kind: .sleep, leading: true, anchor: CGPoint(x: 42.4, y: 12.2)),
        Pin(kind: .recovery, leading: false, anchor: CGPoint(x: 60, y: 44)),
        Pin(kind: .week, leading: true, anchor: CGPoint(x: 44, y: 75)),
        Pin(kind: .legs, leading: false, anchor: CGPoint(x: 61, y: 118)),
    ]
    private let slotWidth: CGFloat = 112
    private let slotInset: CGFloat = 8
    private let bodyTop: CGFloat = 30
    /// From a slot's top to the middle of its value: the leader line meets the value, not the label.
    private let valueMid: CGFloat = 38

    /// The body is 170 × 340 at full size; on a narrower phone it shrinks a little so the readings stay beside it.
    private func bodySize(_ width: CGFloat) -> CGSize {
        let w = min(170, max(128, width - 2 * 90))
        return CGSize(width: w, height: w * 2)
    }

    private var revealKey: String { provenance + "|" + readings.map { "\($0.kind.rawValue)=\($0.slotValue)" }.joined(separator: ",") }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                stackedLayout
            } else {
                // Always beside the body, like the mockup (a narrow phone shrinks the body, never drops the pins).
                pinnedLayout
            }
        }
        // V9: the stage is a lilac aura card (the reference's footprint card); its content reads in white.
        .environment(\.colorScheme, .dark)
        .background { stageBackground }
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(LinearGradient(colors: [AppTheme.ink.opacity(0.4), AppTheme.ink.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                              lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 14)
        .onAppear {
            guard !drawn else { return }
            if reduceMotion || revealed == revealKey {
                var quiet = Transaction()
                quiet.disablesAnimations = true
                withTransaction(quiet) { drawn = true }
            } else {
                revealed = revealKey
                drawn = true
            }
        }
    }

    private var stageBackground: some View {
        ZStack {
            AuraBackground(.body, focus: UnitPoint(x: 0.5, y: 0.42), radius: 260)
            // A warm light high on the card, like the reference's gold-to-lilac footprint card.
            LinearGradient(colors: [Color(rgb: 0xE8DDB0).opacity(0.35), .clear], startPoint: .topLeading, endPoint: .center)
        }
        .accessibilityHidden(true)
    }

    private func motion(_ delay: Double, _ duration: Double = 0.5) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: duration).delay(delay)
    }

    private func bodyFigure(_ size: CGSize) -> some View {
        Button(action: onBody) {
            ZStack {
                // The resting halftone is there first; the week's heat arrives on it.
                TrainingBodyView(brightness: [:], showsLabels: false, facing: .front, heat: [:])
                    .opacity(drawn ? 0 : 1)
                TrainingBodyView(brightness: [:], showsLabels: false, facing: .front, heat: heat)
                    .opacity(drawn ? 1 : 0)
            }
            .animation(motion(0.2, 0.9), value: drawn)
            .frame(width: size.width, height: size.height)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Your body this week")
        .accessibilityHint("Opens this week's training")
    }

    private var pinnedLayout: some View {
        GeometryReader { proxy in
            let size = bodySize(proxy.size.width)
            let origin = CGPoint(x: (proxy.size.width - size.width) / 2, y: bodyTop)
            ZStack(alignment: .topLeading) {
                guides(width: proxy.size.width, origin: origin, size: size)
                bodyFigure(size).offset(x: origin.x, y: origin.y)
                ForEach(Array(pins.enumerated()), id: \.element.kind) { index, pin in
                    if let reading = readings.first(where: { $0.kind == pin.kind }) {
                        let end = CGPoint(x: origin.x + pin.anchor.x / 100 * size.width, y: origin.y + pin.anchor.y / 200 * size.height)
                        let start = CGPoint(x: pin.leading ? slotInset + slotWidth : proxy.size.width - slotInset - slotWidth, y: end.y)
                        leader(reading, from: start, to: end, order: index)
                        slot(reading, leading: pin.leading)
                            .frame(width: slotWidth, alignment: pin.leading ? .leading : .trailing)
                            .offset(x: pin.leading ? slotInset : proxy.size.width - slotInset - slotWidth, y: end.y - valueMid)
                            .opacity(drawn ? 1 : 0)
                            .offset(y: drawn ? 0 : 6)
                            .animation(motion(0.45 + 0.08 * Double(index), 0.4), value: drawn)
                    }
                }
                Text(provenance)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.quietText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 16)
                    .frame(width: proxy.size.width)
                    .offset(y: bodyTop + size.height + 14)
            }
        }
        .frame(height: stageHeight)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            let height = bodyTop + bodySize(width).height + 56
            if abs(height - stageHeight) > 0.5 { stageHeight = height }
        }
    }

    /// The reference's dotted crosshair: a vertical guide down the body's middle and a level one across the hips,
    /// each ending in a small node. Pure orientation, drawn faint.
    private func guides(width: CGFloat, origin: CGPoint, size: CGSize) -> some View {
        let midX = origin.x + size.width / 2
        let hipY = origin.y + size.height * 0.5
        return ZStack {
            DottedGuide(from: CGPoint(x: midX, y: origin.y - 14), to: CGPoint(x: midX, y: origin.y + size.height + 6),
                        color: AppTheme.ink.opacity(0.3), pitch: 6, dot: 1.2, progress: drawn ? 1 : 0)
            DottedGuide(from: CGPoint(x: slotInset + 18, y: hipY), to: CGPoint(x: width - slotInset - 18, y: hipY),
                        color: AppTheme.ink.opacity(0.22), pitch: 6, dot: 1.2, progress: drawn ? 1 : 0)
        }
        .animation(motion(0.1, 0.8), value: drawn)
        .frame(width: width, height: origin.y + size.height + 20, alignment: .topLeading)
    }

    /// A dotted guide from the slot to the body: a node where it leaves the reading, a glass puck where it meets the
    /// body (lemon-centred, with a still ring, when the reading is lit). It draws itself once, slot to body.
    private func leader(_ reading: TwinReading, from: CGPoint, to: CGPoint, order: Int) -> some View {
        let color: Color = reading.lit ? AppTheme.spark.opacity(0.9) : AppTheme.ink.opacity(0.55)
        return ZStack(alignment: .topLeading) {
            DottedGuide(from: from, to: to, color: color, pitch: 4.5, dot: 1.5, nodes: false, progress: drawn ? 1 : 0)
                .animation(motion(0.3 + 0.08 * Double(order)), value: drawn)
            Circle().fill(color)
                .frame(width: 4, height: 4)
                .position(x: from.x, y: from.y)
                .opacity(drawn ? 1 : 0)
                .animation(motion(0.3 + 0.08 * Double(order), 0.2), value: drawn)
            GlassPuck(size: 22, lit: reading.lit)
                .position(x: to.x, y: to.y)
                .scaleEffect(drawn ? 1 : 0.6)
                .opacity(drawn ? 1 : 0)
                .animation(motion(0.75 + 0.08 * Double(order), 0.35), value: drawn)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
        let waiting = reading.slotValue == "–" && reading.learning != nil
        return Button { onReading(reading.kind) } label: {
            VStack(alignment: leading ? .leading : .trailing, spacing: 3) {
                (Text(reading.kind.label).foregroundColor(AppTheme.secondaryText)
                 + Text(reading.slotState.map { " · \($0)" } ?? "").foregroundColor(reading.lit ? AppTheme.spark : AppTheme.ink.opacity(0.85)))
                    .font(.footnote)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(waiting ? "Learning" : reading.slotValue)
                    .font(.system(size: 26, weight: .thin))
                    .monospacedDigit()
                    .tracking(-0.4)
                    .foregroundStyle(reading.lit ? AppTheme.spark : waiting ? AppTheme.ink.opacity(0.6) : AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .contentTransition(.numericText())
                if let progress = reading.progress {
                    DayRuler(progress: progress, leading: leading)
                } else if reading.band != nil {
                    BandGlyph(band: reading.band, value: reading.latest, lit: reading.lit, span: glyphSpan(reading),
                              hollow: reading.kind == .week)
                }
            }
            .padding(.vertical, 6)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .zoomSource(reading.kind, in: zoom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(reading.kind.label)\(reading.slotState.map { ", \($0)" } ?? ""): \(waiting ? "learning, \(reading.learning ?? "")" : reading.slotValue). \(reading.title)")
        .accessibilityHint("Opens the chart")
    }

    /// A fixed span per reading, so the same gap from the usual always looks the same size.
    private func glyphSpan(_ reading: TwinReading) -> Double? {
        switch reading.kind {
        case .sleep: 2.5
        case .recovery: 10
        case .week, .legs: nil
        }
    }
}

// MARK: - The zoom from a slot into its reading (iOS 18; a plain push before)

extension View {
    @ViewBuilder
    func zoomSource(_ kind: TwinReading.Kind, in namespace: Namespace.ID?) -> some View {
        #if os(iOS)
        if #available(iOS 18.0, *), let namespace {
            matchedTransitionSource(id: kind, in: namespace)
        } else {
            self
        }
        #else
        self
        #endif
    }

    @ViewBuilder
    func zoomDestination(_ kind: TwinReading.Kind, in namespace: Namespace.ID?) -> some View {
        #if os(iOS)
        if #available(iOS 18.0, *), let namespace {
            navigationTransition(.zoom(sourceID: kind, in: namespace))
        } else {
            self
        }
        #else
        self
        #endif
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

    /// V9: each box is a small aura tile in its area's tone (the reference's HRV and body tiles).
    private func tone(_ area: TwinChange.Area) -> AuraTone {
        switch area {
        case .performing: .training
        case .changing: .body
        case .mind: .mind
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
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Learning")
                                .scaledFont(size: 18, weight: .light, relativeTo: .body)
                                .foregroundStyle(AppTheme.ink.opacity(0.6))
                            Text("needs a few weeks")
                                .font(.caption)
                                .foregroundStyle(AppTheme.quietText)
                        }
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
                                .scaledFont(size: 18, weight: .light, relativeTo: .body)
                                .monospacedDigit()
                                .foregroundStyle(AppTheme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .opacity(on ? 1 : 0)
                        .offset(y: on ? 0 : 6)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 62, alignment: .topLeading)
                // Four places, always: filled ones hold a change, rings are still empty.
                HStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { index in
                        if index < items.count {
                            Circle().fill(index == tick % items.count ? AppTheme.ink : AppTheme.ink.opacity(0.3)).frame(width: 4, height: 4)
                        } else {
                            Circle().strokeBorder(AppTheme.ink.opacity(0.25), lineWidth: 1).frame(width: 4, height: 4)
                        }
                    }
                }
                .accessibilityHidden(true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 124, alignment: .topLeading)
            .environment(\.colorScheme, tone(area).isDark ? .dark : .light)
            .background(AuraBackground(tone(area), focus: UnitPoint(x: 0.3, y: 0.8), radius: 120))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(tone(area).isDark ? 0.3 : 0.85), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 8)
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
                    .scaledFont(size: 26, weight: .semibold, relativeTo: .title2)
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
                    .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
                        .scaledFont(size: 19, weight: .light, relativeTo: .body)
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
                            .background(AppTheme.ink.opacity(0.1), in: Capsule())
                            .buttonStyle(.pressable)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.opacity)
            }
        }
        .background(AppTheme.ink.opacity(isOpen ? 0.08 : 0.04), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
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
                .overlay(alignment: .top) { Rectangle().fill(AppTheme.hairline).frame(height: 1) }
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
            context.stroke(path, with: .color(AppTheme.ink.opacity(0.55)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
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
    /// The reading's fixed half-span around the usual (sleep 2.5 h, resting heart 10 bpm).
    var span: Double? = nil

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
        VStack(spacing: 6) {
            chart
            // Only where the span starts and ends (WWDC22: label the span, not every tick).
            if let first = plotted.first?.date, let last = plotted.last?.date, first < last {
                HStack {
                    Text(TwinFormat.day(first))
                    Spacer()
                    Text(TwinFormat.day(last))
                }
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(AppTheme.mutedText)
                .padding(.trailing, 44)
                .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var chart: some View {
        Chart {
            if let band, let first = plotted.first?.date, let last = plotted.last?.date, first < last {
                RectangleMark(xStart: .value("From", first), xEnd: .value("To", last),
                              yStart: .value("Low", band.low), yEnd: .value("High", band.high))
                    .foregroundStyle(AppTheme.ink.opacity(0.07))
                RuleMark(y: .value("Usual", band.usual))
                    .foregroundStyle(AppTheme.ink.opacity(0.45))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .annotation(position: .top, alignment: .leading, spacing: 3) {
                        Text("usual").font(.caption2).foregroundStyle(AppTheme.secondaryText.opacity(selectedPoint == nil ? 1 : 0.3))
                    }
                if let limit = band.limit, let label = band.limitLabel {
                    RuleMark(y: .value("Line", limit))
                        .foregroundStyle(tone.opacity(0.55))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [1, 3]))
                        .annotation(position: .bottom, alignment: .leading, spacing: 3) {
                            Text(label).font(.caption2).foregroundStyle(tone.opacity(selectedPoint == nil ? 1 : 0.3))
                        }
                }
            }
            // Always a plain line with its dots (owner, 2026-12-02: line charts like the mockup, not bars). Straight
            // segments: a smoothed curve makes real data look tidier than it is.
            ForEach(Array(runs.enumerated()), id: \.offset) { _, entry in
                LineMark(x: .value("Day", entry.point.date), y: .value("Value", entry.point.value), series: .value("Run", entry.id))
                    .foregroundStyle(AppTheme.ink.opacity(0.55))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.linear)
            }
            ForEach(Array(plotted.enumerated()), id: \.offset) { _, point in
                if isLit(point) {
                    // A ring around a lit point: it reads without colour too.
                    PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                        .symbol { Circle().strokeBorder(tone.opacity(0.4), lineWidth: 1).frame(width: 11, height: 11) }
                    PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                        .foregroundStyle(tone)
                        .symbolSize(32)
                } else {
                    PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                        .foregroundStyle(AppTheme.ink.opacity(0.85))
                        .symbolSize(plotted.count > 40 ? 8 : 18)
                }
            }
            if let point = selectedPoint {
                RuleMark(x: .value("Day", point.date))
                    .foregroundStyle(AppTheme.ink.opacity(0.6))
                    .annotation(position: .top, spacing: 8, overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                        Text("\(TwinFormat.day(point.date)) · \(TwinFormat.value(point.value, unit))")
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.ink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(AppTheme.solid, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                    .foregroundStyle(AppTheme.ink)
                    .symbolSize(60)
            }
        }
        .chartXSelection(value: $selected)
        .sensoryFeedback(Haptics.pick, trigger: selectedPoint?.date)
        .chartYScale(domain: yDomain)
        // The top and bottom of the scale in a right gutter, short ("8 h", "48"); three quiet grid lines.
        .chartYAxis {
            AxisMarks(position: .trailing, values: axisValues) { value in
                AxisGridLine().foregroundStyle(AppTheme.ink.opacity(0.06))
                AxisValueLabel {
                    if let v = value.as(Double.self), v == yDomain.lowerBound || v == yDomain.upperBound {
                        Text(TwinFormat.short(v, unit)).font(.caption2).monospacedDigit().foregroundStyle(AppTheme.mutedText)
                    }
                }
            }
        }
        .chartXAxis(.hidden)
        .chartPlotStyle { $0.padding(.trailing, 4) }
        .animation(.easeInOut(duration: 0.35), value: plotted.count)
    }

    private var axisValues: [Double] {
        let d = yDomain
        return [d.lowerBound, (d.lowerBound + d.upperBound) / 2, d.upperBound]
    }

    /// The data and the band, padded, then rounded out to the unit's own step (whole hours, 5 bpm, whole days), with
    /// the reading's fixed span around the usual when it has one, so 7 d, 4 wk and 3 mo stay comparable (HIG).
    private var yDomain: ClosedRange<Double> {
        var values = plotted.map(\.value)
        if let band {
            values += [band.low, band.high, band.usual] + [band.limit].compactMap { $0 }
            if let span { values += [band.usual - span, band.usual + span] }
        }
        guard var low = values.min(), var high = values.max() else { return 0...1 }
        let pad = max((high - low) * 0.1, abs(high) * 0.02, 0.1)
        low -= pad
        high += pad
        let step: Double? = switch unit {
        case "h": 1
        case "bpm": 5
        case "min": 60
        case "days": 1
        default: nil
        }
        if let step {
            low = (low / step).rounded(.down) * step
            high = (high / step).rounded(.up) * step
            if unit != "bpm" { low = max(low, 0) }
        }
        return low...max(high, low + (step ?? 1))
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
    @Namespace private var rangeSpace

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
                    .scaledFont(size: 22, weight: .regular, relativeTo: .title2)
                    .tracking(-0.2)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(reading.figure)
                        .font(.system(size: 60, weight: .ultraLight))
                        .monospacedDigit()
                        .tracking(-2)
                        .foregroundStyle(reading.lit ? tone : AppTheme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(reading.figureNote)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if reading.daily, reading.series.count > 7 { rangeTrack }
                if shown.isEmpty {
                    Text(reading.learning.map { "Still learning: \($0)." } ?? "No readings yet.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    SeriesChart(points: shown, band: reading.band, bars: reading.bars, unit: reading.unit, tone: tone, daily: reading.daily,
                                bins: reading.kind == .sleep ? .day : reading.kind == .week ? .weekOfYear : nil,
                                span: reading.kind == .sleep ? 2.5 : reading.kind == .recovery ? 10 : nil)
                        .frame(height: 216)
                }
                if !reading.stats.isEmpty {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: min(reading.stats.count, 3)), spacing: 8) {
                        ForEach(reading.stats, id: \.label) { stat in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(stat.value)
                                    .scaledFont(size: 22, weight: .light, relativeTo: .title2)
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
                            .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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

    /// 7 d / 4 wk / 3 mo as one quiet pill track (the system's grey segmented control looked like a settings page).
    private var rangeTrack: some View {
        HStack(spacing: 0) {
            ForEach([7, 28, 91], id: \.self) { days in
                let title = days == 7 ? "7 d" : days == 28 ? "4 wk" : "3 mo"
                Button {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { range = days }
                } label: {
                    Text(title)
                        .font(.subheadline)
                        .foregroundStyle(range == days ? AppTheme.ink : AppTheme.secondaryText)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 36)
                        .background {
                            if range == days {
                                Capsule().fill(AppTheme.ink.opacity(0.16)).matchedGeometryEffect(id: "range", in: rangeSpace)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(range == days ? .isSelected : [])
            }
        }
        .padding(3)
        .background(AppTheme.tile, in: Capsule())
        .sensoryFeedback(Haptics.pick, trigger: range)
    }

    private var bodyZoom: some View {
        ZStack {
            AuraBackground(.body, focus: .center, radius: 220)
            TrainingBodyView(brightness: [:], showsLabels: false, facing: .front, heat: heat)
                .frame(width: 170, height: 340)
                .scaleEffect(zoomed ? zoom.scale : 1)
                .offset(y: zoomed ? zoom.y : 0)
        }
        .frame(height: 230)
        .frame(maxWidth: .infinity)
        .environment(\.colorScheme, .dark)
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
                    ZStack {
                        if factor.outside { Circle().strokeBorder(tone.opacity(0.4), lineWidth: 1).frame(width: 12, height: 12) }
                        Circle().fill(factor.outside ? tone : AppTheme.ink.opacity(0.25)).frame(width: 6, height: 6)
                    }
                    .frame(width: 12)
                    Text(factor.name).font(.body).foregroundStyle(AppTheme.ink)
                    Spacer()
                    Text(factor.value).font(.subheadline).monospacedDigit().foregroundStyle(AppTheme.secondaryText)
                }
                .frame(minHeight: 44)
                .overlay(alignment: .top) { Rectangle().fill(AppTheme.hairline).frame(height: 1) }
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
                    .background(AppTheme.ink.opacity(hasEvidence ? 0.07 : 0.03), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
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
                    .scaledFont(size: 24, weight: .regular, relativeTo: .title2)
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
                    .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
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
                    Text(cell.0).scaledFont(size: 22, weight: .light, relativeTo: .title2).monospacedDigit().foregroundStyle(AppTheme.ink)
                    Text(cell.1).font(.caption).foregroundStyle(AppTheme.secondaryText)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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
                    .overlay(alignment: .top) { Rectangle().fill(AppTheme.hairline).frame(height: 1) }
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
                    .overlay(alignment: .top) { Rectangle().fill(AppTheme.hairline).frame(height: 1) }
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
                                   with: .color(AppTheme.ink.opacity(0.06)), lineWidth: 1)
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
                        context.fill(Path(ellipseIn: dot), with: .color(index == 0 ? tone : AppTheme.ink.opacity(0.55)))
                    }
                    if let median = TwinKnowledgeEngine.median(group.values) {
                        let my = y(median)
                        context.stroke(Path { $0.move(to: CGPoint(x: center - 40, y: my)); $0.addLine(to: CGPoint(x: center + 40, y: my)) },
                                       with: .color(AppTheme.ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        context.draw(Text(TwinFormat.value(median, unit)).font(.caption2).foregroundColor(AppTheme.ink),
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
