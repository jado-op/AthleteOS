import SwiftUI

/// "Know your sport": the sport's guide as one page — what wins, where the
/// athlete is in the season, what the sport asks of the body, what the best
/// do, their position, the gym work and injury prevention that matter,
/// mindset and fuel, the studies behind it, and a short quiz.
struct SportGuideView: View {
    let athlete: Athlete
    @Environment(\.dismiss) private var dismiss
    @State private var slug: String
    @State private var catalogue = Catalogue()
    @State private var detailItem: CatalogueItem?
    @State private var quizzing: SportGuide?
    @State private var passed = SportGuideProgress.passed()
    @State private var showingOtherPositions = false

    init(athlete: Athlete, sportSlug: String? = nil) {
        self.athlete = athlete
        _slug = State(initialValue: sportSlug ?? Self.guideSlugs(athlete).first ?? "")
    }

    /// The athlete's sports that have a guide, the active one first.
    static func guideSlugs(_ athlete: Athlete) -> [String] {
        var seen = Set<String>()
        return athlete.sortedSports.map(\.sportSlug).filter { sportGuidesBySlug[$0] != nil && seen.insert($0).inserted }
    }

    private var guide: SportGuide? { sportGuidesBySlug[slug] }
    private var sport: SportInfo? { allSportsBySlug[slug] }
    private var athleteSport: AthleteSport? { athlete.sports.first { $0.sportSlug == slug } }
    private var sportName: String { sport?.name ?? displayName(forSlug: slug) }

