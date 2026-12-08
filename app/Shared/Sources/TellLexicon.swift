import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// A language for Tell ATHLE that comes from the server: its words and phrases mapped to the English the parser
/// reads ("mañana" → "tomorrow", "me duele" → "hurts", "partido" → "game"). Tell translates a message with it
/// before reading, so every rule works in that language without an app update.
public struct TellLanguage: Codable, Equatable, Sendable {
    public var name: String = ""
    public var phrases: [String: String] = [:]
    public init(name: String = "", phrases: [String: String] = [:]) { self.name = name; self.phrases = phrases }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        phrases = try c.decodeIfPresent([String: String].self, forKey: .phrases) ?? [:]
    }
}

/// Words for Tell ATHLE that come from the server (owner, 2026-12-08: "update Tell ATHLE through the backend
/// without an app update, and everything that works offline keeps working offline").
///
/// The parser's own lists are built into the app and always used. This only *adds* words on top: a new
/// tournament name, a slang word for tired, a misspelling to fix. The app downloads `packs/tell-lexicon.json`
/// at launch (ETag, like the animations), keeps it on the phone, and reads it from there offline. A broken or
/// missing file changes nothing. Edited in `content/src/tell/lexicon.json`; the backend serves it after a deploy.
public struct TellLexicon: Codable, Equatable, Sendable {
    public var version: Int = 0
    /// Phrase lists by name (see `TellLexicon.listNames`): words that mean that thing.
    public var words: [String: [String]] = [:]
    /// Pain areas (`PainArea` raw values) → words for that area.
    public var areas: [String: [String]] = [:]
    /// Tired body regions (`ContextRegion` raw values) → words.
    public var regions: [String: [String]] = [:]
    /// Goals (`Struggle` raw values) → words.
    public var goals: [String: [String]] = [:]
    /// Equipment tags → words for that equipment.
    public var equipment: [String: [String]] = [:]
    /// What a told workout trained, as "pattern/quality" ("squat/lowerStrength", "-/conditioning") → exercise words.
    public var workout: [String: [String]] = [:]
    /// Misspellings and chat words → the word meant ("tmrw" → "tomorrow").
    public var aliases: [String: String] = [:]
    /// Real words that must never be "corrected" into a known word.
    public var keep: [String] = []
    /// More languages by code ("es", "fr"): translated into English before reading.
    public var languages: [String: TellLanguage] = [:]

    public init() {}

    /// Every part may be missing (an older or smaller file).
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 0
        words = try c.decodeIfPresent([String: [String]].self, forKey: .words) ?? [:]
        areas = try c.decodeIfPresent([String: [String]].self, forKey: .areas) ?? [:]
        regions = try c.decodeIfPresent([String: [String]].self, forKey: .regions) ?? [:]
        goals = try c.decodeIfPresent([String: [String]].self, forKey: .goals) ?? [:]
        equipment = try c.decodeIfPresent([String: [String]].self, forKey: .equipment) ?? [:]
        workout = try c.decodeIfPresent([String: [String]].self, forKey: .workout) ?? [:]
        aliases = try c.decodeIfPresent([String: String].self, forKey: .aliases) ?? [:]
        keep = try c.decodeIfPresent([String].self, forKey: .keep) ?? []
        languages = try c.decodeIfPresent([String: TellLanguage].self, forKey: .languages) ?? [:]
    }

    /// The word list built into this app version (`content/src/tell/lexicon.json` at build time): Tell ATHLE is
    /// complete from the first launch, offline, before anything is downloaded.
    public static let bundled: TellLexicon = {
        guard let data = Data(base64Encoded: TellLexiconBundled.base64),
              let lexicon = try? JSONDecoder().decode(TellLexicon.self, from: data) else { return TellLexicon() }
        return lexicon.cleaned()
    }()

    /// The phrase lists the server can add to.
    public static let listNames: Set<String> = ["exam", "sick", "wellAgain", "travel", "holiday", "busy", "cancel", "pain", "head", "fatigue",
                                                "strong", "mild", "noGym", "practiceOff", "practiceOn", "game", "tournament", "meet", "smallTalk"]
    static let areaNames: Set<String> = ["neck", "shoulder", "chest", "arm", "back", "core", "hip", "leg", "knee", "ankle"]
    static let regionNames: Set<String> = ["legs", "calves", "hamstrings", "quads", "hips", "upperBody", "shoulders", "arms", "chest", "back", "core", "wholeBody"]
    static let goalNames: Set<String> = ["acceleration", "maxSpeed", "agility", "strength", "power", "verticalJump", "conditioning", "aerobicFitness",
                                         "mobility", "sportSkill", "recovery", "confidence", "focus"]
    static let equipmentNames: Set<String> = ["dumbbell", "barbell", "rack", "weight-plate", "bench", "cable-machine", "lat-pulldown", "leg-curl-machine",
                                              "band", "mini-band", "kettlebell", "pull-up-bar", "box", "med-ball"]
    static let workoutNames: Set<String> = ["push/upperStrength", "pull/upperStrength", "-/upperStrength", "squat/lowerStrength", "hinge/lowerStrength",
                                            "-/core", "-/conditioning"]

    /// Only what this app version knows how to use, lowercased, sizes capped: a bad file can't break the parser.
    public func cleaned() -> TellLexicon {
        func clean(_ list: [String]) -> [String] {
            Array(list.map { $0.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { (2...60).contains($0.count) }.prefix(3000))
        }
        func pick(_ map: [String: [String]], _ known: Set<String>) -> [String: [String]] {
            map.filter { known.contains($0.key) }.mapValues(clean)
        }
        var out = TellLexicon()
        out.version = version
        out.words = pick(words, Self.listNames)
        out.areas = pick(areas, Self.areaNames)
        out.regions = pick(regions, Self.regionNames)
        out.goals = pick(goals, Self.goalNames)
        out.equipment = pick(equipment, Self.equipmentNames)
        out.workout = pick(workout, Self.workoutNames)
        var aliasOut: [String: String] = [:]
        for (key, value) in aliases.prefix(5000) {
            let k = key.lowercased().trimmingCharacters(in: .whitespaces), v = value.lowercased().trimmingCharacters(in: .whitespaces)
            if (1...30).contains(k.count), (1...40).contains(v.count), !k.contains(" ") { aliasOut[k] = v }
        }
        out.aliases = aliasOut
        out.keep = clean(keep)
        for (code, language) in languages.prefix(40) {
            let key = code.lowercased()
            guard (2...12).contains(key.count), key.allSatisfy({ $0.isLetter || $0 == "-" }) else { continue }
            var phrases: [String: String] = [:]
            for (from, to) in language.phrases.prefix(20_000) {
                let f = from.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                let t = to.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                if (1...60).contains(f.count), (1...80).contains(t.count) { phrases[f] = t }
            }
            if !phrases.isEmpty { out.languages[key] = TellLanguage(name: String(language.name.prefix(40)), phrases: phrases) }
        }
        return out
    }

    /// Every single word the server's lists use (for the spelling vocabulary).
    var allWords: [String] {
        let maps = [words, areas, regions, goals, equipment, workout]
        return maps.flatMap { $0.values.flatMap { $0 } } + Array(aliases.values)
    }
}

