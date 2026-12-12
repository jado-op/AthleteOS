import Foundation

/// The four readings pinned to the twin's body (twin rework, owner 2026-12-02; `docs/TWIN-DESIGN-RESEARCH.md` §4):
/// head = sleep, chest = recovery, core = this week, legs = legs. Each is a word or a value against the athlete's own
/// usual, and the same data one tap down as a chart. Only sleep and recovery can light up, and only when the engine's
/// own rule fires (§8): training and legs stay neutral both ways. Foundation only (harness); the app gathers the input.
public struct TwinReading: Identifiable, Equatable, Sendable {
    public enum Kind: String, CaseIterable, Sendable, Hashable {
        case sleep, recovery, week, legs

        public var label: String {
            switch self {
            case .sleep: "Sleep"
            case .recovery: "Recovery"
            case .week: "This week"
            case .legs: "Legs"
            }
        }
    }

    public struct Stat: Equatable, Sendable, Hashable {
        public var value: String
        public var label: String
    }

    /// One body sign behind the recovery word.
    public struct Factor: Equatable, Sendable, Hashable {
        public var name: String
        public var value: String
        public var outside: Bool
    }

    public var kind: Kind
    public var id: String { kind.rawValue }
    /// The slot on the body: "7 h 40 min", "Recovered", "Thursday".
    public var slotValue: String
    /// The takeaway sentence over the chart.
    public var title: String
    /// The big figure and its note: "6 h 25 min" · "usual 7 h 50 min".
    public var figure: String
    public var figureNote: String
    /// Past the engine's own line (the only coloured state).
    public var lit: Bool
    /// Oldest first: nights, mornings or weeks.
    public var series: [TwinPoint]
    public var band: TwinBand?
    public var bars: Bool
    /// "h", "bpm", "min", "days".
    public var unit: String
    /// Daily series get 7 d / 4 wk / 3 mo.
    public var daily: Bool
    /// Where today sits for the slot's glyph: the latest value (nil: nothing measured lately).
    public var latest: Double?
    public var stats: [Stat]
    public var factors: [Factor]
    /// "What I know about you" lines read here, in this order.
    public var lineIDs: [String]
    /// Too little data for a usual: "9 of 14 nights".
    public var learning: String?
    /// The slot's day ruler: nights so far of those a usual needs, or the legs' recovery days gone of all of them.
    public var progress: Progress?

    public struct Progress: Equatable, Sendable, Hashable {
        public var have: Int
        public var need: Int
    }

    /// The word beside the slot's label, so a reading reads without colour (rework D7, D24): "Sleep · short".
    public var slotState: String? {
        if learning != nil { return "learning" }
        switch kind {
        case .sleep:
            guard let band, let latest else { return nil }
            if lit { return "short" }
            return latest < band.low ? "under usual" : latest > band.high ? "longer" : "usual"
        case .week: return "so far"
        case .recovery, .legs: return nil
        }
    }
}

public struct ReadingsInput: Sendable {
    public var now: Date
    /// Hours asleep by morning (measured first, else the check-in).
    public var sleep: [Date: Double] = [:]
    /// Resting heart rate, one device, by morning.
    public var restingHeart: [TwinPoint] = []
    public var morning: HeartMorning?
    /// The check-in's own word when there is no watch ("from your check-in").
    public var checkInWord: String?
    /// Minutes trained per week, oldest first, this week last (partial).
    public var weeklyMinutes: [TwinPoint] = []
    /// Days until the legs are ready for heavy work again (0 = ready).
    public var legsReadyIn: Int = 0
    /// The athlete's own leg recovery, when the twin knows it.
    public var legRecoveryDays: Int?
    /// Days per hard leg session until the legs felt normal (the `body.legs` evidence).
    public var legEpisodes: [TwinPoint] = []

    public init(now: Date) { self.now = now }
}

public enum TwinReadings {
    public static func build(_ input: ReadingsInput, calendar: Calendar = .current) -> [TwinReading] {
        [sleep(input, calendar), recovery(input, calendar), week(input, calendar), legs(input, calendar)]
    }

