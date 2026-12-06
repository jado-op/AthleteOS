import SwiftUI

// MARK: - Dynamic Type for the V8 type sizes
//
// V8 sets its type in points (34 semibold headlines, 22 light numbers…), and a
// bare `.font(.system(size:))` ignores the athlete's text size. Use
// `.scaledFont(size:weight:design:relativeTo:)` instead for anything that is
// reading text — titles, questions, row labels, values in a list: the size
// follows Dynamic Type along the curve of `relativeTo`, so 34 at the default
// size stays 34 and grows with the setting.
//
// Keep a fixed `.font(.system(size:))` only where growing would break the
// thing itself, and say why at the call site:
// - hero numbers of 40 pt and more (`BigFigure`, countdowns, the rest ring) —
//   they already fill the width and shrink to fit;
// - labels pinned to a drawing (the twin stage's readings, chart marks);
// - SF Symbols sized to sit inside a fixed circle or tile;
// - the printable report (`ReportPage`) — paper has no text size;
// - widgets, Live Activities and the Watch (their own targets, left alone).
// Where a block would break at the accessibility sizes but should still grow,
// cap it with `.dynamicTypeSize(...DynamicTypeSize.accessibility2)`.

/// `.font(.system(size:weight:design:))` that follows Dynamic Type.
/// `@ScaledMetric` re-reads the size whenever the setting changes, on iOS and
/// watchOS alike. The scaled size is capped at twice the design size, so a 34 pt
/// headline never outgrows the screen at the largest accessibility sizes.
public struct ScaledSystemFont: ViewModifier {
    @ScaledMetric private var scaled: CGFloat
    private let base: CGFloat
    private let weight: Font.Weight
    private let design: Font.Design
    private let monospacedDigit: Bool

    public init(size: CGFloat, weight: Font.Weight, design: Font.Design, relativeTo style: Font.TextStyle, monospacedDigit: Bool) {
        _scaled = ScaledMetric(wrappedValue: size, relativeTo: style)
        base = size
        self.weight = weight
        self.design = design
        self.monospacedDigit = monospacedDigit
    }

    public func body(content: Content) -> some View {
        let size = min(scaled, base * 2)
        let font = Font.system(size: size, weight: weight, design: design)
        return content.font(monospacedDigit ? font.monospacedDigit() : font)
    }
}

public extension View {
    /// A V8 point size that grows with Dynamic Type (see the note above).
    /// `relativeTo` picks the curve: `.largeTitle` for 28 pt and up, `.title2`
    /// for 22–27, `.title3` for 20–21, `.headline`/`.body` for 17–19,
    /// `.subheadline` and smaller below.
    func scaledFont(
        size: CGFloat,
        weight: Font.Weight = .regular,
        design: Font.Design = .default,
        relativeTo style: Font.TextStyle = .body,
        monospacedDigit: Bool = false
    ) -> some View {
        modifier(ScaledSystemFont(size: size, weight: weight, design: design, relativeTo: style, monospacedDigit: monospacedDigit))
    }
}

// MARK: - Design V8 (owner, 2026-11-18)
//
// Big, short sentences that carry the whole message ("Good evening, Dominik.
// Today: 45 min — 1 of 4 done."), tap to dig deeper. Colour has a job: each
// kind of thing has its own card colour, and the soft aura inside a card sits
// behind the one number or word the eye should land on. Nothing decorative
// without a function. Black canvas, white type, one bright action per screen.

/// What a card is about — its colour says it before the words do.
public enum AuraTone: String, Sendable, CaseIterable {
    /// Training, workouts, load: ember orange.
    case training
    /// Body: check-in, readiness, sleep, recovery: deep blue.
    case body
    /// Mind and the twin: reflection, Academy, briefings, lessons: magenta.
    case mind
    /// Competitions and games: sage green.
    case game
    /// Everything else: a quiet dark plate.
    case calm

    /// The card's own gradient, top-leading to bottom-trailing.
    var base: [Color] {
        switch self {
        case .training: [Color(rgb: 0x6E1404), Color(rgb: 0xD9480F), Color(rgb: 0xF97316)]
        case .body: [Color(rgb: 0x081A5C), Color(rgb: 0x1E40AF), Color(rgb: 0x3B6FE0)]
        case .mind: [Color(rgb: 0x4A0D3A), Color(rgb: 0x9D2B7A), Color(rgb: 0xD46BAE)]
        case .game: [Color(rgb: 0x0F2A22), Color(rgb: 0x2F5D4E), Color(rgb: 0x6E9583)]
        case .calm: [Color(rgb: 0x111114), Color(rgb: 0x17171B)]
        }
    }

