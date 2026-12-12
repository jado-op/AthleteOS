import SwiftUI

/// Tap Gym: what to train and for how long (owner, 2026-11-19). "You pick"
/// lets ATHLE choose from what was trained when; the athlete's own pick
/// always wins — a focus that isn't ideal today says why, but stays open.
struct GymSetupView: View {
    let athlete: Athlete
    let catalogue: Catalogue
    let onStart: (GeneratedSession) -> Void
    var onPreview: ((GeneratedSession) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var focus: GymFocus = .auto
    @State private var length: GymLength = .standard
    @State private var advice: GymAdvice?
    @State private var session: GeneratedSession?
    @State private var showingAll = false
    @State private var loaded = false
    @State private var lastTime: [String: String] = [:]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    // The same size as every question in a flow (QuestionTitle, 30).
                    Headline([.strong("Gym. "), .soft("What do you want to train?")], size: 30)
                    VStack(alignment: .leading, spacing: Layout.section) {
                        adviceCard
                        focusGrid
                        lengthPicker
                        summary
                    }
                }
                .pageMargins()
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom) { startBar }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .onAppear(perform: load)
            .onChange(of: focus) { _, _ in rebuild() }
            .onChange(of: length) { _, _ in rebuild() }
        }
    }

    // MARK: - Pieces

    /// "You pick": the advisor's choice and its reason, on an ember card.
    @ViewBuilder
    private var adviceCard: some View {
        if let advice {
            Button { withAnimation(.easeInOut(duration: 0.2)) { focus = .auto } } label: {
                AuraCard(.training, focus: UnitPoint(x: 0.15, y: 0.3), radius: 200) {
                    VStack(alignment: .leading, spacing: Space.xs) {
                        HStack {
                            Label("You pick", systemImage: GymFocus.auto.symbol)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                            Spacer(minLength: Space.xs)
                            CheckPuck(on: focus == .auto)
                        }
                        Text(advice.focus.title)
                            .scaledFont(size: 32, weight: .regular, relativeTo: .largeTitle)
                            .tracking(-0.7)
                            .foregroundStyle(AppTheme.ink)
                        Text(advice.reason)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.ink.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                        .strokeBorder(AppTheme.ink.opacity(focus == .auto ? 0.85 : 0), lineWidth: 1.5)
                }
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(tr("Let ATHLE pick: \(advice.focus.title). \(advice.reason)"))
            .accessibilityAddTraits(focus == .auto ? .isSelected : [])
        }
    }

    private var focusGrid: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("Or choose yourself")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s), GridItem(.flexible(), spacing: Space.s)], spacing: Space.s) {
                ForEach(GymFocus.choices) { option in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { focus = option } } label: {
                        focusTile(option)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityAddTraits(focus == option ? .isSelected : [])
                }
            }
        }
    }

    private func focusTile(_ option: GymFocus) -> some View {
        let selected = focus == option
        let warning = advice?.notToday[option]
        // V9: a choice tile — glass, the chosen one the brighter plate with an ink edge and a check puck.
        return VStack(alignment: .leading, spacing: Space.xxs) {
            HStack(alignment: .center) {
                // One glyph box for every tile, so the glyphs (of different widths) start at the text's edge and
                // sit on the check puck's centre line.
                Image(systemName: option.symbol)
                    .scaledFont(size: 20, weight: .regular, relativeTo: .title3)
                    .foregroundStyle(selected ? AppTheme.ink : AppTheme.secondaryText)
                    .frame(height: 28, alignment: .leading)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                CheckPuck(on: selected)
            }
            Spacer(minLength: Space.m)
            Text(option.title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)
            // Always two lines' room, so the titles of a row line up whatever the detail's length.
            Text(warning ?? anchorsLine(option))
                .font(.caption)
                .foregroundStyle(warning == nil ? AppTheme.secondaryText : AppTheme.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .padding(Layout.tile)
        .selectableSurface(selected, shape: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func anchorsLine(_ option: GymFocus) -> String {
        switch option {
        case .upper: "Press, row, pull‑up, overhead"
        case .lower: "Squat, hinge, one leg"
        case .core: "Anti-arch, anti-twist, carries"
        case .full: "Squat, press, row, hinge"
        case .auto: ""
        }
    }

    private var lengthPicker: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SectionHeader("How long")
            HStack(spacing: Space.s) {
                ForEach(GymLength.allCases) { option in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { length = option } } label: {
                        VStack(spacing: Space.xxs) {
                            Text("\(option.minutes)")
                                .scaledFont(size: 28, weight: .light, relativeTo: .largeTitle, monospacedDigit: true)
                            Text(option.title)
                                .font(.caption.weight(.medium))
                        }
                        .foregroundStyle(length == option ? AppTheme.onAccent : AppTheme.ink)
                        .frame(maxWidth: .infinity, minHeight: 72)
                        // V9: a compact value grid — charcoal for the pick, glass for the rest.
                        .background(length == option ? AppTheme.accent : AppTheme.glass,
                                    in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                                .strokeBorder(length == option ? Color.clear : AppTheme.glassEdge, lineWidth: 1)
                        }
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(tr("\(option.title), \(option.minutes) minutes"))
                    .accessibilityAddTraits(length == option ? .isSelected : [])
                }
            }
            Text(length.detail)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    /// The session it builds: title, minutes, and the exercises — anchors marked.
    @ViewBuilder
    private var summary: some View {
        if let session {
            VStack(alignment: .leading, spacing: Space.s) {
                SectionHeader(session.title) {
                    Text(tr("\(session.estimatedMinutes) min"))
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if let note = session.decision?.gymNote, focus != .auto {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                let items = showingAll ? session.items : Array(session.items.prefix(6))
                VStack(alignment: .leading, spacing: Space.s) {
                    ForEach(items, id: \.order) { item in
                        let anchor = item.rationale.hasPrefix("Anchor")
                        HStack(spacing: Space.s) {
                            Circle()
                                .fill(anchor ? AuraTone.training.mark : AppTheme.ink.opacity(0.25))
                                .frame(width: 8, height: 8)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Space.xxs) {
                                Text(catalogue.item(item.itemSlug)?.name ?? displayName(forSlug: item.itemSlug))
                                    .font(.body.weight(anchor ? .semibold : .regular))
                                    .foregroundStyle(AppTheme.ink)
                                    .lineLimit(1)
                                // The number the anchor is chasing.
                                if anchor, let last = lastTime[item.itemSlug] {
                                    Text(tr("Last time \(last)"))
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(AuraTone.training.mark)
                                }
                            }
                            Spacer(minLength: Space.xs)
                            Text(DoseFormatter.text(item.dose))
                                .font(.footnote.monospacedDigit())
                                .foregroundStyle(AppTheme.secondaryText)
                                .lineLimit(1)
                        }
                    }
                }
                if session.items.count > 6 {
                    Button(showingAll ? "Show less" : tr("All \(session.items.count) exercises")) {
                        withAnimation(.easeInOut(duration: 0.2)) { showingAll.toggle() }
                    }
                    .buttonStyle(.quiet)
                }
                // The dot in the same 8 pt column as the list's, beside the note's first line.
                HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                    Circle().fill(AuraTone.training.mark).frame(width: 8, height: 8)
                        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 3 }
                        .accessibilityHidden(true)
                    Text("Anchor lifts stay the same for four weeks, so you can see them go up. The rest changes every time.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } else if loaded {
            EmptyNote(systemImage: "dumbbell", title: "Nothing fits your equipment for this yet.",
                      detail: "Add some in Me → Equipment.")
        }
    }

    private var startBar: some View {
        ButtonRow {
            Button {
                guard let session else { return }
                dismiss()
                onStart(session)
            } label: { HeroCTALabel("Start") }
                .buttonStyle(.primary)
                .disabled(session == nil)
            if let onPreview {
                Button("Details") {
                    guard let session else { return }
                    dismiss()
                    onPreview(session)
                }
                .buttonStyle(.secondary)
                .disabled(session == nil)
            }
        }
        .pageMargins()
        .padding(.top, Space.s)
        .padding(.bottom, Layout.actionBottom)
        // Solid, with a short fade above it: the length picker scrolling
        // underneath must never read through the buttons.
        .background(AppTheme.background.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            LinearGradient(colors: [AppTheme.background.opacity(0), AppTheme.background], startPoint: .top, endPoint: .bottom)
                .frame(height: Space.xl)
                .offset(y: -Space.xl)
                .allowsHitTesting(false)
        }
    }

    // MARK: - Building

    private func load() {
        guard !loaded else { return }
        if let day = TodayEngine.trainingDay(athlete, sessions: athlete.sessions, catalogue: catalogue, plannedGymDay: true) {
            advice = GymHistoryBuilder.request(athlete, day: day, catalogue: catalogue).1
        }
        let saved = GymChoiceStore.choice(on: .now)
        focus = saved?.focus ?? .auto
        length = saved?.length ?? GymChoiceStore.lastLength ?? advice?.length ?? .standard
        loaded = true
        rebuild()
    }

    private func rebuild() {
        guard loaded else { return }
        GymChoiceStore.save(.init(focus: focus, length: length))
        session = TodayEngine.session(.gymDevelopment, athlete: athlete, sessions: athlete.sessions, catalogue: catalogue, plannedGymDay: true)
        lastTime = Self.lastTime(for: Set(session?.items.filter { $0.rationale.hasPrefix("Anchor") }.map(\.itemSlug) ?? []),
                                 sessions: athlete.sessions)
    }

    /// The best set of each anchor's most recent session: "60 kg × 8" (or "× 12"
    /// without a weight), so the athlete walks in knowing the number to beat.
    static func lastTime(for slugs: Set<String>, sessions: [Session]) -> [String: String] {
        guard !slugs.isEmpty else { return [:] }
        let unit = WeightUnit.current
        var found: [String: String] = [:]
        for session in sessions.sorted(by: { $0.startedAt > $1.startedAt }) {
            for slug in slugs where found[slug] == nil {
                let sets = session.sets.filter { $0.itemSlug == slug }
                guard !sets.isEmpty else { continue }
                let best = sets.max { (($0.weightKg ?? 0), ($0.reps ?? 0)) < (($1.weightKg ?? 0), ($1.reps ?? 0)) }
                if let best {
                    if let kg = best.weightKg, kg > 0 {
                        found[slug] = "\(unit.format(kg: kg)) × \(best.reps ?? 0)"
                    } else if let reps = best.reps {
                        found[slug] = "× \(reps)"
                    } else if let seconds = best.seconds {
                        found[slug] = "\(seconds) s"
                    }
                }
            }
            if found.count == slugs.count { break }
        }
        return found
    }
}
