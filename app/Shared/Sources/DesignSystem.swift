import SwiftUI
#if os(iOS)
import UIKit
#endif

/// ATHLE V5: a cinematic performance environment — near-black space,
/// violet light behind frosted glass, oversized type, precise data. Violet
/// behaves like light (glows, reflections, selected marks), not like paint.
/// Always dark (the app forces the dark appearance).
/// The app's appearance: the light V9 mist by default; dark only when the athlete switches it on (Me → Settings).
public enum AppAppearance {
    public static let storageKey = "ui.darkMode"

    #if os(iOS) && !APP_EXTENSION
    /// Sets the style on every window at once (owner, 2026-12-08: "the dark mode toggle should update
    /// immediately, even the window that is popped up"): `.preferredColorScheme` alone reaches an open
    /// sheet only after it is closed; the window's own style changes everything on screen in the same frame.
    @MainActor public static func apply(dark: Bool) {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.overrideUserInterfaceStyle = dark ? .dark : .light }
        }
    }
    #endif
}

public enum AppTheme {
    // V9 (owner, 2026-12-07: "redesign the whole app after these pictures"): a light, misty canvas, dark ink,
    // pastel aura cards. Every ink token is dynamic: a dark aura card sets the dark scheme on its content
    // (`AuraCard`), so the same token reads white there and near-black on the canvas. The Watch stays dark.
    public static let background = Color.dynamic(light: 0xECEBF1, dark: 0x030304)
    public static let backgroundSecondary = Color.dynamic(light: 0xE4E2EA, dark: 0x080A0D)
    /// A glass surface's tint.
    public static let card = Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.62, dark: 0x121216, darkAlpha: 0.45)
    /// Unselected chips/options, ring tracks, thumbnail wells: a whisper of ink.
    public static let fill = Color.dynamic(light: 0x1A1820, lightAlpha: 0.06, dark: 0xFFFFFF, darkAlpha: 0.1)
    /// Primary text.
    public static let ink = Color.dynamic(light: 0x1A1820, dark: 0xFFFFFF)
    /// The primary button, selected marks, the one thing to press: charcoal on the light canvas
    /// (white on a dark card).
    public static let accent = Color.dynamic(light: 0x1C1B22, dark: 0xFFFFFF)
    public static let starlight = accent
    /// Text and glyphs drawn on `accent`.
    public static let onAccent = Color.dynamic(light: 0xFFFFFF, dark: 0x111014)
    public static let secondaryText = Color.dynamic(light: 0x1A1820, lightAlpha: 0.68, dark: 0xFFFFFF, darkAlpha: 0.92)
    public static let mutedText = Color.dynamic(light: 0x1A1820, lightAlpha: 0.38, dark: 0xFFFFFF, darkAlpha: 0.45)
    /// Meta text that should step back further than secondary text: where a reading comes from, footers.
    public static let quietText = Color.dynamic(light: 0x1A1820, lightAlpha: 0.62, dark: 0xFFFFFF, darkAlpha: 0.85)
    /// Glass borders and dividers.
    public static let hairline = Color.dynamic(light: 0x1A1820, lightAlpha: 0.09, dark: 0xFFFFFF, darkAlpha: 0.14)
    /// Glass on the canvas or on a card: frosted white on the mist, a smoky veil on a dark card.
    public static let glass = Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.5, dark: 0xFFFFFF, darkAlpha: 0.14)
    /// A glass edge catching the light.
    public static let glassEdge = Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.85, dark: 0xFFFFFF, darkAlpha: 0.28)
    /// A quiet tile (Home's glance tiles, list wells): a white plate on the mist, a whisper on a dark card.
    public static let tile = Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.58, dark: 0xFFFFFF, darkAlpha: 0.07)
    /// A selected choice's plate.
    public static let selectedPlate = Color.dynamic(light: 0xFFFFFF, lightAlpha: 0.95, dark: 0xFFFFFF, darkAlpha: 0.24)
    /// The one highlight colour of V9: a lemon spark for a lit marker (a puck's centre, a slider's tick).
    public static let spark = Color(rgb: 0xF2EC6B)

    // The signature violet, as light (the names are from the red era).
    // V8 (owner, 2026-11-19: "only the new design language"): no violet left.
    // The old names now carry the V8 colours: the accent is training ember.
    // V9: training is the lemon card. Every tone colour below may be used as text, so its light value is
    // the text-safe shade (≥ 4.5:1 on the mist); the dark value is for a dark card.
    public static let brand = Color.dynamic(light: 0x7A6200, dark: 0xF2EC6B)
    public static let brightRed = brand
    public static let crimson = Color(rgb: 0x6A5500)
    public static let atmosphere = Color.dynamic(light: 0xE4E2EA, dark: 0x111114)
    /// The second accent (rings, highlights): a light ember.
    public static let coral = Color(rgb: 0xF0A27A)
    /// Team practice in the activity colours: the body lilac (gym is lemon/mustard).
    public static let orange = Color.dynamic(light: 0x6A58D6, dark: 0xB7ACFF)
    /// After-practice strength in the activity colours (V9: coral, since gym took the yellow).
    public static let yellow = Color.dynamic(light: 0xA4501A, dark: 0xF5A66A)
    public static let cyan = Color.dynamic(light: 0x0E6F88, dark: 0x22D3EE)
    /// A neutral mark: ink grey on the canvas.
    public static let blue = Color.dynamic(light: 0x1A1820, lightAlpha: 0.55, dark: 0xE5E5E5)
    /// The one real blue — water, calm breathing, a Campus unit. Never a background.
    public static let water = Color(hex: "#1CB0F6")
    public static let waterDeep = Color(hex: "#1899D6")
    /// A solid dark surface with white on it.
    public static let solid = Color.dynamic(light: 0xFFFFFF, dark: 0x1A1B1F)
    /// Mind, sleep and reflection: indigo, so it never reads as the brand violet.
    public static let purple = Color.dynamic(light: 0xA8336F, dark: 0xF09AD0)
    public static let green = Color.dynamic(light: 0x177A42, dark: 0x4ADE80)
    public static let amber = Color.dynamic(light: 0x8A5A00, dark: 0xFBBF24)
    /// Gym in the activity colours, and the brand mark on data.
    public static let red = brand
    /// Real warnings only: pain, head injury, emergency, stop.
    public static let danger = Color.dynamic(light: 0xC02626, dark: 0xF87171)

    /// Glass panels are rounder; controls stay compact.
    public static let cardCornerRadius: CGFloat = 28
    public static let controlCornerRadius: CGFloat = 14

    public static func color(for band: ReadinessBand?) -> Color {
        switch band {
        case .green: green
        case .amber: amber
        case .red: danger
        case nil: secondaryText
        }
    }
}

