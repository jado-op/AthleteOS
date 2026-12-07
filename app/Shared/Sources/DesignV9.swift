import SwiftUI

// MARK: - Design V9 (owner, 2026-12-07: "redesign the whole app after these pictures")
//
// The reference: a light, misty canvas; pastel aura cards (lemon, lilac-violet, coral-magenta, slate-green) with a
// smoky top edge and fine grain; thin, large numbers with small units; and one drawing language for data — halftone
// dots (the footprints made of dots), dotted guide lines with small dot nodes, and glass "pucks" (a lens with a
// white centre) marking the points that matter. Tokens and cards live in DesignSystem/DesignV8; the drawing pieces
// live here. Analysis and rules: docs/DESIGN-V9.md.

/// A glass lens marking a point that matters: a frosted disc, a bright rim at the top, a white centre dot.
/// Lit, its centre turns lemon and a still ring sits around it (never pulsing).
struct GlassPuck: View {
    var size: CGFloat = 26
    var lit = false

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.white.opacity(0.34), Color.white.opacity(0.1)],
                                     center: UnitPoint(x: 0.4, y: 0.35), startRadius: 0, endRadius: size * 0.6))
            Circle()
                .strokeBorder(LinearGradient(colors: [Color.white.opacity(0.95), Color.white.opacity(0.2), Color.white.opacity(0.55)],
                                             startPoint: .top, endPoint: .bottom), lineWidth: 1)
            Circle()
                .fill(lit ? AppTheme.spark : Color.white)
                .frame(width: size * 0.26, height: size * 0.26)
                .shadow(color: (lit ? AppTheme.spark : .white).opacity(0.9), radius: 3)
            if lit {
                Circle()
                    .strokeBorder(AppTheme.spark.opacity(0.55), lineWidth: 0.75)
                    .frame(width: size * 1.45, height: size * 1.45)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 3)
        .accessibilityHidden(true)
    }
}

/// A dotted guide: round dots at an even pitch from one point to another, a small node at each end.
/// A Shape, so `progress` animates (it draws itself once, from `from` to `to`).
struct DottedPath: Shape {
    var from: CGPoint
    var to: CGPoint
    var pitch: CGFloat = 5
    var dot: CGFloat = 1.4
    var nodes = true
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let dx = to.x - from.x, dy = to.y - from.y
        let length = (dx * dx + dy * dy).squareRoot()
        guard length > 0, progress > 0 else { return path }
        let steps = max(1, Int(length / pitch))
        let shown = Int((CGFloat(steps) * min(1, progress)).rounded(.down))
        for i in 0...shown {
            let t = CGFloat(i) / CGFloat(steps)
            let p = CGPoint(x: from.x + dx * t, y: from.y + dy * t)
            path.addEllipse(in: CGRect(x: p.x - dot / 2, y: p.y - dot / 2, width: dot, height: dot))
        }
        if nodes {
            let n = dot * 2.6
            path.addEllipse(in: CGRect(x: from.x - n / 2, y: from.y - n / 2, width: n, height: n))
            if progress >= 1 {
                path.addEllipse(in: CGRect(x: to.x - n / 2, y: to.y - n / 2, width: n, height: n))
            }
        }
        return path
    }
}

/// `DottedPath` filled in one colour.
struct DottedGuide: View {
    let from: CGPoint
    let to: CGPoint
    var color: Color = .white
    var pitch: CGFloat = 5
    var dot: CGFloat = 1.4
    var nodes = true
    var progress: CGFloat = 1

