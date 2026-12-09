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
/// V9 (owner, 2026-12-07, from the reference shots): pastel aura cards on a light mist. Lemon for training (the
/// run card), lilac-violet for the body (the GCT balance and HRV cards), coral-magenta for the mind (the vertical
/// oscillation card), slate-to-green for games (the contact-time disc), frosted glass for everything else.
public enum AuraTone: String, Sendable, CaseIterable {
    /// Training, workouts, load: lemon.
    case training
    /// Body: check-in, readiness, sleep, recovery: lilac to violet.
    case body
    /// Mind and the twin: reflection, Academy, briefings, lessons: coral to magenta.
    case mind
    /// Competitions and games: slate blue to green.
    case game
    /// Everything else: frosted glass.
    case calm

    /// A dark card: its content reads in white (the card sets the dark scheme on it, so every ink token follows).
    public var isDark: Bool {
        switch self {
        case .training, .calm: false
        case .body, .mind, .game: true
        }
    }

    /// The card's own gradient, top to bottom.
    var base: [Color] {
        #if os(watchOS)
        // The Watch is on hold and stays dark (V8 colours, white type).
        return watchBase
        #else
        return lightBase
        #endif
    }

    private var watchBase: [Color] {
        switch self {
        case .training: [Color(rgb: 0x6E1404), Color(rgb: 0xD9480F), Color(rgb: 0xF97316)]
        case .body: [Color(rgb: 0x081A5C), Color(rgb: 0x1E40AF), Color(rgb: 0x3B6FE0)]
        case .mind: [Color(rgb: 0x4A0D3A), Color(rgb: 0x9D2B7A), Color(rgb: 0xD46BAE)]
        case .game: [Color(rgb: 0x0F2A22), Color(rgb: 0x2F5D4E), Color(rgb: 0x6E9583)]
        case .calm: [Color(rgb: 0x111114), Color(rgb: 0x17171B)]
        }
    }

    private var lightBase: [Color] {
        switch self {
        case .training: [Color(rgb: 0xE9E6B8), Color(rgb: 0xF5F08C), Color(rgb: 0xF7F2C6), Color(rgb: 0xEEDDE3)]
        case .body: [Color(rgb: 0x6A6684), Color(rgb: 0x6C5BC0), Color(rgb: 0x5243B8)]
        case .mind: [Color(rgb: 0xB8502C), Color(rgb: 0xB23E78), Color(rgb: 0x8E36AA)]
        case .game: [Color(rgb: 0x34506A), Color(rgb: 0x2D5E57), Color(rgb: 0x2F8A5C)]
        // Frosted glass follows the app's mode: a white plate on the mist, a whisper of white in dark mode.
        case .calm: [Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.7, dark: 0xFFFFFF, darkAlpha: 0.1),
                     Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.52, dark: 0xFFFFFF, darkAlpha: 0.06)]
        }
    }

    /// The aura behind the focal point: a bright, soft bloom, fading out.
    var aura: [Color] {
        #if os(watchOS)
        if self == .training { return [Color(rgb: 0xFFB45C).opacity(0.85), Color(rgb: 0xFF7A1A).opacity(0.35), .clear] }
        #endif
        return switch self {
        case .training: [Color(rgb: 0xFBF77A).opacity(0.95), Color(rgb: 0xF6F08A).opacity(0.4), .clear]
        case .body: [Color(rgb: 0xA493F0).opacity(0.42), Color(rgb: 0x8E7FE8).opacity(0.2), .clear]
        case .mind: [Color(rgb: 0xE0805C).opacity(0.42), Color(rgb: 0xD9609E).opacity(0.2), .clear]
        case .game: [Color(rgb: 0x4FB37E).opacity(0.42), Color(rgb: 0x3E9E6C).opacity(0.2), .clear]
        case .calm: [Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.6, dark: 0xFFFFFF, darkAlpha: 0.06), .clear]
        }
    }

    /// The smoky edge at the top of a card (the reference's dark haze over the lemon card).
    var haze: Color {
        switch self {
        case .training: Color(rgb: 0x5E5A52).opacity(0.42)
        case .body: Color(rgb: 0x3C3A33).opacity(0.35)
        case .mind: Color(rgb: 0x5A2A1A).opacity(0.25)
        case .game: Color(rgb: 0x1B2433).opacity(0.35)
        case .calm: .clear
        }
    }

    /// The colour of a small mark (a dot, a line) of this kind — on the canvas, and on a dark card.
    public var mark: Color {
        switch self {
        case .training: Color.dynamic(light: 0x7A6200, dark: 0xF2EC6B)
        case .body: Color.dynamic(light: 0x6A58D6, dark: 0xCFC6FF)
        case .mind: Color.dynamic(light: 0xA8336F, dark: 0xFFB3DA)
        case .game: Color.dynamic(light: 0x177A42, dark: 0x86EFAC)
        case .calm: AppTheme.secondaryText
        }
    }
}

