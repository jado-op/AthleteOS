import SwiftUI
#if os(iOS) && !APP_EXTENSION
import UIKit
#endif

/// iPad coach mode (25): the readiness board as big tiles, and a full-screen
/// "sideline mode" that refreshes itself and keeps the screen on.
enum BoardBand {
    static func color(_ band: String?) -> Color {
        switch band {
        case "GREEN": AppTheme.green
        case "AMBER": AppTheme.amber
        case "RED": AppTheme.danger
        default: AppTheme.fill
        }
    }

    static func label(_ band: String?) -> String {
        switch band {
        case "GREEN": "Ready"
        case "AMBER": "A bit tired"
        case "RED": "Go easy"
        default: "Checked in"
        }
    }

    /// Who the coach should look at first: paused, red, amber, no check-in, green.
    static func rank(_ member: APIClient.TeamReadiness.Member) -> Int {
        if member.health?.paused == true { return 0 }
        switch member.checkedInToday ? member.readiness : nil {
        case "RED": return 1
        case "AMBER": return 2
        case nil: return 3
        default: return 4
        }
    }

    static func sorted(_ members: [APIClient.TeamReadiness.Member]) -> [APIClient.TeamReadiness.Member] {
        members.sorted { lhs, rhs in
            let left = rank(lhs), right = rank(rhs)
            return left == right ? lhs.nickname.localizedCaseInsensitiveCompare(rhs.nickname) == .orderedAscending : left < right
        }
    }
}

/// One athlete as a big tile.
struct ReadinessTile: View {
    let member: APIClient.TeamReadiness.Member
    var large = false

    var body: some View {
        let paused = member.health?.paused == true
        let band: String? = member.checkedInToday ? member.readiness : nil
        let tint: Color = paused ? AppTheme.danger : BoardBand.color(band)
        VStack(alignment: .leading, spacing: large ? Space.s : Space.xs) {
            HStack(spacing: Space.xs) {
                Circle().fill(tint).frame(width: large ? 18 : 14, height: large ? 18 : 14)
                Text(paused ? "Paused" : (member.checkedInToday ? BoardBand.label(band) : "No check-in"))
                    .font((large ? Font.headline : Font.subheadline).weight(.medium))
                    .foregroundStyle(member.checkedInToday || paused ? AppTheme.ink : AppTheme.secondaryText)
            }
            Text(member.nickname)
                .scaledFont(size: large ? 34 : 24, weight: .regular, relativeTo: .title)
                .foregroundStyle(AppTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(tr("\(member.sessionsThisWeek) workouts · \(member.minutesThisWeek) min this week"))
                .font(large ? .subheadline : .caption)
                .foregroundStyle(AppTheme.secondaryText)
            if let pain = member.health?.pain, !pain.areas.isEmpty {
                Text(tr("Pain: \(pain.areas.joined(separator: ", "))"))
                    .font((large ? Font.subheadline : Font.caption).weight(.medium))
                    .foregroundStyle(AppTheme.amber)
                    .lineLimit(2)
            }
            if let step = member.health?.rtpStep {
                Text(tr("Return to play: step \(step)"))
                    .font((large ? Font.subheadline : Font.caption).weight(.medium))
                    .foregroundStyle(AppTheme.ink)
            }
        }
        .frame(maxWidth: .infinity, minHeight: large ? 170 : 130, alignment: .topLeading)
        .padding(large ? Layout.card : Layout.tile)
        // V9: glass tile (a grid tile: the tile radius); the band shows as its dot and word, never a colour wash.
        .glassSurface(cornerRadius: Radius.tile)
        .accessibilityElement(children: .combine)
    }
}

/// The tiles in a grid that fills the width.
struct ReadinessGrid: View {
    let members: [APIClient.TeamReadiness.Member]
    var large = false

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: large ? 240 : 200), spacing: Space.s)], spacing: Space.s) {
            ForEach(Array(BoardBand.sorted(members).enumerated()), id: \.offset) { _, member in
                ReadinessTile(member: member, large: large)
            }
        }
    }
}

#if os(iOS) && !APP_EXTENSION
/// Full screen, for an iPad on the sideline: refreshes every minute and keeps the screen on.
struct SidelineView: View {
    let team: APIClient.Teams.Coached
    @Environment(\.dismiss) private var dismiss
    @State private var board: APIClient.TeamReadiness?
    @State private var updated: Date?
    @State private var failed = false
    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    var body: some View {
        VStack(spacing: 0) {
        SheetTopBar(onLeading: { dismiss() })
        ScrollView {
            VStack(alignment: .leading, spacing: Space.l) {
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text("Sideline").font(.footnote.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                    Text(team.name).font(.system(size: 44, weight: .light)).foregroundStyle(AppTheme.ink)
                }
                .padding(.bottom, Space.xxs)
                summary
                if let members = board?.members, !members.isEmpty {
                    ReadinessGrid(members: members, large: true)
                } else if board != nil {
                    EmptyNote(systemImage: "person.3", title: "No athletes yet.")
                } else {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                }
                Text(footer).font(.footnote).foregroundStyle(failed ? AppTheme.danger : AppTheme.secondaryText)
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Layout.titleTop)
            .padding(.bottom, Space.xl)
        }
        }
        .appScreen()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .task {
            while !Task.isCancelled {
                await load()
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    private var summary: some View {
        let members = board?.members ?? []
        let counts: [(String, Int, Color)] = [
            ("Ready", members.filter { $0.checkedInToday && $0.readiness == "GREEN" }.count, AppTheme.green),
            ("Tired", members.filter { $0.checkedInToday && $0.readiness == "AMBER" }.count, AppTheme.amber),
            ("Go easy", members.filter { $0.checkedInToday && $0.readiness == "RED" }.count, AppTheme.danger),
            ("Paused", members.filter { $0.health?.paused == true }.count, AppTheme.danger),
            ("No check-in", members.filter { !$0.checkedInToday }.count, AppTheme.secondaryText),
        ]
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: Space.s)], spacing: Space.s) {
            ForEach(counts, id: \.0) { item in
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text("\(item.1)").font(.system(size: 40, weight: .light).monospacedDigit()).foregroundStyle(item.2)
                    Text(item.0).font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Layout.tile)
                .glassSurface(cornerRadius: Radius.tile)
            }
        }
    }

    private var footer: String {
        if failed { return "Couldn't refresh — check the connection. Trying again every minute." }
        guard let updated else { return "Loading…" }
        return tr("Updated \(updated.formatted(date: .omitted, time: .shortened)) · refreshes every minute · screen stays on")
    }

    private func load() async {
        guard let token = try? KeychainTokenStore().read() else { failed = true; return }
        let calendar = Calendar.current
        do {
            board = try await apiClient.teamReadiness(teamID: team.id, today: CampusReview.dayKey(.now, calendar: calendar),
                                                      weekStart: CampusLog.weekKey(.now, calendar: calendar), sessionToken: token)
            updated = .now
            failed = false
        } catch {
            failed = true
        }
    }
}
#endif
