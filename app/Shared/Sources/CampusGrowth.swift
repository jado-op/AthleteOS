import Foundation

// V10 Campus "Keep growing" (owner's notebook, 2026-12-08): four sections — Nutrition, Recovery, Mental,
// Training — over the lesson topics; facts with numbers and their source on the lesson cards; lessons that
// link to each other across sections; and "Read recommended", picked from what the twin reads this morning.

/// One of the four sections. Every Campus topic belongs to exactly one.
public enum GrowArea: String, CaseIterable, Sendable, Hashable, Identifiable {
    case nutrition, recovery, mental, training

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .nutrition: "Nutrition"
        case .recovery: "Recovery"
        case .mental: "Mental"
        case .training: "Training"
        }
    }

    public var line: String {
        switch self {
        case .nutrition: "Fuel, supplements, alcohol and nicotine"
        case .recovery: "Sleep, HRV and your body's signals"
        case .mental: "Confidence, focus and pressure"
        case .training: "Strength, speed and your sport"
        }
    }

    public var symbol: String {
        switch self {
        case .nutrition: "fork.knife"
        case .recovery: "moon.zzz"
        case .mental: "brain.head.profile"
        case .training: "bolt"
        }
    }

    /// The topics in this section, in reading order.
    public var topicIDs: [String] {
        switch self {
        case .nutrition: ["nutrition", "supplements", "substances"]
        case .recovery: ["sleep", "body-signals", "digital"]
        case .mental: ["psychology", "long-term"]
        case .training: ["training-science", "injury-anatomy", "tactics"]
        }
    }

    public var topics: [CampusTopic] { topicIDs.compactMap { id in campusTopics.first { $0.id == id } } }
    public var lessons: [CampusLesson] { topics.flatMap(\.lessons) }

    public static func of(lesson id: String) -> GrowArea? {
        allCases.first { area in area.topics.contains { $0.lessons.contains { $0.id == id } } }
    }
}

/// A number worth seeing, with where it comes from. Shown big on the lesson's first card after the hook.
public struct CampusFact: Sendable, Hashable {
    public var value: String
    public var unit: String?
    public var label: String
    /// 0–1 when the number is a share (drawn as the dotted bar).
    public var share: Double?
    public var source: String
}

public enum CampusFacts {
    public static let byLesson: [String: CampusFact] = [
        "sub-alcohol": CampusFact(value: "4", unit: "×", label: "the chance of alcohol dependence for people who started drinking before 15, compared with 21 or later",
                                  source: "Grant & Dawson, Journal of Substance Abuse, 1997"),
        "sub-alcohol-recovery": CampusFact(value: "37", unit: "%", label: "less muscle rebuilding when alcohol replaced protein after hard training (24 % less even with protein)",
                                           share: 0.37, source: "Parr et al., PLoS One, 2014"),
        "sub-nicotine": CampusFact(value: "20", unit: "cigarettes", label: "about as much nicotine as one 5 % vape pod can hold",
                                   source: "US Centers for Disease Control and Prevention"),
        "sub-cannabis": CampusFact(value: "15", unit: "%", label: "average THC in seized US cannabis in 2018, up from about 4 % in 1995",
                                   share: 0.15, source: "ElSohly et al.; US National Institute on Drug Abuse"),
        "su-checklist": CampusFact(value: "14.8", unit: "%", label: "of 634 supplements bought in 13 countries contained steroids not on the label",
                                   share: 0.148, source: "Geyer et al., International Journal of Sports Medicine, 2004"),
        "sleep-power": CampusFact(value: "1.7", unit: "×", label: "the injury risk for teenage athletes who slept under 8 hours, compared with 8 or more",
                                  source: "Milewski et al., Journal of Pediatric Orthopaedics, 2014"),
        "bs-hrv": CampusFact(value: "7", unit: "days", label: "the rolling average sports scientists use to read HRV — single mornings are too noisy",
                             source: "Plews et al., Sports Medicine, 2013"),
        "bs-recovery-strain": CampusFact(value: "35", unit: "%", label: "of your Recovery comes from HRV against your own usual",
                                         share: 0.35, source: "How ATHLE works it out"),
        "bs-trends": CampusFact(value: "14", unit: "of 28 days", label: "ATHLE needs before it calls anything your usual",
                                share: 0.5, source: "How ATHLE works it out"),
    ]

    public static func fact(for lessonID: String) -> CampusFact? { byLesson[lessonID] }
}