    static func sleep(_ input: ReadingsInput, _ calendar: Calendar) -> TwinReading {
        let today = calendar.startOfDay(for: input.now)
        let since = calendar.date(byAdding: .day, value: -91, to: today) ?? today
        let series = input.sleep.filter { $0.key >= since && $0.key <= input.now }.sorted { $0.key < $1.key }
            .map { TwinPoint(date: calendar.startOfDay(for: $0.key), value: $0.value) }
        let band = TwinBand.sleep(series.map(\.value))
        // "Last night" only for this morning's night; an older one is named by its day.
        let lastPoint = series.last.flatMap { $0.date >= (calendar.date(byAdding: .day, value: -1, to: today) ?? today) ? $0 : nil }
        let last = lastPoint?.value
        let lastName: String = {
            guard let lastPoint, lastPoint.date < today else { return "Last night" }
            let names = DateFormatter()
            names.locale = Locale(identifier: "en_US_POSIX")
            return tr("Your night to \(names.weekdaySymbols[calendar.component(.weekday, from: lastPoint.date) - 1])")
        }()
        let lit = last.map { band?.isLit($0) ?? false } ?? false
        let hours = TwinKnowledgeEngine.hours
        let recent28 = series.filter { $0.date > (calendar.date(byAdding: .day, value: -28, to: today) ?? today) }
        var title: String
        var note = ""
        if let band, let last {
            note = tr("usual \(hours(band.usual))")
            let gap = band.usual - last
            if band.isLit(last) { title = tr("\(lastName) was \(hours(gap)) shorter than your usual.") }
            else if last < band.low { title = tr("\(lastName) was a little under your usual.") }
            else if last > band.high { title = tr("\(lastName) was longer than your usual.") }
            else { title = tr("\(lastName) was close to your usual.") }
        } else if let band {
            title = tr("No night measured since yesterday. Your usual is \(hours(band.usual)).")
        } else {
            title = tr("Your twin learns your usual sleep from 14 nights: \(min(series.suffix(28).count, 14)) so far.")
        }
        let shortNights = band.map { band in recent28.filter { band.isLit($0.value) }.count }
        return TwinReading(kind: .sleep, slotValue: last.map(hours) ?? "–", title: title, figure: last.map(hours) ?? "–", figureNote: note,
                           lit: lit, series: series, band: band, bars: true, unit: "h", daily: true, latest: last,
                           stats: [band.map { TwinReading.Stat(value: hours($0.usual), label: "your usual") },
                                   band.map { TwinReading.Stat(value: "\(hours($0.low)) – \(hours($0.high))", label: "your middle half") },
                                   shortNights.map { TwinReading.Stat(value: "\($0)", label: "short nights, 4 weeks") }].compactMap { $0 },
                           factors: [], lineIDs: ["habits.sleep", "habits.bedtime", "habits.activeSleep", "training.sleep", "games.best.sleep"],
                           learning: band == nil ? tr("\(min(series.suffix(28).count, 14)) of 14 nights") : nil,
                           progress: band == nil ? .init(have: min(series.suffix(28).count, 14), need: 14) : nil)
    }

    static func recovery(_ input: ReadingsInput, _ calendar: Calendar) -> TwinReading {
        let today = calendar.startOfDay(for: input.now)
        let since = calendar.date(byAdding: .day, value: -91, to: today) ?? today
        var series = input.restingHeart.filter { $0.date >= since && $0.date <= input.now }.sorted { $0.date < $1.date }
        let morning = input.morning
        let word = morning.flatMap(WearableRead.recovery)
        let measured = word != nil && word != .learning
        let signs = measured ? (morning?.signs ?? 0) : 0
        // The usual of the 28 days before the last two mornings, without the "raised" line: the rule needs two
        // mornings in a row against the usual of that time, so the chart marks only the two that made it fire.
        var band = TwinBand.restingHeart(series.dropLast(2).map(\.value))
        band?.limit = nil
        band?.side = nil
        band?.limitLabel = nil
        if morning?.raised == true, series.count >= 2 {
            series[series.count - 1].marked = true
            series[series.count - 2].marked = true
        }
        var factors: [TwinReading.Factor] = []
        // Only signs the watch measured: breathing and temperature are named only when they were raised.
        if measured, let morning {
            if let usual = morning.usual, let latest = morning.lastTwo.last {
                factors.append(.init(name: "Resting heart", value: tr("\(Int(latest.rounded())) · usual \(Int(usual.rounded()))"), outside: morning.raised))
            }
            if let recent = morning.variabilityRecent, let usual = morning.variabilityUsual {
                factors.append(.init(name: "Heart rate variability", value: tr("\(Int(recent.rounded())) ms · usual \(Int(usual.rounded()))"),
                                     outside: morning.variabilityLow))
            } else if morning.variabilityLow {
                factors.append(.init(name: "Heart rate variability", value: "lower than your usual", outside: true))
            }
            if morning.breathingRaised {
                factors.append(.init(name: "Breathing in your sleep", value: "above your usual", outside: true))
            }
            if morning.temperatureRaised, signs > 0 {
                factors.append(.init(name: "Wrist temperature", value: "above your usual", outside: true))
            }
        }
        let slot: String
        let title: String
        switch word {
        case .recovered?: slot = "Recovered"; title = "Your body signs are inside your usual this morning."
        case .slightlyTired?: slot = "A bit tired"; title = "One body sign is outside your usual this morning. One alone changes nothing."
        case .takeItEasy?: slot = "Take it easy"; title = "Two of your body signs are outside your usual. How do you feel?"
        case .learning?: slot = "Learning"; title = "Your watch is still learning your usual: it needs 14 nights."
        case nil:
            slot = input.checkInWord ?? "–"
            title = input.checkInWord == nil ? "Check in this morning and your twin reads your recovery from it."
                : "From your check-in this morning. With a watch, your twin also reads your body signs."
        }
        let latest = series.last.flatMap { $0.date >= (calendar.date(byAdding: .day, value: -1, to: today) ?? today) ? $0.value : nil }
        return TwinReading(kind: .recovery, slotValue: slot, title: title, figure: slot,
                           figureNote: word == nil && input.checkInWord != nil ? "from your check-in" : "",
                           lit: signs >= 2, series: series, band: band, bars: false, unit: "bpm", daily: true, latest: latest,
                           stats: [band.map { TwinReading.Stat(value: tr("\(Int($0.usual.rounded())) bpm"), label: "usual resting heart") },
                                   morning?.variabilityUsual.map { TwinReading.Stat(value: tr("\(Int($0.rounded())) ms"), label: "usual HRV") },
                                   measured ? TwinReading.Stat(value: "\(signs)", label: signs == 1 ? "sign outside your usual" : "signs outside your usual") : nil]
                               .compactMap { $0 },
                           factors: factors, lineIDs: ["body.flat", "body.heart", "body.hrv", "body.easyRuns"],
                           learning: word == .learning ? tr("\(min(series.count, 14)) of 14 nights") : nil,
                           progress: word == .learning ? .init(have: min(series.count, 14), need: 14) : nil)
    }