/// The light canvas (V9): a pale lilac-grey with a white bloom high up and a breath of lilac low down.
/// In dark mode (only when the athlete switches it on in Me → Settings) the same mist at night: near-black with a
/// faint violet bloom high up and a breath of magenta low down.
public struct MistBackground: View {
    @Environment(\.colorScheme) private var scheme
    public init() {}

    public var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                AppTheme.background
                if scheme == .dark {
                    RadialGradient(colors: [Color(rgb: 0x6C5BC0).opacity(0.2), .clear], center: UnitPoint(x: 0.5, y: 0.04),
                                   startRadius: 0, endRadius: max(w, 1) * 0.95)
                    RadialGradient(colors: [Color(rgb: 0xB23E78).opacity(0.12), .clear], center: UnitPoint(x: 0.08, y: 0.96),
                                   startRadius: 0, endRadius: max(w, 1) * 0.85)
                } else {
                    RadialGradient(colors: [Color.white.opacity(0.85), Color.white.opacity(0)], center: UnitPoint(x: 0.5, y: 0.08),
                                   startRadius: 0, endRadius: max(w, 1) * 0.95)
                    RadialGradient(colors: [Color(rgb: 0xD8D0F0).opacity(0.55), .clear], center: UnitPoint(x: 0.1, y: 0.92),
                                   startRadius: 0, endRadius: max(w, 1) * 0.9)
                    RadialGradient(colors: [Color(rgb: 0xF3EFD2).opacity(0.5), .clear], center: UnitPoint(x: 0.95, y: 0.55),
                                   startRadius: 0, endRadius: max(w, 1) * 0.6)
                }
            }
            .frame(width: w, height: h)
        }
    }
}

/// Film grain over a card, drawn once: the reference cards have a fine, soft noise.
struct GrainOverlay: View {
    var body: some View {
        Canvas { context, size in
            var state: UInt64 = 0x9E3779B97F4A7C15
            func next() -> Double {
                state = state &* 6364136223846793005 &+ 1442695040888963407
                return Double(state >> 33) / Double(UInt32.max >> 1)
            }
            let count = Int(min(1400, size.width * size.height / 70))
            for _ in 0..<count {
                let x = next() * size.width, y = next() * size.height
                let light = next() > 0.5
                context.fill(Path(CGRect(x: x, y: y, width: 1, height: 1)),
                             with: .color(light ? Color.white.opacity(0.18) : Color.black.opacity(0.07)))
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The card background: the tone's gradient, the haze along the top, the aura on the focal point, fine grain.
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
            #if os(iOS)
            if tone == .calm {
                Rectangle().fill(.ultraThinMaterial)
            }
            #endif
            LinearGradient(colors: tone.base, startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: tone.aura, center: focus, startRadius: 0, endRadius: radius)
            LinearGradient(stops: [.init(color: tone.haze, location: 0), .init(color: .clear, location: 0.32)],
                           startPoint: .top, endPoint: .bottom)
            if tone != .calm {
                GrainOverlay()
            }
        }
        .accessibilityHidden(true)
    }
}

/// A coloured card: one job, one focal point, tap for more. A dark tone sets the dark scheme on its content, so
/// every ink token reads white on it; a light tone keeps the canvas's dark ink.
public struct AuraCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let tone: AuraTone
    let focus: UnitPoint
    let radius: CGFloat
    let padding: CGFloat
    let content: Content

