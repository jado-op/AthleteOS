import SwiftUI

extension MuscleRegion {
    var displayName: String {
        rawValue.replacingOccurrences(of: "-", with: " ").capitalized
    }
}

enum EquipmentFilter: String, CaseIterable, Identifiable {
    case any, bodyweight, minimal, full
    var id: String { rawValue }

    var title: String {
        switch self {
        case .any: "Any equipment"
        case .bodyweight: "Bodyweight"
        case .minimal: "Minimal kit"
        case .full: "Full gym"
        }
    }

    func allows(_ item: CatalogueItem) -> Bool {
        // Explicitly typed: `?? .none` against an Optional would resolve to
        // Optional.none, not EquipmentLevel.none.
        let level: EquipmentLevel = item.equipment.map { equipmentLevelByTag[$0, default: .full] }.max() ?? EquipmentLevel.none
        switch self {
        case .any: return true
        case .bodyweight: return level == EquipmentLevel.none
        case .minimal: return level <= EquipmentLevel.minimal
        case .full: return true
        }
    }
}

/// §15 Tab 4: "Browse every item in the downloaded packs, filterable by
/// quality, equipment, surface and muscle. A body-map picker: tap a muscle
/// to filter."
public struct LibraryView: View {
    @State private var catalogue = Catalogue()
    @State private var searchText = ""
    @State private var group: QualityGroup?
    @State private var equipment: EquipmentFilter = .any
    @State private var kind: String?
    @State private var surface: String?
    @State private var region: MuscleRegion?
    @State private var showingMusclePicker = false
    @State private var showingFilters = false
    @State private var mySportOnly = false
    let athlete: Athlete?

    public init(athlete: Athlete? = nil) {
        self.athlete = athlete
    }

    private var sportSlug: String? { athlete?.activeSport?.sportSlug }
    private var sportName: String? { sportSlug.flatMap { allSportsBySlug[$0]?.name } }

    /// General exercises and the athlete's own sport's drills (every sport
    /// they play on Pro); other sports' drills stay hidden.
    private var allItems: [CatalogueItem] {
        let sports = athlete.map { SportVisibility.sports(for: $0) }
        return catalogue.itemsBySlug.values
            .filter { item in sports.map { SportVisibility.isVisible(item, sports: $0) } ?? true }
            .sorted { $0.name < $1.name }
    }

    private var surfaces: [String] {
        Array(Set(allItems.map(\.surface))).sorted()
    }

    private var filteredItems: [CatalogueItem] {
        let filtered = allItems.filter { item in
            (group == nil || item.qualities.contains { entry in entry.value >= 0.5 && qualitiesBySlug[entry.key]?.group == group })
                && equipment.allows(item)
                && (kind == nil || item.kind == kind)
                && (surface == nil || item.surface == surface)
                && (!mySportOnly || (sportSlug != nil && item.itemSportSlug == sportSlug))
                && (region == nil || item.muscles.contains { entry in entry.value >= 0.5 && musclesBySlug[entry.key]?.region == region })
        }
        // Best matches first: name, then sport, skills, muscles, equipment, how it's done.
        return CatalogueSearch.rank(filtered, query: searchText)
    }

