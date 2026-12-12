import SwiftData
import SwiftUI

extension QualityGroup {
    var color: Color {
        switch self {
        case .speed: AppTheme.orange
        case .power: AppTheme.brand
        case .strength: AppTheme.blue
        case .endurance: AppTheme.green
        case .control: AppTheme.purple
        }
    }

    var systemImage: String {
        switch self {
        case .speed: "hare.fill"
        case .power: "bolt.fill"
        case .strength: "dumbbell.fill"
        case .endurance: "heart.fill"
        case .control: "figure.mind.and.body"
        }
    }

    var displayName: String {
        rawValue.capitalized
    }
}

struct RankedQuality: Identifiable {
    let quality: QualityInfo
    let weight: Double
    var id: String { quality.id }
}

extension SportSkill {
    /// The skill's qualities, strongest first.
    var rankedQualities: [RankedQuality] {
        qualityWeights
            .sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            .compactMap { entry in qualitiesBySlug[entry.key].map { RankedQuality(quality: $0, weight: entry.value) } }
    }
}

enum ImproveRoute: Hashable {
    case setup(skillSlug: String)
    case block(skillSlug: String, gameDate: Date, seed: String, isSaved: Bool)
}

/// §8's skill menu — "the screen worth the most care." Three taps, no
/// typing: a skill, a game date, a dated plan that explains itself.
struct ImproveView: View {
    let athlete: Athlete
    let apiClient: APIClient
    let onPlanInputsChanged: () -> Void

    @Query(sort: \SkillBlock.generatedAt, order: .reverse) private var allSkillBlocks: [SkillBlock]
    @Environment(\.modelContext) private var modelContext
    @State private var blockPendingDelete: SkillBlock?
    @State private var path: [ImproveRoute] = []
    @State private var searchText = ""

    /// Opened from search: straight to one skill's plan.
    init(athlete: Athlete, apiClient: APIClient, onPlanInputsChanged: @escaping () -> Void,
         initialSkillSlug: String? = nil) {
        self.athlete = athlete
        self.apiClient = apiClient
        self.onPlanInputsChanged = onPlanInputsChanged
        _path = State(initialValue: initialSkillSlug.map { [.setup(skillSlug: $0)] } ?? [])
    }

    private var sportSlug: String? { athlete.activeSport?.sportSlug }
    private var sportInfo: SportInfo? { sportSlug.flatMap { allSportsBySlug[$0] } }

    private var skills: [SportSkill] {
        let all = sportInfo?.skills ?? []
        return FuzzySearch.rank(all, query: searchText, fields: CatalogueSearch.fields)
    }

    private var savedBlocks: [SkillBlock] {
        allSkillBlocks.filter { $0.athlete?.id == athlete.id && $0.sportSlug == sportSlug }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                // Rhythm: the title block → the first section 24, sections 32 apart, a section's parts 12 apart.
                VStack(alignment: .leading, spacing: Space.xl) {
                    VStack(alignment: .leading, spacing: Space.s) {
                        Headline([.strong("Improve."), .soft(" Extra training for the one thing you want to get better at.")], size: 32)
                        HStack(spacing: Space.xs) {
                            Text("Training for")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                            SportSwitcher(athlete: athlete, onChanged: onPlanInputsChanged)
                        }
                    }
                    VStack(alignment: .leading, spacing: Layout.section) {
                        if !savedBlocks.isEmpty {
                            savedSection
                        }
                        VStack(alignment: .leading, spacing: Space.s) {
                            SectionHeader("What do you want to improve?", subtitle: "Choose one skill.")
                            howItWorks
                            searchField
                            skillGrid
                        }
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            .appScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ImproveRoute.self) { route in
                switch route {
                case .setup(let skillSlug):
                    if let skill = sportInfo?.skills.first(where: { $0.slug == skillSlug }) {
                        SkillSetupView(athlete: athlete, skill: skill) { gameDate in
                            let seed = "\(athlete.id)-\(skill.slug)-\(Int(gameDate.timeIntervalSince1970))"
                            path.append(.block(skillSlug: skill.slug, gameDate: gameDate, seed: seed, isSaved: false))
                        }
                    }
                case .block(let skillSlug, let gameDate, let seed, let isSaved):
                    if let skill = sportInfo?.skills.first(where: { $0.slug == skillSlug }) {
                        SkillBlockView(athlete: athlete, skill: skill, gameDate: gameDate, seed: seed, alreadySaved: isSaved) {
                            path.removeAll()
                        }
                    }
                }
            }
        }
    }

