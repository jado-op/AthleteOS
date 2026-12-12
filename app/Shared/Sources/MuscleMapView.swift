import SwiftUI

/// §9 job 1 — the muscle map: the muscles an item works, on the V9 halftone body (owner, 2026-12-08:
/// "replace the old mannequin with the new one"). Same body as everywhere else (`TrainingBodyView`):
/// a primary muscle's dots solid and big, secondary and stabilisers smaller and fainter. Non-drawable
/// muscles show through their stand-in (`renderVia`). Colour is never the only channel: the
/// accessibility label names them.
public struct MuscleMapView: View {
    public enum Side: String {
        case front, back
    }

    private let side: Side
    /// Muscle slug -> weight (1.0 primary, 0.5 secondary, lower stabiliser).
    private let weights: [String: Double]

    public init(side: Side, weights: [String: Double]) {
        self.side = side
        self.weights = weights
    }

    /// Each drawable target muscle → the strongest weight that maps to it.
    private var targetWeights: [String: Double] {
        var result: [String: Double] = [:]
        for (slug, weight) in weights {
            guard let muscle = musclesBySlug[slug] else { continue }
            let target = muscle.drawable ? muscle.id : (muscle.renderVia ?? muscle.id)
            result[target] = max(result[target] ?? 0, min(weight, 1))
        }
        return result
    }

    public var body: some View {
        TrainingBodyView(brightness: targetWeights, showsLabels: false, facing: side == .front ? .front : .back)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        let names = weights.keys
            .compactMap { musclesBySlug[$0]?.plainName }
            .sorted()
        return names.isEmpty ? "Muscle map" : tr("Targets \(names.joined(separator: ", "))")
    }
}

#Preview("Front — soccer instep strike") {
    MuscleMapView(side: .front, weights: [
        "rectus-femoris": 1.0, "gluteus-maximus": 0.6, "tibialis-anterior": 0.4,
    ])
    .padding()
}
