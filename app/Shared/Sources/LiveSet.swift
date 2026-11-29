import Foundation

/// What the live workout screen shows for one exercise (owner, 2026-11-29: "when you do a workout it's too
/// busy"; research in `docs/WORKOUT-UX-RESEARCH.md`, rules W1–W12). Foundation only, so the harness tests it.
public enum LiveSet {
    /// Kit that takes added weight. Anything else (bodyweight, bands, a ball, a stick, a partner) has no
    /// weight row unless the athlete asks for one ("Add weight") or logged a weight on it before.
    static let loadableEquipment: Set<String> = [
        "barbell", "dumbbell", "kettlebell", "trap-bar", "weight-plate", "bumper-plates", "landmine",
        "cable-machine", "lat-pulldown", "leg-curl-machine", "reverse-hyper", "sled", "med-ball",
    ]

    /// W3: only what this exercise can change. A weight row for reps work with real load, never for a stretch.
    public static func showsWeight(kind: String, load: String?, equipment: [String], weightKg: Double) -> Bool {
        guard kind == "reps" else { return false }
        if weightKg > 0 { return true }
        if equipment.contains(where: loadableEquipment.contains) { return true }
        guard let load = load?.lowercased() else { return false }
        if load.hasPrefix("bodyweight") || load.contains("band") || load.contains("assisted") { return false }
        return load.hasPrefix("light") || load.hasPrefix("moderate") || load.hasPrefix("heavy")
    }

    /// The set ring only when there is more than one set: "Set 1/1" says nothing.
    public static func showsRing(sets: Int) -> Bool { sets > 1 }

    /// Holds, stretches and timed drills run a clock instead of a tap.
    public static func isTimed(kind: String) -> Bool { kind == "time" }

    /// "0:30", "1:05".
    public static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// The set's values in one line, the card's hero: "8 reps · 60 kg", "10 reps each side", "0:30 each side",
    /// "20 m", "10 jumps". `weight` is already formatted (nil = no weight shown).
    public static func values(kind: String, reps: Int, weight: String?, seconds: Int, distance: String,
                              contacts: Int, perSide: Bool) -> String {
        let side = perSide ? " each side" : ""
        switch kind {
        case "reps":
            let base = "\(reps) \(reps == 1 ? "rep" : "reps")\(side)"
            return weight.map { "\(base) · \($0)" } ?? base
        case "time": return clock(seconds) + side
        case "distance": return distance
        case "contacts": return "\(contacts) \(contacts == 1 ? "jump" : "jumps")"
        default: return ""
        }
    }
}

/// A timed set that runs by the clock, so a locked phone or a swipe away doesn't stop it: the first side,
/// a short "switch sides" pause, the second side. Everything is read from the start time.
public struct HoldClock: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        case work(side: Int)
        case switchSides
    }

    public struct Reading: Equatable, Sendable {
        public let phase: Phase
        public let remaining: Int
        public let total: Int
        public let finished: Bool
    }

    public static let switchSeconds = 5

    public let startedAt: Date
    public let seconds: Int
    public let perSide: Bool

    public init(startedAt: Date, seconds: Int, perSide: Bool) {
        self.startedAt = startedAt
        self.seconds = max(1, seconds)
        self.perSide = perSide
    }

    var segments: [(phase: Phase, length: Int)] {
        perSide ? [(.work(side: 0), seconds), (.switchSides, Self.switchSeconds), (.work(side: 1), seconds)]
                : [(.work(side: 0), seconds)]
    }

    public var totalSeconds: Int { segments.reduce(0) { $0 + $1.length } }

    public var endsAt: Date { startedAt.addingTimeInterval(Double(totalSeconds)) }

    /// Where the clock is at `date`; remaining rounds up, so "0:01" shows until the very end.
    public func reading(at date: Date) -> Reading {
        var elapsed = max(0, date.timeIntervalSince(startedAt))
        for segment in segments {
            let length = Double(segment.length)
            if elapsed < length {
                return Reading(phase: segment.phase, remaining: max(1, Int((length - elapsed).rounded(.up))),
                               total: segment.length, finished: false)
            }
            elapsed -= length
        }
        let last = segments[segments.count - 1]
        return Reading(phase: last.phase, remaining: 0, total: last.length, finished: true)
    }

    /// What's logged when the set ends at `date`: the full time when it ran out; stopped early, the seconds
    /// held on the side being worked (per side, like the plan's "30 s each side"); at least 1.
    public func loggedSeconds(at date: Date) -> Int {
        let reading = reading(at: date)
        if reading.finished { return seconds }
        switch reading.phase {
        case .switchSides: return seconds
        case .work(let side):
            var elapsed = max(0, date.timeIntervalSince(startedAt))
            if side == 1 { elapsed -= Double(seconds + Self.switchSeconds) }
            // Stopped on the second side: that side is the shorter one, so it's what each side managed.
            return max(1, Int(elapsed.rounded(.down)))
        }
    }
}
