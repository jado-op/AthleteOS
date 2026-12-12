import SwiftUI

/// Me isn't a tab any more (the Academy took its place, owner 2026-11-17):
/// it opens from this round button at the top left of every main tab.
struct OpenMeAction {
    let run: () -> Void
    func callAsFunction() { run() }
}

private struct OpenMeKey: EnvironmentKey {
    static var defaultValue: OpenMeAction? { nil }
}

extension EnvironmentValues {
    var openMe: OpenMeAction? {
        get { self[OpenMeKey.self] }
        set { self[OpenMeKey.self] = newValue }
    }
}

/// The athlete's initial in a glass circle; opens Me.
struct ProfileButton: View {
    let name: String?
    @Environment(\.openMe) private var openMe

    private var initial: String? {
        guard let first = name?.trimmingCharacters(in: .whitespaces).first else { return nil }
        return String(first).uppercased()
    }

    var body: some View {
        if let openMe {
            Button { openMe() } label: {
                Group {
                    if let initial {
                        Text(initial).font(.headline.weight(.medium))
                    } else {
                        Image(systemName: "person.fill").font(.system(size: 16, weight: .medium))
                    }
                }
                .foregroundStyle(AppTheme.ink)
                // The same 44 pt round button as every other top-bar button.
                .frame(width: Layout.barButton, height: Layout.barButton)
                .glassCapsule()
                .overlay { Circle().strokeBorder(AppTheme.brightRed.opacity(0.35), lineWidth: 1) }
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Me: profile and settings")
        }
    }
}

/// The tab's name beside the profile button (owner, 2026-12-09: "die Tabs sollen deren Namen oben anzeigen
/// in der Leiste, wo das Profil auch ist").
struct TabTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(AppTheme.ink)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
    }
}

/// What the top bar's day chip and search ask for. Home answers itself; on the other tabs the request
/// goes to Home (where every day and search sheet lives) and the app switches there.
@MainActor
final class TopBarRoute: ObservableObject {
    static let shared = TopBarRoute()
    enum Request: Equatable { case today, search }
    /// Asked on another tab, waiting for Home to open it.
    @Published var pending: Request?
    /// Raised when the day changes, so every tab's chip reads it again.
    @Published var revision = 0
}

struct TopBarAction {
    let run: (TopBarRoute.Request) -> Void
    func callAsFunction(_ request: TopBarRoute.Request) { run(request) }
}

private struct TopBarActionKey: EnvironmentKey {
    static var defaultValue: TopBarAction? { nil }
}

extension EnvironmentValues {
    var topBarAction: TopBarAction? {
        get { self[TopBarActionKey.self] }
        set { self[TopBarActionKey.self] = newValue }
    }
}

/// The one top bar of every tab (owner, 2026-12-09): profile and the tab's name on the left; the kind of day
/// and search on the right, side by side.
struct TabTopBar: View {
    let name: String?
    let title: String
    @Environment(\.topBarAction) private var action
    @ObservedObject private var route = TopBarRoute.shared
    @State private var appeared = 0

    private var status: DayStatus { _ = route.revision; _ = appeared; return DayStatusStore.status() }
    private var said: DayAnswer? { _ = route.revision; _ = appeared; return TodayEngine.said(on: .now) }

    private var chipTitle: String {
        guard status == .active, let said else { return status.title }
        return tr("Today: \(said.label)")
    }

    private var chipImage: String {
        guard status == .active, let first = said?.ordered.first else { return status.systemImage }
        return first.systemImage
    }

    var body: some View {
        HStack(spacing: Space.xs) {
            ProfileButton(name: name)
            TabTitle(title: title)
                .fixedSize()
                .padding(.horizontal, Space.xxs)
            Spacer(minLength: Space.xxs)
            if let action {
                // A normal day: what's on today (the athlete's word), changeable any time. Sick, travel or holiday:
                // that status.
                Button { action(.today) } label: {
                    HStack(spacing: Space.xs) {
                        Image(systemName: chipImage)
                            .foregroundStyle(status == .active ? AppTheme.secondaryText : AppTheme.brand)
                            .accessibilityHidden(true)
                        Text(chipTitle)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Image(systemName: "chevron.down")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .accessibilityHidden(true)
                    }
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .padding(.horizontal, Space.s)
                    .frame(minHeight: 40)
                    .glassCapsule()
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(tr("Today is: \(chipTitle). Change what's on today."))
                // A long day ("game + something light") truncates instead of pushing search off the screen
                // (profile, name and search have fixed sizes; the spacer gives way first).
                Button { action(.search) } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 40, height: 40)
                        .glassCapsule()
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Search")
                .accessibilityHint("Find any part of the app, a workout, a lesson or an exercise")
            }
        }
        .onAppear { appeared += 1 }
    }
}

/// The top bar for tabs without one of their own.
struct ProfileButtonBar: View {
    let name: String?
    var title: String = ""

    var body: some View {
        TabTopBar(name: name, title: title)
    }
}