    private var howItWorks: some View {
        HStack(spacing: 0) {
            step(1, "Choose a skill", "target")
            connector
            step(2, "Set your game", "calendar")
            connector
            step(3, "Get the plan", "list.bullet.clipboard")
        }
        .cardStyle()
    }

    private func step(_ number: Int, _ title: String, _ icon: String) -> some View {
        VStack(spacing: Space.xs) {
            // V9: a thin glyph in a glass circle (these explain; they aren't buttons).
            Image(systemName: icon)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 44, height: 44)
                .background(AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tr("Step \(number): \(title)"))
    }

    private var connector: some View {
        Rectangle()
            .fill(AppTheme.hairline)
            .frame(width: 18, height: 2)
            // Optical: lifts the line to the glyphs' centre (above the one-line step title).
            .padding(.bottom, 22)
    }

    private var searchField: some View {
        HStack(spacing: Space.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
            TextField(tr("Search \(sportInfo?.name.lowercased() ?? "") skills"), text: $searchText)
                .foregroundStyle(AppTheme.ink)
        }
        .fieldSurface()
    }

    @ViewBuilder
    private var skillGrid: some View {
        if skills.isEmpty {
            EmptyNote(systemImage: sportInfo == nil ? "sportscourt" : "magnifyingglass",
                      title: sportInfo == nil ? "Pick a sport first — the skill menu works from your sport." : tr("No skill matches \"\(searchText)\"."))
                .glassSurface()
        } else {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                ForEach(skills, id: \.slug) { skill in
                    NavigationLink(value: ImproveRoute.setup(skillSlug: skill.slug)) {
                        skillCard(skill)
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
    }

    private func skillCard(_ skill: SportSkill) -> some View {
        let top = skill.rankedQualities.prefix(2)
        let group = top.first?.quality.group ?? .power
        return VStack(alignment: .leading, spacing: Space.xxs) {
            // V9: a quiet glyph in a glass circle — no tinted tile.
            Image(systemName: group.systemImage)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 44, height: 44)
                .background(AppTheme.glass, in: Circle())
                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                .accessibilityHidden(true)
                .padding(.bottom, Space.xs)
            Text(skill.name)
                .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Needs " + top.map { $0.quality.shortName.lowercased() }.joined(separator: " and "))
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(2)
        }
        // A grid tile: 16 inside, the tile radius, as tall as the other tile in its row.
        .frame(maxWidth: .infinity, minHeight: 130, maxHeight: .infinity, alignment: .topLeading)
        .padding(Layout.tile)
        .glassSurface(cornerRadius: Radius.tile)
    }

    private var savedSection: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Your skill plans", subtitle: "Today's drills from these also show on your Today screen.")
            ForEach(savedBlocks) { saved in
                HStack(spacing: Space.s) {
                    NavigationLink(value: ImproveRoute.block(skillSlug: saved.skillSlug, gameDate: saved.targetDate, seed: saved.seed, isSaved: true)) {
                        HStack(spacing: Space.s) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 17, weight: .regular))
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 44, height: 44)
                                .background(AppTheme.glass, in: Circle())
                                .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Space.xxs) {
                                Text(sportInfo?.skills.first { $0.slug == saved.skillSlug }?.name ?? displayName(forSlug: saved.skillSlug))
                                    .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                                    .foregroundStyle(AppTheme.ink)
                                Text(tr("Game on \(saved.targetDate.formatted(.dateTime.weekday(.abbreviated).month().day()))"))
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            Spacer(minLength: Space.xs)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.pressable)
                    Button {
                        blockPendingDelete = saved
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(AppTheme.danger)
                            .frame(width: 44, height: 44)
                            .background(AppTheme.glass, in: Circle())
                            .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Delete this skill plan")
                }
                // A row card: 16 to the sides, like every list row.
                .padding(.horizontal, Layout.tile)
                .padding(.vertical, Space.s)
                .cardStyle(padding: 0)
            }
        }
        .confirmationDialog(
            "Delete this skill plan?", isPresented: Binding(
                get: { blockPendingDelete != nil }, set: { if !$0 { blockPendingDelete = nil } }
            ), titleVisibility: .visible
        ) {
            Button("Delete plan", role: .destructive) {
                if let block = blockPendingDelete { try? SkillBlockStore(modelContext: modelContext).delete(block) }
                blockPendingDelete = nil
            }
            Button("Cancel", role: .cancel) { blockPendingDelete = nil }
        } message: {
            Text("Its drills stop showing on your Home screen. Your logged workouts stay.")
        }
    }
}

