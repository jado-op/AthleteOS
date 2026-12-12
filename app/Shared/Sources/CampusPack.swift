import Foundation
#if canImport(CryptoKit)
import CryptoKit
#endif

/// Campus's evidence pack (content/src/campus → Generated/CampusPackContent.swift):
/// the full lessons with their claims, sources and visuals, bundled in the app so
/// everything works offline. Foundation only (the engine harness decodes it).
///
/// Kinds of writing stay apart: a block says whether it is our own teaching, a
/// made-up example, a product rule, or evidence that cites claims (each claim cites
/// checked sources). Nothing in the pack is the athlete's data.
public struct CampusPackContent: Decodable, Sendable {
    public let contentVersion: String
    public let schemaVersion: Int
    public let checked: String
    public let reviewNote: String
    public let lessons: [CampusRichLesson]
    public let claims: [CampusClaim]
    public let visuals: [CampusVisual]
    public let sources: [CampusSource]

    public static let empty = CampusPackContent(contentVersion: "0", schemaVersion: 1, checked: "", reviewNote: "",
                                                lessons: [], claims: [], visuals: [], sources: [])

    init(contentVersion: String, schemaVersion: Int, checked: String, reviewNote: String,
         lessons: [CampusRichLesson], claims: [CampusClaim], visuals: [CampusVisual], sources: [CampusSource]) {
        self.contentVersion = contentVersion; self.schemaVersion = schemaVersion; self.checked = checked
        self.reviewNote = reviewNote; self.lessons = lessons; self.claims = claims; self.visuals = visuals; self.sources = sources
    }
}

public struct CampusRichLesson: Decodable, Sendable, Identifiable, Hashable {
    public let id: String
    public let revision: Int
    public let title: String
    public let subcategory: String
    public let subcategoryTitle: String
    public let minutes: Int
    public let minAge: Int
    public let stage: String?
    public let tags: [String]
    public let related: [String]
    /// True when this lesson is the next revision of an older, shorter lesson with the same id.
    public let merged: Bool
    public let changeSummary: String?
    public let reviewState: String
    public let sourceIDs: [String]
    public let blocks: [CampusBlock]

    enum CodingKeys: String, CodingKey {
        case id, revision, title, subcategory, subcategoryTitle, minutes, minAge, stage, tags, related, merged, changeSummary, reviewState, sourceIDs, blocks
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        revision = try c.decodeIfPresent(Int.self, forKey: .revision) ?? 1
        title = try c.decode(String.self, forKey: .title)
        subcategory = try c.decode(String.self, forKey: .subcategory)
        subcategoryTitle = try c.decodeIfPresent(String.self, forKey: .subcategoryTitle) ?? ""
        minutes = try c.decodeIfPresent(Int.self, forKey: .minutes) ?? 5
        minAge = try c.decodeIfPresent(Int.self, forKey: .minAge) ?? 13
        stage = try c.decodeIfPresent(String.self, forKey: .stage)
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        related = try c.decodeIfPresent([String].self, forKey: .related) ?? []
        merged = try c.decodeIfPresent(Bool.self, forKey: .merged) ?? false
        changeSummary = try c.decodeIfPresent(String.self, forKey: .changeSummary)
        reviewState = try c.decodeIfPresent(String.self, forKey: .reviewState) ?? "draft"
        sourceIDs = try c.decodeIfPresent([String].self, forKey: .sourceIDs) ?? []
        // A block type this build doesn't know is skipped, never a failed lesson.
        blocks = try c.decode([LossyBlock].self, forKey: .blocks).compactMap(\.block)
    }
}

/// One part of a lesson.
public enum CampusBlock: Hashable, Sendable {
    case opening(String)
    case explanation(heading: String?, text: String, productRule: Bool)
    /// Research: the plain line first, then the detail and the claims it cites.
    case evidence(heading: String?, text: String, simple: String?, claimIDs: [String], guidance: Bool)
    case example(heading: String?, text: String)
    case visual(id: String)
    case scenario(nodes: [CampusScenarioNode], personalRoute: CampusRoute?)
    case retrieval(prompt: String, reveal: String, misconception: String?)
    case reflection(prompt: String, sensitive: Bool)
    case safety(text: String, route: CampusRoute)
    case closing(String)
}