    /// The aura behind the focal point: brightest in the middle, fading out.
    var aura: [Color] {
        switch self {
        case .training: [Color(rgb: 0xFFB45C).opacity(0.85), Color(rgb: 0xFF7A1A).opacity(0.35), .clear]
        case .body: [Color(rgb: 0x9CC3FF).opacity(0.75), Color(rgb: 0x4F7DFF).opacity(0.3), .clear]
        case .mind: [Color(rgb: 0xFF8AC8).opacity(0.7), Color(rgb: 0xE11D74).opacity(0.35), .clear]
        case .game: [Color(rgb: 0xD9F99D).opacity(0.6), Color(rgb: 0x84CC16).opacity(0.22), .clear]
        case .calm: [Color.white.opacity(0.05), .clear]
        }
    }

    /// The colour used for a small mark (a dot, a bar) of this kind on black.
    public var mark: Color {
        switch self {
        case .training: Color(rgb: 0xFB7A35)
        case .body: Color(rgb: 0x6E9BFF)
        case .mind: Color(rgb: 0xE879C0)
        case .game: Color(rgb: 0xA3D9A5)
        case .calm: Color.white.opacity(0.6)
        }
    }
}

/// The card background: the tone's gradient with the aura on the focal point.
public struct AuraBackground: View {
    let tone: AuraTone
    let focus: UnitPoint
    let radius: CGFloat

    public init(_ tone: AuraTone, focus: UnitPoint = .center, radius: CGFloat = 190) {
        self.tone = tone
        self.focus = focus
        self.radius = radius
    }

    public var body: some View {
        ZStack {
            LinearGradient(colors: tone.base, startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: tone.aura, center: focus, startRadius: 0, endRadius: radius)
        }
        .accessibilityHidden(true)
    }
}

/// A coloured card: one job, one focal point, tap for more.
public struct AuraCard<Content: View>: View {
    let tone: AuraTone
    let focus: UnitPoint
    let radius: CGFloat
    let padding: CGFloat
    let content: Content

    public init(_ tone: AuraTone, focus: UnitPoint = .center, radius: CGFloat = 190, padding: CGFloat = 22,
                @ViewBuilder content: () -> Content) {
        self.tone = tone
        self.focus = focus
        self.radius = radius
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity)
            .background(AuraBackground(tone, focus: focus, radius: radius))
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .strokeBorder(Color.white.opacity(tone == .calm ? 0.06 : 0.12), lineWidth: 1)
            }
    }
}

/// The big sentence: the words that matter in white, the words that only
/// connect them dimmed, small symbols inline. Short, and it says everything.
public struct Headline: View {
    public enum Part: Sendable {
        case strong(String)
        case soft(String)
        case icon(String)
    }

    let parts: [Part]
    let size: CGFloat

    public init(_ parts: [Part], size: CGFloat = 34) {
        self.parts = parts
        self.size = size
    }

    public var body: some View {
        text
            .scaledFont(size: size, weight: .semibold, relativeTo: .largeTitle)
            .tracking(-0.7)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var text: Text {
        var result = Text("")
        for part in parts {
            switch part {
            case .strong(let words): result = result + Text(words).foregroundColor(AppTheme.ink)
            case .soft(let words): result = result + Text(words).foregroundColor(AppTheme.ink.opacity(0.42))
            case .icon(let name): result = result + Text(Image(systemName: name)).foregroundColor(AppTheme.ink.opacity(0.85))
            }
        }
        return result
    }
}

/// A big number with its unit: light and large, digits that don't jump.
public struct BigFigure: View {
    let value: String
    let unit: String
    let size: CGFloat

