import Foundation

/// A workout another app or device wrote to Apple Health (owner, 2026-11-20):
/// it counts as the day's training straight away, and the next time the
/// athlete opens the app they say how hard it was and what it trained.
///
/// Evidence (docs/WORKOUT-CHECK-RESEARCH.md):
/// - Session effort on Foster's CR-10 × minutes is the validated load
///   measure, in adolescents too; recalled up to 24 h later it stays valid
///   (Scantlebury 2018: r = 0.98), a recall after 72 h does not.
/// - Rating regions separately (differential RPE: legs vs upper body) adds
///   information (McLaren 2015, 2017), so it is offered, never required, on
///   three words instead of 0–10.
/// - Recovery by region and effort: hard sets cost 24–48 h, hard or
///   eccentric leg work up to 72 h (Morán-Navarro 2017).
public enum WorkoutTagging {
    /// What kind of workout Health says it was.
    public enum Kind: String, Codable, Sendable {
        case strength, cardio, sport, light
    }

    public static func kind(ofActivity activity: String) -> Kind {
        switch activity {
        case "Strength training", "Core", "HIIT", "Cross training": .strength
        case "Run", "Ride", "Swim", "Row", "Elliptical", "Stairs", "Jump rope", "Hike", "Cross-country ski", "Climb",
             "Cardio", "Track", "Water fitness", "Step", "Triathlon": .cardio
        case "Walk", "Yoga", "Pilates", "Mobility", "Golf", "Workout": .light
        default: .sport
        }
    }

    /// Whether it is the day's training: a short walk or a stretch isn't.
    public static func countsAsTraining(activity: String, minutes: Int, averageHeartRate: Double? = nil, age: Int = 16) -> Bool {
        minutes >= minimumMinutes(activity: activity, averageHeartRate: averageHeartRate, age: age)
    }

    /// The shortest workout of this kind that counts. "Workout" is Health's "Other": some watches save their gym,
    /// circuit or indoor modes as it, but a walk can be saved as it too (owner, 2026-12-01: "counting a 15 minute
    /// walk as a workout is not really good"). So "Other" counts from 15 min only when the heart rate shows real
    /// effort (average ≥ 60% of max, 208 − 0.7 × age); without that it needs 45 min, like a walk.
    public static func minimumMinutes(activity: String, averageHeartRate: Double? = nil, age: Int = 16) -> Int {
        if activity == "Workout", let rate = averageHeartRate, rate > 0, rate / (208 - 0.7 * Double(age)) >= 0.6 { return 15 }
        return kind(ofActivity: activity) == .light ? 45 : 15
    }

    /// What it probably trained, ticked before the athlete answers.
    public static func guessedRegions(activity: String) -> Set<GymRegion> {
        switch activity {
        case "Swim", "Row", "Cross-country ski", "Climb": [.upper, .lower]
        case "Core": [.core]
        default:
            switch kind(ofActivity: activity) {
            case .cardio, .sport: [.lower]
            case .strength, .light: []
            }
        }
    }

    /// Foster's CR-10 with its validated words (0–10; the gaps have none).
    public static let scale: [(value: Int, word: String?)] = [
        (0, "Rest"), (1, "Very, very easy"), (2, "Easy"), (3, "Moderate"), (4, "Somewhat hard"), (5, "Hard"),
        (6, nil), (7, "Very hard"), (8, nil), (9, nil), (10, "Maximal"),
    ]

    /// The nearest word at or below a rating ("Hard" for 6).
    public static func word(_ rating: Int) -> String {
        scale.filter { $0.value <= rating }.last { $0.word != nil }?.word ?? "Rest"
    }

    /// What a rating feels like, by the talk test (helps a teen pick a number).
    public static func feel(_ rating: Int) -> String {
        switch rating {
        case ...0: "No effort at all."
        case 1: "You barely felt it."
        case 2: "You could chat the whole time."
        case 3: "Breathing up, still talking easily."
        case 4: "Working, still talking in sentences."
        case 5, 6: "Talking only in short phrases."
        case 7, 8: "A few words at a time."
        case 9: "Close to your limit."
        default: "Nothing left at the end."
        }
    }

    /// An SF Symbol for the activity Health named.
    public static func symbol(forActivity activity: String) -> String {
        switch activity {
        case "Run": "figure.run"
        case "Ride": "figure.outdoor.cycle"
        case "Swim": "figure.pool.swim"
        case "Row": "figure.rower"
        case "Walk": "figure.walk"
        case "Hike": "figure.hiking"
        case "Yoga": "figure.yoga"
        case "Pilates", "Mobility": "figure.flexibility"
        case "HIIT": "figure.highintensity.intervaltraining"
        case "Core": "figure.core.training"
        case "Strength training", "Cross training": "figure.strengthtraining.traditional"
        case "Climb": "figure.climbing"
        case "Jump rope": "figure.jumprope"
        case "Elliptical": "figure.elliptical"
        case "Stairs": "figure.stair.stepper"
        default: "figure.mixed.cardio"
        }
    }