public enum CampusRoute: String, Hashable, Sendable, Decodable {
    case checkin, support, emergency
}

public struct CampusScenarioNode: Hashable, Sendable, Decodable {
    public let id: String
    public let prompt: String
    public let next: String?
    public let choices: [CampusScenarioChoice]
}

public struct CampusScenarioChoice: Hashable, Sendable, Decodable {
    public enum Verdict: String, Hashable, Sendable, Decodable {
        case best, reasonable
        case moreInfo = "more_info"
        case unsafe
    }
    public let text: String
    public let verdict: Verdict
    public let why: String
}

/// The raw block, decoded loosely so a new field or type never breaks the app.
private struct LossyBlock: Decodable {
    let block: CampusBlock?

    private struct Raw: Decodable {
        let type: String
        let `class`: String?
        let heading: String?
        let text: String?
        let simple: String?
        let claimIDs: [String]?
        let visualID: String?
        let nodes: [CampusScenarioNode]?
        let personalRoute: String?
        let prompt: String?
        let reveal: String?
        let misconception: String?
        let sensitivity: String?
        let route: String?
    }

    init(from decoder: Decoder) throws {
        guard let raw = try? Raw(from: decoder) else { block = nil; return }
        switch raw.type {
        case "opening": block = raw.text.map(CampusBlock.opening)
        case "explanation": block = raw.text.map { .explanation(heading: raw.heading, text: $0, productRule: raw.class == "product_rule") }
        case "evidence":
            block = raw.text.map { .evidence(heading: raw.heading, text: $0, simple: raw.simple, claimIDs: raw.claimIDs ?? [], guidance: raw.class == "guidance") }
        case "example": block = raw.text.map { .example(heading: raw.heading, text: $0) }
        case "visual": block = raw.visualID.map { .visual(id: $0) }
        case "scenario":
            block = raw.nodes.flatMap { $0.isEmpty ? nil : .scenario(nodes: $0, personalRoute: raw.personalRoute.flatMap(CampusRoute.init(rawValue:))) }
        case "retrieval":
            if let prompt = raw.prompt, let reveal = raw.reveal { block = .retrieval(prompt: prompt, reveal: reveal, misconception: raw.misconception) } else { block = nil }
        case "reflection": block = raw.prompt.map { .reflection(prompt: $0, sensitive: raw.sensitivity == "sensitive") }
        case "safety":
            if let text = raw.text { block = .safety(text: text, route: raw.route.flatMap(CampusRoute.init(rawValue:)) ?? .checkin) } else { block = nil }
        case "closing": block = raw.text.map(CampusBlock.closing)
        default: block = nil
        }
    }
}

// MARK: Claims and sources

public struct CampusClaim: Decodable, Sendable, Identifiable, Hashable {
    public let id: String
    public let statement: String
    public let population: String?
    public let limitations: [String]
    public let evidenceClass: String
    public let sourceIDs: [String]
    public let effect: CampusEffect?

    enum CodingKeys: String, CodingKey { case id, statement, population, limitations, evidenceClass, sourceIDs, effect }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        statement = try c.decode(String.self, forKey: .statement)
        population = try c.decodeIfPresent(String.self, forKey: .population)
        limitations = try c.decodeIfPresent([String].self, forKey: .limitations) ?? []
        evidenceClass = try c.decodeIfPresent(String.self, forKey: .evidenceClass) ?? "empirical"
        sourceIDs = try c.decodeIfPresent([String].self, forKey: .sourceIDs) ?? []
        effect = try? c.decodeIfPresent(CampusEffect.self, forKey: .effect)
    }
}

/// A study's number, exactly as the source reports it. Fields that don't apply stay nil.
public struct CampusEffect: Decodable, Sendable, Hashable {
    public struct Interval: Decodable, Sendable, Hashable {
        public let type: String
        public let level: Double?
        public let lower: Double
        public let upper: Double
    }
    public let type: String
    public let metric: String?
    public let value: Double?
    public let units: String?
    public let nullValue: Double?
    public let interval: Interval?
    public let lower: Double?
    public let upper: Double?
    public let numerator: Int?
    public let denominator: Int?
}