    private var phase: SeasonPhase? {
        athleteSport.map { PhaseCalculator.phase(today: .now, seasonStart: $0.seasonStart, seasonEnd: $0.seasonEnd) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let guide {
                    // Rhythm: the title block (and the sport picker) → the first section 24, sections 32 apart.
                    VStack(alignment: .leading, spacing: Space.xl) {
                        header(guide)
                        if Self.guideSlugs(athlete).count > 1 { sportPicker }
                        VStack(alignment: .leading, spacing: Layout.section) {
                            if let phase { nowCard(guide, phase: phase) }
                            demands(guide)
                            succeed(guide)
                            positions(guide)
                            season(guide)
                            gym(guide)
                            injuries(guide)
                            mindsetAndFuel(guide)
                            quizCard(guide)
                            sources(guide)
                            ReviewNote(reviewed: KnowledgeReleaseStore.current.isReviewed(sport: guide.slug), subject: "guide")
                        }
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.top, Space.xs)
                    .padding(.bottom, Space.xxxl)
                    .containerRelativeFrame(.horizontal)
                } else {
                    EmptyNote(systemImage: "book.closed", title: "No guide for this sport yet",
                              detail: "Guides cover the 29 main sports. Switch to one of them in Me → Sports to read its guide.")
                        .padding(.top, Space.xxxl)
                        .pageMargins()
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .appScreen()
            .toolbar {
                CloseToolbarItem { dismiss() }
            }
            .task { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
            .sheet(item: $detailItem) { item in
                NavigationStack { ItemDetailView(item: item, closes: true) }
            }
            .fullScreenCover(item: $quizzing) { guide in
                CampusLessonPlayer(
                    lesson: CampusLesson(id: "guide-\(guide.slug)", title: "Know your sport", minutes: 3, sections: [], takeaways: []),
                    customSteps: guide.quizSteps
                ) {
                    SportGuideProgress.markPassed(guide.slug)
                    passed = SportGuideProgress.passed()
                }
            }
        }
    }

    // MARK: Sections

    private func header(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text("Know your sport")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            // V8: the sport and what wins it, in one big sentence.
            Headline([.strong(sportName + "."), .soft(" " + guide.headline)], size: 32)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var sportPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Space.xs) {
                ForEach(Self.guideSlugs(athlete), id: \.self) { s in
                    Button { slug = s } label: {
                        // V9: glass chips; the picked one is the brighter plate with an ink edge.
                        Text(allSportsBySlug[s]?.name ?? displayName(forSlug: s))
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1)
                            .padding(.horizontal, Space.m)
                            .frame(minHeight: 44)
                            .foregroundStyle(AppTheme.ink)
                            .selectableSurface(s == slug, shape: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.pressable)
                    .accessibilityAddTraits(s == slug ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    /// Where the athlete is in their season, and what that means right now.
    private func nowCard(_ guide: SportGuide, phase: SeasonPhase) -> some View {
        // V8: the one coloured card — the sport (green) and where the athlete is in its year.
        AuraCard(.game, focus: UnitPoint(x: 0.2, y: 0.3), radius: 200) {
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Right now")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text(AthleteStats.phaseLabel(phase))
                    .scaledFont(size: 30, weight: .regular, relativeTo: .largeTitle)
                    .tracking(-0.6)
                    .foregroundStyle(AppTheme.ink)
                Text(guide.seasonAdvice(for: phase))
                    .font(.body)
                    .foregroundStyle(AppTheme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func demands(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("What the sport asks", subtitle: "What your body has to do in a game or race.")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                ForEach(guide.demands, id: \.self) { d in
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(d.label)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                        Text(d.value)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    // Both tiles of a row as tall as the taller one.
                    .frame(maxWidth: .infinity, minHeight: 90, maxHeight: .infinity, alignment: .topLeading)
                    .padding(Layout.tile)
                    .glassSurface(cornerRadius: Radius.tile)
                }
            }
        }
    }

    private func succeed(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("What the best do", subtitle: "The habits that separate good from great.")
            ForEach(Array(guide.succeed.enumerated()), id: \.offset) { i, tip in
                HStack(alignment: .top, spacing: Space.s) {
                    // A quiet numbered disc: charcoal stays for the one action.
                    Text("\(i + 1)")
                        .font(.subheadline.weight(.medium).monospacedDigit())
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 28, height: 28) // the glyph column
                        .background(AppTheme.fill, in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(tip.title)
                            .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                            .foregroundStyle(AppTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(tip.body)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func positions(_ guide: SportGuide) -> some View {
        let all = sport?.positions ?? []
        let mine = athleteSport?.positionSlug.flatMap { p in all.first { $0.slug == p } }
        if !all.isEmpty, !guide.positions.isEmpty {
            VStack(alignment: .leading, spacing: Space.s) {
                SectionHeader(mine == nil ? "By position" : "Your position", subtitle: "What matters most in each role.")
                if let mine, let tip = guide.positions[mine.slug] {
                    positionRow(mine.name, tip, highlighted: true)
                }
                let others = all.filter { $0.slug != mine?.slug && guide.positions[$0.slug] != nil }
                if mine == nil || showingOtherPositions {
                    ForEach(others, id: \.slug) { p in positionRow(p.name, guide.positions[p.slug] ?? "", highlighted: false) }
                } else if !others.isEmpty {
                    Button("Show the other positions") { showingOtherPositions = true }
                        .buttonStyle(.quiet)
                }
            }
        }
    }

    private func positionRow(_ name: String, _ tip: String, highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Text(name)
                .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                .foregroundStyle(AppTheme.ink)
            Text(tip)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .overlay {
            if highlighted {
                // The athlete's own position: the selected edge (ink), never a heavy charcoal frame.
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(AppTheme.ink.opacity(0.85), lineWidth: 1.5)
            }
        }
    }

    private func season(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Through the year", subtitle: "Your plan changes with the season — this is why.")
            VStack(spacing: 0) {
                seasonRow("Off-season", guide.season.off, current: phase == .offSeason || phase == .postSeason)
                Rectangle().fill(AppTheme.hairline).frame(height: 1)
                seasonRow("Pre-season", guide.season.pre, current: phase == .preSeason)
                Rectangle().fill(AppTheme.hairline).frame(height: 1)
                seasonRow("In-season", guide.season.inSeason, current: phase == .inSeason)
            }
            // A list card: rows 16 in from the edge, 16 to the first and last row's text.
            .padding(.horizontal, Layout.tile)
            .padding(.vertical, Space.xxs)
            .cardStyle(padding: 0)
        }
    }

    private func seasonRow(_ title: String, _ body: String, current: Bool) -> some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            HStack(spacing: Space.xs) {
                Text(title)
                    .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                    .foregroundStyle(AppTheme.ink)
                if current { Tag("Now", color: AuraTone.game.mark) }
            }
            Text(body)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Space.s)
    }

    private func gym(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("In the gym", subtitle: "What to build. Your plan already includes these — tap one to see how it's done.")
            VStack(alignment: .leading, spacing: Space.xs) {
                ForEach(guide.gym.focus, id: \.self) { f in
                    Label {
                        Text(f).foregroundStyle(AppTheme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle").foregroundStyle(AppTheme.secondaryText)
                    }
                    .font(.subheadline.weight(.medium))
                }
            }
            exerciseChips(guide.gym.exercises)
        }
    }

    private func injuries(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Stay healthy", subtitle: "Common injuries and what prevents them.")
            ForEach(guide.injuries, id: \.self) { injury in
                VStack(alignment: .leading, spacing: Space.s) {
                    Label {
                        Text(injury.area).foregroundStyle(AppTheme.ink)
                    } icon: {
                        Image(systemName: "cross.case").foregroundStyle(AppTheme.secondaryText)
                    }
                    .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                    Text(injury.body)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    if !injury.exercises.isEmpty { exerciseChips(injury.exercises) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
    }

    /// Exercises by name; the ones in the downloaded library open their page.
    private func exerciseChips(_ slugs: [String]) -> some View {
        WrapLayout(spacing: Space.xs) {
            ForEach(slugs, id: \.self) { s in
                let item = catalogue.item(s)
                Button { detailItem = item } label: {
                    HStack(spacing: Space.xs) {
                        Text(item?.name ?? displayName(forSlug: s)).lineLimit(1)
                        if item != nil {
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                                .accessibilityHidden(true)
                        }
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .padding(.horizontal, Space.m)
                    .frame(minHeight: 44)
                    .background(AppTheme.glass, in: Capsule())
                    .overlay { Capsule().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    .contentShape(Capsule())
                }
                .buttonStyle(.pressable)
                .disabled(item == nil)
            }
        }
    }

    private func mindsetAndFuel(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Mind and fuel", subtitle: "The parts of performance you can't see.")
            VStack(alignment: .leading, spacing: Space.s) {
                Label {
                    Text("Mindset").foregroundStyle(AppTheme.ink)
                } icon: {
                    Image(systemName: "brain.head.profile").foregroundStyle(AppTheme.secondaryText)
                }
                .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                ForEach(guide.mindset, id: \.self) { m in
                    Text("• \(m)")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
            VStack(alignment: .leading, spacing: Space.s) {
                Label {
                    Text("Fuel").foregroundStyle(AppTheme.ink)
                } icon: {
                    Image(systemName: "fork.knife").foregroundStyle(AppTheme.secondaryText)
                }
                .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                Text(guide.fuel)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    private func quizCard(_ guide: SportGuide) -> some View {
        let done = passed.contains(guide.slug)
        return VStack(alignment: .leading, spacing: Space.m) {
            HStack(spacing: Space.s) {
                // V9: a thin glyph in a glass circle, no tinted tile.
                Image(systemName: done ? "checkmark.seal" : "questionmark.bubble")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(done ? AppTheme.green : AppTheme.secondaryText)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.glass, in: Circle())
                    .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(done ? "Quiz passed" : "Test yourself")
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                    Text(done ? "Passed. Take it again any time." : "\(guide.quiz.count) questions about \(sportName).")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button(done ? "Take the quiz again" : "Start the quiz") { quizzing = guide }
                .buttonStyle(.primary)
        }
        .padding(Layout.card)
        .glassSurface()
    }

    private func sources(_ guide: SportGuide) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("The science", subtitle: "Everything above comes from these studies and guidelines.")
            ForEach(guide.sources, id: \.self) { source in
                VStack(alignment: .leading, spacing: Space.xxs) {
                    if let url = URL(string: source.url) {
                        Link(destination: url) {
                            Text(source.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.ink)
                                .underline()
                                .multilineTextAlignment(.leading)
                        }
                    }
                    Text(source.detail)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// The entry to a sport guide (Campus and Workout): a big tappable card.
struct SportGuideCard: View {
    let athlete: Athlete
    let action: () -> Void

    private var slug: String? { SportGuideView.guideSlugs(athlete).first }

    /// Whether the athlete's sport has a guide (the card draws nothing otherwise).
    static func hasGuide(_ athlete: Athlete) -> Bool {
        SportGuideView.guideSlugs(athlete).first.map { sportGuidesBySlug[$0] != nil } ?? false
    }

    var body: some View {
        if let slug, let guide = sportGuidesBySlug[slug] {
            let passed = SportGuideProgress.passed().contains(slug)
            Button(action: action) {
                // A row of Campus's list card: the same glyph column, title and detail as the rows beside it.
                ListRow(systemImage: "book.closed", color: AppTheme.secondaryText,
                        title: "Know your sport: \(allSportsBySlug[slug]?.name ?? displayName(forSlug: slug))",
                        detail: passed ? "Quiz passed · what wins, the season, staying healthy" : "What wins, the season, staying healthy — and a quiz (\(guide.quiz.count) questions)")
            }
            .buttonStyle(.pressable)
        }
    }
}