    var body: some View {
        DottedPath(from: from, to: to, pitch: pitch, dot: dot, nodes: nodes, progress: progress)
            .fill(color)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// The anatomy as a halftone: a staggered dot grid over the body, each dot knowing the muscle under it.
/// Computed once per side (a few thousand points), then drawn cheaply with Canvas.
@MainActor
enum HalftoneAnatomy {
    struct Dot: Sendable {
        let point: CGPoint
        /// The drawable muscle under the dot; nil = skin between muscles, the head, hands and feet.
        let slug: String?
    }

    /// The grid's pitch in the 100 × 200 anatomy space.
    static let pitch: CGFloat = 1.75

    private static var cache: [BodyAnatomy.Facing: [Dot]] = [:]
    private static var silhouetteCache: Path?

    /// The outline and the head as one path, for the glow behind the dots.
    static var silhouette: Path {
        if let silhouetteCache { return silhouetteCache }
        var whole = BodyAnatomy.outline
        whole.addPath(BodyAnatomy.head)
        silhouetteCache = whole
        return whole
    }

    static func dots(_ facing: BodyAnatomy.Facing) -> [Dot] {
        if let hit = cache[facing] { return hit }
        let outline = BodyAnatomy.outline
        let head = BodyAnatomy.head
        // Each muscle's box first: a point only runs the (slow) path test against the few muscles whose box holds it.
        let muscles = BodyAnatomy.muscles(facing).map { (muscle: $0, box: $0.path.boundingRect) }
        let outlineBox = outline.boundingRect.union(head.boundingRect)
        let rowStep = pitch * 0.866
        var made: [Dot] = []
        var row = 0
        var y: CGFloat = pitch / 2
        while y < CGFloat(muscleMapCanonicalHeight) {
            var x: CGFloat = (row % 2 == 0 ? pitch / 2 : pitch)
            while x < CGFloat(muscleMapCanonicalWidth) {
                let p = CGPoint(x: x, y: y)
                if outlineBox.contains(p), outline.contains(p) || head.contains(p) {
                    let hit = muscles.last(where: { $0.box.contains(p) && $0.muscle.path.contains(p) })
                    made.append(Dot(point: p, slug: hit?.muscle.slug))
                }
                x += pitch
            }
            y += rowStep
            row += 1
        }
        cache[facing] = made
        return made
    }
}

/// How one halftone dot is drawn: its size (as a share of the pitch) and its strength (0…1).
struct HalftoneInk {
    let size: CGFloat
    let strength: Double
    /// The hardest worked dots carry the lemon spark.
    let spark: Bool

    static let skin = HalftoneInk(size: 0.26, strength: 0.32, spark: false)
    static let rested = HalftoneInk(size: 0.3, strength: 0.42, spark: false)

    static func heat(_ band: WorkoutTagging.Band?) -> HalftoneInk {
        switch band {
        case nil: rested
        case .light?: HalftoneInk(size: 0.38, strength: 0.66, spark: false)
        case .solid?: HalftoneInk(size: 0.46, strength: 0.88, spark: false)
        case .veryHard?: HalftoneInk(size: 0.54, strength: 1, spark: true)
        }
    }

    /// A 0…1 training level (the body map's brightness).
    static func level(_ value: Double) -> HalftoneInk {
        guard value > 0 else { return rested }
        return HalftoneInk(size: 0.34 + 0.2 * value, strength: 0.55 + 0.45 * value, spark: value >= 0.85)
    }
}

/// Draws the halftone body into a Canvas: a soft glow of the silhouette, then every dot by its muscle's ink.
/// The dots and the silhouette are read on the main actor (`HalftoneAnatomy`, `BodyAnatomy`) and handed in.
enum HalftoneFigure {
    static func draw(_ context: inout GraphicsContext, size: CGSize, dots: [HalftoneAnatomy.Dot], silhouette: Path?,
                     ink: Color, spark: Color, inkFor: (String?) -> (HalftoneInk, dimmed: Bool)) {
        let scale = min(size.width / muscleMapCanonicalWidth, size.height / muscleMapCanonicalHeight)
        let x0 = (size.width - muscleMapCanonicalWidth * scale) / 2
        let y0 = (size.height - muscleMapCanonicalHeight * scale) / 2
        let t = CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: x0, ty: y0)
        if let silhouette {
            // The ethereal figure of the reference: the silhouette as soft light behind the dots.
            let whole = silhouette.applying(t)
            var soft = context
            soft.addFilter(.blur(radius: 6 * scale))
            soft.fill(whole, with: .color(ink.opacity(0.14)))
        }
        let pitch = HalftoneAnatomy.pitch * scale
        for dot in dots {
            let (look, dimmed) = inkFor(dot.slug)
            let d = pitch * look.size * 2
            let c = dot.point.applying(t)
            let rect = CGRect(x: c.x - d / 2, y: c.y - d / 2, width: d, height: d)
            let alpha = look.strength * (dimmed ? 0.3 : 1)
            context.fill(Path(ellipseIn: rect), with: .color((look.spark && !dimmed ? spark : ink).opacity(alpha)))
        }
    }
}

/// The reference's day-pill check: a small charcoal disc with a tick when chosen, an empty glass ring when not.
/// Readable on the mist (a GlassPuck is white on white there).
struct CheckPuck: View {
    var on: Bool
    var size: CGFloat = 22

    var body: some View {
        ZStack {
            Circle().fill(on ? AppTheme.accent : AppTheme.glass)
            Circle().strokeBorder(on ? Color.clear : AppTheme.ink.opacity(0.2), lineWidth: 1)
            if on {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(AppTheme.onAccent)
            }
        }
        .frame(width: size, height: size)
        .animation(.easeOut(duration: 0.15), value: on)
        .accessibilityHidden(true)
    }
}

/// One segmented switch for the whole app: a glass track, a charcoal thumb that slides to the picked segment.
struct SegmentSwitch<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String