    public init(_ value: String, unit: String = "", size: CGFloat = 72) {
        self.value = value
        self.unit = unit
        self.size = size
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(value)
                .font(.system(size: size, weight: .light))
                .monospacedDigit()
                .tracking(-1.5)
                .foregroundStyle(AppTheme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if !unit.isEmpty {
                Text(unit)
                    .font(.system(size: max(15, size * 0.24), weight: .semibold))
                    .foregroundStyle(AppTheme.ink.opacity(0.7))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// A section label (V8): one short bold title, a quiet detail on the right — no number, no hairline.
public struct SectionLabel<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    public init(_ title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.title = title
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title)
                .scaledFont(size: 24, weight: .semibold, relativeTo: .title2)
                .tracking(-0.4)
                .foregroundStyle(AppTheme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}

/// A number without a box (V8): light and big, its label under it — replaces the telemetry plates.
public struct FigureStat: View {
    let value: String
    let unit: String
    let label: String
    let size: CGFloat

    public init(_ value: String, unit: String = "", label: String, size: CGFloat = 34) {
        self.value = value
        self.unit = unit
        self.label = label
        self.size = size
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            BigFigure(value, unit: unit, size: size)
            Text(label)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// One question per page for first-run steps (V8): StepScaffold's back and progress, the question big, one white button.
public struct QuestionStep<Content: View>: View {
    let progress: Double?
    let question: String
    let hint: String?
    let buttonTitle: String
    let buttonEnabled: Bool
    let onBack: (() -> Void)?
    let onClose: (() -> Void)?
    let onContinue: () -> Void
    let tone: AuraTone?
    let content: Content

    public init(progress: Double? = nil, question: String, hint: String? = nil, buttonTitle: String = "Continue",
                buttonEnabled: Bool = true, onBack: (() -> Void)? = nil, onClose: (() -> Void)? = nil, tone: AuraTone? = nil,
                onContinue: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.progress = progress
        self.question = question
        self.hint = hint
        self.buttonTitle = buttonTitle
        self.buttonEnabled = buttonEnabled
        self.onBack = onBack
        self.onClose = onClose
        self.onContinue = onContinue
        self.tone = tone
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                if let onBack {
                    CircleIconButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: onBack)
                } else if let onClose {
                    CircleIconButton(systemImage: "xmark", accessibilityLabel: "Close", action: onClose)
                }
                if let progress {
                    StepProgressBar(progress: progress)
                } else {
                    Spacer(minLength: 0)
                }
            }
            .frame(minHeight: 44)
            .padding(.horizontal, 24)
            .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(question)
                            .scaledFont(size: 34, weight: .semibold, relativeTo: .largeTitle)
                            .tracking(-0.7)
                            .foregroundStyle(AppTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if let hint {
                            Text(hint)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 24)
            }
            Button(buttonTitle, action: onContinue)
                .buttonStyle(.primary)
                .disabled(!buttonEnabled)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .appScreen()
    }
}

/// A big ring around one figure (V8): the focal point of a live set or a rest —
/// sits on an AuraCard, white ring on the card's colour, the figure light and big.
public struct RingTimer: View {
    let progress: Double
    let value: String
    let unit: String
    let caption: String
    let size: CGFloat
    /// A clock running down: the ring moves at an even pace, not in eased steps.
    let countdown: Bool

    public init(progress: Double, value: String, unit: String = "", caption: String, size: CGFloat = 220, countdown: Bool = false) {
        self.countdown = countdown
        self.progress = progress
        self.value = value
        self.unit = unit
        self.caption = caption
        self.size = size
    }

    public var body: some View {
        let lineWidth = max(8, size * 0.055)
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(Color.white, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(countdown ? .linear(duration: 1) : .easeOut(duration: 0.5), value: progress)
            VStack(spacing: 2) {
                Text(caption)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.ink.opacity(0.75))
                BigFigure(value, unit: unit, size: size * 0.3)
            }
            .padding(lineWidth * 2)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(caption): \(value) \(unit)")
    }
}

/// The floating tab bar: a dark pill, the open tab a white circle that
/// slides to the tab you tap (with a selection tick on the phone).
struct PillTabBar: View {
    @Binding var selection: AppTab
    let items: [(tab: AppTab, title: String, symbol: String)]
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.title) { item in
                let selected = selection == item.tab
                Button {
                    withAnimation(Motion.reduced ? nil : .snappy(duration: 0.3)) { selection = item.tab }
                } label: {
                    Image(systemName: item.symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(selected ? Color.black : Color.white.opacity(0.62))
                        .frame(width: 58, height: 52)
                        .background {
                            if selected {
                                Capsule().fill(Color.white).matchedGeometryEffect(id: "selected", in: pill)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(6)
        .background(Capsule().fill(Color(rgb: 0x141417).opacity(0.94)))
        .overlay { Capsule().strokeBorder(Color.white.opacity(0.08), lineWidth: 1) }
        .shadow(color: .black.opacity(0.5), radius: 18, x: 0, y: 8)
        .modifier(TabTick(selection: selection))
    }
}

/// The selection tick when the tab changes (phone only).
private struct TabTick: ViewModifier {
    let selection: AppTab
    func body(content: Content) -> some View {
        #if os(iOS) && !APP_EXTENSION
        content.sensoryFeedback(Haptics.pick, trigger: selection)
        #else
        content
        #endif
    }
}

// MARK: - Motion (owner, 2026-11-30: "little animations… without making the app look weird")

/// Arrives once: a short fade and a 10-point rise the first time a piece shows, one after another by `order`.
/// It never repeats while the view lives and never loops. Reduce Motion: just there.
struct RiseIn: ViewModifier {
    let order: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let visible = shown || reduceMotion
        return content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 10)
            .onAppear {
                guard !shown else { return }
                if reduceMotion {
                    shown = true
                } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.9).delay(Double(min(order, 8)) * 0.06)) { shown = true }
                }
            }
    }
}

extension View {
    /// See `RiseIn`.
    func riseIn(_ order: Int = 0) -> some View { modifier(RiseIn(order: order)) }
}

extension AnyTransition {
    /// A notice arriving or leaving: it fades and settles from slightly smaller, anchored at its top edge.
    static var notice: AnyTransition { .opacity.combined(with: .scale(scale: 0.96, anchor: .top)) }
}