/// The lexicon in use: the downloaded one, or empty (only the built-in words).
public final class TellLexiconStore: @unchecked Sendable {
    public static let shared = TellLexiconStore()

    private let lock = NSLock()
    private var current = TellLexicon.bundled
    /// Bumped on every change, so derived data (the spelling vocabulary) is rebuilt once.
    private var generation = 0

    public var lexicon: TellLexicon {
        lock.lock(); defer { lock.unlock() }
        return current
    }

    var state: (TellLexicon, Int) {
        lock.lock(); defer { lock.unlock() }
        return (current, generation)
    }

    public func use(_ lexicon: TellLexicon) {
        let clean = lexicon.cleaned()
        lock.lock()
        if clean != current { current = clean; generation += 1 }
        lock.unlock()
    }

    // MARK: On the phone

    private var directory: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appending(path: "TellLexicon")
    }

    /// At launch: the last downloaded lexicon, so it works offline — unless this app version ships a newer one.
    public func loadCached() {
        guard let url = directory?.appending(path: "tell-lexicon.json"), let data = try? Data(contentsOf: url),
              let lexicon = try? JSONDecoder().decode(TellLexicon.self, from: data), lexicon.version >= TellLexicon.bundled.version else { return }
        use(lexicon)
    }

    /// Fetches the server's lexicon when it changed (ETag) and keeps it. Quietly does nothing offline or on a bad file.
    public func refresh(packsBaseURL: URL, session: URLSession = .shared) async {
        guard let directory else { return }
        let file = directory.appending(path: "tell-lexicon.json"), tag = directory.appending(path: "etag")
        var request = URLRequest(url: packsBaseURL.appending(path: "tell-lexicon.json"))
        request.cachePolicy = .reloadIgnoringLocalCacheData
        if FileManager.default.fileExists(atPath: file.path), let etag = try? String(contentsOf: tag, encoding: .utf8) {
            request.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }
        guard let (data, response) = try? await session.data(for: request), let http = response as? HTTPURLResponse,
              http.statusCode == 200, let lexicon = try? JSONDecoder().decode(TellLexicon.self, from: data),
              lexicon.version >= TellLexicon.bundled.version else { return }
        use(lexicon)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? data.write(to: file, options: .atomic)
        if let etag = http.value(forHTTPHeaderField: "ETag") { try? etag.write(to: tag, atomically: true, encoding: .utf8) }
    }
}

extension TellParser {
    /// A built-in list plus what the server added to it.
    static func list(_ name: String, _ builtIn: [String]) -> [String] {
        let more = TellLexiconStore.shared.lexicon.words[name] ?? []
        return more.isEmpty ? builtIn : builtIn + more
    }

    /// Built-in (words, key) pairs plus the server's words for those keys.
    static func keyed(_ builtIn: [([String], String)], _ extra: [String: [String]]) -> [([String], String)] {
        guard !extra.isEmpty else { return builtIn }
        var out = builtIn
        for (key, words) in extra.sorted(by: { $0.key < $1.key }) where !words.isEmpty {
            if let index = out.firstIndex(where: { $0.1 == key }) { out[index].0 += words } else { out.append((words, key)) }
        }
        return out
    }
}
