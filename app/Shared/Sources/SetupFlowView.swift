import SwiftData
import SwiftUI

/// §15 onboarding after sign-in: "pick your sport, then position → season
/// dates (with sensible defaults per sport, editable) → equipment you
/// actually have access to → do you train under a coach → downloads your
/// sport pack." Only the sport choice is required; everything else has a
/// sensible default and a Skip.
@MainActor
public struct SetupFlowView: View {
    let athlete: Athlete
    @Environment(\.modelContext) private var modelContext

    private enum Step: Int, CaseIterable {
        case sport, position, season, equipment, finishing
    }

    @State private var step: Step = .sport
    @State private var sportSlug: String?
    @State private var positionSlug: String?
    @State private var formatSlug: String?
    @State private var seasonStart = Date.now
    @State private var seasonEnd = Date.now
    @State private var equipment: Set<String> = []
    @State private var trainsUnderCoach: Bool?
    @State private var finishingMessage = "Building your plan…"

    public init(athlete: Athlete) {
        self.athlete = athlete
    }

    private var sport: SportInfo? { sportSlug.flatMap { allSportsBySlug[$0] } }

    /// One bar across the whole first run: age and sign-in filled the first 40%.
    private var progress: Double {
        0.4 + 0.6 * Double(step.rawValue + 1) / Double(Step.allCases.count - 1)
    }

    public var body: some View {
        Group {
            switch step {
            case .sport:
                QuestionStep(
                    progress: progress, question: "What's your sport?", hint: "Your plan is built around it. Add more sports later in Me.",
                    buttonEnabled: sportSlug != nil, tone: .game, onContinue: chooseSport
                ) {
                    SportChooser(selection: $sportSlug)
                }
            case .position:
                QuestionStep(
                    progress: progress, question: sport?.positions.isEmpty == false ? "What position do you play?" : "How do you play?",
                    hint: sport?.positions.isEmpty == false ? "Each position needs different things — a goalkeeper trains differently from a midfielder." : "Your plan uses the drills for the way you play.",
                    onBack: { go(.sport) }, tone: .game, onContinue: { go(.season) }
                ) {
                    if let sport {
                        PositionChooser(sport: sport, selection: $positionSlug, format: $formatSlug)
                    }
                }
            case .season:
                QuestionStep(
                    progress: progress, question: "When's your season?", hint: tr("We filled in the usual dates for \(sport?.name ?? "your sport"). Adjust them to your team's."),
                    onBack: { go(sport?.hasRoleChoice == true ? .position : .sport) }, tone: .game, onContinue: { go(.equipment) }
                ) {
                    SeasonEditor(start: $seasonStart, end: $seasonEnd)
                }
            case .equipment:
                QuestionStep(
                    progress: progress, question: "What can you train with?", hint: "Only pick what you actually have access to. Nothing is fine too.",
                    buttonTitle: "Finish setup", onBack: { go(.season) }, tone: .training, onContinue: finish
                ) {
                    EquipmentChooser(selection: $equipment)
                }
            case .finishing:
                finishingView
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    /// V8: one big sentence while the plan builds — nothing else to look at.
    private var finishingView: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            Spacer()
            Image(systemName: sportSlug.map(SportIcon.name(for:)) ?? "sportscourt.fill")
                .scaledFont(size: 34, weight: .light, relativeTo: .largeTitle)
                .foregroundStyle(AuraTone.training.mark)
                .accessibilityHidden(true)
            Headline([.strong(finishingMessage),
                      .soft(tr(" Downloading your \(sport?.name ?? "sport") library and generating this week."))], size: 34)
            ProgressView()
                .tint(AppTheme.ink)
            Spacer()
        }
        .padding(.horizontal, Layout.page)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appScreen()
    }

    private func go(_ next: Step) {
        step = next
    }

    private func chooseSport() {
        guard let sport else { return }
        let defaults = SeasonDefaults.dates(for: sport)
        seasonStart = defaults.start
        seasonEnd = defaults.end
        positionSlug = nil
        formatSlug = nil
        go(sport.hasRoleChoice ? .position : .season)
    }

    private func finish() {
        guard let sport else { return }
        go(.finishing)
        Task {
            // The library downloads in the background; a slow signal never
            // holds the first plan for more than a few seconds (the sport's
            // profile is compiled in).
            let context = modelContext
            Task { await SportPackInstaller.install(slug: sport.slug, context: context) }
            for _ in 0..<10 {
                if (try? DownloadedPackRecorder(context: context).isDownloaded(slug: sport.slug, atLeastVersion: 0)) == true { break }
                try? await Task.sleep(for: .milliseconds(500))
            }
            athlete.equipmentAvailable = Array(equipment).sorted()
            athlete.trainsUnderCoach = trainsUnderCoach ?? false
            modelContext.insert(AthleteSport(
                sportSlug: sport.slug, positionSlug: positionSlug, formatSlug: formatSlug,
                seasonStart: seasonStart, seasonEnd: seasonEnd, isPrimary: true, athlete: athlete
            ))
            try? modelContext.save()
        }
    }
}

/// Downloads one sport's pack if it can. §3 offline-first: the sport's
/// profile is compiled in, so a failed download never blocks anything.
@MainActor
enum SportPackInstaller {
    static func install(slug: String, context: ModelContext) async {
        let client = APIClient(baseURL: AppConfig.backendBaseURL)
        let downloader = PackDownloader(client: client, packsDirectory: AppConfig.packsDirectory())
        guard let manifest = try? await downloader.fetchManifest() else { return }
        for pack in manifest.packs where pack.slug == slug || pack.slug == "core" {
            if (try? await downloader.download(slug: pack.slug, manifest: manifest)) != nil {
                try? DownloadedPackRecorder(context: context).record(slug: pack.slug, version: pack.version)
            }
        }
    }
}