    /// For each region the answer trained: days from the workout's day until
    /// it's ready for hard work again (0 = ready the same day).
    public static func readyAfter(_ answer: Answer, minutes: Int) -> [(region: GymRegion, days: Int)] {
        let bands = effectiveBands(answer, minutes: minutes)
        return [GymRegion.lower, .upper, .core].compactMap { region in
            bands[region].map { (region, recoveryDays(region, after: $0)) }
        }
    }

    /// How hard one part of the body worked, in three words.
    public enum Band: String, Codable, Sendable, CaseIterable, Comparable {
        case light, solid, veryHard

        public var title: String {
            switch self {
            case .light: "Light"
            case .solid: "Solid"
            case .veryHard: "Very hard"
            }
        }

        public static func < (lhs: Band, rhs: Band) -> Bool { lhs.order < rhs.order }
        private var order: Int { Band.allCases.firstIndex(of: self) ?? 0 }

        var harder: Band { self == .light ? .solid : .veryHard }
        var easier: Band { self == .veryHard ? .solid : .light }
    }

    /// The band an overall rating stands for: 0–3 light, 4–6 solid, 7–10 very hard.
    public static func band(forRating rating: Int) -> Band {
        rating <= 3 ? .light : rating <= 6 ? .solid : .veryHard
    }

    /// The athlete's answer for one workout.
    public struct Answer: Codable, Sendable, Equatable {
        /// Overall effort, 0–10 (nil: skipped).
        public var rating: Int?
        /// Region → band (stored by raw values so the JSON stays a plain object).
        public var regions: [String: String]
        /// "Mostly running or cardio": legs, one band easier unless it was very hard.
        public var cardio: Bool
        /// "Anything hurt?" (nil: not asked or skipped).
        public var hurt: Bool?
        /// Exercises picked instead of (or as well as) regions.
        public var exercises: [String]
        /// What it was, when Health didn't say ("Run", "Strength training"); nil: as Health named it.
        public var activity: String? = nil
        /// Kilometres the athlete gave when the watch saved none.
        public var distanceKm: Double? = nil

        public init(rating: Int? = nil, regions: [GymRegion: Band] = [:], cardio: Bool = false, hurt: Bool? = nil,
                    exercises: [String] = []) {
            self.rating = rating
            self.regions = Dictionary(uniqueKeysWithValues: regions.map { ($0.key.rawValue, $0.value.rawValue) })
            self.cardio = cardio
            self.hurt = hurt
            self.exercises = exercises
        }

        public var bands: [GymRegion: Band] {
            Dictionary(uniqueKeysWithValues: regions.compactMap { key, value in
                GymRegion(rawValue: key).flatMap { region in Band(rawValue: value).map { (region, $0) } }
            })
        }
    }

    /// What the workout trained and how hard, as the athlete said it: their
    /// per-region words, cardio as legs one band easier unless very hard.
    /// (The body map reads this; recovery adds length and pain on top.)
    public static func trainedBands(_ answer: Answer) -> [GymRegion: Band] {
        let overall = answer.rating.map(band(forRating:)) ?? .solid
        var bands = answer.bands
        if answer.cardio, bands[.lower] == nil {
            bands[.lower] = (answer.rating ?? 0) >= 7 ? .veryHard : overall.easier
        }
        return bands
    }

    /// Before the athlete answers: the regions the activity usually trains,
    /// counted light (a run is legs, a swim upper body and legs). A gym
    /// session says nothing until they answer.
    public static func guessedAnswer(activity: String) -> Answer {
        let cardio = kind(ofActivity: activity) == .cardio
        let regions = guessedRegions(activity: activity).subtracting(cardio ? [.lower] : [])
        return Answer(rating: cardio ? 3 : nil, regions: Dictionary(uniqueKeysWithValues: regions.map { ($0, .light) }), cardio: cardio)
    }

    /// The sets a region-only answer stands for on the body map, per muscle
    /// group: an estimate, kept modest (a real gym session logs more).
    public static func bodyMapSets(_ band: Band) -> Int {
        switch band {
        case .light: 2
        case .solid: 3
        case .veryHard: 5
        }
    }

    /// The effort a band stands for on the 0–10 scale (its middle).
    public static func effort(of band: Band) -> Double {
        switch band {
        case .light: 3
        case .solid: 5
        case .veryHard: 8
        }
    }

