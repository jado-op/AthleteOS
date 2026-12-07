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
                    withAnimation(reduceMotion ? nil : .snappy(duration: 0.25)) { selection = option }
                } label: {
                    Text(title(option))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(picked ? AppTheme.onAccent : AppTheme.ink.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 38)
                        .background {
                            if picked {
                                Capsule().fill(AppTheme.accent).matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(picked ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(3)
        .glassCapsule()
        .sensoryFeedback(Haptics.pick, trigger: selection)
    }
}
