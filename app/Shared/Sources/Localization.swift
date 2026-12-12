import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

// Languages (owner, 2026-12-11: "mach alles in verschiedenen Sprachen, die sich mit der iPhone-Sprache ändern, aber auch
// über die Einstellungen geändert werden können"): English, German, Spanish, French, Portuguese (Brazil), Italian, Japanese.
//
// How it works, one system for the iPhone, the Watch and the Linux harness:
// - The English sentence in the code is the key. `AppLanguage.t("Start")` looks it up in the chosen language's
//   `<lang>.lproj/Localizable.strings` and falls back to the English when there is no translation.
// - `Text`, `Button`, `Toggle`, `Label`, `navigationTitle` and `accessibilityLabel` given a plain `String` (a literal or a
//   variable — the engine's sentences included) look it up by themselves (the overloads at the bottom), so most code
//   needs no change at all.
// - A sentence with values inside uses `tr("You slept \(hours) and your recovery is \(percent).")`: the key keeps `%@`
//   for each value ("You slept %@ and your recovery is %@."), a translation may reorder them with `%1$@`, `%2$@`.
// - `tools/l10n.mjs extract` collects every key from the sources into `l10n/en.json`; translations live in
//   `l10n/<lang>.json` and `tools/l10n.mjs build` writes the `.strings` files.

public enum AppLanguage {
    /// The app's languages, in the order the picker shows them.
    public static let supported = ["en", "de", "es", "fr", "pt-BR", "it", "ja"]
    /// The athlete's choice; missing or "" = follow the iPhone.
    public static let storageKey = "ui.language"

    /// Each language in its own words (the picker never translates these).
    public static func nativeName(_ code: String) -> String {
        switch code {
        case "en": "English"
        case "de": "Deutsch"
        case "es": "Español"
        case "fr": "Français"
        case "pt-BR": "Português (Brasil)"
        case "it": "Italiano"
        case "ja": "日本語"
        default: code
        }
    }

    /// The chosen code, or nil = the iPhone's language.
    public static var chosen: String? {
        guard let code = UserDefaults.standard.string(forKey: storageKey), supported.contains(code) else { return nil }
        return code
    }

    /// The language in use now.
    public static var current: String { Store.shared.current }

    /// The locale that matches it (dates and numbers follow the language when the athlete picked one).
    public static var locale: Locale {
        chosen.map { Locale(identifier: $0) } ?? .autoupdatingCurrent
    }

    /// Pick a language (nil = like the iPhone). Text in the app changes at once; system texts (alerts from iOS,
    /// permission prompts) follow at the next launch.
    public static func set(_ code: String?) {
        let defaults = UserDefaults.standard
        if let code, supported.contains(code) {
            defaults.set(code, forKey: storageKey)
            defaults.set([code], forKey: "AppleLanguages")
        } else {
            defaults.removeObject(forKey: storageKey)
            defaults.removeObject(forKey: "AppleLanguages")
        }
        Store.shared.reset()
        NotificationCenter.default.post(name: changed, object: nil)
    }

    public static let changed = Notification.Name("AppLanguage.changed")

    /// The English sentence in the current language.
    public static func t(_ english: String) -> String {
        Store.shared.lookup(english)
    }

    /// Fill `%@` / `%1$@` placeholders with the values in order (`%%` is a percent sign).
    public static func fill(_ template: String, _ args: [String]) -> String {
        guard template.contains("%") else { return template }
        var out = ""
        var next = 0
        let chars = Array(template)
        var i = 0
        while i < chars.count {
            let c = chars[i]
            guard c == "%", i + 1 < chars.count else { out.append(c); i += 1; continue }
            if chars[i + 1] == "%" { out.append("%"); i += 2; continue }
            if chars[i + 1] == "@" {
                out += next < args.count ? args[next] : ""
                next += 1
                i += 2
                continue
            }
            // %1$@ … %9$@
            if i + 3 < chars.count, let n = chars[i + 1].wholeNumberValue, chars[i + 2] == "$", chars[i + 3] == "@" {
                out += n - 1 < args.count && n >= 1 ? args[n - 1] : ""
                i += 4
                continue
            }
            out.append(c)
            i += 1
        }
        return out
    }

    final class Store: @unchecked Sendable {
        static let shared = Store()
        private let lock = NSLock()
        private var resolved: String?
        private var bundle: Bundle?

        var current: String {
            lock.lock(); defer { lock.unlock() }
            return resolveLocked()
        }