    private var activeFilterCount: Int {
        [equipment != .any, kind != nil, surface != nil].filter { $0 }.count
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → 24 → the rest, 12 apart.
                LazyVStack(alignment: .leading, spacing: Space.s, pinnedViews: []) {
                    ScreenTitle("Library", subtitle: tr("\(allItems.count) exercises and drills, all offline."))
                        .padding(.bottom, Space.s)
                    TipCard(id: "library", icon: "play.rectangle.fill", title: "Every move, step by step",
                            message: "Tap an exercise to see its key positions.")
                    searchRow
                    groupChips
                    if let region {
                        activeRegionRow(region)
                    }
                    Text(countedNoun(filteredItems.count, "result"))
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(.top, Space.xs)
                    if catalogue.itemsBySlug.isEmpty {
                        emptyState
                    } else {
                        ForEach(filteredItems) { item in
                            NavigationLink {
                                ItemDetailView(item: item)
                            } label: {
                                LibraryRow(item: item)
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            .appScreen()
            .toolbar(.hidden, for: .navigationBar)
            .task { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
            .sheet(isPresented: $showingMusclePicker) {
                MusclePickerSheet(selection: $region)
            }
            .sheet(isPresented: $showingFilters) {
                LibraryFilterSheet(equipment: $equipment, kind: $kind, surface: $surface, surfaces: surfaces)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var searchRow: some View {
        HStack(spacing: Space.xs) {
            HStack(spacing: Space.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppTheme.secondaryText)
                    .accessibilityHidden(true)
                TextField("Search exercises", text: $searchText)
                    .foregroundStyle(AppTheme.ink)
            }
            // 24 + the field's 12 above and below = 48, the height of the two buttons beside it.
            .frame(minHeight: 24)
            .fieldSurface()

            Button {
                showingMusclePicker = true
            } label: {
                // V9: glass when off, charcoal while a muscle filter is on.
                Image(systemName: "figure.stand")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(region == nil ? AppTheme.ink : AppTheme.onAccent)
                    .frame(width: 48, height: 48)
                    .background(region == nil ? AppTheme.glass : AppTheme.accent, in: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous)
                            .strokeBorder(region == nil ? AppTheme.glassEdge : Color.clear, lineWidth: 1)
                    }
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Filter by muscle")
            .accessibilityAddTraits(region == nil ? [] : .isSelected)

            Button {
                showingFilters = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(activeFilterCount == 0 ? AppTheme.ink : AppTheme.onAccent)
                        .frame(width: 48, height: 48)
                        .background(activeFilterCount == 0 ? AppTheme.glass : AppTheme.accent, in: RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: AppTheme.controlCornerRadius, style: .continuous)
                                .strokeBorder(activeFilterCount == 0 ? AppTheme.glassEdge : Color.clear, lineWidth: 1)
                        }
                    if activeFilterCount > 0 {
                        Text("\(activeFilterCount)")
                            .font(.caption2.weight(.semibold).monospacedDigit())
                            .foregroundStyle(AppTheme.ink)
                            .frame(width: 18, height: 18)
                            .background(AppTheme.selectedPlate, in: Circle())
                            .overlay { Circle().strokeBorder(AppTheme.ink.opacity(0.15), lineWidth: 1) }
                            .offset(x: 5, y: -5)
                    }
                }
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("More filters")
            .accessibilityValue(activeFilterCount == 0 ? "" : tr("\(activeFilterCount) on"))
        }
    }

    private var groupChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Space.xs) {
                Button { group = nil; mySportOnly = false } label: { Chip("All", isSelected: group == nil && !mySportOnly) }
                    .buttonStyle(.pressable)
                if let sportName {
                    Button { mySportOnly.toggle() } label: { Chip(tr("\(sportName) drills"), isSelected: mySportOnly) }
                        .buttonStyle(.pressable)
                }
                ForEach(QualityGroup.allCases, id: \.self) { value in
                    Button { group = group == value ? nil : value } label: {
                        Chip(value.displayName, isSelected: group == value)
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
    }

    private func activeRegionRow(_ region: MuscleRegion) -> some View {
        HStack {
            Label(region.displayName, systemImage: "figure.stand")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.ink)
            Spacer()
            Button("Clear") { self.region = nil }
                .buttonStyle(.quiet)
        }
        .frame(minHeight: 56)
        .scheduleRowCard()
    }

    private var emptyState: some View {
        EmptyNote(systemImage: "books.vertical", title: "Nothing downloaded yet.",
                  detail: "Your sport's library downloads the first time you're online.")
    }
}

struct LibraryRow: View {
    let item: CatalogueItem

    var body: some View {
        HStack(spacing: Space.s) {
            ItemThumbnail(item: item)
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(item.name)
                    .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text("\(item.kind == "drill" ? "Drill" : "Exercise") · \(DoseFormatter.text(item.defaultDose))")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                if item.profile != nil {
                    // What it trains: "Power · glutes, quads".
                    Text(item.planProfile.trainsLabel)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AuraTone.training.mark)
                        .lineLimit(1)
                } else if let quality = item.primaryQuality {
                    Tag(quality.shortName, color: quality.group.color)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
        }
        .cardStyle(padding: Layout.tile)
    }
}

/// The body-map picker: a region list beside a live muscle map that lights
/// up whatever region is chosen.
struct MusclePickerSheet: View {
    @Binding var selection: MuscleRegion?
    @Environment(\.dismiss) private var dismiss
    @State private var pending: MuscleRegion?

    private var highlight: [String: Double] {
        guard let pending else { return [:] }
        return Dictionary(uniqueKeysWithValues: muscles.filter { $0.region == pending }.map { ($0.id, 1.0) })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s) {
                    ScreenTitle("Filter by muscle", subtitle: "Pick a body area to see what trains it.")
                        .padding(.bottom, Space.s)
                    HStack(spacing: Space.s) {
                        MuscleMapView(side: .front, weights: highlight)
                            .frame(height: 220)
                        MuscleMapView(side: .back, weights: highlight)
                            .frame(height: 220)
                    }
                    .frame(maxWidth: .infinity)
                    .cardStyle()
                    .accessibilityHidden(true)

                    FlowLayout(spacing: Space.xs) {
                        ForEach(MuscleRegion.allCases, id: \.self) { region in
                            Button {
                                pending = pending == region ? nil : region
                            } label: {
                                Chip(region.displayName, isSelected: pending == region)
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() }) {
                ConfirmCircleButton {
                    selection = pending
                    dismiss()
                }
                .accessibilityLabel("Show results")
            }
            .onAppear { pending = selection }
        }
    }
}

struct LibraryFilterSheet: View {
    @Binding var equipment: EquipmentFilter
    @Binding var kind: String?
    @Binding var surface: String?
    let surfaces: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    ScreenTitle("Filters")
                    filterGroup("Equipment") {
                        ForEach(EquipmentFilter.allCases) { value in
                            Button { equipment = value } label: { Chip(value.title, isSelected: equipment == value) }
                                .buttonStyle(.pressable)
                        }
                    }
                    filterGroup("Type") {
                        Button { kind = nil } label: { Chip("All", isSelected: kind == nil) }
                            .buttonStyle(.pressable)
                        Button { kind = "exercise" } label: { Chip("Exercises", isSelected: kind == "exercise") }
                            .buttonStyle(.pressable)
                        Button { kind = "drill" } label: { Chip("Sport drills", isSelected: kind == "drill") }
                            .buttonStyle(.pressable)
                    }
                    filterGroup("Surface") {
                        Button { surface = nil } label: { Chip("All", isSelected: surface == nil) }
                            .buttonStyle(.pressable)
                        ForEach(surfaces, id: \.self) { value in
                            Button { surface = value } label: { Chip(value.capitalized, isSelected: surface == value) }
                                .buttonStyle(.pressable)
                        }
                    }
                    ButtonRow {
                        Button("Reset") {
                            equipment = .any
                            kind = nil
                            surface = nil
                        }
                        .buttonStyle(.secondary)
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() }) {
                ConfirmCircleButton { dismiss() }
                    .accessibilityLabel("Show results")
            }
        }
    }

    private func filterGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
            FlowLayout(spacing: Space.xs) {
                content()
            }
        }
    }
}

