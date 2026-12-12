import Foundation

/// "What I know about you" (owner, 2026-11-27: the twin should be a great
/// feature with "more information and knowledge about him inside of it").
/// A portrait of the athlete from their own data, in short sentences grouped
/// by area, plus what the twin is still learning. Rules: `docs/TWIN-RESEARCH.md`
/// (T1–T15). In short:
/// - Nothing is said before its minimum data (T1); until then a line says
///   what's missing ("4 of 10 rated games"), never a direction.
/// - The athlete is compared only with their own usual (T2), on a short,
///   fixed list of factors (T4), with counts instead of statistics (T5).
/// - A pattern must hold now *and* before the last few cases (T6); otherwise
///   it is still "checking", with no direction given.
/// - "Goes with", never "causes" (T7). Pain that comes back is always "show
///   it to an athletic trainer, physio or doctor" (T9). Never a score.
/// Foundation only (harness); `TwinInputBuilder` gathers the data.
public struct KnowledgeInput: Sendable {
    public struct RatedGame: Sendable {
        public var date: Date
        /// The athlete's own 1 (poorly) … 5 (great), never the result (research §1).
        public var rating: Int
        public init(date: Date, rating: Int) { self.date = date; self.rating = rating }
    }

    public struct Pain: Sendable {
        public var date: Date
        public var areas: [String]
        public init(date: Date, areas: [String]) { self.date = date; self.areas = areas }
    }

    /// How hard one body region worked in a session (CR-10, from the workout check).
    public struct RegionEffort: Sendable {
        public var date: Date
        public var region: String
        public var effort: Int
        public init(date: Date, region: String, effort: Int) { self.date = date; self.region = region; self.effort = effort }
    }

    public var base: TwinInput
    public var ratedGames: [RatedGame]
    public var pains: [Pain]
    public var efforts: [RegionEffort]
    /// Days the athlete said were exams, travel or sick: left out of the
    /// sleep comparisons (they shorten sleep and lower practice alike).
    public var excludedDays: Set<Date>
    /// Resting heart rate per day from Apple Health (any watch or band).
    public var restingHeart: [HeartNight]
    /// Hours asleep Apple Health measured, by the morning (start of day): the
    /// usual sleep is known from Health's history, not only from check-ins.
    public var measuredSleep: [Date: Double] = [:]
    /// HRV per day and device from Apple Health.
    public var variability: [HeartNight] = []
    /// Two or more body signs this morning and the athlete's own energy under their usual on 3 of the last 5
    /// check-ins (`HeartSignals.flat`).
    public var bodyFlat = false
    /// When the athlete fell asleep, by the morning: minutes from that morning's midnight (negative = the evening
    /// before), from Apple Health's nights.
    public var bedtimes: [Date: Double] = [:]
    /// Steps per finished day from Apple Health.
    public var steps: [Date: Double] = [:]
    /// Runs, rides, swims… from Health, with what the device (or the athlete) said about them.
    public var cardio: [Cardio] = []
    /// Distances in miles (the athlete's kg / lb choice, `DistanceUnits`); stored values stay km.
    public var imperial = false

    public struct Cardio: Sendable, Equatable {
        public var date: Date
        public var activity: String
        public var minutes: Int
        public var km: Double?
        public var averageHeartRate: Double?
        /// The recording app or device: heart rates are compared one device with itself.
        public var source: String?
        public var seconds: Double?
        public init(date: Date, activity: String, minutes: Int, km: Double? = nil, averageHeartRate: Double? = nil,
                    source: String? = nil, seconds: Double? = nil) {
            self.date = date
            self.activity = activity
            self.minutes = minutes
            self.km = km
            self.averageHeartRate = averageHeartRate
            self.source = source
            self.seconds = seconds
        }
    }

    public init(base: TwinInput, ratedGames: [RatedGame] = [], pains: [Pain] = [], efforts: [RegionEffort] = [], excludedDays: Set<Date> = [],
                restingHeart: [HeartNight] = []) {
        self.base = base
        self.restingHeart = restingHeart
        self.ratedGames = ratedGames
        self.pains = pains
        self.efforts = efforts
        self.excludedDays = excludedDays
    }
}

public struct KnowledgeLine: Identifiable, Equatable, Sendable, Codable {
    public enum Area: String, CaseIterable, Sendable, Codable {
        case body, training, games, mind, habits

        public var title: String {
            switch self {
            case .body: "Your body"
            case .training: "Your training"
            case .games: "Your games"
            case .mind: "Your mind"
            case .habits: "Your habits"
            }
        }
    }

    /// Stable, so a correction ("That's not right") sticks to the same line.
    public var id: String
    public var area: Area
    /// The sentence: "You usually sleep about 7 h 40 min."
    public var text: String
    /// Where it comes from, in counts: "median of 26 nights".
    public var basis: String
    /// Show it to someone (pain that came back).
    public var safety: Bool = false
    /// The athlete's own data behind the sentence, for the evidence screen (twin rework, 2026-12-02): every point,
    /// or two groups side by side with their counts. Never on a pain line (its own safety path). Not stored.
    public var evidence: TwinEvidence?

    enum CodingKeys: String, CodingKey { case id, area, text, basis, safety }

    public init(id: String, area: Area, text: String, basis: String, safety: Bool = false, evidence: TwinEvidence? = nil) {
        self.id = id
        self.area = area
        self.text = text
        self.basis = basis
        self.safety = safety
        self.evidence = evidence
    }
}

/// Something the twin can't say yet, and what it needs (T1).
public struct LearningItem: Identifiable, Equatable, Sendable, Codable {
    public var id: String
    public var area: KnowledgeLine.Area
    /// "What your best games have in common"
    public var question: String
    public var have: Int
    public var need: Int
    /// "rated games"
    public var unit: String
    /// A pattern seen once, waiting for the next cases to agree (T6).
    public var checking: Bool = false

    public var progress: String {
        checking ? tr("Checking it against your next \(need - have) \(unit)") : tr("\(min(have, need)) of \(need) \(unit) so far")
    }
}