extension Color {
    /// One colour for the light canvas and one for a dark surface (a dark aura card, the Watch).
    static func dynamic(light: UInt32, lightAlpha: CGFloat = 1, dark: UInt32, darkAlpha: CGFloat = 1) -> Color {
        #if os(iOS)
        Color(uiColor: UIColor { traits in
            // Increase Contrast: every translucent text, edge and line steps up (a quiet alpha becomes a strong one),
            // so glass edges and secondary words stay visible on the mist and on the cards.
            let high = traits.accessibilityContrast == .high
            func boosted(_ alpha: CGFloat) -> CGFloat { high && alpha < 1 ? min(1, alpha + (1 - alpha) * 0.6) : alpha }
            return traits.userInterfaceStyle == .dark ? UIColor(rgb: dark).withAlphaComponent(boosted(darkAlpha))
                : UIColor(rgb: light).withAlphaComponent(boosted(lightAlpha))
        })
        #else
        Color(rgb: dark).opacity(Double(darkAlpha))
        #endif
    }

    init(rgb: UInt32) {
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

#if os(iOS)
extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
#endif

// MARK: - Surfaces

/// How much light a screen gets: the main screens (Home, Campus, Workout,
/// Progress, Me) glow; functional screens stay calm.
public enum Atmosphere: Sendable {
    case subtle, hero

    var strength: Double { self == .hero ? 1 : 0.45 }
}

/// Deep space (owner, 2026-11-18): a quiet, real starfield on near-black —
/// most stars faint, a few bright, a handful faintly blue or warm — and two
/// very soft nebulae. The sky follows the time of day (`SkyPalette`): plum
/// and rose at dawn, deep blue by day with the stars dimmed, violet and a warm
/// edge at dusk, near-black at night. Always dark. No sport lines behind content.
public struct AppBackground: View {
    let atmosphere: Atmosphere

    public init(_ atmosphere: Atmosphere = .subtle, sportSlug: String? = nil) {
        self.atmosphere = atmosphere
    }

    public var body: some View {
        // V9 (owner, 2026-12-07): a light, misty canvas — a white bloom high up, a breath of lilac low down,
        // like light falling on a studio wall. Colour still lives in the cards. The starfield (`sky`) is not drawn.
        MistBackground()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private func sky(_ palette: SkyPalette) -> some View {
        let k = atmosphere.strength
        let stars = Starfield.stars
        return Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .radialGradient(
                Gradient(colors: [palette.top.color, palette.bottom.color]),
                center: CGPoint(x: size.width / 2, y: size.height * 0.2), startRadius: 0, endRadius: max(size.width, size.height) * 0.95))
            // Nebulae: one high on the right, one low on the left.
            for (x, y, r, tone, alpha) in [(0.88, 0.05, 0.62, palette.nebulaHigh, palette.nebulaHighAlpha * k),
                                          (0.08, 0.72, 0.7, palette.nebulaLow, palette.nebulaLowAlpha * k)] {
                let centre = CGPoint(x: size.width * x, y: size.height * y)
                let radius = size.width * r
                context.fill(Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)),
                             with: .radialGradient(Gradient(colors: [tone.color.opacity(alpha), .clear]), center: centre, startRadius: 0, endRadius: radius))
            }
            // Stars, scattered over a fixed 400 × 900 tile repeated down long screens.
            var tileY: CGFloat = 0
            for _ in 0..<12 where tileY < size.height {
                for star in stars {
                    let x = star.x * size.width, y = tileY + star.y * 900
                    guard y < size.height else { continue }
                    let rect = CGRect(x: x - star.size / 2, y: y - star.size / 2, width: star.size, height: star.size)
                    context.fill(Path(ellipseIn: rect), with: .color(star.color.opacity(star.alpha * palette.stars)))
                    if star.size > 1.4 {
                        context.fill(Path(ellipseIn: rect.insetBy(dx: -2.5, dy: -2.5)), with: .color(Color(rgb: 0xC8BEFF).opacity(0.07 * palette.stars)))
                    }
                }
                tileY += 900
            }
        }
    }
}

/// The sky's colours at an hour of the day, blended between anchors.
public struct SkyPalette: Equatable, Sendable {
    public struct Tone: Equatable, Sendable {
        var r: Double, g: Double, b: Double

        init(_ hex: UInt32) {
            r = Double((hex >> 16) & 0xFF) / 255
            g = Double((hex >> 8) & 0xFF) / 255
            b = Double(hex & 0xFF) / 255
        }

        init(r: Double, g: Double, b: Double) {
            self.r = r
            self.g = g
            self.b = b
        }

        var color: Color { Color(red: r, green: g, blue: b) }

        func mixed(_ other: Tone, _ t: Double) -> Tone {
            Tone(r: r + (other.r - r) * t, g: g + (other.g - g) * t, b: b + (other.b - b) * t)
        }
    }

    var top: Tone
    var bottom: Tone
    var nebulaHigh: Tone
    var nebulaHighAlpha: Double
    var nebulaLow: Tone
    var nebulaLowAlpha: Double
    /// How bright the stars are (dimmed by day).
    var stars: Double

    static let night = SkyPalette(top: Tone(0x070816), bottom: Tone(0x020309), nebulaHigh: Tone(0x5B21B6), nebulaHighAlpha: 0.30,
                                  nebulaLow: Tone(0x312E81), nebulaLowAlpha: 0.18, stars: 1)
    static let dawn = SkyPalette(top: Tone(0x1C1030), bottom: Tone(0x07050D), nebulaHigh: Tone(0xA8558F), nebulaHighAlpha: 0.30,
                                 nebulaLow: Tone(0xD97706), nebulaLowAlpha: 0.10, stars: 0.55)
    static let day = SkyPalette(top: Tone(0x0C1733), bottom: Tone(0x040915), nebulaHigh: Tone(0x2563EB), nebulaHighAlpha: 0.24,
                                nebulaLow: Tone(0x7C3AED), nebulaLowAlpha: 0.12, stars: 0.35)
    static let dusk = SkyPalette(top: Tone(0x1A0E2C), bottom: Tone(0x07040D), nebulaHigh: Tone(0x7C3AED), nebulaHighAlpha: 0.34,
                                 nebulaLow: Tone(0xEA580C), nebulaLowAlpha: 0.11, stars: 0.7)