    @Namespace private var thumb
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                let picked = option == selection
                Button {
                    withAnimation(reduceMotion ? nil : .smooth(duration: 0.25)) { selection = option }
                } label: {
                    Text(title(option))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(picked ? AppTheme.onAccent : AppTheme.ink.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, Space.m)
                        // Thumb 38 + the 3 pt track inset on each side = a 44 pt control.
                        .frame(minHeight: Layout.barButton - 6)
                        .background {
                            if picked {
                                Capsule().fill(AppTheme.accent).matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(picked ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(3) // track inset: the thumb floats 3 pt inside the glass
        .glassCapsule()
        .sensoryFeedback(Haptics.pick, trigger: selection)
    }
}

// MARK: - Fields, empty states, steppers (V9 detail pass)

extension View {
    /// A text field or editor on the mist: frosted glass, a bright edge, the control corner radius.
    func fieldSurface(cornerRadius: CGFloat = AppTheme.controlCornerRadius) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return padding(.horizontal, Space.m)
            .padding(.vertical, Space.s)
            .background(AppTheme.glass, in: shape)
            .overlay { shape.strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
    }
}

/// A calm empty state: a thin glyph in a glass circle, one short line, an optional detail and action.
struct EmptyNote<Action: View>: View {
    let systemImage: String
    let title: String
    var detail: String?
    let action: Action

    init(systemImage: String, title: String, detail: String? = nil, @ViewBuilder action: () -> Action) {
        self.systemImage = systemImage
        self.title = title
        self.detail = detail
        self.action = action()
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 20, weight: .light))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 52, height: 52)
                .background(AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                .accessibilityHidden(true)
            Text(title)
                .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.center)
            if let detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            action
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Space.xxl)
        .padding(.horizontal, Layout.card)
    }
}

extension EmptyNote where Action == EmptyView {
    init(systemImage: String, title: String, detail: String? = nil) {
        self.init(systemImage: systemImage, title: title, detail: detail) { EmptyView() }
    }
}

/// The round − / + buttons of a stepper: minus is glass, plus is charcoal (the action), thin glyphs.
struct StepCircle: View {
    enum Kind { case minus, plus }
    let kind: Kind
    var size: CGFloat = 44
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: kind == .plus ? "plus" : "minus")
                .font(.system(size: size * 0.38, weight: .regular))
                .foregroundStyle(kind == .plus ? AppTheme.onAccent : AppTheme.ink)
                .frame(width: size, height: size)
                .background(kind == .plus ? AppTheme.accent : AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(kind == .plus ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(label)
    }
}

// MARK: - Rhythm (owner, 2026-12-07: "uneven spacing and stuff like this is all over the app … everything really
// thought through")
//
// One spacing scale and one set of radii for the whole app. Every padding, stack spacing and corner radius comes
// from here; a number outside the scale needs a reason in a comment. Rules: docs/DESIGN-V9.md, "Rhythm".

/// The spacing scale: 4, 8, 12, 16, 20, 24, 32, 40.
public enum Space {
    /// Inside a text pair (title → its one-line detail, a number → its label).
    public static let xxs: CGFloat = 4
    /// Between small related things (chips, an icon and its label, lines of a meta row).
    public static let xs: CGFloat = 8
    /// Between rows, tiles and cards that belong together; a section title → its content.
    public static let s: CGFloat = 12
    /// Inside compact tiles and rows; between groups inside a card.
    public static let m: CGFloat = 16
    /// The page margin and the inside of every card.
    public static let l: CGFloat = 20
    /// Between a page's title block and its first section.
    public static let xl: CGFloat = 24
    /// Between sections of a page.
    public static let xxl: CGFloat = 32
    /// Above a page's footer (help text, privacy notes, delete links).
    public static let xxxl: CGFloat = 40
}

/// Fixed measures every screen shares.
public enum Layout {
    /// The side margin of every screen, sheet and flow.
    public static let page: CGFloat = Space.l
    /// The inside of every card (glass or aura).
    public static let card: CGFloat = Space.l
    /// The inside of a compact tile or a row inside a card.
    public static let tile: CGFloat = Space.m
    /// Between the sections of a page.
    public static let section: CGFloat = Space.xxl
    /// Top of a popup's bar (✕, ‹, progress, ✓) below the sheet's edge.
    public static let barTop: CGFloat = Space.s
    /// Every round top-bar button (✕, ‹, ✓, ⋯, ✎): one size everywhere.
    public static let barButton: CGFloat = 44
    /// From the bar to the page's title.
    public static let titleTop: CGFloat = Space.xl
    /// Under the bottom action button.
    public static let actionBottom: CGFloat = Space.m
}