public struct CampusSource: Decodable, Sendable, Identifiable, Hashable {
    public let id: String
    public let authors: String?
    public let year: Int?
    public let title: String
    public let url: String
    public let kind: String?
    public let design: String?
    public let population: String?
    public let finding: String?
    public let limitation: String?
    public let doi: String?
    public let living: Bool?

    /// "Dunlosky et al. (2013)".
    public var shortCitation: String {
        let who = authors ?? "Unsigned"
        return year.map { "\(who) (\($0))" } ?? who
    }
}

// MARK: Visuals

/// A chart or diagram. Every visual has a text table, the accessible fallback.
public struct CampusVisual: Decodable, Sendable, Identifiable, Hashable {
    public struct Table: Decodable, Sendable, Hashable {
        public let columns: [String]
        public let rows: [[String]]

        enum CodingKeys: String, CodingKey { case columns, rows }
        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            columns = try c.decodeIfPresent([String].self, forKey: .columns) ?? []
            rows = (try c.decodeIfPresent([[Cell]].self, forKey: .rows) ?? []).map { $0.map(\.text) }
        }
        /// A cell may be a string or a number in the JSON.
        struct Cell: Decodable {
            let text: String
            init(from decoder: Decoder) throws {
                let c = try decoder.singleValueContainer()
                if let s = try? c.decode(String.self) { text = s }
                else if let d = try? c.decode(Double.self) { text = d.formatted() }
                else { text = "" }
            }
        }
    }
    public struct IntervalRow: Decodable, Sendable, Hashable {
        public let label: String
        public let value: Double
        public let lower: Double
        public let upper: Double
        public let intervalType: String?
        public let sensitivity: Bool?
    }
    public struct Panel: Decodable, Sendable, Hashable {
        public let label: String
        public let metric: String?
        public let nullValue: Double?
        public let scale: String?
        public let units: String?
        public let rows: [IntervalRow]?
        /// Icon arrays.
        public let marked: Int?
        public let total: Int?
    }
    public struct Row: Decodable, Sendable, Hashable {
        public let label: String
        public let value: Double?
        public let lower: Double?
        public let upper: Double?
        public let highlight: Bool?
    }
    public struct Point: Decodable, Sendable, Hashable {
        public let label: String
        public let value: Double?
        public let note: String?
    }
    public struct Card: Decodable, Sendable, Hashable {
        public let title: String
        public let placeholder: String?
    }
    public struct Step: Decodable, Sendable, Hashable {
        public let title: String
        public let text: String?
    }
    public struct Branch: Decodable, Sendable, Hashable {
        public let label: String
        public let title: String
        public let safety: Bool?
    }
    public struct Column: Decodable, Sendable, Hashable {
        public let title: String
        public let items: [String]
    }
    public struct Player: Decodable, Sendable, Hashable {
        public let label: String
        public let side: String?
        public let x: Double
        public let y: Double
    }

    public let id: String
    public let chartType: String
    public let title: String
    public let caption: String
    public let altText: String
    public let evidenceClass: String
    public let synthetic: Bool?
    public let advanced: Bool?
    public let limitationLabel: String?
    public let populationLabel: String?
    public let units: String?
    public let panels: [Panel]?
    public let rows: [Row]?
    public let denominator: Int?
    public let denominatorLabel: String?
    public let points: [Point]?
    public let cards: [Card]?
    public let editable: Bool?
    public let steps: [Step]?
    public let branches: [Branch]?
    public let columns: [Column]?
    public let labels: [String]?
    public let players: [Player]?
    public let space: Player?
    public let sourceIDs: [String]?
    public let table: Table

    /// Made-up numbers (never the athlete's own, never written to Health).
    public var isIllustrative: Bool { synthetic == true || evidenceClass == "illustrative" }
}

// MARK: The downloaded pack

/// A Campus pack the server published after this build (owner, 2026-12-09; spec §7.10). The updater
/// (`CampusPackUpdater`, iPhone) checks the manifest's Ed25519 signature, the size and the sha256 before
/// anything is written; here it is only read back — and used only when its sha256 still matches, its
/// schema is the one this build reads, and its release is higher than the bundled one. A failed or
/// half-finished update leaves the bundled pack in use. Takes effect at the next launch.
public enum CampusPackCache {
    public static let schemaVersion = 1
    public struct Info: Codable, Equatable, Sendable {
        public var release: Int
        public var sha256: String
        public var schemaVersion: Int
        public init(release: Int, sha256: String, schemaVersion: Int) {
            self.release = release
            self.sha256 = sha256
            self.schemaVersion = schemaVersion
        }
    }

