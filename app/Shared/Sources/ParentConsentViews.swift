import SwiftUI

/// Whether a parent's OK is still missing (under 16 in the EU, `ParentConsent`).
/// Reads the same UserDefaults keys through `@AppStorage`, so a view using it
/// redraws the moment the answer arrives.
struct ParentConsentGate: DynamicProperty {
    @AppStorage(ParentConsentStore.statusKey) private var statusRaw = ""
    @AppStorage(ParentConsentStore.neededUntilKey) private var neededUntil: Double = 0

    var isNeeded: Bool {
        ParentConsent.allowsServer(neededUntil: neededUntil > 0 ? Date(timeIntervalSince1970: neededUntil) : nil,
                                   approved: statusRaw == ParentConsentStore.Status.approved.rawValue) == false
    }
}

@MainActor
enum ParentConsentRegion {
    /// The phone's region decides, read whenever the birth date is known.
    static func refresh(birthDate: Date) {
        ParentConsentStore.refresh(birthDate: birthDate, regionCode: Locale.current.region?.identifier)
    }
}

/// Where a server feature would be while a parent's OK is missing: one calm
/// line and "Ask a parent". Checks the answer when it appears and on every
/// return to the app (at most every few minutes), never in a loop.
struct ParentConsentCard: View {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(ParentConsentStore.statusKey) private var statusRaw = ""
    @State private var asking = false
    @State private var checking = false

    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    private var status: ParentConsentStore.Status { ParentConsentStore.Status(rawValue: statusRaw) ?? .notAsked }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(line)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if status == .pending {
                Button(checking ? "Checking…" : "Check again") { Task { await check(force: true) } }
                    .buttonStyle(.secondary)
                    .disabled(checking)
                Button("Ask someone else") { asking = true }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(minHeight: 44)
            } else {
                Button("Ask a parent") { asking = true }
                    .buttonStyle(.secondary)
            }
        }
        .cardStyle(padding: 16)
        .sheet(isPresented: $asking) { AskParentSheet() }
        .task(id: scenePhase) {
            if scenePhase == .active { await check(force: false) }
        }
    }

    private var line: String {
        switch status {
        case .pending:
            "Waiting for \(ParentConsentStore.parentEmail() ?? "your parent") to answer. Until then, everything stays on this phone."
        case .declined:
            "Your parent said no, so everything stays on this phone. Your training works the same."
        case .expired:
            "The request ran out after 14 days. Everything stays on this phone until a parent agrees."
        case .notAsked, .approved:
            "You're under 16, so a parent agrees before anything leaves this phone — backup, teams and sharing. Your training works the same."
        }
    }

    private func check(force: Bool) async {
        checking = true
        await ParentConsentCheck.checkIfDue(apiClient: apiClient, force: force)
        checking = false
    }
}

/// The athlete types a parent's email; the parent gets one email with what
/// AthleteOS keeps on its server and decides on the page it links to.
struct AskParentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var firstName = ""
    @State private var sending = false
    @State private var message: String?

    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    private var trimmedEmail: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Headline([.strong("Ask a parent."), .soft(" They get one email that explains what AthleteOS keeps, and decide with one tap.")], size: 30)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("With their OK")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                        ForEach(["Sign in with Apple and an encrypted backup", "Your coach's team, if you join one",
                                 "Parent summary and shared workouts"], id: \.self) { line in
                            Label(line, systemImage: "checkmark")
                                .font(.footnote)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text("Apple Health data and what you write stay on this phone either way.")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.mutedText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    TextField("Parent's email", text: $email)
                        #if os(iOS)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .textContentType(.emailAddress)
                        #endif
                        .autocorrectionDisabled()
                        .font(.title3)
                        .padding(16)
                        .background(AppTheme.fill, in: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                    VStack(alignment: .leading, spacing: 6) {
                        TextField("Your first name (optional)", text: $firstName)
                            #if os(iOS)
                            .textContentType(.givenName)
                            #endif
                            .font(.title3)
                            .padding(16)
                            .background(AppTheme.fill, in: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                        Text("So they know who's asking. It's only used in the email.")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    if let message {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(AppTheme.red)
                    }
                    Button(sending ? "Sending…" : "Send the email") { Task { await send() } }
                        .buttonStyle(.primary)
                        .disabled(sending || !trimmedEmail.contains("@") || !trimmedEmail.contains("."))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .containerRelativeFrame(.horizontal)
            }
            .appScreen()
            .toolbar {
                CloseToolbarItem { dismiss() }
            }
        }
    }

    private func send() async {
        sending = true
        defer { sending = false }
        let name = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            let created = try await apiClient.askParent(email: trimmedEmail.lowercased(), firstName: name.isEmpty ? nil : name)
            ParentConsentStore.saveRequest(id: created.id, secret: created.pollSecret, parentEmail: trimmedEmail.lowercased())
            dismiss()
        } catch APIClient.APIError.http(status: 400, _) {
            message = "That doesn't look like an email address."
        } catch APIClient.APIError.http(status: 429, _) {
            message = "You've asked a few times already. Try again in an hour."
        } catch {
            message = "Couldn't reach the server — check your connection."
        }
    }
}