    /// (minute of the day, palette); wraps around midnight.
    static let anchors: [(minute: Int, palette: SkyPalette)] = [
        (0, .night), (300, .night),       // until 5:00 night
        (390, .dawn), (450, .dawn),       // 6:30–7:30 dawn
        (600, .day), (960, .day),         // 10:00–16:00 day
        (1110, .dusk), (1200, .dusk),     // 18:30–20:00 dusk
        (1320, .night), (1440, .night),   // from 22:00 night
    ]

    public static func at(_ date: Date, calendar: Calendar = .current) -> SkyPalette {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return at(minute: (parts.hour ?? 0) * 60 + (parts.minute ?? 0))
    }

    public static func at(minute: Int) -> SkyPalette {
        let m = ((minute % 1440) + 1440) % 1440
        for index in 0..<(anchors.count - 1) {
            let (from, to) = (anchors[index], anchors[index + 1])
            guard m >= from.minute, m <= to.minute else { continue }
            let span = Double(to.minute - from.minute)
            let t = span == 0 ? 0 : Double(m - from.minute) / span
            return from.palette.mixed(to.palette, t)
        }
        return .night
    }

    func mixed(_ other: SkyPalette, _ t: Double) -> SkyPalette {
        let t = min(max(t, 0), 1)
        func lerp(_ a: Double, _ b: Double) -> Double { a + (b - a) * t }
        return SkyPalette(top: top.mixed(other.top, t), bottom: bottom.mixed(other.bottom, t),
                          nebulaHigh: nebulaHigh.mixed(other.nebulaHigh, t), nebulaHighAlpha: lerp(nebulaHighAlpha, other.nebulaHighAlpha),
                          nebulaLow: nebulaLow.mixed(other.nebulaLow, t), nebulaLowAlpha: lerp(nebulaLowAlpha, other.nebulaLowAlpha),
                          stars: lerp(stars, other.stars))
    }
}

/// The stars, placed once (a fixed seed, so every screen shows the same sky).
enum Starfield {
    struct Star: Sendable {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let alpha: Double
        let color: Color
    }

    static let stars: [Star] = {
        var seed: UInt64 = 11
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 33) / Double(UInt64(1) << 31)
        }
        var out: [Star] = []
        for _ in 0..<380 {
            let x = next(), y = next(), magnitude = next(), alpha = next(), hue = next()
            let bright = magnitude > 0.985
            let size: CGFloat = bright ? 1.6 : (magnitude > 0.9 ? 1.1 : 0.7)
            let color: Color = hue < 0.12 ? Color(rgb: 0xBECDFF) : (hue < 0.18 ? Color(rgb: 0xFFE2C8) : .white)
            out.append(Star(x: x, y: y, size: size, alpha: bright ? 0.85 : 0.16 + alpha * 0.42, color: color))
        }
        return out
    }()
}

/// Mission-control type: telemetry lines and numbers in the monospaced face.
public extension Font {
    static func telemetry(_ size: CGFloat = 12, weight: Font.Weight = .regular) -> Font {
        // V8: no monospaced "instrument" face any more — the regular face
        // with digits that don't jump.
        .system(size: size, weight: weight).monospacedDigit()
    }
}

/// A numbered section: "01  Today ……… 1 of 4 done", on a hairline.
public struct SpaceSection<Trailing: View>: View {
    let number: Int
    let title: String
    let trailing: Trailing

    public init(_ number: Int, _ title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.number = number
        self.title = title
        self.trailing = trailing()
    }

    public var body: some View {
        // V8: a plain big label — the number and the hairline are gone.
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

private struct CardBackground: ViewModifier {
    let padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .glassSurface()
    }
}

public extension View {
    /// A frosted glass panel: the light behind shows through.
    func cardStyle(padding: CGFloat = Layout.card) -> some View {
        modifier(CardBackground(padding: padding))
    }

    /// Frosted glass: blur, a translucent dark tint, a 1 px white edge that
    /// catches the light at the top, a soft shadow. `tint` lights it from
    /// behind (a red bloom for the thing that matters).
    func glassSurface(cornerRadius: CGFloat = AppTheme.cardCornerRadius, tint: Color? = nil) -> some View {
        // Space panels: a faint, nearly transparent plate with a hairline edge —
        // the sky stays visible behind; `tint` lights the top edge for what matters.
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background {
            ZStack {
                // V9: frosted white glass on the mist (colour is for AuraCards).
                shape.fill(AppTheme.card)
                if let tint {
                    shape.fill(LinearGradient(colors: [tint.opacity(0.16), tint.opacity(0)], startPoint: .top, endPoint: .center))
                }
            }
            .shadow(color: Color.black.opacity(0.05), radius: 18, x: 0, y: 10)
        }
        .overlay {
            shape.strokeBorder(LinearGradient(colors: [tint.map { $0.opacity(0.5) } ?? AppTheme.glassEdge, AppTheme.glassEdge.opacity(0.3)],
                                              startPoint: .top, endPoint: .bottom), lineWidth: 1)
        }
    }

    /// A small floating glass capsule (top controls, chips on the hero).
    func glassCapsule() -> some View {
        background {
            Capsule().fill(AppTheme.card)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 5)
        }
        .overlay { Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
    }

    /// The standard screen canvas, full-bleed. The status bar gets its own
    /// backdrop, so scrolled content never sits under the clock, and every
    /// scroll view ends with room to spare above the tab bar.
    func appScreen(_ atmosphere: Atmosphere = .subtle, sportSlug: String? = nil) -> some View {
        background(AppBackground(atmosphere, sportSlug: sportSlug))
            // The status bar's own backdrop: a zero-height strip at the top
            // whose fill reaches up into the safe area (the fill ignores the
            // safe area *inside* the frame, so it covers exactly the clock's
            // band), then a short fade so scrolled content slips under it.
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    AppTheme.background.opacity(0.97)
                        .ignoresSafeArea(edges: .top)
                        .frame(height: 0)
                    LinearGradient(colors: [AppTheme.background.opacity(0.97), AppTheme.background.opacity(0)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 8)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .contentMargins(.bottom, 24, for: .scrollContent)
            .modifier(ReadableWidth())
    }
}

/// On iPad (regular width) the content keeps a readable column in the
/// middle instead of stretching edge to edge. Phones are unchanged.
struct ReadableWidth: ViewModifier {
    static let maxWidth: CGFloat = 680
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    #endif