    static func week(_ input: ReadingsInput, _ calendar: Calendar) -> TwinReading {
        let weeks = input.weeklyMinutes
        let thisWeek = weeks.last?.value ?? 0
        // The usual week: earlier weeks with any training, 3 needed. Never lit: a big or a light week isn't a warning.
        let band = TwinBand.of(weeks.dropLast().map(\.value).filter { $0 > 0 }, need: 3)
        let figure = minutes(thisWeek)
        let title = band.map { tr("\(figure) so far this week. Your usual week is \(minutes($0.usual)).") }
            ?? tr("\(figure) so far this week. Your twin learns your usual week from 3 weeks of training.")
        return TwinReading(kind: .week, slotValue: figure, title: title, figure: figure, figureNote: "so far",
                           lit: false, series: weeks, band: band, bars: true, unit: "min", daily: false, latest: thisWeek,
                           stats: [band.map { TwinReading.Stat(value: minutes($0.usual), label: "your usual week") },
                                   band.map { TwinReading.Stat(value: "\(minutes($0.low)) – \(minutes($0.high))", label: "your middle half") }]
                               .compactMap { $0 },
                           factors: [], lineIDs: ["training.rhythm", "training.practice", "training.distance"], learning: nil,
                           progress: band == nil ? .init(have: min(weeks.dropLast().filter { $0.value > 0 }.count, 3), need: 3) : nil)
    }

    static func legs(_ input: ReadingsInput, _ calendar: Calendar) -> TwinReading {
        let ready = calendar.date(byAdding: .day, value: input.legsReadyIn, to: calendar.startOfDay(for: input.now)) ?? input.now
        let names = DateFormatter()
        names.locale = Locale(identifier: "en_US_POSIX")
        let dayName = names.weekdaySymbols[calendar.component(.weekday, from: ready) - 1]
        let slot = input.legsReadyIn <= 0 ? "Ready" : input.legsReadyIn == 1 ? "Tomorrow" : dayName
        let title = input.legsReadyIn <= 0 ? "Your legs are ready for heavy work."
            : tr("Your legs are still recovering. Ready for heavy work \(input.legsReadyIn == 1 ? "tomorrow" : "on \(dayName)").")
        let usual = input.legRecoveryDays ?? TwinKnowledgeEngine.defaultLegRecoveryDays
        return TwinReading(kind: .legs, slotValue: slot, title: title, figure: slot,
                           figureNote: input.legsReadyIn <= 0 ? "for heavy work" : "ready for heavy work",
                           lit: false, series: input.legEpisodes, band: TwinBand.of(input.legEpisodes.map(\.value), need: 4), bars: true,
                           unit: "days", daily: false, latest: input.legEpisodes.last?.value,
                           stats: [TwinReading.Stat(value: tr("\(usual) days"), label: input.legRecoveryDays == nil ? "what your plan gives them" : "your legs usually need"),
                                   TwinReading.Stat(value: "\(input.legEpisodes.count)", label: "hard leg sessions read")],
                           factors: [], lineIDs: ["body.legs"], learning: nil,
                           // Recovery days gone of the days the legs get: all filled = ready.
                           progress: .init(have: max(0, usual - min(max(input.legsReadyIn, 0), usual)), need: max(usual, 1)))
    }

    /// "5 h 40 min", "45 min".
    public static func minutes(_ value: Double) -> String {
        value >= 60 ? TwinKnowledgeEngine.hours(value / 60) : tr("\(Int(value.rounded())) min")
    }
}