    public init(_ tone: AuraTone, focus: UnitPoint = .center, radius: CGFloat = 190, padding: CGFloat = Layout.card,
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
            // A coloured card sets its own scheme (dark tones white ink, lemon dark ink); frosted glass follows the app.
            .environment(\.colorScheme, tone == .calm ? scheme : (tone.isDark ? .dark : .light))
            .background(AuraBackground(tone, focus: focus, radius: radius))
            .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [Color.white.opacity(tone.isDark ? 0.35 : (tone == .calm && scheme == .dark ? 0.16 : 0.9)), Color.white.opacity(0.08)],
                                                 startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(tone == .calm ? 0.05 : 0.1), radius: 22, x: 0, y: 12)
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
            .scaledFont(size: size, weight: .regular, relativeTo: .largeTitle)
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
            case .soft(let words): result = result + Text(words).foregroundColor(AppTheme.quietText)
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
                // Hero numbers follow Dynamic Type too, capped at twice the size and shrinking to fit the width.
                .scaledFont(size: size, weight: size >= 48 ? .thin : .light, relativeTo: .largeTitle, monospacedDigit: true)
                .tracking(-1.5)
                .foregroundStyle(AppTheme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if !unit.isEmpty {
                Text(unit)
                    .font(.system(size: max(15, size * 0.24), weight: .regular))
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
        // One section size everywhere (SectionHeader, SpaceSection, SectionLabel): 22 medium.
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Text(title)
                .scaledFont(size: 22, weight: .medium, relativeTo: .title2)
                .tracking(-0.3)
                .foregroundStyle(AppTheme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Space.xs)
            trailing
                .font(.subheadline.weight(.medium))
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
        VStack(alignment: .leading, spacing: Space.xxs) {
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
            SheetTopBar(leading: onBack != nil ? .back : (onClose != nil ? .close : .none), progress: progress,
                        onLeading: { (onBack ?? onClose ?? {})() })
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    QuestionTitle(question, hint: hint)
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            Button(buttonTitle, action: onContinue)
                .buttonStyle(.primary)
                .disabled(!buttonEnabled)
                .padding(.horizontal, Layout.page)
                .padding(.bottom, Layout.actionBottom)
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
            // V9: the track is a ring of dots (the reference's dotted arcs); the solid arc runs over it.
            Circle()
                .stroke(AppTheme.ink.opacity(0.28),
                        style: StrokeStyle(lineWidth: lineWidth * 0.4, lineCap: .round, dash: [0.1, lineWidth * 0.95]))
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(AppTheme.ink, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(countdown ? .linear(duration: 1) : .easeOut(duration: 0.5), value: progress)
            VStack(spacing: Space.xxs) {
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
                    withAnimation(Motion.reduced ? nil : .smooth(duration: 0.3)) { selection = item.tab }
                } label: {
                    Image(systemName: item.symbol)
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(selected ? AppTheme.onAccent : AppTheme.secondaryText)
                        .frame(width: 58, height: 52)
                        .background {
                            if selected {
                                Capsule().fill(AppTheme.accent).matchedGeometryEffect(id: "selected", in: pill)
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
        // V9: a frosted glass pill on the mist; the open tab a charcoal capsule (the reference's glass rail).
        .background {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(Color.white.opacity(0.55))
            }
        }
        .overlay { Capsule().strokeBorder(Color.white.opacity(0.9), lineWidth: 1) }
        .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 10)
        .environment(\.colorScheme, .light)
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
