import Foundation

// Content in the athlete's language (owner, 2026-12-12: "Alles übersetzen, so dass es komplett fertig ist"): Campus
// lessons and the evidence behind them, briefings, sport guides, sports and positions, and every exercise in the packs
// are JSON written in English. Before a pack is decoded, every shown text in it is swapped for its translation from
// `<lang>.lproj/Content.strings` (written by `tools/l10n.mjs build` from `l10n/<lang>.content.json`); ids, slugs, codes
// and links stay as they are, so nothing that matches on them changes. A downloaded pack goes through the same door, so
// a lesson already translated stays translated after a content update; a new sentence shows in English until the next
// app build carries it. `tools/l10n.mjs content` collects the texts with the same rule (`translatable`), keep both alike.

public enum ContentL10n {
    /// Keys whose values are codes, never shown — kept as they are (same list in `tools/l10n.mjs`).
    public static let codeKeys: Set<String> = [
        "id", "slug", "slugs", "baseSlug", "startPose", "endPose", "url", "tags", "group", "sourceIDs", "sourceLocator", "doi",
        "visualID", "exercises", "pmid", "related", "equipment", "secondary", "primary", "progressions", "regressions",
        "substitutes", "commonLoadAreas", "pattern", "quality", "qualities", "kind", "type", "role", "prop", "metric",
        "forbiddenInterpretations", "insight", "key", "stage", "season", "modality", "editorialStatus", "verdict", "topic",
        "contactLevel", "unilateralPosePattern", "unilateralStabilityQuality", "evidenceClass", "class", "regions", "energy",
        "constraintAxes", "axis", "totalParticipantsMissing", "route", "sensitivity", "next", "scale", "side", "chartType",
        "surface", "subcategory", "legacyID", "governing", "reviewState", "intervalMissing", "supervisionLevel", "sport",
        "position", "positions_slugs", "authors", "journal", "event", "events", "defaultFamily", "sportFamilies", "merged",
        "changeSummary", "contentVersion", "checked", "claimIDs", "claimID", "lessonID", "lessonIDs", "replaces", "venue",
        "variant", "muscles", "qualityProfile", "format", "formats", "icon", "symbol", "color", "tone", "answerKey",
    ]

    /// Subtrees left in English: the bibliography (paper titles are cited as published).
    public static let skippedSubtrees: Set<String> = ["sources"]

    /// Whether the text under `key` is something people read (the extractor asks the same).
    public static func translatable(key: String?, value: String) -> Bool {
        if let key, codeKeys.contains(key) { return false }
        let t = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.count >= 2, t.unicodeScalars.contains(where: { CharacterSet.letters.contains($0) }) else { return false }
        if t.hasPrefix("http://") || t.hasPrefix("https://") || t.hasPrefix("10.") { return false }
        // slugs and codes: "band-pull-apart", "max_strength", "E001"
        if t.range(of: #"^[a-z0-9]+([-_./][a-z0-9]+)*$"#, options: .regularExpression) != nil, t.contains(where: { "-_./".contains($0) }) { return false }
        if t.range(of: #"^[A-Z0-9_]{1,12}$"#, options: .regularExpression) != nil, t.contains(where: \.isNumber) || t.contains("_") { return false }
        return true
    }

    /// The pack's JSON with every shown text in the current language (unchanged in English or without translations).
    public static func localize(_ data: Data) -> Data {
        guard AppLanguage.current != "en", AppLanguage.Store.shared.hasContent,
              let root = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) else { return data }
        let out = walk(root, key: nil)
        return (try? JSONSerialization.data(withJSONObject: out, options: [.fragmentsAllowed])) ?? data
    }

    public static func localize(_ json: String) -> Data { localize(Data(json.utf8)) }

    /// One text in the current language (nil when there is no translation).
    public static func text(_ english: String) -> String? { AppLanguage.Store.shared.content(english) }

    private static func walk(_ value: Any, key: String?) -> Any {
        if let string = value as? String {
            guard translatable(key: key, value: string) else { return string }
            return text(string) ?? string
        }
        if let array = value as? [Any] { return array.map { walk($0, key: key) } }
        if let object = value as? [String: Any] {
            var out: [String: Any] = [:]
            for (k, v) in object {
                // a code key keeps its own strings; an object under it still has texts of its own ("sport": {"name": …})
                out[k] = skippedSubtrees.contains(k) ? v : walk(v, key: k)
            }
            return out
        }
        return value
    }
}

/// A value worked out once per language: a pack decoded in German is decoded again when the athlete picks Spanish.
public final class PerLanguage<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private let make: () -> Value
    private var cached: (language: String, value: Value)?

    public init(_ make: @escaping () -> Value) { self.make = make }

    public var value: Value {
        let language = AppLanguage.current
        lock.lock()
        if let cached, cached.language == language { lock.unlock(); return cached.value }
        lock.unlock()
        let made = make()
        lock.lock()
        cached = (language, made)
        lock.unlock()
        return made
    }
}
