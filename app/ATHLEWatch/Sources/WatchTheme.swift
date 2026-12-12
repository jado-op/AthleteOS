import SwiftUI

/// V9 on the wrist (owner, 2026-12-11: "die Apple Watch komplett neu im neuen Design"). watchOS keeps a black
/// canvas (an OLED face, worn in the dark); the app's aura tones become each page's light — training lemon, body
/// lilac→violet, mind coral→magenta, games slate→green — with thin big numbers and small units, glass for
/// everything pressable, the dot language for progress and the lemon spark as the one lit accent.
enum WatchTone {
    case training, body, mind, game, calm

    var colors: [Color] {
        switch self {
        case .training: [Color(rgb: 0xF5F08C), Color(rgb: 0xC9C36A)]
        case .body: [Color(rgb: 0x8E7FE8), Color(rgb: 0x5243B8)]
        case .mind: [Color(rgb: 0xE0805C), Color(rgb: 0xB23E78)]
        case .game: [Color(rgb: 0x5A7FA0), Color(rgb: 0x2F8A5C)]
        case .calm: [Color(rgb: 0x3A3A42), Color(rgb: 0x1C1C21)]
        }
    }

    /// The tone's own mark (a dot, a lit ring).
    var mark: Color { colors[0] }

    /// A page's light: the tone glows from the top and fades into the black canvas, so white type stays readable.
    var page: some View {
        ZStack {
            Color.black
            RadialGradient(colors: [colors[0].opacity(self == .training ? 0.42 : 0.62), colors[1].opacity(0.28), .clear],
                           center: UnitPoint(x: 0.5, y: -0.1), startRadius: 4, endRadius: 230)
        }
    }
}

enum WatchInk {
    static let primary = Color.white
    static let secondary = Color.white.opacity(0.66)
    static let tertiary = Color.white.opacity(0.42)
    /// Dark ink on a lemon card.
    static let onLemon = Color(rgb: 0x16171A)
}

/// A thin big number with a small unit (V9).
struct WatchFigure: View {
    let value: String
    var unit: String?
    var size: CGFloat = 44

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(value)
                .font(.system(size: size, weight: .thin, design: .rounded).monospacedDigit())
                .contentTransition(.numericText())
            if let unit {
                Text(unit)
                    .font(.system(size: max(11, size * 0.28), weight: .medium))
                    .foregroundStyle(WatchInk.secondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

/// A small quiet label above a value.
struct WatchEyebrow: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(WatchInk.secondary)
    }
}

/// Ten dots = checkpoints; a glass capsule covers the reached ones like a highlighter (the app's `DotProgressBar`).
struct WatchDotBar: View {
    /// 0 … 1.
    let value: Double
    var dots = 10
    var tint: Color = AppTheme.spark

    var body: some View {
        GeometryReader { proxy in
            let reached = Int((min(max(value, 0), 1) * Double(dots)).rounded())
            let step = proxy.size.width / CGFloat(dots)
            ZStack(alignment: .leading) {
                if reached > 0 {
                    Capsule()
                        .fill(tint.opacity(0.28))
                        .overlay(Capsule().strokeBorder(tint.opacity(0.55), lineWidth: 0.5))
                        .frame(width: step * CGFloat(reached), height: 12)
                }
                HStack(spacing: 0) {
                    ForEach(0..<dots, id: \.self) { index in
                        Circle()
                            .fill(index < reached ? tint : Color.white.opacity(0.22))
                            .frame(width: 5, height: 5)
                            .frame(width: step)
                    }
                }
            }
            .frame(height: 12)
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

/// Glass for everything pressable.
struct WatchGlassButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(prominent ? WatchInk.onLemon : WatchInk.primary)
            .frame(maxWidth: .infinity, minHeight: 40)
            .padding(.horizontal, 8)
            .background {
                if prominent {
                    Capsule().fill(AppTheme.spark)
                } else {
                    Capsule().fill(Color.white.opacity(0.14))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.5))
                }
            }
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == WatchGlassButtonStyle {
    static var glass: WatchGlassButtonStyle { WatchGlassButtonStyle() }
    static var spark: WatchGlassButtonStyle { WatchGlassButtonStyle(prominent: true) }
}

/// A rounded glass row: an icon in the tone's colour, a title and a quiet detail.
struct WatchRow: View {
    let icon: String
    let title: String
    var detail: String?
    var tint: Color = WatchInk.secondary

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(2)
                if let detail {
                    Text(detail)
                        .font(.system(size: 12))
                        .foregroundStyle(WatchInk.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 10)
        .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// The lemon training card (light card, dark ink).
struct WatchLemonCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .foregroundStyle(WatchInk.onLemon)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [Color(rgb: 0xF7F2C6), Color(rgb: 0xF5F08C), Color(rgb: 0xE9E6B8)],
                               startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
    }
}

enum WatchFormat {
    static func hours(_ value: Double) -> String {
        let minutes = Int((value * 60).rounded())
        return minutes % 60 == 0 ? "\(minutes / 60) h" : tr("\(minutes / 60) h \(minutes % 60) min")
    }

    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }

    static func weekday(_ date: Date) -> String {
        Calendar.current.isDateInToday(date) ? "Today"
            : Calendar.current.isDateInTomorrow(date) ? "Tomorrow"
            : date.formatted(.dateTime.weekday(.wide))
    }
}

extension TrainingCalendar.Item.Kind {
    /// The calendar's four kinds, four colours (+ a day off), on the wrist.
    var watchColor: Color {
        switch self {
        case .workout: Color(rgb: 0xFB7A35)
        case .practice: Color(rgb: 0x5B8DEF)
        case .game: Color(rgb: 0x34C77B)
        case .mobility: Color(rgb: 0x3FD0E0)
        case .off: Color.white.opacity(0.4)
        }
    }

    var watchIcon: String {
        switch self {
        case .workout: "dumbbell.fill"
        case .practice: "figure.run"
        case .game: "sportscourt.fill"
        case .mobility: "figure.cooldown"
        case .off: "moon.zzz.fill"
        }
    }
}