    func body(content: Content) -> some View {
        #if os(iOS)
        if sizeClass == .regular {
            GeometryReader { geometry in
                content.contentMargins(.horizontal, max(0, (geometry.size.width - Self.maxWidth) / 2), for: .scrollContent)
            }
        } else {
            content
        }
        #else
        content
        #endif
    }
}

// MARK: - Buttons

/// The primary action: a glass capsule lit red from behind — calm, tactile,
/// never a flat red block.
public struct PrimaryButtonStyle: ButtonStyle {
    /// A compact pill sized to its label (44 pt high), for an action inside a card or row.
    var compact = false
    public init(compact: Bool = false) { self.compact = compact }
    public func makeBody(configuration: Configuration) -> some View {
        PrimaryButtonBody(configuration: configuration, compact: compact)
    }

    private struct PrimaryButtonBody: View {
        let configuration: Configuration
        let compact: Bool
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .font(.headline.weight(.semibold))
                // One line, never wrapped: shrink a little first; a row of
                // buttons that still doesn't fit stacks instead (ButtonRow).
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, Space.l)
                // V9: a charcoal pill with white type ("Next step →" in the reference) — the one thing on
                // the screen to press; white with dark type on a dark card.
                .foregroundStyle(AppTheme.onAccent)
                .frame(maxWidth: compact ? nil : .infinity, minHeight: compact ? 44 : 54)
                .background(Capsule().fill(AppTheme.accent))
                .overlay { Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5) }
                .shadow(color: Color.black.opacity(isEnabled ? 0.16 : 0), radius: 14, x: 0, y: 6)
                .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.3)
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
                .animation(.spring(response: 0.28, dampingFraction: 1), value: configuration.isPressed)
                .modifier(PressHaptic(pressed: configuration.isPressed))
        }
    }
}

/// The quieter secondary action: transparent with a thin light edge.
public struct SecondaryButtonStyle: ButtonStyle {
    var compact = false
    public init(compact: Bool = false) { self.compact = compact }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, Space.l)
            .foregroundStyle(AppTheme.ink)
            .tint(AppTheme.ink)
            .frame(maxWidth: compact ? nil : .infinity, minHeight: compact ? 44 : 54)
            // V9: a frosted glass capsule, readable on the mist and on a coloured card.
            .background(AppTheme.glass, in: Capsule())
            .overlay { Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
            // On the light mist white glass alone barely reads as a button: a faint ink line gives it its edge.
            .overlay { Capsule().strokeBorder(AppTheme.hairline, lineWidth: 1) }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .modifier(PressScale(pressed: configuration.isPressed))
    }
}

/// The 0.97 dip of a pressed control; Reduce Motion keeps only the dim (no scale).
struct PressScale: ViewModifier {
    let pressed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content: Content) -> some View {
        content
            .scaleEffect(pressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 1), value: pressed)
    }
}

/// A small action that still reads as a button (Skip, Not now, Clear,
/// Hide): a compact capsule with a hairline, never bare grey text.
public struct QuietButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.medium))
            .lineLimit(1)
            .foregroundStyle(AppTheme.ink.opacity(0.88))
            .padding(.horizontal, Space.m)
            .frame(minHeight: 44)
            .background(AppTheme.glass.opacity(configuration.isPressed ? 0.6 : 1), in: Capsule())
            .overlay { Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
            .overlay { Capsule().strokeBorder(AppTheme.hairline, lineWidth: 1) }
            .contentShape(Capsule())
            .modifier(PressScale(pressed: configuration.isPressed))
    }
}

public extension ButtonStyle where Self == QuietButtonStyle {
    static var quiet: QuietButtonStyle { QuietButtonStyle() }
}

/// The app's haptic vocabulary: one feeling per kind of moment, so a tap
/// means the same thing on every screen. Use these with `.sensoryFeedback`
/// (`.sensoryFeedback(Haptics.saved, trigger: …)`) rather than picking a new
/// one; UIKit feedback generators aren't used. The Watch keeps its own
/// `WKInterfaceDevice` sounds.
///
/// | Moment                                         | Haptic                  | Name        |
/// |------------------------------------------------|-------------------------|-------------|
/// | Picking a value (scale, chip, range, scrub)    | `.selection`            | `pick`      |
/// | A primary button going down                    | `.impact(.light, 0.7)`  | `press`     |
/// | A set saved, a step done                       | `.impact(.light)`       | `saved`     |
/// | Starting a workout                             | `.impact(.medium)`      | `start`     |
/// | A clock event you may not be looking at        | `.impact(.heavy)`       | `clock`     |
/// |   (a hold switching sides)                     |                         |             |
/// | A new breathing phase                          | `.impact(.soft)`        | `breath`    |
/// | Finishing: workout, check-in, goal, a new best | `.success`              | `done`      |
/// | A wrong answer (Campus quiz)                   | `.error`                | `wrong`     |
/// | Needs you now: pain/stop prompts, rest is over | `.warning`              | `attention` |
/// | Steppers and counters going up / down          | `.increase`/`.decrease` | `up`/`down` |
///
/// Never for decoration, never on a loop, and never success on a pain answer.
/// Reduce Motion, read where a view has no environment at hand.
public enum Motion {
    public static var reduced: Bool {
        #if os(iOS)
        UIAccessibility.isReduceMotionEnabled
        #else
        false
        #endif
    }
    public static var voiceOver: Bool {
        #if os(iOS)
        UIAccessibility.isVoiceOverRunning
        #else
        false
        #endif
    }
}

public extension AnyTransition {
    /// The given movement, or only a fade when Reduce Motion is on.
    static func moving(_ t: AnyTransition) -> AnyTransition { Motion.reduced ? .opacity : t }
}

public enum Haptics {
    public static var pick: SensoryFeedback { .selection }
    public static var press: SensoryFeedback { .impact(weight: .light, intensity: 0.7) }
    public static var saved: SensoryFeedback { .impact(weight: .light) }
    public static var start: SensoryFeedback { .impact(weight: .medium) }
    public static var clock: SensoryFeedback { .impact(weight: .heavy) }
    public static var breath: SensoryFeedback { .impact(flexibility: .soft) }
    public static var done: SensoryFeedback { .success }
    public static var wrong: SensoryFeedback { .error }
    public static var attention: SensoryFeedback { .warning }
    public static var up: SensoryFeedback { .increase }
    public static var down: SensoryFeedback { .decrease }
}

/// A light tap felt when a primary button goes down (phone only).
struct PressHaptic: ViewModifier {
    let pressed: Bool
    func body(content: Content) -> some View {
        #if os(iOS) && !APP_EXTENSION
        content.sensoryFeedback(Haptics.press, trigger: pressed) { _, isDown in isDown }
        #else
        content
        #endif
    }
}

