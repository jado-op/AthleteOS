import Foundation

/// Each sport in its own words (owner, 2026-12-01: "skiing can be dry land or on snow team practice. It's also not a
/// match but a race. Do that for every sport"). One place says, for every sport the app knows (and its formats):
/// - what a competition is called ("race", "meet", "match", "bout"…), its verb ("Did you race?") and its day;
/// - what training with the team is called ("practice", "training", "rehearsal") and which kinds it comes in — on snow
///   or dry land, in the pool or dry land, on the water or on the erg — and what each kind already trains;
/// - how a result is written down (a score, a time and place, judges' points, strokes…);
/// - what the position list is called ("Event group", "Discipline"…);
/// - whether it's a team sport (teammate questions, "Did you play?").
/// Foundation only, in the engine harness. Unknown sports fall back to plain team-sport words.
public struct SportLanguage: Sendable, Equatable {
    /// How a result is written down in the competitions hub.
    public enum Result: String, Sendable {
        /// Us vs them: "3–1".
        case score
        /// A time and a place: "11.84 s · 3rd".
        case time
        /// A place only (a regatta, a contest heat).
        case placing
        /// Judges' points: "38.45".
        case judged
        /// Won or lost, with the sets or bouts: "6–4 3–6 7–5".
        case bouts
        /// Strokes for the round: "74 (+2)".
        case strokes
        /// A total lifted, shot or knocked down: "185 kg", "582".
        case total
    }

    /// What a kind of practice already trains, so the plan around it knows.
    public enum Covers: String, Sendable {
        /// The sport itself (skills, tactics, play): the usual practice.
        case sport
        /// Dry land, off-ice, off-court fitness: strength and conditioning, without the sport's own impact.
        case dryLand
        /// Conditioning on a machine or the road (erg, indoor trainer): the engine, little impact.
        case conditioning
    }

    public struct PracticeKind: Sendable, Equatable, Hashable {
        /// Short, for a chip: "On snow", "Dry land".
        public let name: String
        /// In a sentence: "on-snow training", "dry land".
        public let noun: String
        public let covers: Covers

        public init(_ name: String, noun: String? = nil, covers: Covers = .sport) {
            self.name = name
            self.noun = noun ?? name.lowercased()
            self.covers = covers
        }
    }

    /// "race", "meet", "match", "game"…
    public let event: String
    public let events: String
    /// "Did you race?" / "Did you play?"
    public let verb: String
    /// "You raced yesterday."
    public let past: String
    /// "practice", "training", "rehearsal".
    public let practice: String
    /// The kinds of practice, the usual one first. One kind means nothing to pick.
    public let kinds: [PracticeKind]
    public let result: Result
    /// What the position list is called in this sport.
    public let positionLabel: String
    public let team: Bool

    public init(event: String, events: String? = nil, verb: String, past: String, practice: String = "practice",
                kinds: [PracticeKind]? = nil, result: Result, positionLabel: String = "Position", team: Bool) {
        self.event = event
        self.events = events ?? event + "s"
        self.verb = verb
        self.past = past
        self.practice = practice
        self.kinds = kinds ?? [PracticeKind("Team practice", noun: practice)]
        self.result = result
        self.positionLabel = positionLabel
        self.team = team
    }

    /// "Race", "Meet".
    public var Event: String { event.prefix(1).uppercased() + event.dropFirst() }
    public var Events: String { events.prefix(1).uppercased() + events.dropFirst() }
    /// "Race day".
    public var eventDay: String { tr("\(Event) day") }
    /// "Practice", "Training".
    public var Practice: String { practice.prefix(1).uppercased() + practice.dropFirst() }
    /// "Did you race?"
    public var didYou: String { tr("Did you \(verb)?") }
    /// "How did you race?" reads oddly; "How did the race go?" works for every sport.
    public var howDidItGo: String { tr("How did the \(event) go?") }
    /// More than one kind of practice to choose from.
    public var hasKinds: Bool { kinds.count > 1 }