/// Lessons that read well after each other — often across sections (sleep ↔ HRV ↔ alcohol).
public enum CampusLinks {
    static let explicit: [String: [String]] = [
        "sub-alcohol": ["sub-alcohol-recovery", "sub-saying-no"],
        "sub-alcohol-recovery": ["bs-hrv", "sleep-power"],
        "sub-nicotine": ["sub-saying-no", "su-risks"],
        "sub-cannabis": ["su-risks", "sub-saying-no"],
        "sub-saying-no": ["ps-self-talk", "sub-alcohol"],
        "su-checklist": ["su-evidence", "su-risks"],
        "su-what": ["su-checklist"],
        "su-creatine": ["su-checklist"],
        "bs-hrv": ["bs-trends", "sub-alcohol-recovery"],
        "bs-resting-hr": ["bs-hrv", "overtraining"],
        "bs-recovery-strain": ["bs-hrv", "rest-days"],
        "bs-trends": ["sc-reading-body", "bs-recovery-strain"],
        "sleep-power": ["bs-hrv", "sr-routine"],
        "sr-how-much": ["bs-trends"],
        "overtraining": ["bs-resting-hr", "bs-hrv"],
        "rest-days": ["bs-recovery-strain"],
        "sr-school-stress": ["bs-hrv"],
    ]

    /// Up to two lessons to read next: the hand-picked ones, then lessons sharing a situation tag in another
    /// section. Not-yet-learned first; never the lesson itself.
    public static func next(after id: String, learned: Set<String>) -> [CampusLesson] {
        var ids = explicit[id] ?? []
        if let tags = CampusLibrary.tags[id] {
            let home = GrowArea.of(lesson: id)
            let shared = CampusLibrary.tags.filter { $0.key != id && !$0.value.isDisjoint(with: tags) }.map(\.key).sorted()
            ids += shared.filter { GrowArea.of(lesson: $0) != home } + shared.filter { GrowArea.of(lesson: $0) == home }
        }
        var seen: Set<String> = [id]
        let lessons = ids.compactMap { id -> CampusLesson? in
            guard seen.insert(id).inserted else { return nil }
            return LessonPicker.lesson(id)?.lesson
        }
        let fresh = lessons.filter { !learned.contains($0.id) }
        return Array((fresh + lessons.filter { learned.contains($0.id) }).prefix(2))
    }
}

/// "Read recommended": the twin's own readings first (a short night for you, HRV under your usual, a raised
/// resting heart, low Recovery, a very hard day), then the day's situation (`LessonPicker`). A body reading
/// only picks a lesson not learned yet; pain always comes first.
public enum CampusRecommend {
    public struct Body: Sendable, Equatable {
        public var lastNight: Double?
        public var usualNight: Double?
        public var hrvLow: Bool
        public var restingRaised: Bool
        public var recoveryPercent: Int?
        public var strain: Double?

        public init(lastNight: Double? = nil, usualNight: Double? = nil, hrvLow: Bool = false, restingRaised: Bool = false,
                    recoveryPercent: Int? = nil, strain: Double? = nil) {
            self.lastNight = lastNight
            self.usualNight = usualNight
            self.hrvLow = hrvLow
            self.restingRaised = restingRaised
            self.recoveryPercent = recoveryPercent
            self.strain = strain
        }
    }

    public static func pick(body: Body, day: LessonPicker.Context) -> (id: String, reason: String)? {
        if day.pain { return LessonPicker.forToday(day) }
        func fresh(_ ids: [String], _ reason: String) -> (id: String, reason: String)? {
            ids.first { !day.learned.contains($0) && LessonPicker.lesson($0) != nil }.map { ($0, reason) }
        }
        if body.hrvLow, body.restingRaised,
           let pick = fresh(["bs-resting-hr", "bs-hrv", "overtraining"], "Your HRV is under your usual and your resting heart is up.") {
            return pick
        }
        if body.hrvLow, let pick = fresh(["bs-hrv", "bs-trends"], "Your HRV has been under your usual.") { return pick }
        if body.restingRaised, let pick = fresh(["bs-resting-hr"], "Your resting heart is higher than your usual.") { return pick }
        if let last = body.lastNight, let usual = body.usualNight, last <= usual - 1,
           let pick = fresh(["sleep-power", "sr-how-much", "sr-routine", "sr-consistency"],
                            "You slept \(BodyScores.hours(last)), an hour under your usual \(BodyScores.hours(usual)).") {
            return pick
        }
        if let percent = body.recoveryPercent, percent <= 33,
           let pick = fresh(["bs-recovery-strain", "rest-days"], "Your Recovery is \(percent) % this morning.") {
            return pick
        }
        if let strain = body.strain, strain >= 8,
           let pick = fresh(["sr-downshift", "ts-fatigue"], "A very hard day: Strain \(String(format: "%.1f", strain)).") {
            return pick
        }
        if let situation = LessonPicker.forToday(day) { return situation }
        if body.recoveryPercent != nil, let pick = fresh(["bs-recovery-strain"], "You have a Recovery score now: what's in it.") {
            return pick
        }
        return nil
    }
}
