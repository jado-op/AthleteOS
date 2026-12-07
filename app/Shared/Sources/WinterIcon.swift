#if os(iOS) && !APP_EXTENSION
import UIKit

/// The winter edition of the app icon (owner, 2026-12-07: "use the new logo usually, the winter
/// version when it is winter season"): AppIconWinter from December to February, the usual icon the
/// rest of the year. Me → Settings → "Winter icon" turns the switch off (`ui.winterIcon` = false).
/// iOS shows its own short note when the icon changes, so it only changes when the season does.
enum WinterIcon {
    static let storageKey = "ui.winterIcon"
    static let name = "AppIconWinter"

    /// December, January, February.
    static func isSeason(_ date: Date = .now, calendar: Calendar = .current) -> Bool {
        [12, 1, 2].contains(calendar.component(.month, from: date))
    }

    static var enabled: Bool {
        UserDefaults.standard.object(forKey: storageKey) as? Bool ?? true
    }

    /// Puts the icon that fits today and the setting in place (no change, no call).
    @MainActor static func apply(date: Date = .now) async {
        let app = UIApplication.shared
        guard app.supportsAlternateIcons else { return }
        let wanted: String? = enabled && isSeason(date) ? name : nil
        guard app.alternateIconName != wanted else { return }
        try? await app.setAlternateIconName(wanted)
    }
}
#endif