/// Wraps chips onto as many lines as they need.
struct FlowLayout: SwiftUI.Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width.isFinite ? width : x, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// Item detail: the looping pose on a gray hero, the muscle map, then every
/// §7 field in its own card.
struct ItemDetailView: View {
    let item: CatalogueItem
    /// Opened on its own (a popup): ✕ closes it. Pushed from a list: ‹ goes back.
    var closes = false
    @Environment(\.dismiss) private var dismiss
    @AppStorage("libraryOpened") private var libraryOpened = false

    private var muscleNames: [String] {
        item.muscles.sorted { $0.value > $1.value }.compactMap { musclesBySlug[$0.key]?.plainName }
    }

    var body: some View {
        ScrollView {
            // The cards 12 apart; the title block 24 from what follows it.
            VStack(alignment: .leading, spacing: Space.s) {
                ZStack(alignment: .topLeading) {
                    ZStack {
                        // V9: the figure stands on frosted glass in a soft lemon light, the one focal point.
                        AuraBackground(.calm)
                        RadialGradient(colors: [AppTheme.spark.opacity(0.35), .clear], center: UnitPoint(x: 0.5, y: 0.6),
                                       startRadius: 0, endRadius: 190)
                        if let pattern = item.posePattern {
                            RigPoseView(pattern: pattern, muscles: item.muscles, detailed: true)
                                .padding(Space.xl)
                        }
                    }
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: Radius.card, style: .continuous).strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    CircleIconButton(systemImage: closes ? "xmark" : "chevron.left", accessibilityLabel: closes ? "Close" : "Back") { dismiss() }
                        .padding(Space.s)
                }

                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(item.name)
                        .scaledFont(size: 34, weight: .regular, relativeTo: .largeTitle)
                        .tracking(-0.7)
                        .foregroundStyle(AppTheme.ink)
                    FlowLayout(spacing: Space.xs) {
                        Tag(item.kind == "drill" ? "Sport drill" : "Exercise", color: AppTheme.ink)
                        ForEach(item.qualities.sorted { $0.value > $1.value }.prefix(3), id: \.key) { entry in
                            if let quality = qualitiesBySlug[entry.key] {
                                Tag(quality.shortName, color: quality.group.color)
                            }
                        }
                        if item.isCoached {
                            Tag("Do with a coach", color: AppTheme.brand)
                        }
                    }
                }
                .padding(.top, Space.xs)
                .padding(.bottom, Space.s)

                if item.profile != nil { trainsCard }

                StartWorkoutButton("Try it now", session: .single(item))

                VStack(spacing: Space.s) {
                    factCard(DoseFormatter.text(item.defaultDose), "Suggested start", "repeat")
                    // Two equal tiles, the same height whatever their text.
                    HStack(alignment: .top, spacing: Space.s) {
                        factCard(DoseFormatter.duration(item.restSeconds), "Rest between sets", "timer")
                        factCard(item.surface.capitalized, "Where", "mappin.and.ellipse")
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: Space.s) {
                    Text("Muscles worked")
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    HStack(spacing: Space.s) {
                        MuscleMapView(side: .front, weights: item.muscles)
                            .frame(height: 190)
                        MuscleMapView(side: .back, weights: item.muscles)
                            .frame(height: 190)
                    }
                    .frame(maxWidth: .infinity)
                    Text(muscleNames.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .cardStyle()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(tr("Muscles worked: \(muscleNames.joined(separator: ", "))"))

                if !item.equipment.isEmpty {
                    listCard("Equipment", item.equipment.map(displayName(forSlug:)), icon: "bag")
                }
                listCard("Setup", item.setup, icon: "1.circle")
                listCard("How to do it", item.execution, icon: "play.circle")
                listCard("Coaching cues", item.cues, icon: "megaphone")
                listCard("Common mistakes", item.mistakes, icon: "exclamationmark.triangle")
                if !item.progressions.isEmpty {
                    listCard("Make it harder", item.progressions.map(displayName(forSlug:)), icon: "arrow.up.circle")
                }
                if !item.regressions.isEmpty {
                    listCard("Make it easier", item.regressions.map(displayName(forSlug:)), icon: "arrow.down.circle")
                }
                if !item.substitutes.isEmpty {
                    listCard("Swap for", item.substitutes.map(displayName(forSlug:)), icon: "arrow.left.arrow.right.circle")
                }
                ReviewNote(reviewed: KnowledgeReleaseStore.current.isReviewed(item: item.slug), subject: "exercise")
                    .padding(.top, Space.xl - Space.s)
            }
            .pageMargins()
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xl)
        }
        .scrollIndicators(.hidden)
        .appScreen()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { libraryOpened = true }
    }

