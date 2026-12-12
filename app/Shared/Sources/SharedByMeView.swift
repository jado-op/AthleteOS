import SwiftUI

/// Workouts this athlete shared with a code: anyone with the code can open
/// them, so each can be taken back for good.
struct SharedByMeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var workouts: [APIClient.MySharedWorkout]?
    @State private var message: String?
    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(onLeading: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s) {
                    ScreenTitle("Shared workouts", subtitle: "Anyone with the code can open these. Stop sharing and the code stops working.")
                        .padding(.bottom, Space.s)
                    if let message {
                        Text(message).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                    }
                    if let workouts {
                        if workouts.isEmpty {
                            Text("You haven't shared a workout.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        ForEach(workouts) { workout in
                            HStack(spacing: Space.s) {
                                VStack(alignment: .leading, spacing: Space.xxs) {
                                    Text(workout.title).font(.body.weight(.medium)).foregroundStyle(AppTheme.ink)
                                    Text(tr("\(workout.code) · \(workout.itemCount) exercises"))
                                        .font(.subheadline.monospacedDigit())
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                Spacer(minLength: 0)
                                Button("Stop sharing") { Task { await stop(workout) } }
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.danger)
                                    .frame(minHeight: 44)
                            }
                            .padding(Layout.tile)
                            .glassSurface(cornerRadius: Radius.tile)
                        }
                    } else {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 56)
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            .task { await load() }
        }
        .appScreen()
    }

    private func load() async {
        guard let token = try? KeychainTokenStore().read() else {
            workouts = []
            message = "Sign in to see what you shared."
            return
        }
        do {
            workouts = try await apiClient.mySharedWorkouts(sessionToken: token)
        } catch {
            workouts = []
            message = "Couldn't load them — check your connection."
        }
    }

    private func stop(_ workout: APIClient.MySharedWorkout) async {
        guard let token = try? KeychainTokenStore().read() else { return }
        do {
            try await apiClient.stopSharing(code: workout.code, sessionToken: token)
            withAnimation { workouts?.removeAll { $0.code == workout.code } }
        } catch {
            message = "Couldn't stop sharing — try again."
        }
    }
}