        func reset() {
            lock.lock(); defer { lock.unlock() }
            resolved = nil
            bundle = nil
        }

        private func resolveLocked() -> String {
            if let resolved { return resolved }
            let code = AppLanguage.chosen
                ?? Bundle.preferredLocalizations(from: AppLanguage.supported, forPreferences: Locale.preferredLanguages).first
                ?? "en"
            resolved = code
            if code != "en", let path = Bundle.main.path(forResource: code, ofType: "lproj") {
                bundle = Bundle(path: path)
            } else {
                bundle = nil
            }
            return code
        }

        func lookup(_ english: String) -> String {
            lock.lock()
            _ = resolveLocked()
            let bundle = self.bundle
            lock.unlock()
            guard let bundle, !english.isEmpty else { return english }
            return bundle.localizedString(forKey: english, value: english, table: "Localizable")
        }

        /// Content text (lessons, guides, exercises): `Content.strings` first, then the UI table; nil = no translation.
        func content(_ english: String) -> String? {
            lock.lock()
            _ = resolveLocked()
            let bundle = self.bundle
            lock.unlock()
            guard let bundle, !english.isEmpty else { return nil }
            let missing = "\u{1}"
            let found = bundle.localizedString(forKey: english, value: missing, table: "Content")
            if found != missing { return found }
            let ui = bundle.localizedString(forKey: english, value: missing, table: "Localizable")
            return ui == missing ? nil : ui
        }

        /// The bundle has content translations at all (else a pack needn't be walked).
        var hasContent: Bool {
            lock.lock()
            _ = resolveLocked()
            let bundle = self.bundle
            lock.unlock()
            return bundle?.path(forResource: "Content", ofType: "strings") != nil
        }
    }
}

/// A sentence with values in it, translated: `tr("Ready \(day)")`.
public struct Tr: ExpressibleByStringInterpolation, Sendable {
    public var key: String
    public var args: [String]

    public init(stringLiteral value: String) {
        key = value.replacingOccurrences(of: "%", with: "%%")
        args = []
    }

    public init(stringInterpolation: StringInterpolation) {
        key = stringInterpolation.key
        args = stringInterpolation.args
    }

    public struct StringInterpolation: StringInterpolationProtocol, Sendable {
        var key = ""
        var args: [String] = []
        public init(literalCapacity: Int, interpolationCount: Int) {}
        public mutating func appendLiteral(_ literal: String) {
            key += literal.replacingOccurrences(of: "%", with: "%%")
        }
        public mutating func appendInterpolation<T>(_ value: T) {
            key += "%@"
            args.append(String(describing: value))
        }
    }
}

public func tr(_ text: Tr) -> String {
    // A value that is itself a word the app knows ("race", "Soccer", "Legs") is said in the language too.
    AppLanguage.fill(AppLanguage.t(text.key), text.args.map(AppLanguage.t))
}

#if canImport(SwiftUI)
// Plain strings shown by SwiftUI go through the language (non-generic beats SwiftUI's generic `StringProtocol` inits,
// and a literal picks `String` over `LocalizedStringKey`). User text that isn't a key comes back unchanged.
public extension Text {
    init(_ content: String) {
        self.init(verbatim: AppLanguage.t(content))
    }
}

public extension Button where Label == Text {
    init(_ title: String, action: @escaping () -> Void) {
        self.init(action: action) { Text(verbatim: AppLanguage.t(title)) }
    }

    init(_ title: String, role: ButtonRole?, action: @escaping () -> Void) {
        self.init(role: role, action: action) { Text(verbatim: AppLanguage.t(title)) }
    }
}

public extension Toggle where Label == Text {
    init(_ title: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { Text(verbatim: AppLanguage.t(title)) }
    }
}

public extension Label where Title == Text, Icon == Image {
    init(_ title: String, systemImage: String) {
        self.init { Text(verbatim: AppLanguage.t(title)) } icon: { Image(systemName: systemImage) }
    }
}

public extension View {
    func navigationTitle(_ title: String) -> some View {
        navigationTitle(Text(verbatim: AppLanguage.t(title)))
    }

    func accessibilityLabel(_ label: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {
        accessibilityLabel(Text(verbatim: AppLanguage.t(label)))
    }
}
#endif

public extension String {
    /// A name inside a sentence ("your soccer season"): lowercased, except in German, where nouns keep their capital.
    var inSentence: String { AppLanguage.current == "de" ? self : lowercased() }
}