    /// The kind with this name (nil: unknown, e.g. a sport changed since it was saved).
    public func kind(named name: String?) -> PracticeKind? {
        guard let name else { return nil }
        return kinds.first { $0.name == name }
    }

    /// Words an athlete uses for each kind (EN + DE), beyond its own name.
    static let kindWords: [String: [String]] = [
        "Dry land": ["dry land", "dryland", "dry-land", "trockentraining", "athletiktraining", "athletik"],
        "On snow": ["on snow", "on the snow", "on the hill", "schneetraining", "auf dem schnee", "auf schnee", "skitraining"],
        "Off-ice": ["off-ice", "off ice", "athletiktraining"],
        "On ice": ["on ice", "on the ice", "eistraining", "auf dem eis"],
        "Erg": ["erg", "ergo", "ergometer", "rowing machine", "ruderergometer"],
        "On the water": ["on the water", "in the boat", "auf dem wasser", "im boot"],
        "In the pool": ["in the pool", "pool", "becken", "schwimmhalle"],
        "Indoor trainer": ["indoor trainer", "turbo trainer", "zwift", "auf der rolle", "rollentraining"],
        "Off court": ["off court", "off-court"],
        "Off the horse": ["off the horse", "ohne pferd"],
        "Board & strength": ["hangboard", "fingerboard", "kraftraum"],
    ]

    /// The kind of practice a sentence names ("dry land was brutal"), for this sport; nil when it names none.
    public func kindMentioned(in text: String) -> PracticeKind? { kindsMentioned(in: text).first }

    /// Every kind a message names, in the sport's order.
    public func kindsMentioned(in text: String) -> [PracticeKind] {
        guard hasKinds else { return [] }
        let lower = " " + text.lowercased() + " "
        func says(_ phrase: String) -> Bool {
            // Whole words only: "erg" must not match "energy".
            lower.range(of: "(?<![a-zäöüß])\(NSRegularExpression.escapedPattern(for: phrase))(?![a-zäöüß])", options: .regularExpression) != nil
        }
        return kinds.filter { kind in
            says(kind.name.lowercased()) || (Self.kindWords[kind.name] ?? []).contains(where: says)
        }
    }

    // MARK: Every sport

    /// The words for a sport (and its format, where that changes them).
    public static func of(_ sportSlug: String?, format: String? = nil) -> SportLanguage {
        if let format, let slug = sportSlug, let byFormat = formats["\(slug)/\(format)"] { return byFormat }
        return sportSlug.flatMap { table[$0] } ?? teamGame
    }

    private static func dry(_ name: String = "Dry land", noun: String? = nil) -> PracticeKind {
        PracticeKind(name, noun: noun ?? name.lowercased(), covers: .dryLand)
    }

    static let teamGame = SportLanguage(event: "game", verb: "play", past: "played", result: .score, team: true)
    private static let teamMatch = SportLanguage(event: "match", events: "matches", verb: "play", past: "played", result: .score, team: true)
    private static let racket = SportLanguage(event: "match", events: "matches", verb: "play", past: "played",
                                              kinds: [PracticeKind("On court", noun: "practice"), dry("Off court", noun: "off-court fitness")],
                                              result: .bouts, team: false)
    private static let performance = SportLanguage(event: "competition", verb: "perform", past: "performed", result: .judged, team: true)