    /// The bands the planner uses: the athlete's per-region words, otherwise
    /// the overall rating's band for every region they ticked; cardio means
    /// legs one band easier unless the whole thing was very hard; long
    /// sessions (over 90 min) and anything that hurt count one band harder.
    public static func effectiveBands(_ answer: Answer, minutes: Int) -> [GymRegion: Band] {
        var bands = trainedBands(answer)
        if minutes > 90 || answer.hurt == true {
            bands = bands.mapValues { $0.harder }
        }
        return bands
    }

    /// Days a region wants before its next hard session after this band
    /// (legs 24 / 48 / 72 h, upper body 24 / 48 / 48 h, core 0 / 24 / 48 h).
    public static func recoveryDays(_ region: GymRegion, after band: Band) -> Int {
        switch (region, band) {
        case (.lower, .light), (.upper, .light): 1
        case (.lower, .solid), (.upper, .solid), (.upper, .veryHard): 2
        case (.lower, .veryHard): 3
        case (.core, .light): 0
        case (.core, .solid): 1
        case (.core, .veryHard): 2
        }
    }

    // MARK: Effort from the heart-rate series (owner, 2026-12-02; docs/HEALTH-DATA-RESEARCH.md B)

    /// One heart-rate reading.
    public struct HeartSample: Sendable, Equatable {
        public var date: Date
        public var bpm: Double
        public init(date: Date, bpm: Double) {
            self.date = date
            self.bpm = bpm
        }
    }

    /// The heart rate minute by minute (each reading holds until the next one), or nil when the readings don't
    /// cover the workout: a gap of more than 2 minutes, or none near its start or end. A watch that saves only
    /// an average gives nil, and the average is used instead.
    public static func byMinute(_ samples: [HeartSample], start: Date, end: Date) -> [Double]? {
        let inside = samples.filter { $0.date >= start.addingTimeInterval(-60) && $0.date <= end && $0.bpm > 30 && $0.bpm < 240 }
            .sorted { $0.date < $1.date }
        let minutes = Int(end.timeIntervalSince(start) / 60)
        guard minutes >= 10, let first = inside.first, let last = inside.last,
              first.date.timeIntervalSince(start) <= 120, end.timeIntervalSince(last.date) <= 120 else { return nil }
        for (a, b) in zip(inside, inside.dropFirst()) where b.date.timeIntervalSince(a.date) > 120 { return nil }
        var sums = [Double](repeating: 0, count: minutes)
        var weights = [Double](repeating: 0, count: minutes)
        for (index, sample) in inside.enumerated() {
            let from = max(sample.date, start)
            let to = min(index + 1 < inside.count ? inside[index + 1].date : end, end)
            var t = from
            while t < to {
                let minute = Int(t.timeIntervalSince(start) / 60)
                guard minute < minutes else { break }
                let minuteEnd = start.addingTimeInterval(Double(minute + 1) * 60)
                let piece = min(to, minuteEnd).timeIntervalSince(t)
                sums[minute] += sample.bpm * piece
                weights[minute] += piece
                t = min(to, minuteEnd)
            }
        }
        guard !weights.contains(where: { $0 <= 0 }) else { return nil }
        return zip(sums, weights).map { $0 / $1 }
    }

    /// Effort 1–10 from time in heart-rate zones (Edwards' summated zones: 50–60 % of max = 1 … 90–100 % = 5,
    /// below 50 % = 0; the time-weighted mean zone × 2). Max = 208 − 0.7 × age, as everywhere in the app.
    /// Catches the sprints an average hides in a team session (Buchheit 2014). Nil under 10 minutes.
    public static func zoneEffort(_ byMinute: [Double], age: Int) -> Int? {
        guard byMinute.count >= 10 else { return nil }
        let maximum = 208 - 0.7 * Double(age)
        let zones = byMinute.map { bpm -> Double in
            switch bpm / maximum {
            case ..<0.5: 0
            case ..<0.6: 1
            case ..<0.7: 2
            case ..<0.8: 3
            case ..<0.9: 4
            default: 5
            }
        }
        let mean = zones.reduce(0, +) / Double(zones.count)
        return min(10, max(1, Int((mean * 2).rounded())))
    }

    /// The measured effort: time in zones when known, never below what the average heart rate says
    /// (personal data only ever adds load, never takes a caution away).
    public static func measuredEffort(zones: Int?, average: Int) -> Int { max(zones ?? 0, average) }

    /// Ask only on the day of the workout or the day after: a recall after
    /// 24 h is no longer trustworthy.
    public static func stillAskable(workoutEnd: Date, now: Date) -> Bool {
        now.timeIntervalSince(workoutEnd) <= 24 * 3600 && now >= workoutEnd
    }
}
