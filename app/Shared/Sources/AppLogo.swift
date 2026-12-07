import Foundation

/// The in-app picture of the app icon (Apple's renders, `tools/icon-renders.py`): the winter
/// edition from December to February unless Me → "Winter icon in winter" is off, like the icon.
enum AppLogo {
    static let winterSettingKey = "ui.winterIcon"

    /// December, January, February.
    static func isWinter(_ date: Date = .now, calendar: Calendar = .current) -> Bool {
        [12, 1, 2].contains(calendar.component(.month, from: date))
    }

    static var winterEnabled: Bool {
        UserDefaults.standard.object(forKey: winterSettingKey) as? Bool ?? true
    }

    /// The asset to show today: "LogoWinter" or "Logo".
    static var assetName: String { winterEnabled && isWinter() ? "LogoWinter" : "Logo" }
}
