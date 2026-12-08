import SwiftUI

/// The Academy tab: two pages under one quiet switch (owner, 2026-11-19) —
/// Twin (the athlete as widgets, with Trends) and Campus (questions that form
/// a picture of them, the lessons and long reads). The training calendar is in
/// the Workout tab (owner, 2026-11-26).
enum AcademyPage: String, CaseIterable, Sendable {
    case twin, campus

    var title: String {
        switch self {
        case .twin: "Twin"
        case .campus: "Campus"
        }
    }
}

@MainActor
final class AcademyNavigation: ObservableObject {
    static let shared = AcademyNavigation()
    @Published var page: AcademyPage = .twin
    /// Set to open the Campus page (e.g. a lesson picked in a briefing).
    @Published var showingLessons = false
    /// A briefing to open (Home's "Next step · read").
    @Published var pendingBriefingID: String?
    /// Home's "Meet your twin": open the interview.
    @Published var pendingInterview = false
    /// A page of the twin to open on arrival ("trends", "tests"): search
    /// lands in the one home of each thing, not in a copy on Home.
    @Published var pendingTwinSheet: String?

    /// Every "why" that comes from the twin opens the twin line behind it:
    /// the Academy's Twin page — at the top ("top": the hero leads with a plan
    /// change this week), or at a part ("know", "learning").
    static let openTwinRequested = Notification.Name("AcademyNavigation.openTwin")

    func openTwin(_ part: String = "top") {
        page = .twin
        pendingTwinSheet = part
        NotificationCenter.default.post(name: Self.openTwinRequested, object: nil)
    }
}

/// The Workout tab's own routes: the training calendar (what you did lives
/// next to what to do; owner, 2026-11-26 — it left the Academy).
@MainActor
final class WorkoutNavigation: ObservableObject {
    static let shared = WorkoutNavigation()
    @Published var showingCalendar = false
}

/// The top of every page: the profile button and the Twin · Campus switch.
struct AcademyPageSwitcher: View {
    let name: String?
    /// The tab's name beside the profile button ("Twin", "Campus").
    var title: String? = nil

    var body: some View {
        HStack(spacing: Space.s) {
            ProfileButton(name: name)
            if let title { TabTitle(title: title) }
            Spacer(minLength: 0)
            // Twin and Campus are tabs now (owner, 2026-12-08): no switch, the bar keeps its 44 pt so the
            // profile button sits on the same pixel as on every tab.
            Color.clear.frame(width: Layout.barButton, height: Layout.barButton)
        }
        // No extra top padding (owner, 2026-12-08: "the profile button on all pages on the exact same pixel"):
        // every tab's scroll content starts Space.xs down, the bar is 44 pt on each.
    }
}