    public static var directory: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("campus", isDirectory: true)
    }

    public static func info(in dir: URL? = directory) -> Info? {
        guard let dir, let data = try? Data(contentsOf: dir.appendingPathComponent("release.json")) else { return nil }
        return try? JSONDecoder().decode(Info.self, from: data)
    }

    /// The downloaded pack, or nil (then the bundled one is used).
    public static func load(from dir: URL? = directory, bundledRelease: Int = campusPackRelease) -> CampusPackContent? {
        guard let dir, let info = info(in: dir), info.release > bundledRelease, info.schemaVersion == schemaVersion,
              let data = try? Data(contentsOf: dir.appendingPathComponent("pack.json")),
              let hash = sha256Hex(data), hash == info.sha256,
              let json = String(data: data, encoding: .utf8),
              let pack = CampusPackStore.decode(json), !pack.lessons.isEmpty else { return nil }
        return pack
    }

    /// Writes a verified pack: the new file first, then its release record (a crash in between leaves a
    /// record that no longer matches the file, so the bundled pack is used). The last pack is kept beside it.
    public static func install(_ pack: Data, info: Info, in dir: URL? = directory) throws {
        guard let dir else { return }
        let fm = FileManager.default
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let current = dir.appendingPathComponent("pack.json")
        let previous = dir.appendingPathComponent("pack.previous.json")
        let incoming = dir.appendingPathComponent("pack.incoming.json")
        try pack.write(to: incoming, options: .atomic)
        if fm.fileExists(atPath: current.path) {
            try? fm.removeItem(at: previous)
            try fm.moveItem(at: current, to: previous)
        }
        try fm.moveItem(at: incoming, to: current)
        try JSONEncoder().encode(info).write(to: dir.appendingPathComponent("release.json"), options: .atomic)
    }

    public static func sha256Hex(_ data: Data) -> String? {
        #if canImport(CryptoKit)
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        #else
        return nil // Linux (the engine harness): no downloaded packs there.
        #endif
    }
}

// MARK: The store

/// The pack, decoded once at launch: a downloaded, verified pack when it is newer than the
/// bundled one (`CampusPackCache`), else the bundled pack. An undecodable pack means no rich
/// lessons: the older short lessons stay, nothing crashes.
public enum CampusPackStore {
    /// Decoded again when the athlete picks another language (`ContentL10n`).
    public static var shared: CampusPackContent { indexed.value.pack }

    public static func decode(_ json: String) -> CampusPackContent? {
        guard json.data(using: .utf8) != nil else { return nil }
        return try? JSONDecoder().decode(CampusPackContent.self, from: ContentL10n.localize(json))
    }

