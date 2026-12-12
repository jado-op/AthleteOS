import Foundation

/// Every change in the athlete's own data, by area (twin rework, owner 2026-12-02: the three boxes under the body
/// rotate through the biggest changes, and a tap lists every change with every step). Each change is the athlete
/// against their own start — never a norm, never a score, never good or bad for body values (the wording stays
/// neutral; only performances have a "better" direction, and even there the number is just the number).
/// Foundation only (harness); `TwinKnowledgeStore` gathers the input.
public struct TwinChange: Identifiable, Equatable, Sendable {
    public enum Area: String, CaseIterable, Sendable {
        case performing, changing, mind

        public var title: String {
            switch self {
            case .performing: "Performing"
            case .changing: "Changing"
            case .mind: "Mind"
            }
        }
    }

    public var id: String
    public var area: Area
    public var name: String
    /// Oldest first: one per day for performances, one per week otherwise.
    public var points: [TwinPoint]
    /// How a value reads: "kg", "bpm", "ms", "h", "clock", "/5", "/10", "min".
    public var unit: String
    /// "+7.5 kg", "−3 bpm", "20 min later".
    public var change: String
    /// "80 kg → 92.5 kg".
    public var fromTo: String
    /// Relative size, for "biggest change first".
    public var size: Double
    /// The "What I know about you" line with the evidence for it, when there is one.
    public var lineID: String?

    public var since: Date? { points.first?.date }
}

public struct ChangesInput: Sendable {
    public var now: Date
    public var performances: [PerformanceRecord] = []
    /// One device each (`HeartSignals.oneSource`), any order.
    public var restingHeart: [HeartNight] = []
    public var variability: [HeartNight] = []
    /// Minutes trained per week (practice, games, workouts), oldest first.
    public var weeklyMinutes: [TwinPoint] = []
    /// Hours asleep by morning.
    public var sleep: [Date: Double] = [:]
    /// Minutes from the morning's midnight (negative = the evening before).
    public var bedtimes: [Date: Double] = [:]
    /// Weekly calm (6 − stress, 1…5) and how training felt (1…5), oldest first, answered check-ins only.
    public var calm: [TwinPoint] = []
    public var felt: [TwinPoint] = []

    public init(now: Date) { self.now = now }
}

public enum TwinChanges {
    /// How far back a change reaches.
    public static let lookbackDays = 182
    /// Weeks needed for a weekly series to count as a change.
    public static let minimumWeeks = 4