public struct TwinKnowledge: Equatable, Sendable {
    public var lines: [KnowledgeLine]
    public var learning: [LearningItem]
    /// Days the athlete's legs usually need after their hardest sessions,
    /// when that is longer than the planner assumes (T10: only ever longer).
    public var legRecoveryDays: Int?

    public func lines(in area: KnowledgeLine.Area) -> [KnowledgeLine] { lines.filter { $0.area == area } }
}

public enum TwinKnowledgeEngine {
    /// The planner assumes legs are ready again on day 3 (72 h, GymAdvisor).
    public static let defaultLegRecoveryDays = 3

    public static func build(_ input: KnowledgeInput, calendar: Calendar = .current) -> TwinKnowledge {
        var lines: [KnowledgeLine] = []
        var learning: [LearningItem] = []
        func add(_ result: Result) {
            switch result {
            case .line(let line): lines.append(line)
            case .learning(let item): learning.append(item)
            case .lines(let many): lines.append(contentsOf: many)
            case .none: break
            }
        }
        add(usualSleep(input, calendar: calendar))
        add(trainingRhythm(input, calendar: calendar))
        add(usualPractice(input, calendar: calendar))
        add(bestGames(input, calendar: calendar))
        let recovery = legRecovery(input, calendar: calendar)
        add(recovery.result)
        add(painReturns(input, calendar: calendar))
        add(flatDays(input))
        add(restingHeart(input, calendar: calendar))
        add(variability(input, calendar: calendar))
        add(sleepAndPractice(input, calendar: calendar))
        add(bedtime(input, calendar: calendar))
        add(activeDaysAndSleep(input, calendar: calendar))
        add(distances(input, calendar: calendar))
        add(easyRuns(input, calendar: calendar))
        return TwinKnowledge(lines: lines, learning: learning,
                             legRecoveryDays: recovery.days.flatMap { $0 > defaultLegRecoveryDays ? $0 : nil })
    }

    enum Result {
        case line(KnowledgeLine)
        case lines([KnowledgeLine])
        case learning(LearningItem)
        case none
    }

    // MARK: - Helpers

