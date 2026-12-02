import Foundation

/// The athlete's own usual, drawn as a band on every twin chart (twin rework, owner 2026-12-02;
/// `docs/TWIN-DESIGN-RESEARCH.md` D6, §8): the middle half of their own recent values with the usual (median) in it,
/// and — only where the engine already has a rule — the line past which a value counts ("short for you", "raised"),
/// taken from that same rule. Training and mind bands have no line: they never light up either way (no load warning,
/// no guilt about rest). Never a population value, never a score. Foundation only (harness).
public struct TwinBand: Equatable, Sendable {
    public enum Side: Sendable, Equatable { case below, above }

    /// The median of the values.
    public var usual: Double
    /// The middle half: 25th to 75th percentile.
    public var low: Double
    public var high: Double
    public var count: Int
    /// The engine's own line; nil = this band never lights up.
    public var limit: Double?
    public var side: Side?
    /// "short for you", "raised".
    public var limitLabel: String?

    public init(usual: Double, low: Double, high: Double, count: Int, limit: Double? = nil, side: Side? = nil, limitLabel: String? = nil) {
        self.usual = usual
        self.low = low
        self.high = high
        self.count = count
        self.limit = limit
        self.side = side
        self.limitLabel = limitLabel
    }

    /// Past the engine's line: the only marks a chart colours.
    public func isLit(_ value: Double) -> Bool {
        guard let limit, let side else { return false }
        return side == .below ? value <= limit : value >= limit
    }

    /// A plain band (no line) from at least `need` values.
    public static func of(_ values: [Double], need: Int) -> TwinBand? {
        let sorted = values.filter(\.isFinite).sorted()
        guard !sorted.isEmpty, sorted.count >= need else { return nil }
        return TwinBand(usual: quantile(sorted, 0.5), low: quantile(sorted, 0.25), high: quantile(sorted, 0.75), count: sorted.count)
    }

    /// Sleep: the last 28 nights, 14 needed (as `TwinAnalysis.usualSleep`); "short for you" = an hour under the usual,
    /// the twin's own rule (twin priors step 4).
    public static func sleep(_ lastNights: [Double]) -> TwinBand? {
        guard var band = of(Array(lastNights.suffix(28)), need: 14) else { return nil }
        band.limit = band.usual - 1
        band.side = .below
        band.limitLabel = "short for you"
        return band
    }

    /// Resting heart rate, one device: the usual of up to 28 days (14 needed) and the morning rule's "raised" line,
    /// usual + max(3 bpm, 5 %) (`HeartSignals.raisedLine`).
    public static func restingHeart(_ lastDays: [Double]) -> TwinBand? {
        guard var band = of(Array(lastDays.suffix(HeartSignals.baselineNights)), need: HeartSignals.minimumNights) else { return nil }
        band.limit = HeartSignals.raisedLine(usual: band.usual)
        band.side = .above
        band.limitLabel = "raised"
        return band
    }

    /// Linear interpolation between the closest ranks (the median for p = 0.5).
    static func quantile(_ sorted: [Double], _ p: Double) -> Double {
        guard sorted.count > 1 else { return sorted.first ?? 0 }
        let position = p * Double(sorted.count - 1)
        let lower = Int(position.rounded(.down)), upper = min(sorted.count - 1, lower + 1)
        let fraction = position - Double(lower)
        return sorted[lower] + (sorted[upper] - sorted[lower]) * fraction
    }
}