/// The corner radii: cards, tiles inside a card or in a grid, controls, small marks.
public enum Radius {
    public static let card: CGFloat = AppTheme.cardCornerRadius   // 28
    public static let tile: CGFloat = 20
    public static let control: CGFloat = AppTheme.controlCornerRadius   // 14
    public static let small: CGFloat = 8
}

/// The bar at the top of every custom popup and flow: one leading round button (✕ closes, ‹ goes back), then either
/// a progress bar, a centred title or nothing, then up to one trailing round button. Same size and place everywhere,
/// so the ✕ never jumps between screens.
struct SheetTopBar<Trailing: View>: View {
    enum Leading { case close, back, none }
    var leading: Leading = .close
    var title: String? = nil
    var progress: Double? = nil
    var progressTint: Color? = nil
    /// What VoiceOver says for the leading button when "Close"/"Back" isn't enough ("Quit lesson").
    var leadingLabel: String? = nil
    var onLeading: () -> Void = {}
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: Space.m) {
            switch leading {
            case .close: CircleIconButton(systemImage: "xmark", accessibilityLabel: leadingLabel ?? "Close", action: onLeading)
            case .back: CircleIconButton(systemImage: "chevron.left", accessibilityLabel: leadingLabel ?? "Back", action: onLeading)
            case .none: EmptyView()
            }
            if let progress {
                StepProgressBar(progress: progress, tint: progressTint)
            } else {
                Spacer(minLength: 0)
            }
            trailing()
        }
        .frame(height: Layout.barButton)
        // The title sits in the middle of the screen, whatever sits left and right of it.
        .overlay {
            if let title, progress == nil {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .padding(.horizontal, Layout.barButton + Space.m)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .padding(.horizontal, Layout.page)
        .padding(.top, Layout.barTop)
    }
}

extension SheetTopBar where Trailing == EmptyView {
    init(leading: Leading = .close, title: String? = nil, progress: Double? = nil, progressTint: Color? = nil,
         leadingLabel: String? = nil, onLeading: @escaping () -> Void) {
        self.init(leading: leading, title: title, progress: progress, progressTint: progressTint, leadingLabel: leadingLabel,
                  onLeading: onLeading) { EmptyView() }
    }
}

extension View {
    /// The page's side margin.
    func pageMargins() -> some View { padding(.horizontal, Layout.page) }
}

extension View {
    /// A popup's top bar in place of the navigation bar: the same 44 pt ✕ in the same place as every `SheetTopBar`
    /// popup (the system bar put its ✕ lower and larger). Content scrolls under a frosted fade. Pages pushed
    /// inside the popup keep their own navigation bar with its back button.
    func sheetBar(_ title: String? = nil, onClose: @escaping () -> Void) -> some View {
        sheetBar(title, onClose: onClose) { EmptyView() }
    }

    /// The same, with one trailing round button (a ✓ that saves).
    func sheetBar<Trailing: View>(_ title: String? = nil, onClose: @escaping () -> Void,
                                  @ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        #if os(iOS)
        return self
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                SheetTopBar(leading: .close, title: title, onLeading: onClose, trailing: trailing)
                    .padding(.bottom, Space.xs)
                    .background {
                        // Frosted like a system bar, fading out at its foot so no hard edge shows on the mist.
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .mask {
                                LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.7),
                                                       .init(color: .clear, location: 1)],
                                               startPoint: .top, endPoint: .bottom)
                            }
                            .ignoresSafeArea(edges: .top)
                    }
            }
        #else
        return self
        #endif
    }
}

/// Motion rule (docs/MOTION-RESEARCH.md): a chart draws once in time's direction, left to right, the first time it
/// shows — data arriving, read like a timeline. Never again on redraws; Reduce Motion shows it at once.
private struct DrawIn: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .mask(alignment: .leading) {
                GeometryReader { proxy in
                    // Taller and wider than the plot: a scrub tooltip above it or a label at its edge stays visible.
                    Rectangle()
                        .frame(width: shown || reduceMotion ? proxy.size.width + 160 : 0, height: proxy.size.height + 240)
                        .offset(x: -80, y: -120)
                }
            }
            .onAppear {
                guard !shown else { return }
                if reduceMotion { shown = true } else { withAnimation(.easeOut(duration: 0.7)) { shown = true } }
            }
    }
}

extension View {
    func drawIn() -> some View { modifier(DrawIn()) }
}