    public static func build(_ input: ChangesInput, calendar: Calendar = .current) -> [TwinChange] {
        let since = calendar.date(byAdding: .day, value: -lookbackDays, to: input.now) ?? input.now
        var out: [TwinChange] = []

        // Performing: each performance from its first result in the window to its best now.
        for record in input.performances {
            let history = record.history.filter { $0.date >= since && $0.date <= input.now }
            guard history.count >= 2, let first = history.first, let last = history.last,
                  let span = calendar.dateComponents([.day], from: first.date, to: last.date).day, span >= 14 else { continue }
            let best = record.higherIsBetter ? history.map(\.value).max() ?? last.value : history.map(\.value).min() ?? last.value
            let delta = best - first.value
            guard abs(delta) > 1e-9, first.value != 0 else { continue }
            out.append(TwinChange(id: "perf.\(record.id)", area: .performing, name: record.name, points: history, unit: record.unit,
                                  change: signed(delta, unit: record.unit), fromTo: "\(value(first.value, record.unit)) → \(value(best, record.unit))",
                                  size: abs(delta / first.value), lineID: nil))
        }

        // Changing: the body and the training week, week by week.
        func weekly(_ byDay: [Date: Double]) -> [TwinPoint] {
            let grouped = Dictionary(grouping: byDay.filter { $0.key >= since && $0.key <= input.now }) { entry in
                calendar.dateInterval(of: .weekOfYear, for: entry.key)?.start ?? calendar.startOfDay(for: entry.key)
            }
            return grouped.compactMap { week, days -> TwinPoint? in
                guard days.count >= 3, let mid = TwinKnowledgeEngine.median(days.map(\.value)) else { return nil }
                return TwinPoint(date: week, value: mid)
            }.sorted { $0.date < $1.date }
        }
        func byDay(_ nights: [HeartNight]) -> [Date: Double] {
            var out: [Date: Double] = [:]
            for night in HeartSignals.oneSource(nights, now: input.now, calendar: calendar) { out[calendar.startOfDay(for: night.date)] = night.value }
            return out
        }
        func add(_ id: String, _ area: TwinChange.Area, _ name: String, _ points: [TwinPoint], unit: String, minimum: Double,
                 scale: Double? = nil, lineID: String? = nil) {
            guard points.count >= minimumWeeks, let first = points.first, let last = points.last else { return }
            // The ends as the median of the first and the last two weeks: one odd week doesn't make a change.
            let start = TwinKnowledgeEngine.median(points.prefix(2).map(\.value)) ?? first.value
            let end = TwinKnowledgeEngine.median(points.suffix(2).map(\.value)) ?? last.value
            let delta = end - start
            guard abs(delta) >= minimum else { return }
            out.append(TwinChange(id: id, area: area, name: name, points: points, unit: unit, change: signed(delta, unit: unit),
                                  fromTo: "\(value(start, unit)) → \(value(end, unit))",
                                  size: abs(delta) / (scale ?? max(abs(start), 1e-9)), lineID: lineID))
        }
        add("body.heart", .changing, "Resting heart", weekly(byDay(input.restingHeart)), unit: "bpm", minimum: 1, lineID: "body.heart")
        add("body.hrv", .changing, "Heart rate variability", weekly(byDay(input.variability)), unit: "ms", minimum: 2, lineID: "body.hrv")
        add("habits.sleep", .changing, "Usual sleep", weekly(input.sleep), unit: "h", minimum: 1.0 / 6, lineID: "habits.sleep")
        add("habits.bedtime", .changing, "Falling asleep", weekly(input.bedtimes), unit: "clock", minimum: 10, scale: 600, lineID: "habits.bedtime")
        add("training.week", .changing, "Training per week", input.weeklyMinutes.filter { $0.date >= since && $0.value > 0 },
            unit: "min", minimum: 15)
        add("mind.calm", .mind, "Calm", input.calm.filter { $0.date >= since }, unit: "/5", minimum: 0.3, scale: 4)
        add("mind.felt", .mind, "How training felt", input.felt.filter { $0.date >= since }, unit: "/5", minimum: 0.3, scale: 4)

        return out.sorted { $0.size == $1.size ? $0.name < $1.name : $0.size > $1.size }
    }

    public static func area(_ changes: [TwinChange], _ area: TwinChange.Area) -> [TwinChange] { changes.filter { $0.area == area } }

    // MARK: Words

    /// "7 h 40 min", "22:40", "92.5 kg", "4.2 of 5".
    public static func value(_ v: Double, _ unit: String) -> String {
        switch unit {
        case "h": return TwinKnowledgeEngine.hours(v)
        case "clock": return SleepSchedule.clock(v)
        case "min": return v >= 60 ? TwinKnowledgeEngine.hours(v / 60) : tr("\(Int(v.rounded())) min")
        case "/5", "/10": return String(format: "%.1f of %@", v, String(unit.dropFirst()))
        default: return "\(number(v)) \(unit)"
        }
    }

    /// "+7.5 kg", "−3 bpm", "+15 min", "20 min later", "+0.6".
    public static func signed(_ delta: Double, unit: String) -> String {
        let sign = delta > 0 ? "+" : "−"
        switch unit {
        case "clock":
            let minutes = Int((abs(delta) / 5).rounded()) * 5
            return tr("\(max(minutes, 5)) min \(delta > 0 ? "later" : "earlier")")
        case "h": return tr("\(sign)\(Int((abs(delta) * 60 / 5).rounded()) * 5) min")
        case "min": return abs(delta) >= 60 ? "\(sign)\(TwinKnowledgeEngine.hours(abs(delta) / 60))" : tr("\(sign)\(Int(abs(delta).rounded())) min")
        case "/5", "/10": return "\(sign)\(String(format: "%.1f", abs(delta)))"
        default: return "\(sign)\(number(abs(delta))) \(unit)"
        }
    }

    /// Whole numbers without decimals, others to one or two places ("92.5", "3.24").
    static func number(_ v: Double) -> String {
        if abs(v - v.rounded()) < 0.005 { return String(Int(v.rounded())) }
        if abs(v * 10 - (v * 10).rounded()) < 0.05 { return String(format: "%.1f", v) }
        return String(format: "%.2f", v)
    }
}