/// Step two: "My next game is…" plus what the skill actually depends on.
struct SkillSetupView: View {
    let athlete: Athlete
    let skill: SportSkill
    let onBuild: (Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var gameDate: Date
    @State private var catalogue = Catalogue()
    @State private var detailItem: CatalogueItem?

    init(athlete: Athlete, skill: SportSkill, onBuild: @escaping (Date) -> Void) {
        self.athlete = athlete
        self.skill = skill
        self.onBuild = onBuild
        let nextGame = AthleteStats.upcomingCompetitions(athlete).first?.date
        _gameDate = State(initialValue: nextGame ?? Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now)
    }

    private var upcomingGames: [Competition] {
        Array(AthleteStats.upcomingCompetitions(athlete).prefix(3))
    }

    /// Drills written for exactly this skill, then the library items that
    /// best match its qualities — "what are the best exercises for this?"
    private var bestDrills: [CatalogueItem] {
        let sport = athlete.activeSport?.sportSlug
        let tagged = catalogue.itemsBySlug.values
            .filter { $0.baseSlug == nil && $0.itemSportSlug == sport && ($0.skills ?? []).contains(skill.slug) }
            .sorted { $0.name < $1.name }
        let weights = skill.qualityWeights
        func score(_ item: CatalogueItem) -> Double {
            item.qualities.reduce(0) { $0 + $1.value * (weights[$1.key] ?? 0) }
        }
        let matched = catalogue.itemsBySlug.values
            .filter { $0.baseSlug == nil && !tagged.contains($0) && ($0.itemSportSlug == nil || $0.itemSportSlug == sport) }
            .sorted { score($0) != score($1) ? score($0) > score($1) : $0.slug < $1.slug }
        return Array((tagged + matched).prefix(8))
    }

    var body: some View {
        StepScaffold(
            progress: 0.66, title: skill.name, subtitle: "When is your next game?",
            buttonTitle: "Build my plan", onClose: { dismiss() }, onContinue: { onBuild(gameDate) }
        ) {
            VStack(alignment: .leading, spacing: Space.s) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Space.xs) {
                        ForEach(upcomingGames) { game in
                            quickChip(tr("Game · \(game.date.formatted(.dateTime.month(.abbreviated).day()))"), date: game.date)
                        }
                        quickChip("In 3 days", date: Calendar.current.date(byAdding: .day, value: 3, to: .now) ?? .now)
                        quickChip("In 1 week", date: Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now)
                        quickChip("In 2 weeks", date: Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now)
                    }
                }
                DatePicker("Game date", selection: $gameDate, in: Calendar.current.startOfDay(for: .now)..., displayedComponents: .date)
                    .labelsHidden()
                    .calendarDatePickerStyle()
                    .tint(AppTheme.accent)
                    .cardStyle(padding: Layout.tile)
            }

