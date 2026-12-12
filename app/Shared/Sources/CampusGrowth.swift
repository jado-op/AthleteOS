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
        // The three substance facts follow the full lessons' checked claims (2026-12-09).
        "sub-alcohol": CampusFact(value: "40", unit: "%+", label: "of adults who started drinking at 14 or younger became alcohol dependent — about 10 % of those who started at 20 or older",
                                  share: 0.4, source: "Grant & Dawson, Journal of Substance Abuse, 1997 (27,616 adults)"),
        "sub-alcohol-recovery": CampusFact(value: "37", unit: "%", label: "less muscle rebuilding when alcohol replaced protein after hard training (24 % less even with protein)",
                                           share: 0.37, source: "Parr et al., PLoS One, 2014"),
        "sub-nicotine": CampusFact(value: "60", unit: "of 95", label: "seventh-graders who had started smoking already showed a sign of nicotine dependence",
                                   share: 60.0 / 95.0, source: "DiFranza et al., Tobacco Control, 2000"),
        "sub-cannabis": CampusFact(value: "72", unit: "h", label: "without cannabis before young users' thinking no longer clearly differed from non-users' in 69 studies",
                                   source: "Scott et al., JAMA Psychiatry, 2018"),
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
        // Nutrition (research pass 2026-12-09; each checked against the abstract).
        "nu-hydration-check": CampusFact(value: "95", unit: "of 107", label: "young soccer players were already under-hydrated before a summer-camp practice",
                                         share: 95.0 / 107.0, source: "Arnaoutis et al., Int J Sport Nutr Exerc Metab, 2013"),
        "nu-electrolytes": CampusFact(value: "2", unit: "%", label: "of body weight lost as sweat is where the American College of Sports Medicine draws the line",
                                      source: "ACSM position stand: exercise and fluid replacement, 2007"),
        "nu-energy-availability": CampusFact(value: "44.7", unit: "%", label: "of 6,118 athletes in 46 studies had low energy availability — 49 % of the men",
                                             share: 0.447, source: "Gallant et al., Sports Medicine, 2025"),
        "nu-iron": CampusFact(value: "30.9", unit: "%", label: "of women's iron-store tests at one US college showed iron deficiency (men: 2.9 %)",
                              share: 0.309, source: "Parks et al., Medicine & Science in Sports & Exercise, 2017"),
        "nu-food-worries": CampusFact(value: "13.5", unit: "%", label: "of elite athletes had eating problems, against 4.6 % of non-athletes",
                                      share: 0.135, source: "Sundgot-Borgen & Torstveit, Clinical Journal of Sport Medicine, 2004"),
        "nu-timing": CampusFact(value: "10–30", unit: "%", label: "of children and teenagers in the US and Europe skip breakfast",
                                source: "Rampersaud et al., Journal of the American Dietetic Association, 2005"),
        "su-what": CampusFact(value: "40–100", unit: "%", label: "of athletes use supplements, depending on the sport, the level and what counts",
                              source: "Garthe & Maughan, Int J Sport Nutr Exerc Metab, 2018"),
        "su-evidence": CampusFact(value: "4", unit: "kinds", label: "caffeine, creatine, buffers and nitrate: the few the IOC says have good evidence — in adult elite athletes",
                                  source: "Maughan et al., IOC consensus statement, Br J Sports Med, 2018"),
        "su-risks": CampusFact(value: "38", unit: "%", label: "of 66 high-risk supplements bought online contained doping substances not on the label",
                               share: 0.38, source: "Duiven et al., Journal of Sports Science and Medicine, 2021"),
        "su-caffeine": CampusFact(value: "57", unit: "studies", label: "link energy drinks in young people with shorter, worse sleep — a link, not proof of cause",
                                  source: "Ajibo et al., Public Health, 2024"),
        "su-vitamins": CampusFact(value: "56", unit: "%", label: "of 2,313 athletes had too little vitamin D — more often in winter and spring, and indoors",
                                  share: 0.56, source: "Farrokhyar et al., Sports Medicine, 2015"),
        "sub-saying-no": CampusFact(value: "18.3", unit: "%", label: "of high-school team athletes vaped (only), against 13.4 % of students not on a team",
                                    share: 0.183, source: "Rapoport et al., Pediatrics, 2023"),
        // Recovery (research pass 2026-12-09).
        "sr-how-much": CampusFact(value: "72.7", unit: "%", label: "of US high-school students slept under 8 hours on school nights",
                                  share: 0.727, source: "Wheaton et al., CDC MMWR, 2018"),
        "sr-school-stress": CampusFact(value: "42.4", unit: "%", label: "of 628 college athletes slept poorly, and 51 % were very sleepy in the day",
                                       share: 0.424, source: "Mah et al., Sleep Health, 2018"),
        "dg-sleep": CampusFact(value: "2.17", unit: "×", label: "the odds of too little sleep for children and teens using a device at bedtime",
                               source: "Carter et al., JAMA Pediatrics, 2016"),
        "sr-naps": CampusFact(value: "30–60", unit: "min", label: "naps helped physical and mental performance most — with over an hour to wake up before the test",
                              source: "Mesas et al., British Journal of Sports Medicine, 2023"),
        "sr-travel": CampusFact(value: "1", unit: "day", label: "per time zone for the body clock to catch up flying east — about half a day flying west",
                                source: "Janse van Rensburg et al., consensus statement, Sports Medicine, 2021"),
        "sr-after-games": CampusFact(value: "72", unit: "h", label: "after a soccer match, soreness and muscle damage were still not fully back to normal",
                                     source: "Silva et al., Sports Medicine, 2018"),
        "rc-sleep-bank": CampusFact(value: "111", unit: "min", label: "more sleep a night for 5–7 weeks: faster sprints and about 9 % better shooting",
                                    source: "Mah et al., Sleep, 2011"),
        "rc-caffeine-sleep": CampusFact(value: "6", unit: "h", label: "before bed, caffeine still cut into sleep in a sleep-lab study",
                                        source: "Drake et al., Journal of Clinical Sleep Medicine, 2013"),
        "rc-cold-water": CampusFact(value: "17", unit: "%", label: "growth in fast-twitch muscle fibres — only in the group that skipped the ice bath after lifting",
                                    source: "Roberts et al., Journal of Physiology, 2015"),
        "rc-sick-return": CampusFact(value: "4.9", unit: "×", label: "as likely not to finish a race when running with a whole-body illness",
                                     source: "Gordon et al., SAFER study, British Journal of Sports Medicine, 2017"),
        // Mental (research pass 2026-12-09).
        "ps-goals": CampusFact(value: "27", unit: "studies", label: "process goals moved performance most, performance goals less, outcome goals barely at all",
                               source: "Williamson et al., Int Rev Sport Exerc Psychol, 2022"),
        "ps-self-talk": CampusFact(value: "32", unit: "studies", label: "self-talk training improved sport performance by a moderate amount — most for fine skills and new tasks",
                                   source: "Hatzigeorgiadis et al., Perspectives on Psychological Science, 2011"),
        "ps-imagery": CampusFact(value: "37", unit: "studies", label: "from 1995 to 2018 still found mental practice helps — a small but real effect",
                                 source: "Toth et al., Psychology of Sport and Exercise, 2020"),
        "ps-routines": CampusFact(value: "112", unit: "results", label: "pre-performance routines helped under pressure and without, whatever the age or level",
                                  source: "Rupprecht et al., Int Rev Sport Exerc Psychol, 2021"),
        "ps-identity": CampusFact(value: "26", unit: "%", label: "of former elite athletes reported anxiety or depression symptoms",
                                  share: 0.26, source: "Gouttebarge et al., British Journal of Sports Medicine, 2019"),
        "ps-mental-health": CampusFact(value: "34", unit: "%", label: "of elite athletes reported anxiety or depression symptoms",
                                       share: 0.34, source: "Gouttebarge et al., British Journal of Sports Medicine, 2019"),
        "ps-perfectionism": CampusFact(value: "43", unit: "studies", label: "high standards weren't linked to burnout; fear of mistakes and judgement was",
                                       source: "Hill & Curran, Personality and Social Psychology Review, 2016"),
        "ps-keep-it-fun": CampusFact(value: "8", unit: "%", label: "of 327 young athletes had dropped out a year later — enjoyment predicted who stayed",
                                     share: 0.08, source: "Gardner et al., Journal of Physical Activity and Health, 2017"),
        // Training (research pass 2026-12-09).
        "warm-up": CampusFact(value: "79", unit: "%", label: "of the performance measures studied improved after a proper warm-up",
                              share: 0.79, source: "Fradkin et al., Journal of Strength and Conditioning Research, 2010"),
        "landing": CampusFact(value: "2/3", unit: "fewer", label: "non-contact ACL tears in female athletes after landing and strength programmes — half fewer overall",
                              share: 0.67, source: "Webster & Hewett, Journal of Orthopaedic Research, 2018"),
        "ts-acceleration": CampusFact(value: "3.1", unit: "%", label: "faster sprints on average when squat strength went up — at every age studied",
                                      source: "Seitz et al., Sports Medicine, 2014"),
        "specialise": CampusFact(value: "1.81", unit: "×", label: "the overuse injuries in highly specialised young athletes, against those who mixed sports",
                                 source: "Bell et al., Pediatrics, 2018"),
        "am-mobility-stability": CampusFact(value: "0", unit: "effect", label: "stretching alone had on sports injuries across trials — strength training cut them to under a third",
                                            source: "Lauersen et al., British Journal of Sports Medicine, 2014"),
        "tr-prevention-programs": CampusFact(value: "51", unit: "%", label: "fewer hamstring injuries, at best, in programmes with Nordics — 8,459 athletes",
                                             share: 0.51, source: "van Dyk et al., British Journal of Sports Medicine, 2019"),
        "tr-growth-spurts": CampusFact(value: "9.8", unit: "%", label: "of 12- to 15-year-olds had Osgood–Schlatter, a painful bump below the kneecap",
                                       share: 0.098, source: "de Lucena et al., American Journal of Sports Medicine, 2011"),
        "tr-more-than-one-sport": CampusFact(value: "772", unit: "of 6,096", label: "world-class athletes: they played more sports as kids and specialised later",
                                             share: 772.0 / 6096.0, source: "Güllich et al., Perspectives on Psychological Science, 2022"),
        "tr-how-fitness-fades": CampusFact(value: "<1", unit: "%", label: "change in squat strength after 14 days without lifting",
                                           source: "Hortobágyi et al., Medicine & Science in Sports & Exercise, 1993"),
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
        "nu-hydration-check": ["nu-electrolytes", "hydration"],
        "nu-energy-availability": ["nu-food-worries", "bs-resting-hr"],
        "nu-iron": ["nu-energy-availability", "su-vitamins"],
        "nu-food-worries": ["nu-energy-availability", "ps-self-talk"],
        "rc-sleep-bank": ["sr-consistency", "bs-trends"],
        "rc-caffeine-sleep": ["su-caffeine", "dg-sleep"],
        "su-caffeine": ["rc-caffeine-sleep"],
        "rc-cold-water": ["sr-after-games", "ts-soreness"],
        "rc-sick-return": ["bs-resting-hr", "sleep-power"],
        "ps-nerves-excitement": ["pressure", "ps-routines"],
        "pressure": ["ps-nerves-excitement"],
        "ps-perfectionism": ["ps-goals", "ps-mental-health"],
        "ps-mental-health": ["ps-identity", "nu-food-worries"],
        "ps-keep-it-fun": ["ps-identity", "ps-motivation"],
        "tr-prevention-programs": ["landing", "warm-up"],
        "landing": ["tr-prevention-programs"],
        "tr-growth-spurts": ["nu-growth", "pain"],
        "tr-more-than-one-sport": ["specialise", "ps-keep-it-fun"],
        "specialise": ["tr-more-than-one-sport"],
        "tr-how-fitness-fades": ["rc-sick-return", "ts-in-season"],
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
                            tr("You slept \(BodyScores.hours(last)), an hour under your usual \(BodyScores.hours(usual)).")) {
            return pick
        }
        if let percent = body.recoveryPercent, percent <= 33,
           let pick = fresh(["bs-recovery-strain", "rest-days"], tr("Your Recovery is \(percent) % this morning.")) {
            return pick
        }
        if let strain = body.strain, strain >= 8,
           let pick = fresh(["sr-downshift", "ts-fatigue"], tr("A very hard day: Strain \(String(format: "%.1f", strain)).")) {
            return pick
        }
        if let situation = LessonPicker.forToday(day) { return situation }
        if body.recoveryPercent != nil, let pick = fresh(["bs-recovery-strain"], "You have a Recovery score now: what's in it.") {
            return pick
        }
        return nil
    }
}