    static let table: [String: SportLanguage] = [
        // Field and court team sports: a game, a score, team practice.
        "soccer": teamGame,
        "football": teamGame,
        "flag-football": teamGame,
        "lacrosse": teamGame,
        "field-hockey": teamGame,
        "ultimate": teamGame,
        "unified-sports": teamGame,
        "basketball": teamGame,
        "team-handball": teamGame,
        "netball": teamGame,
        "goalball": teamGame,
        "spikeball": teamGame,
        "baseball": teamGame,
        "softball": teamGame,
        "rugby": teamMatch,
        "volleyball": teamMatch,
        "ice-hockey": SportLanguage(event: "game", verb: "play", past: "played",
                                    kinds: [PracticeKind("On ice", noun: "practice"), dry("Off-ice", noun: "off-ice training")],
                                    result: .score, team: true),
        "water-polo": SportLanguage(event: "game", verb: "play", past: "played",
                                    kinds: [PracticeKind("In the pool", noun: "practice"), dry()], result: .score, team: true),
        // Racket sports: a match, sets.
        "tennis": racket,
        "badminton": racket,
        "table-tennis": racket,
        "squash": racket,
        "pickleball": racket,
        "racquetball": racket,
        // Endurance: a race, a time and a place.
        "cross-country": SportLanguage(event: "race", verb: "race", past: "raced", result: .time, team: false),
        "swimming-diving": SportLanguage(event: "race", verb: "race", past: "raced",
                                         kinds: [PracticeKind("In the pool", noun: "swim practice"), dry()],
                                         result: .time, positionLabel: "Event", team: false),
        "rowing": SportLanguage(event: "race", verb: "race", past: "raced",
                                kinds: [PracticeKind("On the water", noun: "on-water practice"),
                                        PracticeKind("Erg", noun: "erg session", covers: .conditioning), dry()],
                                result: .time, positionLabel: "Seat", team: true),
        "cycling": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                                 kinds: [PracticeKind("On the road", noun: "ride"),
                                         PracticeKind("Indoor trainer", noun: "indoor ride", covers: .conditioning)],
                                 result: .time, team: false),
        "mountain-biking": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                                         kinds: [PracticeKind("On the trail", noun: "trail ride"),
                                                 PracticeKind("Indoor trainer", noun: "indoor ride", covers: .conditioning)],
                                         result: .time, team: false),
        "triathlon": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                                   kinds: [PracticeKind("Swim", noun: "swim"), PracticeKind("Bike", noun: "ride"),
                                           PracticeKind("Run", noun: "run"), PracticeKind("Brick", noun: "brick session")],
                                   result: .time, team: false),
        "orienteering": SportLanguage(event: "race", verb: "race", past: "raced", result: .time, team: false),
        "sailing": SportLanguage(event: "regatta", verb: "race", past: "raced",
                                 kinds: [PracticeKind("On the water", noun: "on-water practice"), dry()], result: .placing, team: false),
        // Track and field: a meet, a time or a mark, event groups.
        "track-and-field": SportLanguage(event: "meet", verb: "compete", past: "competed", result: .time,
                                         positionLabel: "Event group", team: false),
        "indoor-track-and-field": SportLanguage(event: "meet", verb: "compete", past: "competed", result: .time,
                                                positionLabel: "Event group", team: false),
        // Combat sports: a match (fencers fence bouts at a tournament), won or lost.
        "wrestling": SportLanguage(event: "match", events: "matches", verb: "wrestle", past: "wrestled",
                                   kinds: [PracticeKind("On the mat", noun: "practice")], result: .bouts,
                                   positionLabel: "Weight class", team: false),
        "judo": SportLanguage(event: "tournament", verb: "compete", past: "competed", result: .bouts,
                              positionLabel: "Weight class", team: false),
        "fencing": SportLanguage(event: "tournament", verb: "fence", past: "fenced", result: .bouts, positionLabel: "Weapon", team: false),
        // Judged sports: a competition or meet, judges' points.
        "gymnastics": SportLanguage(event: "meet", verb: "compete", past: "competed", result: .judged, team: false),
        "competitive-spirit": performance,
        "competitive-dance": performance,
        "step-team": performance,
        "color-guard": performance,
        "marching-band-athletics": SportLanguage(event: "competition", verb: "perform", past: "performed", practice: "rehearsal",
                                                 kinds: [PracticeKind("Rehearsal", noun: "rehearsal")], result: .judged, team: true),
        "equestrian": SportLanguage(event: "show", verb: "ride", past: "rode", practice: "training",
                                    kinds: [PracticeKind("Riding", noun: "riding"), dry("Off the horse", noun: "off-the-horse fitness")],
                                    result: .judged, team: false),
        // Precision sports: a round or a match, strokes or a total.
        "golf": SportLanguage(event: "round", verb: "play", past: "played",
                              kinds: [PracticeKind("Range", noun: "range practice"), PracticeKind("On the course", noun: "course play")],
                              result: .strokes, team: false),
        "disc-golf": SportLanguage(event: "round", verb: "play", past: "played", result: .strokes, team: false),
        "bowling": SportLanguage(event: "match", events: "matches", verb: "bowl", past: "bowled", result: .total, team: true),
        "rifle": SportLanguage(event: "match", events: "matches", verb: "shoot", past: "shot", result: .total, team: false),
        "archery": SportLanguage(event: "tournament", verb: "shoot", past: "shot", result: .total, team: false),
        "boccia": SportLanguage(event: "match", events: "matches", verb: "play", past: "played", result: .bouts, team: false),
        // Strength sports: a meet, a total.
        "weightlifting": SportLanguage(event: "meet", verb: "lift", past: "lifted", practice: "training",
                                       kinds: [PracticeKind("Lifting", noun: "training")], result: .total,
                                       positionLabel: "Weight class", team: false),
        "powerlifting": SportLanguage(event: "meet", verb: "lift", past: "lifted", practice: "training",
                                      kinds: [PracticeKind("Lifting", noun: "training")], result: .total,
                                      positionLabel: "Weight class", team: false),
        "crossfit-style-conditioning": SportLanguage(event: "competition", verb: "compete", past: "competed", practice: "training",
                                                     kinds: [PracticeKind("Training", noun: "training")], result: .placing, team: false),
        "esports-physical-conditioning": SportLanguage(event: "match", events: "matches", verb: "play", past: "played",
                                                       result: .bouts, team: true),
        // Snow, board and wheels: a race or a contest — and on-snow vs dry-land training.
        "skiing": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                                kinds: [PracticeKind("On snow", noun: "on-snow training"), dry()], result: .time,
                                positionLabel: "Discipline", team: false),
        "snowboarding": SportLanguage(event: "competition", verb: "compete", past: "competed", practice: "training",
                                      kinds: [PracticeKind("On snow", noun: "on-snow training"), dry()], result: .judged,
                                      positionLabel: "Discipline", team: false),
        "surfing": SportLanguage(event: "contest", verb: "surf", past: "surfed", practice: "training",
                                 kinds: [PracticeKind("In the water", noun: "surfing"), dry()], result: .judged, team: false),
        "skateboarding": SportLanguage(event: "contest", verb: "skate", past: "skated", practice: "session",
                                       kinds: [PracticeKind("Session", noun: "session")], result: .judged, team: false),
        "bmx": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                             kinds: [PracticeKind("On the track", noun: "track session"), dry()], result: .placing, team: false),
        "climbing": SportLanguage(event: "competition", verb: "climb", past: "climbed", practice: "training",
                                  kinds: [PracticeKind("On the wall", noun: "climbing"), dry("Board & strength", noun: "board and strength training")],
                                  result: .placing, team: false),
    ]

    /// Formats that change the words: beach volleyball is played in pairs; a unified team's sport decides.
    static let formats: [String: SportLanguage] = [
        "triathlon/duathlon": SportLanguage(event: "race", verb: "race", past: "raced", practice: "training",
                                            kinds: [PracticeKind("Run", noun: "run"), PracticeKind("Bike", noun: "ride"),
                                                    PracticeKind("Brick", noun: "brick session")],
                                            result: .time, team: false),
        "unified-sports/track": SportLanguage(event: "meet", verb: "compete", past: "competed", result: .time, team: true),
        "unified-sports/bowling": SportLanguage(event: "match", events: "matches", verb: "bowl", past: "bowled", result: .total, team: true),
        "competitive-spirit/sideline": SportLanguage(event: "game", verb: "cheer", past: "cheered", result: .judged, team: true),
    ]
}