    /// What it trains, big and short: the quality, the main muscles, and how
    /// that quality is trained (docs/TRAINING-RESEARCH.md §2–§3).
    private var trainsCard: some View {
        let profile = item.planProfile
        let main = profile.primaryMuscles.map(FocusMuscle.title)
        let helps = profile.secondaryMuscles.map(FocusMuscle.title)
        return AuraCard(.training, focus: UnitPoint(x: 0.2, y: 0.3), radius: 170) {
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Trains")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Headline(main.isEmpty ? [.strong(profile.trains.title)]
                         : [.strong(profile.trains.title), .soft(" for your "), .strong(PlanExplanation.list(main))], size: 26)
                    .accessibilityRemoveTraits(.isHeader)
                Text(profile.trains.howItsTrained)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                let helpLine: String? = helps.isEmpty ? nil : tr("Helps: \(helps.joined(separator: ", "))")
                let energyLine: String? = profile.energySystem.map { tr("Energy: \($0.title.lowercased())") }
                let extras: [String] = [helpLine, energyLine].compactMap { $0 }
                if !extras.isEmpty {
                    Text(extras.joined(separator: " · "))
                        .font(.telemetry(12))
                        .foregroundStyle(AppTheme.ink.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func factCard(_ value: String, _ label: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Image(systemName: icon)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
            Text(value)
                .scaledFont(size: 22, weight: .light, relativeTo: .title2)
                .foregroundStyle(AppTheme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
        }
        // A compact glass tile (16 inside, the tile radius), filling its row's height.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(Layout.tile)
        .glassSurface(cornerRadius: Radius.tile)
    }

    @ViewBuilder
    private func listCard(_ title: String, _ lines: [String], icon: String) -> some View {
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: Space.s) {
                Label {
                    Text(title).foregroundStyle(AppTheme.ink)
                } icon: {
                    Image(systemName: icon).fontWeight(.regular).foregroundStyle(AppTheme.secondaryText)
                }
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                        Circle()
                            .fill(AppTheme.quietText)
                            .frame(width: 5, height: 5)
                            // Optically centred on the line's x-height: its centre 4 pt above the baseline.
                            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                            .accessibilityHidden(true)
                        Text(line)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.ink.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }
}