    static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let mid = sorted.count / 2
        return sorted.count % 2 == 0 ? (sorted[mid - 1] + sorted[mid]) / 2 : sorted[mid]
    }

    static func mean(_ values: [Double]) -> Double { values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count) }

    /// "7 h 40 min", "8 h".
    static func hours(_ value: Double) -> String {
        let minutes = Int((value * 60).rounded())
        let rounded = (minutes + 2) / 5 * 5
        return rounded % 60 == 0 ? "\(rounded / 60) h" : tr("\(rounded / 60) h \(rounded % 60) min")
    }

    static func dayKey(_ date: Date, _ calendar: Calendar) -> Date { calendar.startOfDay(for: date) }

    static func short(_ date: Date, _ calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    /// Sleep by the morning it was reported on.
    static func sleepByDay(_ input: KnowledgeInput, _ calendar: Calendar) -> [Date: Double] {
        var byDay: [Date: Double] = [:]
        for morning in input.base.mornings {
            if let sleep = morning.sleepHours, sleep > 0 { byDay[dayKey(morning.date, calendar)] = sleep }
        }
        // A measured night counts for more than a guess (owner, 2026-11-19).
        for (day, hours) in input.measuredSleep where hours > 0 { byDay[dayKey(day, calendar)] = hours }
        return byDay
    }

    // MARK: - Habits

    /// "You usually sleep about 7 h 40 min" — the median of the last 28 nights (T2).
    static func usualSleep(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let since = calendar.date(byAdding: .day, value: -28, to: input.base.now) ?? input.base.now
        // Check-ins and Apple Health's nights: with a watch the usual is known on day one.
        let recent = sleepByDay(input, calendar).filter { $0.key >= dayKey(since, calendar) && $0.key <= input.base.now }
        let nights = recent.map(\.value)
        let need = 7
        guard nights.count >= need, let usual = median(nights) else {
            return .learning(LearningItem(id: "habits.sleep", area: .habits, question: "How much you usually sleep",
                                          have: nights.count, need: need, unit: "nights"))
        }
        // "Short for you" needs the twin's real usual: 14 of the last 28 nights (as everywhere else).
        let marks = nights.count >= 14
        let points = recent.sorted { $0.key < $1.key }.map { TwinPoint(date: $0.key, value: $0.value, marked: marks && $0.value <= usual - 1) }
        return .line(KnowledgeLine(id: "habits.sleep", area: .habits, text: tr("You usually sleep about \(hours(usual))."),
                                   basis: tr("Middle value of your last \(nights.count) nights"),
                                   evidence: TwinEvidence(style: .bars, points: points, unit: "h",
                                                          caption: tr("Your last \(nights.count) nights · marked: an hour or more under your usual"))))
    }

    /// "You train about 3 times a week, plus 2 team practices" — last 4 weeks.
    static func trainingRhythm(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let now = input.base.now
        guard let since = calendar.date(byAdding: .day, value: -28, to: now) else { return .none }
        let first = (input.base.sessions + input.base.practices.map(\.date)).min()
        let daysKnown = first.map { calendar.dateComponents([.day], from: $0, to: now).day ?? 0 } ?? 0
        guard daysKnown >= 14 else {
            return .learning(LearningItem(id: "training.rhythm", area: .training, question: "Your usual training week",
                                          have: max(0, daysKnown), need: 14, unit: "days"))
        }
        let weeks = Double(min(daysKnown, 28)) / 7
        let sessionDays = Set(input.base.sessions.filter { $0 >= since }.map { dayKey($0, calendar) }).count
        let practiceDays = Set(input.base.practices.filter { $0.date >= since }.map { dayKey($0.date, calendar) }).count
        let perWeek = Int((Double(sessionDays) / weeks).rounded())
        let practices = Int((Double(practiceDays) / weeks).rounded())
        var text = perWeek == 0 ? "No workouts logged in the last few weeks" : tr("You train about \(perWeek) \(perWeek == 1 ? "time" : "times") a week")
        if practices > 0 { text += tr(", plus \(practices) team \(practices == 1 ? "practice" : "practices")") }
        return .line(KnowledgeLine(id: "training.rhythm", area: .training, text: text + ".",
                                   basis: tr("\(sessionDays) workout days and \(practiceDays) logged practices in the last \(Int(weeks.rounded())) weeks")))
    }

    /// "Your practices usually run about 1 h 30 min at 6 of 10 — hard.
    /// Tuesday's is usually the hardest." From practices the athlete rated in
    /// the evening (CR-10, Foster) — never a load figure or a ratio (A28).
    static func usualPractice(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let need = 6
        guard let since = calendar.date(byAdding: .day, value: -56, to: input.base.now) else { return .none }
        // By day: a practice rated tonight counts tonight, whatever its clock time.
        let rated = input.base.practices.filter { $0.date >= since && calendar.startOfDay(for: $0.date) <= input.base.now && $0.rpe != nil }
        // Only for athletes with team practice at all.
        guard !input.base.practices.isEmpty else { return .none }
        guard rated.count >= need else {
            return .learning(LearningItem(id: "training.practice", area: .training, question: "How hard your practices usually are",
                                          have: rated.count, need: need, unit: "rated practices"))
        }
        let efforts = rated.compactMap(\.rpe).map(Double.init)
        guard let effort = median(efforts) else { return .none }
        let level = Int(effort.rounded())
        var text = "Your practices usually run"
        let minutes = rated.compactMap(\.minutes).filter { $0 > 0 }.map(Double.init)
        if let usualMinutes = median(minutes) {
            text += usualMinutes < 60 ? tr(" about \(Int(usualMinutes.rounded())) min") : tr(" about \(hours(usualMinutes / 60))")
        }
        text += tr(" at \(level) of 10 — \(WorkoutTagging.word(level).lowercased()).")
        // One weekday clearly harder than every other (each seen at least twice).
        let byWeekday = Dictionary(grouping: rated) { calendar.component(.weekday, from: $0.date) }
            .filter { $0.value.count >= 2 }
            .compactMapValues { median($0.compactMap(\.rpe).map(Double.init)) }
        if byWeekday.count >= 2, let hardest = byWeekday.max(by: { $0.value < $1.value }),
           byWeekday.filter({ $0.key != hardest.key }).allSatisfy({ hardest.value - $0.value >= 2 }) {
            text += tr(" \(calendar.weekdaySymbols[hardest.key - 1])'s is usually the hardest.")
        }
        let points = rated.sorted { $0.date < $1.date }.compactMap { practice in practice.rpe.map { TwinPoint(date: practice.date, value: Double($0)) } }
        return .line(KnowledgeLine(id: "training.practice", area: .training, text: text,
                                   basis: tr("median of \(rated.count) practices you rated in the last 8 weeks"),
                                   evidence: TwinEvidence(style: .bars, points: points, unit: "/10", caption: "How hard each practice felt, 0–10")))
    }

    // MARK: - Games (research §1)

    struct GameFacts {
        var rating: Int
        var sleep: Double?
        var energy: Double?
        var soreness: Double?
        var stress: Double?
        var hardestPractice: Double?
        var heavyLegs: Bool
    }

    static func gameFacts(_ input: KnowledgeInput, calendar: Calendar) -> [GameFacts] {
        let sleep = sleepByDay(input, calendar)
        var morningByDay: [Date: TwinInput.Morning] = [:]
        for morning in input.base.mornings where !morning.assumed && morning.assumedItems.isEmpty { morningByDay[dayKey(morning.date, calendar)] = morning }
        return input.ratedGames.sorted { $0.date < $1.date }.map { game in
            let day = dayKey(game.date, calendar)
            let before = calendar.date(byAdding: .day, value: -1, to: day) ?? day
            let twoNights = [sleep[day], sleep[before]].compactMap { $0 }
            let morning = morningByDay[day]
            let windowStart = calendar.date(byAdding: .day, value: -2, to: day) ?? day
            let practice = input.base.practices.filter { $0.date >= windowStart && $0.date < day }.map { Double($0.hard) }.max()
            let legs = input.efforts.contains { $0.region == "legs" && $0.effort >= 7 && $0.date >= windowStart && $0.date < game.date }
            return GameFacts(rating: game.rating, sleep: twoNights.count == 2 ? mean(twoNights) : nil,
                             energy: morning.map { Double($0.energy) }, soreness: morning.map { Double($0.soreness) },
                             stress: morning.flatMap { $0.stress > 0 ? Double($0.stress) : nil },
                             hardestPractice: practice, heavyLegs: legs)
        }
    }

    struct Factor {
        let id: String
        let value: (GameFacts) -> Double?
        /// Smallest difference worth saying (sleep 30 min, scales 1 point).
        let minimum: Double
        /// The one direction looked for, declared in advance (T4): best games
        /// above (true) or below (false) the athlete's median. The other
        /// direction is never tested — and some (less sleep, harder practice,
        /// heavy legs before good games) would invite the wrong habit anyway.
        let bestHigher: Bool
        let say: (_ best: Double, _ others: Double, _ count: Int) -> String
    }

    /// Five factors, one direction each (T4; research §1).
    static let gameFactors: [Factor] = [
        Factor(id: "sleep", value: { $0.sleep }, minimum: 0.5, bestHigher: true) { best, others, count in
            tr("Your \(count) best-rated games so far all came after two nights of \(hours(best)) or more sleep. Your other games averaged \(hours(others)).")
        },
        Factor(id: "soreness", value: { $0.soreness }, minimum: 1, bestHigher: true) { _, _, count in
            tr("Your \(count) best-rated games came on mornings you felt more sore than on your other game days — some soreness doesn't decide your game.")
        },
        Factor(id: "stress", value: { $0.stress }, minimum: 1, bestHigher: true) { _, _, count in
            tr("Your \(count) best-rated games came on more nervous mornings than your other game days — nerves can go with playing well.")
        },
        Factor(id: "practice", value: { $0.hardestPractice }, minimum: 1, bestHigher: false) { _, _, count in
            tr("Your \(count) best-rated games all came after easier practices in the two days before.")
        },
        Factor(id: "legs", value: { $0.heavyLegs ? 1 : 0 }, minimum: 0.5, bestHigher: false) { _, _, count in
            tr("None of your \(count) best-rated games came within two days of a hard leg session.")
        }
    ]

    /// Who counts as "best": the top third by the athlete's own rating, never
    /// more than half the games; nil when ratings are too alike to tell.
    static func bestIndices(_ games: [GameFacts]) -> Set<Int>? {
        let ranked = games.indices.sorted { games[$0].rating > games[$1].rating }
        let target = max(3, games.count / 3)
        guard ranked.count >= target + 3 else { return nil }
        let cut = games[ranked[target - 1]].rating
        let withTies = ranked.filter { games[$0].rating >= cut }
        let strict = ranked.filter { games[$0].rating > cut }
        let chosen = withTies.count <= games.count / 2 ? withTies : strict
        return chosen.count >= 3 ? Set(chosen) : nil
    }

    /// The factors where every best game sits on its declared side of the
    /// athlete's own median, far enough from the others to matter.
    static func patterns(_ games: [GameFacts], best chosen: Set<Int>) -> [(factor: Factor, best: Double, others: Double, count: Int)] {
        let best = chosen.sorted().map { games[$0] }
        let others = games.indices.filter { !chosen.contains($0) }.map { games[$0] }
        var found: [(Factor, Double, Double, Int)] = []
        for factor in gameFactors {
            let all = games.compactMap(factor.value)
            let bestValues = best.compactMap(factor.value)
            let otherValues = others.compactMap(factor.value)
            guard bestValues.count == best.count, otherValues.count >= 3, let mid = median(all) else { continue }
            let bestMean = mean(bestValues), otherMean = mean(otherValues)
            let gap = factor.bestHigher ? bestMean - otherMean : otherMean - bestMean
            guard gap >= factor.minimum else { continue }
            let side = factor.bestHigher ? bestValues.allSatisfy({ $0 > mid }) : bestValues.allSatisfy({ $0 < mid })
            if side { found.append((factor, factor.bestHigher ? (bestValues.min() ?? bestMean) : (bestValues.max() ?? bestMean), otherMean, best.count)) }
        }
        return found
    }

    static func gameFactorUnit(_ id: String) -> String {
        switch id {
        case "sleep": "h"
        case "legs": ""
        default: "/5"
        }
    }

    static func gameFactorCaption(_ id: String) -> String {
        switch id {
        case "sleep": "Sleep over the two nights before each game"
        case "soreness": "How sore you felt on the morning of each game, 1–5"
        case "stress": "How nervous you felt on the morning of each game, 1–5"
        case "practice": "Your hardest practice in the two days before, 1–5"
        default: "A hard leg session in the two days before (1 = yes)"
        }
    }

    static let minimumRatedGames = 10
    /// A pattern must also have held before the last this-many games (T6).
    static let replicationGames = 3

    static func bestGames(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let games = gameFacts(input, calendar: calendar)
        let question = "What your best games have in common"
        guard games.count >= minimumRatedGames else {
            return .learning(LearningItem(id: "games.best", area: .games, question: question,
                                          have: games.count, need: minimumRatedGames, unit: "rated games"))
        }
        guard let best = bestIndices(games) else {
            // Every game rated about the same: nothing can stand out.
            return .learning(LearningItem(id: "games.best", area: .games, question: question + " (your ratings are very alike so far)",
                                          have: games.count, need: games.count + replicationGames, unit: "rated games", checking: true))
        }
        let now = patterns(games, best: best)
        let earlierGames = Array(games.dropLast(replicationGames))
        let earlier = earlierGames.count >= minimumRatedGames ? bestIndices(earlierGames).map { patterns(earlierGames, best: $0) } ?? [] : []
        // New evidence, not the same games again (T6): one of the newest
        // games must itself be a best game that agrees.
        let newestBest = best.contains { $0 >= games.count - replicationGames }
        let held = newestBest ? now.filter { pattern in earlier.contains { $0.factor.id == pattern.factor.id } } : []
        if held.isEmpty {
            // Something showed up once, or nothing yet: no direction either way.
            return .learning(LearningItem(id: "games.best", area: .games, question: question,
                                          have: games.count, need: games.count + replicationGames,
                                          unit: "rated games", checking: true))
        }
        let bestGames = best.sorted().map { games[$0] }
        let otherGames = games.indices.filter { !best.contains($0) }.map { games[$0] }
        return .lines(held.prefix(2).map { pattern in
            let factor = pattern.factor
            let groups = [TwinEvidenceGroup(label: "your best-rated games", values: bestGames.compactMap(factor.value)),
                          TwinEvidenceGroup(label: "your other games", values: otherGames.compactMap(factor.value))]
            return KnowledgeLine(id: "games.best.\(factor.id)", area: .games,
                                 text: factor.say(pattern.best, pattern.others, pattern.count),
                                 basis: tr("Your \(games.count) rated games; it held again in your newest ones. It goes with playing well — it doesn't decide it."),
                                 evidence: TwinEvidence(style: .bars, points: [], unit: gameFactorUnit(factor.id),
                                                        caption: gameFactorCaption(factor.id), groups: groups))
        })
    }

    // MARK: - Body (research §2, §4)

    /// Days until the athlete's soreness is back to their usual after a hard
    /// leg session (effort ≥ 7). Needs 4 such sessions with answers after.
    static func legRecovery(_ input: KnowledgeInput, calendar: Calendar) -> (result: Result, days: Int?) {
        var soreness: [Date: Int] = [:]
        let answered = input.base.mornings.filter { !$0.assumed && !$0.assumedItems.contains("soreness") }
        for morning in answered { soreness[dayKey(morning.date, calendar)] = morning.soreness }
        guard let usual = median(answered.sorted { $0.date < $1.date }.suffix(28).map { Double($0.soreness) }) else {
            return (.learning(LearningItem(id: "body.legs", area: .body, question: "How long your legs take to recover",
                                           have: 0, need: 4, unit: "hard leg sessions")), nil)
        }
        let hard = input.efforts.filter { $0.region == "legs" && $0.effort >= 7 }.sorted { $0.date < $1.date }
        var episodes: [Int] = []
        var episodeDays: [Date] = []
        var lastDay: Date?
        let hardDays = Set(hard.map { dayKey($0.date, calendar) })
        let gameDays = Set(input.base.games.map { dayKey($0, calendar) })
        for effort in hard {
            let day = dayKey(effort.date, calendar)
            if let lastDay, day == lastDay { continue }
            lastDay = day
            let window = (1...4).compactMap { calendar.date(byAdding: .day, value: $0, to: day) }
            // Another hard leg session or a game in the window: that soreness
            // isn't this session's, so the episode says nothing.
            guard window.count == 4, !window.contains(where: { hardDays.contains($0) || gameDays.contains($0) }) else { continue }
            let after = window.map { soreness[$0] }
            guard after.prefix(3).compactMap({ $0 }).count >= 2 else { continue }
            // The first answered day soreness is back at or below usual. Still
            // above on day 4 = "5 or later"; never answered as back = unknown.
            if let back = after.enumerated().first(where: { $0.element.map { Double($0) <= usual } ?? false }) {
                episodes.append(back.offset + 1)
                episodeDays.append(day)
            } else if let fourth = after[3], Double(fourth) > usual {
                episodes.append(5)
                episodeDays.append(day)
            }
        }
        guard episodes.count >= 4, let personal = median(episodes.map(Double.init)) else {
            return (.learning(LearningItem(id: "body.legs", area: .body, question: "How long your legs take to recover",
                                           have: episodes.count, need: 4, unit: "hard leg sessions with check-ins after")), nil)
        }
        let days = Int(personal.rounded(.up))
        let recent = episodes.suffix(4)
        // A direction only when at least 3 of the last 4 point the same way.
        let longer = days > defaultLegRecoveryDays && recent.filter { $0 >= defaultLegRecoveryDays + 1 }.count >= 3
        let shorter = days < defaultLegRecoveryDays && recent.filter { $0 <= defaultLegRecoveryDays - 1 }.count >= 3
        let agree = episodes.filter { longer ? $0 >= days : $0 <= days }.count
        let legEvidence = TwinEvidence(style: .bars, points: zip(episodeDays, episodes).map { TwinPoint(date: $0, value: Double($1)) },
                                       unit: "days", caption: "Days until your legs felt normal again after each hard leg session")
        guard longer || shorter else {
            return (.line(KnowledgeLine(id: "body.legs", area: .body,
                                        text: tr("After your hardest leg days your legs usually feel normal again by day \(defaultLegRecoveryDays) — what your plan expects."),
                                        basis: tr("\(episodes.count) hard leg sessions with check-ins after"), evidence: legEvidence)), defaultLegRecoveryDays)
        }
        let text = longer
            ? tr("After your hardest leg days your legs usually feel normal again on day \(min(days, 5))\(days >= 5 ? " or later" : ""), not day \(defaultLegRecoveryDays) (\(agree) of \(episodes.count) times). Your plan gives them that extra day.")
            : tr("After your hardest leg days your legs usually feel normal again by day \(days) (\(agree) of \(episodes.count) times). Your plan still keeps \(defaultLegRecoveryDays) days between heavy leg sessions.")
        return (.line(KnowledgeLine(id: "body.legs", area: .body, text: text,
                                    basis: tr("\(episodes.count) hard leg sessions and your soreness answers on the days after"),
                                    evidence: legEvidence)), longer ? days : nil)
    }

    /// The athlete's usual resting heart rate and how it moved over two months
    /// (research §3, T2, T7): their own numbers only, never a norm or a verdict.
    static func restingHeart(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard !input.restingHeart.isEmpty else { return .none }  // No watch or band: nothing to learn here.
        let heart = HeartSignals.knowledge(input.restingHeart, now: input.base.now, calendar: calendar)
        guard let usual = heart.usual else {
            return .learning(LearningItem(id: "body.heart", area: .body, question: "Your usual resting heart rate",
                                          have: heart.nights, need: HeartSignals.minimumNights, unit: "nights from your watch"))
        }
        var text = tr("Your usual resting heart rate is about \(Int(usual.rounded())) beats a minute.")
        if let was = heart.was {
            text += was > usual
                ? tr(" It has come down from about \(Int(was.rounded())) two months ago — that often goes with getting fitter.")
                : tr(" It's up from about \(Int(was.rounded())) two months ago. That can go with hard training, short sleep, stress or being run down.")
        }
        return .line(KnowledgeLine(id: "body.heart", area: .body, text: text,
                                   basis: tr("Middle value of your last \(heart.nights) nights from Apple Health. Compared only with you."),
                                   evidence: heartEvidence(input.restingHeart, now: input.base.now, unit: "bpm",
                                                           caption: "Your resting heart rate, one watch, last 8 weeks", calendar: calendar)))
    }

    /// Flat days with the body agreeing (research F, owner OK 2026-12-02): said once while it lasts; only ever
    /// suggests easier days, never a label or a diagnosis.
    static func flatDays(_ input: KnowledgeInput) -> Result {
        guard input.bodyFlat else { return .none }
        return .line(KnowledgeLine(id: "body.flat", area: .body,
                                   text: "The last few days you've felt flatter than usual, and your body signs agree. An easier few days may help. If it keeps going, talk to your athletic trainer or a doctor.",
                                   basis: "Your energy answers and your watch's readings, compared only with you"))
    }

    /// The athlete's usual HRV on their watch and how it moved over two months (research E): their own number,
    /// never good or bad (T14), one device only.
    static func variability(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard !input.variability.isEmpty else { return .none }
        let hrv = HeartSignals.variabilityKnowledge(input.variability, now: input.base.now, calendar: calendar)
        guard let usual = hrv.usual else {
            return .learning(LearningItem(id: "body.hrv", area: .body, question: "Your usual heart rate variability",
                                          have: hrv.days, need: HeartSignals.minimumNights, unit: "days from your watch"))
        }
        var text = tr("Your usual heart rate variability on this watch is about \(Int(usual.rounded())) ms.")
        if let was = hrv.was {
            text += usual > was
                ? tr(" It's up from about \(Int(was.rounded())) two months ago — that often goes with getting fitter or sleeping better.")
                : tr(" It's down from about \(Int(was.rounded())) two months ago. That can go with hard training, short sleep, stress or being run down.")
        }
        return .line(KnowledgeLine(id: "body.hrv", area: .body, text: text,
                                   basis: tr("Middle value of your last \(hrv.days) days from Apple Health, one watch. Compared only with you."),
                                   evidence: heartEvidence(input.variability, now: input.base.now, unit: "ms",
                                                           caption: "Your heart rate variability, one watch, last 8 weeks", calendar: calendar)))
    }

    /// The last 8 weeks of one device (the one the twin reads), oldest first.
    static func heartEvidence(_ nights: [HeartNight], now: Date, unit: String, caption: String, calendar: Calendar) -> TwinEvidence {
        let since = calendar.date(byAdding: .day, value: -56, to: now) ?? now
        let points = HeartSignals.oneSource(nights, now: now, calendar: calendar)
            .filter { $0.date >= since && $0.date <= now }
            .sorted { $0.date < $1.date }
            .map { TwinPoint(date: $0.date, value: $0.value) }
        return TwinEvidence(style: .lines, points: points, unit: unit, caption: caption)
    }

    // MARK: Step 3 (owner, 2026-12-02, docs/HEALTH-DATA-RESEARCH.md G–I)

    /// When the athlete usually falls asleep and how steady it is (G): 10 of the last 14 nights. A plain time
    /// and minutes, never an index or a score; the Campus lesson on consistency goes deeper.
    static func bedtime(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard !input.bedtimes.isEmpty else { return .none }  // No watch at night: nothing to learn here.
        let since = dayKey(calendar.date(byAdding: .day, value: -13, to: input.base.now) ?? input.base.now, calendar)
        let recentNights = input.bedtimes.filter { $0.key >= since && $0.key <= input.base.now }.sorted { $0.key < $1.key }
        let recent = recentNights.map(\.value)
        let need = 10
        guard recent.count >= need, let usual = median(recent) else {
            return .learning(LearningItem(id: "habits.bedtime", area: .habits, question: "When you usually fall asleep",
                                          have: recent.count, need: need, unit: "nights from your watch"))
        }
        let within = recent.filter { abs($0 - usual) <= 30 }.count
        let spread = median(recent.map { abs($0 - usual) }) ?? 0
        let minutes = Int((spread / 5).rounded()) * 5
        let around = tr("You usually fall asleep around \(SleepSchedule.clock(usual))")
        let text = 3 * within >= 2 * recent.count
            ? tr("\(around), most nights within half an hour of that.")
            : tr("\(around); a usual night is about \(minutes) minutes either side of that.")
        return .line(KnowledgeLine(id: "habits.bedtime", area: .habits, text: text,
                                   basis: tr("Your last \(recent.count) nights from Apple Health"),
                                   evidence: TwinEvidence(style: .lines, points: recentNights.map { TwinPoint(date: $0.key, value: $0.value) },
                                                          unit: "clock", caption: "When you fell asleep, minutes from midnight")))
    }

    /// Active days and that night's sleep (I): days above vs below the athlete's own median steps, and when they
    /// fell asleep the night after. Needs 20 pairs in 8 weeks, 20+ minutes apart, the same way in the older and the
    /// newer half (T6). "Goes with", never a cause; steps are never training load.
    static func activeDaysAndSleep(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard !input.steps.isEmpty, !input.bedtimes.isEmpty,
              let since = calendar.date(byAdding: .day, value: -56, to: input.base.now) else { return .none }
        let pairs: [(day: Date, steps: Double, bed: Double)] = input.steps.compactMap { day, steps in
            guard day >= dayKey(since, calendar), let morning = calendar.date(byAdding: .day, value: 1, to: day),
                  let bed = input.bedtimes[dayKey(morning, calendar)] else { return nil }
            return (day, steps, bed)
        }.sorted { $0.day < $1.day }
        guard pairs.count >= 20, let middle = median(pairs.map(\.steps)) else { return .none }
        func difference(_ part: ArraySlice<(day: Date, steps: Double, bed: Double)>) -> Double? {
            let active = part.filter { $0.steps > middle }.map(\.bed)
            let quiet = part.filter { $0.steps <= middle }.map(\.bed)
            guard active.count >= 3, quiet.count >= 3, let a = median(active), let q = median(quiet) else { return nil }
            return q - a  // positive: earlier to sleep after active days
        }
        let half = pairs.count / 2
        guard let all = difference(pairs[...]), abs(all) >= 20,
              let older = difference(pairs[..<half]), let newer = difference(pairs[half...]),
              older.sign == all.sign, newer.sign == all.sign, abs(older) >= 10, abs(newer) >= 10 else { return .none }
        let minutes = Int((abs(all) / 5).rounded()) * 5
        let groups = [TwinEvidenceGroup(label: "after your more active days", values: pairs.filter { $0.steps > middle }.map(\.bed)),
                      TwinEvidenceGroup(label: "after your quieter days", values: pairs.filter { $0.steps <= middle }.map(\.bed))]
        let text = all > 0
            ? tr("On your more active days you usually fall asleep about \(minutes) minutes earlier.")
            : tr("On your more active days you usually fall asleep about \(minutes) minutes later.")
        return .line(KnowledgeLine(id: "habits.activeSleep", area: .habits, text: text,
                                   basis: tr("\(pairs.count) days of steps and the night after, from Apple Health. Goes with, not caused by."),
                                   evidence: TwinEvidence(style: .bars, points: [], unit: "clock", caption: "When you fell asleep, minutes from midnight",
                                                          groups: groups, halvesAgree: true)))
    }

    static func cardioWord(_ activity: String, _ count: Int) -> (doing: String, noun: String) {
        switch activity {
        case "Run", "Track": ("running", count == 1 ? "run" : "runs")
        case "Ride": ("riding", count == 1 ? "ride" : "rides")
        case "Swim": ("swimming", count == 1 ? "swim" : "swims")
        case "Row": ("rowing", count == 1 ? "row" : "rows")
        case "Hike": ("hiking", count == 1 ? "hike" : "hikes")
        default: (activity.lowercased(), count == 1 ? "session" : "sessions")
        }
    }

    /// The last four weeks in distance (H): per activity with 3+ sessions that have a distance. Information only.
    static func distances(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard let since = calendar.date(byAdding: .day, value: -28, to: input.base.now) else { return .none }
        let recent = input.cardio.filter { $0.date >= since && $0.date <= input.base.now && ($0.km ?? 0) > 0 }
        let parts: [String] = ["Run", "Ride", "Swim", "Row", "Hike"].compactMap { activity in
            let these = recent.filter { $0.activity == activity || (activity == "Run" && $0.activity == "Track") }
            guard these.count >= 3 else { return nil }
            let km = these.compactMap(\.km).reduce(0, +)
            let words = cardioWord(activity, these.count)
            let amount = DistanceUnits.amount(km: km, imperial: input.imperial)
            return tr("\(amount) \(words.doing) in \(these.count) \(words.noun)")
        }
        guard !parts.isEmpty else { return .none }
        let joined = parts.count == 1 ? parts[0] : parts.dropLast().joined(separator: ", ") + " and " + parts[parts.count - 1]
        let points = recent.sorted { $0.date < $1.date }.compactMap { session in
            session.km.map { TwinPoint(date: session.date, value: DistanceUnits.value(km: $0, imperial: input.imperial)) }
        }
        return .line(KnowledgeLine(id: "training.distance", area: .training, text: tr("In the last four weeks: \(joined)."),
                                   basis: "Workouts from Apple Health with a distance",
                                   evidence: TwinEvidence(style: .bars, points: points, unit: DistanceUnits.unit(imperial: input.imperial), caption: "Each session with a distance, last 4 weeks")))
    }

    /// Easy runs at the athlete's usual pace (H, Buchheit 2014: heart rate at a fixed pace is the steadiest marker):
    /// runs of 15+ min within 5 % of their usual pace (median of 12 weeks), median heart rate of the last 4 weeks vs
    /// 6–12 weeks ago (3+ runs each). Said only at a change of 3 % or more. Information only — it never moves the plan.
    static func easyRuns(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let now = input.base.now
        guard let twelve = calendar.date(byAdding: .day, value: -84, to: now),
              let four = calendar.date(byAdding: .day, value: -28, to: now),
              let six = calendar.date(byAdding: .day, value: -42, to: now) else { return .none }
        let all = input.cardio.filter { ($0.activity == "Run") && $0.date >= twelve && $0.date <= now && $0.minutes >= 15 }
        // One device compared with itself (a chest strap and a wrist read differently): the one with most runs.
        let sources = Dictionary(grouping: all.filter { $0.averageHeartRate != nil }, by: { $0.source ?? "" }).mapValues(\.count)
        let device = sources.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
        let runs = all.filter { ($0.source ?? "") == (device ?? "") }
            .compactMap { run -> (date: Date, pace: Double, heart: Double)? in
                guard let km = run.km, km > 0.5, let heart = run.averageHeartRate, heart > 0 else { return nil }
                return (run.date, (run.seconds.map { $0 / 60 } ?? Double(run.minutes)) / km, heart)
            }
        guard !runs.isEmpty else { return .none }  // Not a runner (or no heart rate): nothing to learn here.
        guard let pace = median(runs.map(\.pace)) else { return .none }
        let comparable = runs.filter { abs($0.pace - pace) <= 0.05 * pace }
        let recent = comparable.filter { $0.date >= four }.map(\.heart)
        let before = comparable.filter { $0.date < six }.map(\.heart)
        guard recent.count >= 3, before.count >= 3, let nowHeart = median(recent), let thenHeart = median(before) else {
            return .learning(LearningItem(id: "body.easyRuns", area: .body, question: "How your runs at your usual pace change",
                                          have: min(recent.count, 3) + min(before.count, 3), need: 6, unit: "runs at your usual pace"))
        }
        let change = (nowHeart - thenHeart) / thenHeart
        guard abs(change) >= 0.03 else { return .none }
        let beats = Int(abs(nowHeart - thenHeart).rounded())
        let text = change < 0
            ? tr("Your runs at your usual pace take about \(beats) fewer beats a minute than two months ago — that often goes with getting fitter.")
            : tr("Your runs at your usual pace take about \(beats) more beats a minute than two months ago. That can go with hard training, heat, short sleep or being run down.")
        let groups = [TwinEvidenceGroup(label: "last 4 weeks", values: recent), TwinEvidenceGroup(label: "6–12 weeks ago", values: before)]
        return .line(KnowledgeLine(id: "body.easyRuns", area: .body, text: text,
                                   basis: tr("\(recent.count + before.count) runs within 5 % of your usual pace, from Apple Health"),
                                   evidence: TwinEvidence(style: .bars, points: [], unit: "bpm", caption: "Average heart rate on runs at your usual pace",
                                                          groups: groups)))
    }

    /// Pain in the same area on two separate occasions within 8 weeks (T9).
    static func painReturns(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        guard let since = calendar.date(byAdding: .day, value: -56, to: input.base.now) else { return .none }
        var lines: [KnowledgeLine] = []
        let areas = Set(input.pains.flatMap(\.areas)).sorted()
        for area in areas {
            let days = input.pains.filter { $0.date >= since && $0.areas.contains(area) }.map { dayKey($0.date, calendar) }.sorted()
            // Separate occasions: at least 3 pain-free days between them.
            var occasions: [(start: Date, end: Date)] = []
            for day in days {
                if let current = occasions.last, let gap = calendar.dateComponents([.day], from: current.end, to: day).day, gap <= 3 {
                    occasions[occasions.count - 1].end = day
                } else {
                    occasions.append((day, day))
                }
            }
            let subject = painSubject(area)
            if occasions.count >= 2 {
                let dates = occasions.suffix(3).map { short($0.start, calendar) }
                let joined = dates.count == 2 ? tr("\(dates[0]) and \(dates[1])") : tr("\(dates[0]), \(dates[1]) and \(dates[2])")
                lines.append(KnowledgeLine(id: "body.pain.\(area)", area: .body,
                                           text: tr("\(subject) hurt again: \(joined). Pain that comes back is worth showing to an athletic trainer, physio or doctor."),
                                           basis: "Your check-ins in the last 8 weeks", safety: true))
            } else if let only = occasions.first, let span = calendar.dateComponents([.day], from: only.start, to: only.end).day, span >= 10 {
                // Pain that never really stopped is the same message, sooner.
                lines.append(KnowledgeLine(id: "body.pain.\(area)", area: .body,
                                           text: tr("\(subject) has hurt on and off since \(short(only.start, calendar)). Pain that lasts is worth showing to an athletic trainer, physio or doctor."),
                                           basis: "Your check-ins in the last 8 weeks", safety: true))
            }
        }
        return lines.isEmpty ? .none : .lines(lines)
    }

    /// "Your knee", "Your thigh or calf".
    static func painSubject(_ area: String) -> String {
        switch area {
        case "leg": "Your thigh or calf"
        case "arm": "Your arm or wrist"
        case "core": "Your stomach or side"
        case "hip": "Your hip or groin"
        case "ankle": "Your ankle or foot"
        case "other": "The spot you marked \"somewhere else\""
        default: tr("Your \(area)")
        }
    }

    // MARK: - Training (research §6)

    static func sleepAndPractice(_ input: KnowledgeInput, calendar: Calendar) -> Result {
        let sleep = sleepByDay(input, calendar)
        let excluded = Set(input.excludedDays.map { dayKey($0, calendar) })
        let pairs = input.base.practices.compactMap { practice -> (date: Date, sleep: Double, went: Double)? in
            let day = dayKey(practice.date, calendar)
            guard practice.went > 0, !excluded.contains(day), let slept = sleep[day] else { return nil }
            return (day, slept, Double(practice.went))
        }.sorted { $0.date < $1.date }
        guard let usual = median(pairs.map(\.sleep)) else {
            return .learning(LearningItem(id: "training.sleep", area: .training, question: "Whether short nights change your practices",
                                          have: 0, need: 20, unit: "practices with sleep logged"))
        }
        let isShort = { (value: Double) in value <= usual - 1 }
        let shortCount = pairs.filter { isShort($0.sleep) }.count
        guard pairs.count >= 20, shortCount >= 5 else {
            let have = pairs.count >= 20 ? shortCount : pairs.count
            return .learning(LearningItem(id: "training.sleep", area: .training, question: "Whether short nights change your practices",
                                          have: have, need: pairs.count >= 20 ? 5 : 20,
                                          unit: pairs.count >= 20 ? "short nights before a practice" : "practices with sleep logged"))
        }
        func gap(_ set: ArraySlice<(date: Date, sleep: Double, went: Double)>) -> Double? {
            let short = set.filter { isShort($0.sleep) }.map(\.went)
            let rest = set.filter { !isShort($0.sleep) }.map(\.went)
            guard !short.isEmpty, !rest.isEmpty else { return nil }
            return mean(short) - mean(rest)
        }
        // Replication (research §6): the same direction in each of the last
        // two 4-week halves, not just overall.
        let now = input.base.now
        let fourWeeksAgo = calendar.date(byAdding: .day, value: -28, to: now) ?? now
        let eightWeeksAgo = calendar.date(byAdding: .day, value: -56, to: now) ?? now
        let older = pairs.filter { $0.date >= eightWeeksAgo && $0.date < fourWeeksAgo }
        let newer = pairs.filter { $0.date >= fourWeeksAgo }
        let all = gap(pairs[...])
        let first = gap(older[...]), second = gap(newer[...])
        let usualWent = mean(pairs.filter { !isShort($0.sleep) }.map(\.went))
        let lower = pairs.filter { isShort($0.sleep) && $0.went < usualWent }.count
        if let all, let first, let second, all <= -0.5, first < 0, second < 0 {
            let step = all <= -1 ? "about a step" : "a little"
            let groups = [TwinEvidenceGroup(label: "after your usual nights", values: pairs.filter { !isShort($0.sleep) }.map(\.went)),
                          TwinEvidenceGroup(label: "after short nights", values: pairs.filter { isShort($0.sleep) }.map(\.went))]
            return .line(KnowledgeLine(id: "training.sleep", area: .training,
                                       text: tr("On days after short nights you rated practice \(step) lower (\(lower) of \(shortCount) times)."),
                                       basis: tr("\(pairs.count) practices; short = an hour under your usual \(hours(usual)). Exam, travel and sick days left out."),
                                       evidence: TwinEvidence(style: .bars, points: [], unit: "/5", caption: "How practice went, 1–5",
                                                              groups: groups, halvesAgree: true)))
        }
        // No difference yet is not "short sleep is fine" — it is "keep watching".
        // Different in the two halves, or the other way round: keep watching.
        return .learning(LearningItem(id: "training.sleep", area: .training, question: "Whether short nights change your practices",
                                      have: pairs.count, need: pairs.count + 8, unit: "practices", checking: true))
    }
}