    private struct Indexed {
        let pack: CampusPackContent
        let lessonsByID: [String: CampusRichLesson]
        let claimsByID: [String: CampusClaim]
        let visualsByID: [String: CampusVisual]
        let sourcesByID: [String: CampusSource]
        init(_ pack: CampusPackContent) {
            self.pack = pack
            lessonsByID = Dictionary(pack.lessons.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            claimsByID = Dictionary(pack.claims.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            visualsByID = Dictionary(pack.visuals.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            sourcesByID = Dictionary(pack.sources.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        }
    }

    private static let indexed = PerLanguage { Indexed(CampusPackCache.load() ?? decode(campusPackJSON) ?? .empty) }
    private static var lessonsByID: [String: CampusRichLesson] { indexed.value.lessonsByID }
    private static var claimsByID: [String: CampusClaim] { indexed.value.claimsByID }
    private static var visualsByID: [String: CampusVisual] { indexed.value.visualsByID }
    private static var sourcesByID: [String: CampusSource] { indexed.value.sourcesByID }

    public static func lesson(_ id: String) -> CampusRichLesson? { lessonsByID[id] }
    public static func claim(_ id: String) -> CampusClaim? { claimsByID[id] }
    public static func visual(_ id: String) -> CampusVisual? { visualsByID[id] }
    public static func source(_ id: String) -> CampusSource? { sourcesByID[id] }

    /// The sources a lesson cites, in the order it cites them.
    public static func sources(for lesson: CampusRichLesson) -> [CampusSource] { lesson.sourceIDs.compactMap(source) }

    /// Lessons the older library doesn't have yet, for a topic (they join its list).
    public static func newLessons(inTopic topicID: String, existing: Set<String>) -> [CampusLesson] {
        shared.lessons.filter { $0.subcategory == topicID && !existing.contains($0.id) }.map(\.summary)
    }

    /// Spaced-review questions for a rich lesson: each scenario step with a best answer.
    public static func questions(for id: String) -> [CampusQuestion] {
        guard let lesson = lesson(id) else { return [] }
        var out: [CampusQuestion] = []
        for block in lesson.blocks {
            guard case .scenario(let nodes, _) = block else { continue }
            for node in nodes {
                guard let best = node.choices.firstIndex(where: { $0.verdict == .best }) else { continue }
                out.append(.choice(prompt: node.prompt, options: node.choices.map(\.text), answer: best, explain: node.choices[best].why))
            }
        }
        return out
    }
}

public extension CampusRichLesson {
    /// The lesson as the library lists, searches and reads it aloud, in the library's
    /// shape (teaching cards, the athlete example last, three things to keep). Everything
    /// comes from the lesson's own blocks; nothing is added.
    var summary: CampusLesson {
        var sections: [CampusSection] = []
        var example: CampusSection?
        var closing: String?
        var reveals: [String] = []
        var bestWhy: String?
        for block in blocks {
            switch block {
            case .opening(let text): sections.append(CampusSection(heading: title, body: text))
            case .explanation(let heading, let text, _): sections.append(CampusSection(heading: heading ?? title, body: text))
            case .evidence(let heading, let text, let simple, _, _):
                sections.append(CampusSection(heading: heading ?? "What research says", body: [text, simple].compactMap { $0 }.joined(separator: "\n\n")))
            case .example(let heading, let text):
                if example == nil { example = CampusSection(heading: CampusLesson.exampleHeading, body: [heading, text].compactMap { $0 }.joined(separator: ": ")) }
                else { sections.append(CampusSection(heading: heading ?? CampusLesson.exampleHeading, body: text)) }
            case .scenario(let nodes, _):
                if bestWhy == nil, let best = nodes.lazy.flatMap(\.choices).first(where: { $0.verdict == .best }) { bestWhy = best.why }
                if example == nil, let first = nodes.first { example = CampusSection(heading: CampusLesson.exampleHeading, body: first.prompt) }
            case .retrieval(_, let reveal, _): reveals.append(reveal)
            case .safety(let text, _): sections.append(CampusSection(heading: "Safety first", body: text))
            case .closing(let text): closing = text
            default: break
            }
        }
        if let example { sections.append(example) }
        let keep = Array(([closing] + reveals.map(Optional.some) + [bestWhy]).compactMap { $0 }.prefix(3))
        return CampusLesson(id: id, title: title, minutes: minutes, sections: sections, takeaways: keep)
    }

    /// Short text a screen reader or search can use.
    var plainText: String { summary.sections.map { "\($0.heading). \($0.body)" }.joined(separator: " ") }
}

/// Which updated lessons the athlete has opened since they changed: an updated
/// lesson the athlete learned before shows "Updated" until they open it again.
/// Completion history is never touched.
public enum CampusRevisionSeen {
    public static let key = "campus.revisionSeen"

    public static func seen(_ id: String, defaults: UserDefaults = .standard) -> Int {
        (defaults.dictionary(forKey: key) as? [String: Int])?[id] ?? 1
    }

    public static func markSeen(_ id: String, revision: Int, defaults: UserDefaults = .standard) {
        var all = (defaults.dictionary(forKey: key) as? [String: Int]) ?? [:]
        all[id] = max(all[id] ?? 1, revision)
        defaults.set(all, forKey: key)
    }

    /// True for a learned lesson whose content changed since the athlete last read it.
    public static func isUpdated(_ id: String, learned: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard learned, let lesson = CampusPackStore.lesson(id), lesson.merged else { return false }
        return lesson.revision > seen(id, defaults: defaults)
    }
}
