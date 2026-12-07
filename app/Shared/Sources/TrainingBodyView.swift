import SwiftUI

/// The athlete's body, front and back, with every muscle lit in the V8
/// training ember by how much it has been trained (`MuscleTraining.Report.brightness`):
/// the most trained muscle is solid, less trained ones fainter, untrained
/// ones only a hairline outline. The anatomy is the muscle map's (every muscle
/// its own shape); the look is the old twin hologram, quietened for the
/// "space" design — hairlines, no glow, no motion.
struct TrainingBodyView: View {
    /// Drawable muscle slug → 0…1.
    let brightness: [String: Double]
    /// One group in focus: its muscles lit, the rest dimmed.
    var focus: MuscleGroup? = nil
    /// Small labels under each figure.
    var showsLabels = true

    /// One side only (the twin's week view turns the body around).
    var facing: BodyAnatomy.Facing? = nil
    /// The twin's heat body: drawable muscle slug → how hard it worked this
    /// week; every other muscle drawn rested. Replaces `brightness` when set.
    var heat: [String: WorkoutTagging.Band]? = nil
    /// Tapping a muscle (its drawable slug).
    var onTapMuscle: ((String) -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: Space.xs) {
            if let facing {
                figure(facing, label: facing == .front ? "Front" : "Back")
            } else {
                figure(.front, label: "Front")
                figure(.back, label: "Back")
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func figure(_ facing: BodyAnatomy.Facing, label: String) -> some View {
        VStack(spacing: Space.xs) {
            BodyFigureCanvas(facing: facing, brightness: brightness, focus: focus?.drawableMuscles, heat: heat)
                .aspectRatio(muscleMapCanonicalWidth / muscleMapCanonicalHeight, contentMode: .fit)
                .overlay {
                    if let onTapMuscle {
                        GeometryReader { proxy in
                            Color.clear
                                .contentShape(Rectangle())
                                .onTapGesture(coordinateSpace: .local) { location in
                                    if let slug = BodyAnatomy.muscle(at: location, in: proxy.size, facing: facing) { onTapMuscle(slug) }
                                }
                        }
                    }
                }
            if showsLabels {
                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var accessibilityText: String {
        let lit = brightness.filter { $0.value > 0 }
        guard !lit.isEmpty else { return "Body map: nothing trained yet" }
        let groups = MuscleGroup.allCases.filter { group in group.drawableMuscles.contains { (lit[$0] ?? 0) >= 0.5 } }
        return groups.isEmpty ? "Body map" : "Body map. Most trained: " + groups.map(\.name).joined(separator: ", ")
    }
}

/// One side of the body.
private struct BodyFigureCanvas: View {
    let facing: BodyAnatomy.Facing
    let brightness: [String: Double]
    let focus: Set<String>?
    var heat: [String: WorkoutTagging.Band]? = nil

    var body: some View {
        // V9 (owner, 2026-12-07): the body is a halftone — the reference's dotted footprints, as a whole athlete.
        // Each dot takes its muscle's training: bigger and stronger the harder it worked, the hardest in the lemon
        // spark. Ink follows the surface (dark dots on the mist, white on a dark card).
        let ink = AppTheme.ink
        let spark = AuraTone.training.mark
        let dots = HalftoneAnatomy.dots(facing)
        let silhouette = HalftoneAnatomy.silhouette
        let focus = focus, heat = heat, brightness = brightness
        Canvas { context, size in
            HalftoneFigure.draw(&context, size: size, dots: dots, silhouette: silhouette, ink: ink, spark: spark) { slug in
                guard let slug else { return (.skin, dimmed: focus != nil) }
                let inFocus = focus.map { $0.contains(slug) } ?? true
                if let heat {
                    return (HalftoneInk.heat(heat[slug]), dimmed: !inFocus)
                }
                return (HalftoneInk.level(brightness[slug] ?? 0), dimmed: !inFocus)
            }
        }
    }
}

/// The twin's heat scale (owner, 2026-11-20: "how hard you worked each
/// muscle group by colour"). One hue whose lightness rises with effort, as
/// sequential data should be drawn: readable for colour-blind athletes and in
/// grey, never a rainbow (docs/TWIN-WEEK-DESIGN.md).
enum HeatScale {
    // V9: one hue (lemon to mustard) on the light canvas, deepening with effort; on a dark card it lightens.
    static let body = AppTheme.fill
    static let rested = Color.dynamic(light: 0x1A1820, lightAlpha: 0.12, dark: 0xFFFFFF, darkAlpha: 0.16)

    static func color(_ band: WorkoutTagging.Band?) -> Color {
        switch band {
        case nil: rested
        case .light?: Color.dynamic(light: 0xEDE48A, dark: 0x8A7A2A)
        case .solid?: Color.dynamic(light: 0xD9B92A, dark: 0xD9C94A)
        case .veryHard?: Color.dynamic(light: 0xA8820A, dark: 0xF6F08A)
        }
    }

    static func word(_ band: WorkoutTagging.Band?) -> String {
        band.map(\.title) ?? "Rested"
    }
}

/// The anatomy, parsed once into paths in the canonical 100 × 200 space.
@MainActor
enum BodyAnatomy {
    /// The drawable muscle under a point of a figure drawn at `size`.
    static func muscle(at point: CGPoint, in size: CGSize, facing: Facing) -> String? {
        let scale = min(size.width / muscleMapCanonicalWidth, size.height / muscleMapCanonicalHeight)
        guard scale > 0 else { return nil }
        let x0 = (size.width - muscleMapCanonicalWidth * scale) / 2
        let y0 = (size.height - muscleMapCanonicalHeight * scale) / 2
        let canonical = CGPoint(x: (point.x - x0) / scale, y: (point.y - y0) / scale)
        if let hit = muscles(facing).last(where: { $0.path.contains(canonical) }) { return hit.slug }
        // A near miss on a thin muscle: the closest one within a few units.
        let near = muscles(facing).map { muscle -> (String, CGFloat) in
            let box = muscle.path.boundingRect
            let dx = max(box.minX - canonical.x, 0, canonical.x - box.maxX)
            let dy = max(box.minY - canonical.y, 0, canonical.y - box.maxY)
            return (muscle.slug, (dx * dx + dy * dy).squareRoot())
        }.min { $0.1 < $1.1 }
        return near.flatMap { $0.1 < 3 ? $0.0 : nil }
    }

    enum Facing: String { case front, back }

    struct Muscle {
        let slug: String
        let path: Path
    }

    private static var muscleCache: [Facing: [Muscle]] = [:]
    private static var detailCache: [Facing: [Path]] = [:]
    private static var outlineCache: Path?

    static var outline: Path {
        if let outlineCache { return outlineCache }
        let path = SVGPathParser.path(from: anatomyOutlinePath)
        outlineCache = path
        return path
    }

    static var head: Path {
        Path(ellipseIn: CGRect(x: anatomyHead.cx - anatomyHead.rx, y: anatomyHead.cy - anatomyHead.ry,
                               width: anatomyHead.rx * 2, height: anatomyHead.ry * 2))
    }

    static func muscles(_ facing: Facing) -> [Muscle] {
        if let hit = muscleCache[facing] { return hit }
        let made = muscleMapPaths.keys.sorted().compactMap { key -> Muscle? in
            let parts = key.split(separator: ".")
            guard parts.count == 3, parts[1] == facing.rawValue, let d = muscleMapPaths[key] else { return nil }
            return Muscle(slug: String(parts[0]), path: SVGPathParser.path(from: d))
        }
        muscleCache[facing] = made
        return made
    }

    static func details(_ facing: Facing) -> [Path] {
        if let hit = detailCache[facing] { return hit }
        let made = (facing == .front ? anatomyDetailPathsFront : anatomyDetailPathsBack).map { SVGPathParser.path(from: $0) }
        detailCache[facing] = made
        return made
    }
}