            VStack(alignment: .leading, spacing: Space.m) {
                // A card's title: 20 medium.
                Text(tr("What \(skill.name.lowercased()) depends on"))
                    .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    .foregroundStyle(AppTheme.ink)
                ForEach(skill.rankedQualities.prefix(5)) { entry in
                    VStack(alignment: .leading, spacing: Space.xs) {
                        HStack(spacing: Space.xs) {
                            Image(systemName: entry.quality.group.systemImage)
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .accessibilityHidden(true)
                            Text(entry.quality.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                            Spacer()
                        }
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule().fill(AppTheme.fill)
                                Capsule()
                                    .fill(entry.quality.group.color)
                                    .frame(width: proxy.size.width * entry.weight)
                            }
                        }
                        .frame(height: 6)
                        Text(entry.quality.info)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
            }
            .cardStyle()

            if !bestDrills.isEmpty {
                VStack(alignment: .leading, spacing: Space.s) {
                    Text("Best exercises and drills for it")
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    ForEach(bestDrills) { item in
                        Button {
                            detailItem = item
                        } label: {
                            HStack(spacing: Space.s) {
                                ItemThumbnail(item: item, size: 48)
                                VStack(alignment: .leading, spacing: Space.xxs) {
                                    Text(item.name)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(AppTheme.ink)
                                        .multilineTextAlignment(.leading)
                                    Text(item.kind == "drill" ? tr("\(skill.name) drill · \(DoseFormatter.text(item.defaultDose))") : tr("Builds what \(skill.name.lowercased()) needs · \(DoseFormatter.text(item.defaultDose))"))
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(.pressable)
                    }
                }
                .cardStyle()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
        .sheet(item: $detailItem) { item in
            NavigationStack { ItemDetailView(item: item, closes: true) }
        }
    }

    private func quickChip(_ title: String, date: Date) -> some View {
        Button {
            gameDate = date
        } label: {
            Chip(title, isSelected: Calendar.current.isDate(date, inSameDayAs: gameDate))
        }
        .buttonStyle(.pressable)
    }
}

/// Step three: the dated block, day by day, each item explaining itself.
struct SkillBlockView: View {
    let athlete: Athlete
    let skill: SportSkill
    let gameDate: Date
    let seed: String
    let alreadySaved: Bool
    let onFinished: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var block: GeneratedSkillBlock?
    @State private var catalogue = Catalogue()
    @State private var isSaved = false
    @State private var detailItem: CatalogueItem?
    @State private var showingPaywall = false

    private var saveHint: String {
        let remaining = ProGate.remainingSkillBlocks(isPro: ProAccess.isPro, savedBlockDates: SkillBlockStore.quotaDates(for: athlete))
        let base = "Saving puts each day's drills on your Today screen."
        guard let remaining else { return base }
        return base + tr(" \(remaining) of \(ProLimits.freeSkillBlocksPerMonth) free plans left this month.")
    }

    private var trainingDays: Int {
        block?.days.filter { !$0.items.isEmpty }.count ?? 0
    }

    var body: some View {
        VStack(spacing: 0) {
            // The app's flow bar: ‹ back to the game date, in the same place as every other popup's button.
            SheetTopBar(leading: .back, onLeading: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    if let block {
                        hero(block)
                        VStack(alignment: .leading, spacing: Space.s) {
                            expectationCard(block)
                            ForEach(Array(block.days.enumerated()), id: \.offset) { index, day in
                                dayCard(day, dayNumber: index + 1, isLast: index == block.days.count - 1)
                            }
                        }
                        if isSaved {
                            Label("Saved — today's drills show on your Today screen", systemImage: "checkmark.circle.fill")
                                .multilineTextAlignment(.center)
                                .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                                .foregroundStyle(AppTheme.green)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Space.s)
                            Button("Back to your skills", action: onFinished)
                                .buttonStyle(.secondary)
                        } else {
                            VStack(spacing: Space.xs) {
                                Button("Save this plan", action: save)
                                    .buttonStyle(.primary)
                                Text(saveHint)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
        }
        .appScreen()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $detailItem) { item in
            NavigationStack { ItemDetailView(item: item, closes: true) }
        }
        .skillPlanPaywall(isPresented: $showingPaywall, athlete: athlete)
        .task {
            isSaved = alreadySaved
            catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory())
            guard let sportSlug = athlete.activeSport?.sportSlug else { return }
            block = SkillMenuEngine.generate(SkillMenuInput(
                sportSlug: sportSlug, skillSlug: skill.slug, skillName: skill.name,
                qualityWeights: skill.qualityWeights,
                // A saved plan keeps the dates it was made with, so its days
                // don't shift each time it's opened.
                today: athlete.skillBlocks.first { $0.seed == seed }?.generatedAt ?? .now, gameDate: gameDate,
                birthDate: athlete.birthDate, trainsUnderCoach: athlete.trainsUnderCoach,
                equipmentAvailable: Set(athlete.equipmentAvailable), catalogue: catalogue, seed: seed,
                positionSlug: athlete.activeSport?.positionSlug, formatSlug: athlete.activeSport?.formatSlug
            ))
        }
    }

    /// V8: the skill and the game in one sentence; the days to it big on the training card.
    private func hero(_ block: GeneratedSkillBlock) -> some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            Headline([.strong(skill.name), .soft(" for your game on "),
                      .strong(gameDate.formatted(.dateTime.weekday(.wide).month().day())), .soft(".")], size: 32)
            AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.5), radius: 200) {
                VStack(alignment: .leading, spacing: Space.s) {
                    BigFigure("\(block.days.count)", unit: block.days.count == 1 ? "day" : "days", size: 72)
                    HStack(spacing: Space.xs) {
                        ForEach(skill.rankedQualities.prefix(2)) { entry in
                            Text(entry.quality.shortName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .padding(.horizontal, Space.s)
                                .padding(.vertical, Space.xxs)
                                .background(AppTheme.ink.opacity(0.16), in: Capsule())
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func expectationCard(_ block: GeneratedSkillBlock) -> some View {
        HStack(alignment: .top, spacing: Space.s) {
            Image(systemName: "lightbulb")
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text("What to expect")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                Text(block.realisticExpectation)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                Text(tr("\(trainingDays) training days, the heavy work early, sharp and fresh for the game."))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func dayCard(_ day: GeneratedSession, dayNumber: Int, isLast: Bool) -> some View {
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.s) {
                Group {
                    if isLast {
                        Image(systemName: "flag.checkered")
                    } else {
                        Text("\(dayNumber)")
                    }
                }
                // A quiet numbered disc: charcoal stays for the one action.
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(AppTheme.ink)
                .frame(width: 28, height: 28)
                .background(AppTheme.fill, in: Circle())
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(day.date.formatted(.dateTime.weekday(.wide).month().day()))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    Text(day.title)
                        .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                        .foregroundStyle(AppTheme.ink)
                }
                Spacer(minLength: 0)
                if day.estimatedMinutes > 0 {
                    Text(tr("\(day.estimatedMinutes) min"))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.ink)
                        .padding(.horizontal, Space.s)
                        .padding(.vertical, Space.xxs)
                        .background(AppTheme.fill, in: Capsule())
                }
            }
            ForEach(day.items, id: \.order) { item in
                let catalogueItem = catalogue.item(item.itemSlug)
                Button {
                    detailItem = catalogueItem
                } label: {
                    HStack(alignment: .top, spacing: Space.s) {
                        ItemThumbnail(item: catalogueItem, size: 48)
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            Text(catalogueItem?.name ?? displayName(forSlug: item.itemSlug))
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .multilineTextAlignment(.leading)
                            Text(DoseFormatter.text(item.dose))
                                .font(.caption.weight(.medium))
                                .foregroundStyle(AuraTone.training.mark)
                            Text(item.rationale)
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.pressable)
                .disabled(catalogueItem == nil)
            }
            if !day.items.isEmpty {
                let isToday = Calendar.current.isDateInToday(day.date)
                StartWorkoutButton(isToday ? "Start today's drills" : tr("Do day \(dayNumber) now"), session: day, prominent: isToday)
                    .padding(.top, Space.xxs)
            }
        }
        .cardStyle()
    }

    private func save() {
        guard let sportSlug = athlete.activeSport?.sportSlug else { return }
        #if os(iOS) && !APP_EXTENSION
        // §4: three saved skill plans a month on free, unlimited on Pro.
        guard ProGate.canSaveSkillBlock(isPro: ProStore.shared.isPro, savedBlockDates: SkillBlockStore.quotaDates(for: athlete)) else {
            showingPaywall = true
            return
        }
        #endif
        try? SkillBlockStore(modelContext: modelContext).save(
            athlete: athlete, sportSlug: sportSlug, skillSlug: skill.slug, targetDate: gameDate, seed: seed
        )
        isSaved = true
    }
}

extension View {
    /// What skill plans add with Pro, and the Upgrade button (the paywall
    /// itself only exists in the iOS app).
    @ViewBuilder
    func skillPlanPaywall(isPresented: Binding<Bool>, athlete: Athlete) -> some View {
        proFeature(isPresented: isPresented, athlete: athlete, feature: .skillBlocks)
    }
}