/// Cards and rows that open something: they give a little under the finger,
/// so a tap feels answered before the next screen arrives.
public struct PressableStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        PressableBody(configuration: configuration)
    }

    private struct PressableBody: View {
        let configuration: Configuration
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            // Motion rule (docs/MOTION-RESEARCH.md): feedback that the tap landed, 0.97 under the finger, a spring
            // without bounce; with Reduce Motion only the dim stays.
            configuration.label
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
                .opacity(configuration.isPressed ? 0.88 : 1)
                .animation(.spring(duration: 0.22, bounce: 0), value: configuration.isPressed)
        }
    }
}

public extension ButtonStyle where Self == PressableStyle {
    static var pressable: PressableStyle { PressableStyle() }
}

/// Buttons side by side when every label fits on one line, stacked
/// otherwise — so big text never squeezes a label onto two lines.
public struct ButtonRow<Content: View>: View {
    let spacing: CGFloat
    let content: Content

    public init(spacing: CGFloat = Space.s, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) { content }
            VStack(spacing: Space.s) { content }
        }
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
    static var primaryCompact: PrimaryButtonStyle { PrimaryButtonStyle(compact: true) }
}

public extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
    static var secondaryCompact: SecondaryButtonStyle { SecondaryButtonStyle(compact: true) }
}

// MARK: - Popup buttons
//
// One rule for every popup: top left an ✕ closes it (anything not saved is
// discarded); top right a ✓ saves and closes, only where there's something
// to save; ‹ only goes back a page inside a flow. No "Done" or "Cancel" text.

/// ✕ in a popup's navigation bar.
public struct CloseToolbarItem: ToolbarContent {
    let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            // V9: the same glass circle as every other ✕ in the app.
            Button(action: action) {
                ToolbarGlyph(systemImage: "xmark")
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Close")
        }
    }
}

/// ✓ in a popup's navigation bar: saves and closes.
public struct ConfirmToolbarItem: ToolbarContent {
    let enabled: Bool
    let accessibilityLabel: String
    let action: () -> Void

    public init(enabled: Bool = true, accessibilityLabel: String = "Save", action: @escaping () -> Void) {
        self.enabled = enabled
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            // V9: a charcoal circle when it can save, a quiet one when not.
            Button(action: action) {
                ToolbarGlyph(systemImage: "checkmark", prominent: true, enabled: enabled)
            }
            .buttonStyle(.pressable)
            .disabled(!enabled)
            .accessibilityLabel(accessibilityLabel)
        }
    }
}

/// A toolbar button's face. On iOS 26 the navigation bar puts its own glass around every item, so the glyph stands
/// alone there (a ✓ that can save gets the charcoal fill inside that glass); before iOS 26 it draws the same glass
/// circle as `CircleIconButton`. Either way it looks like the ✕ of the custom popups (`SheetTopBar`).
struct ToolbarGlyph: View {
    let systemImage: String
    var prominent = false
    var enabled = true

    var body: some View {
        let glyph = Image(systemName: systemImage)
            .font(.system(size: 16, weight: prominent ? .semibold : .medium))
            .foregroundStyle(prominent ? (enabled ? AppTheme.onAccent : AppTheme.mutedText) : AppTheme.ink)
        if #available(iOS 26.0, *) {
            if prominent {
                glyph
                    .frame(width: 36, height: 36)
                    .background(enabled ? AppTheme.accent : Color.clear, in: Circle())
            } else {
                glyph.frame(width: 36, height: 36)
            }
        } else {
            glyph
                .frame(width: Layout.barButton, height: Layout.barButton)
                .background(prominent && enabled ? AppTheme.accent : AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: prominent && enabled ? 0 : 1) }
                .contentShape(Circle())
        }
    }
}

/// ✓ at the top right of a full-page popup (StepScaffold): saves and closes.
public struct ConfirmCircleButton: View {
    let enabled: Bool
    let action: () -> Void

    public init(enabled: Bool = true, action: @escaping () -> Void) {
        self.enabled = enabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(enabled ? AppTheme.onAccent : AppTheme.secondaryText)
                .frame(width: Layout.barButton, height: Layout.barButton)
                .background(enabled ? AppTheme.accent : AppTheme.fill, in: Circle())
        }
        .buttonStyle(.pressable)
        .disabled(!enabled)
        .accessibilityLabel("Save")
    }
}

/// A round gray icon button (back chevron and toolbar icons).
public struct CircleIconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    public init(systemImage: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            CircleIconFace(systemImage: systemImage)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// The face of `CircleIconButton` without the button — for a Menu's label, so a ⋯ menu
/// looks exactly like the round buttons beside it.
public struct CircleIconFace: View {
    let systemImage: String

    public init(systemImage: String) {
        self.systemImage = systemImage
    }

    public var body: some View {
        // V9: a round glass button with a thin glyph (the reference's side rail).
        Image(systemName: systemImage)
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(AppTheme.ink)
            .frame(width: Layout.barButton, height: Layout.barButton)
            .background(AppTheme.glass, in: Circle())
            .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            .contentShape(Circle())
    }
}

// MARK: - Choices

public extension View {
    /// A choice's surface: selected is lit red from within (a red glass tint
    /// and a red edge), unselected is a whisper of glass with a hairline.
    func selectableSurface<S: InsettableShape>(_ selected: Bool, shape: S) -> some View {
        // V8: selected is a bright white edge on a lifted plate — no coloured
        // glow; unselected is the calm dark plate.
        // V9: unselected is frosted glass; selected is the brighter plate with an ink edge.
        background(selected ? AppTheme.selectedPlate : AppTheme.glass, in: shape)
            .overlay { shape.strokeBorder(selected ? AppTheme.ink.opacity(0.85) : AppTheme.glassEdge, lineWidth: selected ? 1.5 : 1) }
            .animation(.easeOut(duration: 0.18), value: selected)
    }
}

/// A big rounded choice row: red when selected, soft gray when not.
public struct OptionRow: View {
    let title: String
    let subtitle: String?
    let systemImage: String?
    let isSelected: Bool

    public init(title: String, subtitle: String? = nil, systemImage: String? = nil, isSelected: Bool) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.isSelected = isSelected
    }

    public var body: some View {
        HStack(spacing: Space.m) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .regular))
                    .frame(width: 44, height: 44)
                    // The selected row's plate is bright, so its glyph sits on a faint ink disc instead of vanishing.
                    .background(isSelected ? AppTheme.ink.opacity(0.07) : AppTheme.glass, in: Circle())
                    .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
            }
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(title)
                    .scaledFont(size: 18, weight: .medium, relativeTo: .body)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            Spacer(minLength: 0)
            // V9: the reference's check puck — the choice shows by more than colour.
            CheckPuck(on: isSelected)
        }
        .foregroundStyle(AppTheme.ink)
        .padding(.horizontal, Layout.tile)
        .padding(.vertical, Layout.tile)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        .selectableSurface(isSelected, shape: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// One row of a list card (Home's TODAY, Me's settings): a tinted icon, a
/// title, one short detail, and what's on the right (a time, a tick, a chevron).
public struct ListRow<Trailing: View>: View {
    let systemImage: String
    let color: Color
    let title: String
    let detail: String?
    let trailing: Trailing

    public init(systemImage: String, color: Color = AppTheme.ink, title: String, detail: String? = nil,
                @ViewBuilder trailing: () -> Trailing = { Image(systemName: "chevron.right").font(.footnote.weight(.medium)).foregroundStyle(AppTheme.secondaryText) }) {
        self.systemImage = systemImage
        self.color = color
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }

    public var body: some View {
        // V8: the glyph stands on its own in its colour — no tinted tile —
        // and the title carries the row.
        HStack(spacing: Space.m) {
            Image(systemName: systemImage)
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: Space.xxs / 2) {
                Text(title)
                    .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.leading)
                if let detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.leading)
                }
            }
            Spacer(minLength: Space.xs)
            trailing
        }
        // Room above and below, so two-line rows never touch the next one.
        .padding(.vertical, Space.xs)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}

