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
    @ObservedObject private var navigation = AcademyNavigation.shared

    var body: some View {
        HStack(spacing: Space.s) {
            ProfileButton(name: name)
            Spacer(minLength: 0)
            // V9: the app's one segmented switch (glass track, charcoal thumb that slides).
            SegmentSwitch(options: Array(AcademyPage.allCases), selection: $navigation.page) { $0.title }
            Spacer(minLength: 0)
            // Balances the profile button (40 pt), so the switch sits in the middle.
            Color.clear.frame(width: Layout.barButton, height: Layout.barButton)
        }
        // No extra top padding (owner, 2026-12-08: "the profile button on all pages on the exact same pixel"):
        // every tab's scroll content starts Space.xs down, the bar is 44 pt on each.
    }
}

struct AcademyTabView: View {
    let athlete: Athlete
    let week: GeneratedWeek?
    let onPlanInputsChanged: () -> Void
    @ObservedObject private var navigation = AcademyNavigation.shared

    var body: some View {
        Group {
            switch navigation.page {
            case .twin: AcademyHomeView(athlete: athlete)
            case .campus: CampusPage(athlete: athlete)
            }
        }
        // Twin ↔ Campus is switched many times a day: the page changes at once, no cross-fade (remove-animations).
        .transaction(value: navigation.page) { $0.animation = nil }
        .onAppear(perform: openLessonsIfAsked)
        .onChange(of: navigation.showingLessons) { openLessonsIfAsked() }
    }

    /// Old routes asked for the lessons sheet: they open the Campus page now.
    private func openLessonsIfAsked() {
        guard navigation.showingLessons else { return }
        navigation.showingLessons = false
        withAnimation(.easeInOut(duration: 0.2)) { navigation.page = .campus }
    }
}