/// A big answer for a one-tap question (check-in, reflection): the answers
/// share the width, two to a row when they don't fit on one.
public struct ChoiceGrid<Option: Hashable>: View {
    let options: [Option]
    let title: (Option) -> String
    let isSelected: (Option) -> Bool
    let onTap: (Option) -> Void

    public init(_ options: [Option], title: @escaping (Option) -> String, isSelected: @escaping (Option) -> Bool, onTap: @escaping (Option) -> Void) {
        self.options = options
        self.title = title
        self.isSelected = isSelected
        self.onTap = onTap
    }

    public var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: Space.s)], spacing: Space.s) {
            ForEach(options, id: \.self) { option in
                let selected = isSelected(option)
                Button { onTap(option) } label: {
                    Text(title(option))
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.ink)
                        .padding(.horizontal, Space.s)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .selectableSurface(selected, shape: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// A calm one-question-at-a-time flow (check-in, reflection): close and a
/// thin progress bar on top, the question big, its answers, one button.
public struct QuestionPage<Content: View>: View {
    let progress: Double
    let question: String
    let hint: String?
    let buttonTitle: String?
    let buttonEnabled: Bool
    let onClose: () -> Void
    let onBack: (() -> Void)?
    let onButton: () -> Void
    /// V8: what the flow is about (check-in = body, reflection = mind). The
    /// question gets bigger and a faint glow of that colour sits behind it.
    let tone: AuraTone?
    let content: Content

    public init(progress: Double, question: String, hint: String? = nil, buttonTitle: String? = "Next", buttonEnabled: Bool = true,
                onClose: @escaping () -> Void, onBack: (() -> Void)? = nil, onButton: @escaping () -> Void = {},
                tone: AuraTone? = nil,
                @ViewBuilder content: () -> Content) {
        self.tone = tone
        self.progress = progress
        self.question = question
        self.hint = hint
        self.buttonTitle = buttonTitle
        self.buttonEnabled = buttonEnabled
        self.onClose = onClose
        self.onBack = onBack
        self.onButton = onButton
        self.content = content()
    }

    /// Set by a flow that holds its bar and button still (`questionFlowHost`): this page then only keeps their room
    /// and hands what they say to the host, so only the question moves between steps.
    @Environment(\.questionFlowPage) private var hostedPage

    public var body: some View {
        VStack(spacing: 0) {
            if hostedPage != nil {
                bar.hidden()
            } else {
                bar
            }
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    if !question.isEmpty || hint != nil {
                        QuestionTitle(question, hint: hint)
                    }
                    // A flow opened from inside this page has its own bar.
                    content.environment(\.questionFlowPage, nil)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            if let buttonTitle {
                if hostedPage != nil {
                    QuestionFlowButton(title: buttonTitle, enabled: buttonEnabled, action: onButton).hidden()
                } else {
                    QuestionFlowButton(title: buttonTitle, enabled: buttonEnabled, action: onButton)
                }
            }
        }
        // Unslop (2026-12-01): no wash behind the question; the flow's colour lives in its progress bar.
        .appScreen()
        .preference(key: QuestionFlowChromeKey.self, value: hostedPage.map { [chrome(page: $0)] } ?? [])
    }

    private var bar: some View {
        SheetTopBar(leading: onBack == nil ? .close : .back, progress: progress, progressTint: tone?.mark,
                    onLeading: { (onBack ?? onClose)() })
    }

    private func chrome(page: AnyHashable) -> QuestionFlowChrome {
        QuestionFlowChrome(page: page, progress: progress, tint: tone?.mark, isBack: onBack != nil,
                           onLeading: { (onBack ?? onClose)() },
                           buttonTitle: buttonTitle, buttonEnabled: buttonEnabled, onButton: onButton)
    }
}

/// A question flow's one full-width action, at the foot of the page.
struct QuestionFlowButton: View {
    let title: String
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.primary)
            .disabled(!enabled)
            .padding(.horizontal, Layout.page)
            .padding(.bottom, Layout.actionBottom)
    }
}

// MARK: - Question flows: the question moves, the bar stays (motion research, plan 3)

/// What one page of a hosted flow puts in the fixed bar and button.
struct QuestionFlowChrome {
    let page: AnyHashable
    let progress: Double
    let tint: Color?
    let isBack: Bool
    let onLeading: () -> Void
    let buttonTitle: String?
    let buttonEnabled: Bool
    let onButton: () -> Void
}

struct QuestionFlowChromeKey: PreferenceKey {
    static var defaultValue: [QuestionFlowChrome] { [] }
    static func reduce(value: inout [QuestionFlowChrome], nextValue: () -> [QuestionFlowChrome]) {
        value += nextValue()
    }
}

private struct QuestionFlowPageKey: EnvironmentKey {
    static var defaultValue: AnyHashable? { nil }
}

extension EnvironmentValues {
    var questionFlowPage: AnyHashable? {
        get { self[QuestionFlowPageKey.self] }
        set { self[QuestionFlowPageKey.self] = newValue }
    }
}

/// The still bar and button over a flow's pages. While one page slides in and the last fades out, both report;
/// the bar follows the current step, so its progress grows and its back button already acts for the new page.
/// A step that isn't a QuestionPage reports nothing and draws its own top.
private struct QuestionFlowChromeView: View {
    let pages: [QuestionFlowChrome]
    let current: AnyHashable

    var body: some View {
        if let chrome = pages.last(where: { $0.page == current }) {
            VStack(spacing: 0) {
                SheetTopBar(leading: chrome.isBack ? .back : .close, progress: chrome.progress, progressTint: chrome.tint,
                            onLeading: chrome.onLeading)
                Spacer(minLength: 0)
                if let title = chrome.buttonTitle {
                    QuestionFlowButton(title: title, enabled: chrome.buttonEnabled, action: chrome.onButton)
                }
            }
        }
    }
}

extension View {
    /// On the flow's container: draws the bar and button of the current step's page, still, above the pages.
    func questionFlowHost<ID: Hashable>(_ current: ID) -> some View {
        overlayPreferenceValue(QuestionFlowChromeKey.self) { pages in
            QuestionFlowChromeView(pages: pages, current: AnyHashable(current))
        }
    }

    /// On one step's page (inside its `.id`): tells its QuestionPage it is hosted, and which step it is.
    func questionFlowPage<ID: Hashable>(_ id: ID) -> some View {
        environment(\.questionFlowPage, AnyHashable(id))
    }
}

/// The question of a one-question-at-a-time flow (check-in, reflection, workout check, interview): one size and
/// weight everywhere, its hint a quiet line under it.
struct QuestionTitle: View {
    let question: String
    let hint: String?

    init(_ question: String, hint: String? = nil) {
        self.question = question
        self.hint = hint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            if !question.isEmpty {
                Text(question)
                    .scaledFont(size: 30, weight: .medium, relativeTo: .title)
                    .tracking(-0.6)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if let hint {
                Text(hint)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Static chips that wrap (e.g. the athlete's development goals).
struct FlowChips: View {
    let titles: [String]

    init(_ titles: [String]) {
        self.titles = titles
    }

    var body: some View {
        WrapLayout(spacing: Space.xs) {
            ForEach(titles, id: \.self) { title in
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .padding(.horizontal, Space.s)
                    .padding(.vertical, Space.xs)
                    .background(AppTheme.fill, in: Capsule())
            }
        }
    }
}

/// A small capsule chip, for filters and 1–5 scales.
public struct Chip: View {
    let title: String
    let isSelected: Bool

    public init(_ title: String, isSelected: Bool) {
        self.title = title
        self.isSelected = isSelected
    }

    public var body: some View {
        Text(title)
            .font(.headline)
            .lineLimit(1)
            .foregroundStyle(AppTheme.ink)
            .padding(.horizontal, Space.m)
            .padding(.vertical, Space.s)
            .frame(minHeight: 44)
            .selectableSurface(isSelected, shape: Capsule())
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// A small tinted label, e.g. a quality or phase name.
public struct Tag: View {
    let title: String
    let color: Color

    public init(_ title: String, color: Color = AppTheme.secondaryText) {
        self.title = title
        self.color = color
    }

    public var body: some View {
        // V9: text is always ink (a tone colour as small text fails on the mist); the colour is a dot and a wash.
        HStack(spacing: Space.xxs) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.ink)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.14), in: Capsule())
    }
}

// MARK: - Layout helpers

/// A screen title: very large, bold, left-aligned, inside the scroll
/// content rather than in a navigation bar.
public struct ScreenTitle: View {
    let title: String
    let subtitle: String?

    public init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            // V3 type scale: page 32 bold, section 22 semibold, card 18–20,
            // body 15–17, secondary 14–15.
            Text(title)
                .scaledFont(size: 34, weight: .regular, relativeTo: .largeTitle)
                .tracking(-0.7)
                .foregroundStyle(AppTheme.ink)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityAddTraits(.isHeader)
    }
}

/// A section heading with a one-line explanation under it, so every block
/// on a screen says what it is for.
public struct SectionHeader<Trailing: View>: View {
    let title: String
    let subtitle: String?
    let trailing: Trailing

    public init(_ title: String, subtitle: String? = nil, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    public var body: some View {
        // Space: each section starts on a hairline, the title calm, the
        // subtitle a quiet line — the content carries the screen.
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(title)
                        .scaledFont(size: 22, weight: .medium, relativeTo: .title2)
                        .tracking(-0.3)
                        .foregroundStyle(AppTheme.ink)
                        .accessibilityAddTraits(.isHeader)
                    if let subtitle {
                        Text(subtitle)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: Space.xs)
                trailing
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
    }
}

public struct SectionTitle: View {
    let title: String

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            .font(.title3.weight(.medium))
            .foregroundStyle(AppTheme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A thin capsule progress bar, as at the top of every onboarding step.
public struct StepProgressBar: View {
    let progress: Double
    var tint: Color? = nil

    public init(progress: Double, tint: Color? = nil) {
        self.progress = progress
        self.tint = tint
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                // V9: a visible track, the bar always charcoal (a tone colour on the mist is too faint).
                Capsule().fill(AppTheme.ink.opacity(0.12))
                Capsule()
                    .fill(AppTheme.accent)
                    .frame(width: proxy.size.width * max(0, min(1, progress)))
                    .animation(.easeOut(duration: 0.3), value: progress)
            }
        }
        .frame(height: 4)
        .accessibilityElement()
        .accessibilityLabel("Step progress")
        .accessibilityValue(tr("\(Int(progress * 100)) percent"))
    }
}

/// The frame every onboarding-style step uses: back button and progress bar
/// on top, a big left-aligned title, the content, and a primary button pinned
/// to the bottom.
public struct StepScaffold<Content: View>: View {
    let progress: Double?
    let title: String
    let subtitle: String?
    let buttonTitle: String
    let buttonEnabled: Bool
    let onBack: (() -> Void)?
    let onClose: (() -> Void)?
    let onConfirm: (() -> Void)?
    let onContinue: (() -> Void)?
    let content: Content

    /// `onBack` ‹ goes back a page; `onClose` ✕ closes the popup;
    /// `onConfirm` ✓ saves and closes; `onContinue` is the big button at
    /// the bottom (Next, Build my plan…), left out when ✓ saves.
    public init(
        progress: Double? = nil, title: String, subtitle: String? = nil,
        buttonTitle: String = "Continue", buttonEnabled: Bool = true,
        onBack: (() -> Void)? = nil, onClose: (() -> Void)? = nil, onConfirm: (() -> Void)? = nil,
        onContinue: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.progress = progress
        self.title = title
        self.subtitle = subtitle
        self.buttonTitle = buttonTitle
        self.buttonEnabled = buttonEnabled
        self.onBack = onBack
        self.onClose = onClose
        self.onConfirm = onConfirm
        self.onContinue = onContinue
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(leading: onBack != nil ? .back : (onClose != nil ? .close : .none), progress: progress,
                        onLeading: { (onBack ?? onClose ?? {})() }) {
                if let onConfirm {
                    ConfirmCircleButton(enabled: buttonEnabled, action: onConfirm)
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    // A question reads as a question in every flow (QuestionTitle); a page name is a ScreenTitle.
                    if title.hasSuffix("?") {
                        QuestionTitle(title, hint: subtitle)
                    } else {
                        ScreenTitle(title, subtitle: subtitle)
                    }
                    content
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }

            if let onContinue {
                Button(buttonTitle, action: onContinue)
                    .buttonStyle(.primary)
                    .disabled(!buttonEnabled)
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.actionBottom)
            }
        }
        .appScreen()
    }
}

/// A thumbnail well: the item's pose on a gray rounded square, used in every
/// exercise list row.
public struct ItemThumbnail: View {
    let item: CatalogueItem?
    let size: CGFloat

    public init(item: CatalogueItem?, size: CGFloat = 64) {
        self.item = item
        self.size = size
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .fill(AppTheme.fill)
            if let pattern = item?.posePattern {
                RigStillView(pattern: pattern)
                    .padding(4)
            } else {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.title2)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// "1 set", "3 sets".
public func countedNoun(_ n: Int, _ singular: String, plural: String? = nil) -> String {
    "\(n) \(n == 1 ? singular : (plural ?? singular + "s"))"
}

/// Human-readable dose, e.g. "3 × 8", "3 × 20s", "2 × 10 contacts".
public enum DoseFormatter {
    /// In plain words: "3 sets of 8 reps", "2 sets of 30 seconds each side".
    public static func text(_ dose: Dose) -> String {
        let perSide = dose.perSide == true ? " each side" : ""
        let sets = countedNoun(dose.sets, "set")
        switch dose.kind {
        case "reps": return tr("\(sets) of \(countedNoun(dose.reps ?? 0, "rep"))\(perSide)")
        case "time": return tr("\(sets) of \(duration(dose.seconds ?? 0))\(perSide)")
        case "distance": return "\(dose.sets == 1 ? "1 time" : "\(dose.sets) times") \(Measure.distance(m: dose.metres ?? 0))"
        case "contacts": return tr("\(sets) of \(dose.contacts ?? 0) jumps")
        default: return sets
        }
    }

    /// "30 seconds", "1 minute", "1 min 30 s".
    public static func duration(_ seconds: Int) -> String {
        if seconds < 60 { return tr("\(seconds) seconds") }
        let m = seconds / 60, s = seconds % 60
        if s == 0 { return m == 1 ? "1 minute" : tr("\(m) minutes") }
        return tr("\(m) min \(s) s")
    }

    /// "Rest 90 seconds between sets".
    public static func rest(_ seconds: Int) -> String {
        seconds <= 0 ? "No rest needed" : tr("Rest \(duration(seconds)) between sets")
    }
}

/// A catalogue slug turned into a readable name when the item itself isn't
/// downloaded (e.g. a substitute from another sport's pack).
public func displayName(forSlug slug: String) -> String {
    slug.replacingOccurrences(of: "-", with: " ").capitalized
}

// MARK: - Units

/// Pounds or kilograms. Everything is stored in kg; this is only how it's
/// shown and stepped. Defaults to the phone's region (lb in the US).
public enum WeightUnit: String, Sendable, CaseIterable {
    case kg, lb

    public static let storageKey = "weightUnit"
    private static let kgPerLb = 0.45359237

    public static var current: WeightUnit {
        if let raw = UserDefaults.standard.string(forKey: storageKey), let unit = WeightUnit(rawValue: raw) { return unit }
        return Locale.current.measurementSystem == .us ? .lb : .kg
    }

    public func value(kg: Double) -> Double {
        self == .kg ? kg : kg / Self.kgPerLb
    }

    public func kg(from value: Double) -> Double {
        self == .kg ? value : value * Self.kgPerLb
    }

    /// One tap of the weight stepper, in kg.
    public var stepKg: Double {
        self == .kg ? 2.5 : 5 * Self.kgPerLb
    }

    public func format(kg: Double) -> String {
        let shown = value(kg: kg)
        let rounded = self == .lb ? shown.rounded() : (shown * 2).rounded() / 2
        return "\(rounded.formatted(.number.precision(.fractionLength(0...1)))) \(rawValue)"
    }
}

/// Lengths and distances in the athlete's units: imperial when weights are
/// in pounds (one choice for the whole app). Stored values stay metric.
public enum Measure {
    public static var imperial: Bool { WeightUnit.current == .lb }

    /// A jump or a throw: "47 cm" / "18.5 in".
    public static func length(cm: Double, imperial: Bool = Measure.imperial) -> String {
        imperial ? tr("\((cm / 2.54).formatted(.number.precision(.fractionLength(0...1)))) in") : tr("\(Int(max(-1e9, min(1e9, cm.rounded())))) cm")
    }

    /// A drill or a sprint: "20 m" / "22 yd".
    public static func distance(m: Double, imperial: Bool = Measure.imperial) -> String {
        imperial ? tr("\(Int(max(-1e9, min(1e9, (m / 0.9144).rounded())))) yd") : "\(Int(max(-1e9, min(1e9, m.rounded())))) m"
    }

    /// A body height: "175 cm" / "5 ft 9 in".
    public static func height(cm: Int, imperial: Bool = Measure.imperial) -> String {
        guard imperial else { return tr("\(cm) cm") }
        let inches = Int((Double(cm) / 2.54).rounded())
        return tr("\(inches / 12) ft \(inches % 12) in")
    }

    /// What the athlete types for a length, back to centimetres.
    public static func centimetres(fromTyped value: Double, imperial: Bool = Measure.imperial) -> Double {
        imperial ? value * 2.54 : value
    }

    /// A run or a ride: "5.2 km" / "3.2 mi" (km stored; `DistanceUnits` holds
    /// the rules, Foundation-only, so the twin and Health cards share them).
    public static func distance(km: Double, imperial: Bool = Measure.imperial) -> String {
        DistanceUnits.amount(km: km, imperial: imperial)
    }
}
