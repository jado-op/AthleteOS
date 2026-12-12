import SwiftUI

// MARK: - The workout editor

/// Change anything in a workout: swap an exercise for another, add and
/// remove exercises, drag them into a new order, and set the sets, reps,
/// time and rest of each one.
struct WorkoutEditorView: View {
    let heading: String
    let sportSlug: String?
    /// Everything can change (Pro, or the athlete's own workout); otherwise
    /// exercises can be swapped and the rest opens Pro.
    var fullAccess = true
    /// "Back to the app's version" (for a planned workout the athlete edited).
    var onReset: (() -> Void)? = nil
    let onSave: (CustomWorkout) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: CustomWorkout
    @State private var catalogue = Catalogue()
    @State private var picking: Picking?
    @State private var dosing: CustomItem?
    @State private var confirmReset = false
    @State private var showingPaywall = false
    @Environment(\.workoutContext) private var context
    #if os(iOS)
    @State private var editMode: EditMode = .inactive
    #endif

    /// Adding a new exercise, or swapping the one with this id.
    struct Picking: Identifiable {
        let id = UUID()
        let replacing: UUID?
    }

    init(heading: String, workout: CustomWorkout, sportSlug: String?, fullAccess: Bool = true,
         onReset: (() -> Void)? = nil, onSave: @escaping (CustomWorkout) -> Void) {
        self.heading = heading
        self.sportSlug = sportSlug
        self.fullAccess = fullAccess
        self.onReset = onReset
        self.onSave = onSave
        _draft = State(initialValue: workout)
    }

    var body: some View {
        NavigationStack {
            List {
                if !fullAccess {
                    Section {
                        Button { showingPaywall = true } label: {
                            HStack(alignment: .top, spacing: Space.s) {
                                Image(systemName: "arrow.left.arrow.right.circle.fill").font(.title3)
                                VStack(alignment: .leading, spacing: Space.xxs) {
                                    Text("Swap any exercise for free").font(.headline)
                                    Text("With Pro you can also add, remove and reorder exercises and set your own sets, reps and rest.")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                Spacer(minLength: 0)
                            }
                            .foregroundStyle(AppTheme.ink)
                        }
                        .buttonStyle(.pressable)
                    }
                    .listRowBackground(AppTheme.card)
                }
                Section {
                    TextField("Name", text: $draft.title)
                        .font(.title3.weight(.semibold))
                    Label(tr("About \(draft.estimatedMinutes) min · \(draft.items.count) exercises"), systemImage: "clock")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                } footer: {
                    Text("Tap an exercise to change its sets, reps and rest. ⇄ swaps it for another, swipe left removes it, and Reorder lets you drag them into a new order.")
                }
                .listRowBackground(AppTheme.card)

                Section {
                    ForEach(draft.items) { item in
                        row(item)
                    }
                    .onDelete(perform: deleteAction)
                    #if os(iOS)
                    .onMove(perform: moveAction)
                    #endif
                    Button {
                        if fullAccess { picking = Picking(replacing: nil) } else { showingPaywall = true }
                    } label: {
                        HStack {
                            Label("Add an exercise", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .foregroundStyle(AppTheme.ink)
                        }
                    }
                } header: {
                    HStack {
                        Text("Exercises")
                        Spacer()
                        #if os(iOS)
                        Button {
                            if fullAccess {
                                withAnimation { editMode = editMode == .active ? .inactive : .active }
                            } else {
                                showingPaywall = true
                            }
                        } label: {
                            if editMode == .active {
                                Image(systemName: "checkmark").accessibilityLabel("Finish reordering")
                            } else {
                                Text("Reorder")
                            }
                        }
                        .font(.subheadline.weight(.semibold))
                        .textCase(nil)
                        #endif
                    }
                }
                .listRowBackground(AppTheme.card)

                if let onReset {
                    Section {
                        Button("Back to the app's version", role: .destructive) { confirmReset = true }
                    } footer: {
                        Text("Your changes go; the workout is built for you again each week.")
                    }
                    .listRowBackground(AppTheme.card)
                    .confirmationDialog("Undo your changes to this workout?", isPresented: $confirmReset, titleVisibility: .visible) {
                        Button("Undo my changes", role: .destructive) {
                            onReset()
                            dismiss()
                        }
                    }
                }
            }
            #if os(iOS)
            .environment(\.editMode, $editMode)
            #endif
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(heading)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .sheetBar(heading, onClose: { dismiss() }) {
                ConfirmCircleButton(enabled: !draft.items.isEmpty) {
                    var saved = draft
                    saved.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "My workout" : draft.title
                    onSave(saved)
                    dismiss()
                }
            }
            .task { catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory()) }
            .proFeature(isPresented: $showingPaywall, athlete: context?.athlete, feature: .workoutEditor)
            .sheet(item: $picking) { picking in
                ExercisePickerView(catalogue: catalogue, sportSlug: sportSlug, suggestions: suggestions(for: picking)) { item in
                    if let id = picking.replacing, let index = draft.items.firstIndex(where: { $0.id == id }) {
                        draft.items[index] = CustomItem(item: item)
                    } else {
                        draft.items.append(CustomItem(item: item))
                    }
                    self.picking = nil
                }
            }
            .sheet(item: $dosing) { item in
                DoseEditorSheet(name: name(item.itemSlug), item: item) { updated in
                    if let index = draft.items.firstIndex(where: { $0.id == updated.id }) { draft.items[index] = updated }
                }
            }
        }
    }

    private func name(_ slug: String) -> String { catalogue.item(slug)?.name ?? displayName(forSlug: slug) }

    /// Removing and reordering are part of full editing.
    private var deleteAction: ((IndexSet) -> Void)? {
        guard fullAccess else { return nil }
        return { offsets in draft.items.remove(atOffsets: offsets) }
    }

    private var moveAction: ((IndexSet, Int) -> Void)? {
        guard fullAccess else { return nil }
        return { offsets, destination in draft.items.move(fromOffsets: offsets, toOffset: destination) }
    }

    private func suggestions(for picking: Picking) -> [CatalogueItem] {
        guard let id = picking.replacing, let current = draft.items.first(where: { $0.id == id }) else { return [] }
        return alternatives(for: current)
    }

    private func row(_ item: CustomItem) -> some View {
        HStack(spacing: Space.s) {
            Button { if fullAccess { dosing = item } else { showingPaywall = true } } label: {
                HStack(spacing: Space.s) {
                    ItemThumbnail(item: catalogue.item(item.itemSlug), size: 48)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(name(item.itemSlug))
                            .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                            .foregroundStyle(AppTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(tr("\(DoseFormatter.text(item.dose)) · rest \(item.restSec) s"))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            Button { picking = Picking(replacing: item.id) } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 40, height: 40)
                    .background(AppTheme.glass, in: Circle())
                    .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(tr("Swap \(name(item.itemSlug))"))
        }
    }

    /// Good swaps: the exercise's own substitutes, easier and harder
    /// versions, then others that train the same thing.
    private func alternatives(for item: CustomItem) -> [CatalogueItem] {
        guard let current = catalogue.item(item.itemSlug) else { return [] }
        var slugs = current.substitutes + current.regressions + current.progressions
        if let quality = current.qualities.max(by: { $0.value < $1.value })?.key {
            let similar = catalogue.itemsBySlug.values
                .filter { $0.kind == current.kind && ($0.qualities[quality] ?? 0) >= 0.6 && $0.fits(sport: sportSlug, position: nil) && $0.variant == nil }
                // Same kind of place: a gym exercise never swaps to an on-snow or on-water drill.
                .filter { $0.venue != .away || current.venue == .away }
                .sorted { ($0.qualities[quality] ?? 0) > ($1.qualities[quality] ?? 0) }
                .prefix(12).map(\.slug)
            slugs += similar
        }
        var seen: Set<String> = [current.slug]
        return slugs.compactMap { slug in
            guard seen.insert(slug).inserted else { return nil }
            return catalogue.item(slug)
        }
    }
}

/// Sets, reps (or time, distance, jumps), each side, and rest.
struct DoseEditorSheet: View {
    let name: String
    @State var item: CustomItem
    let onDone: (CustomItem) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(tr("Sets: \(item.dose.sets)"), value: $item.dose.sets, in: 1...10)
                    switch item.dose.kind {
                    case "time":
                        Stepper(tr("Time: \(DoseFormatter.duration(item.dose.seconds ?? 30))"),
                                value: Binding(get: { item.dose.seconds ?? 30 }, set: { item.dose.seconds = $0 }), in: 5...900, step: 5)
                    case "distance":
                        Stepper(tr("Distance: \(Int(item.dose.metres ?? 20)) m"),
                                value: Binding(get: { Int(item.dose.metres ?? 20) }, set: { item.dose.metres = Double($0) }), in: 5...10000, step: 5)
                    case "contacts":
                        Stepper(tr("Jumps: \(item.dose.contacts ?? 10)"),
                                value: Binding(get: { item.dose.contacts ?? 10 }, set: { item.dose.contacts = $0 }), in: 1...100)
                    default:
                        Stepper(tr("Reps: \(item.dose.reps ?? 10)"),
                                value: Binding(get: { item.dose.reps ?? 10 }, set: { item.dose.reps = $0 }), in: 1...100)
                    }
                    Toggle("Each side", isOn: Binding(get: { item.dose.perSide == true }, set: { item.dose.perSide = $0 ? true : nil }))
                        .tint(AppTheme.accent)
                } footer: {
                    Text(DoseFormatter.text(item.dose))
                }
                .listRowBackground(AppTheme.card)
                Section {
                    Stepper(tr("Rest: \(item.restSec) s"), value: $item.restSec, in: 0...600, step: 15)
                } footer: {
                    Text("Rest between sets.")
                }
                .listRowBackground(AppTheme.card)
            }
            // The same mist and glass rows as the workout editor it opens from.
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(name)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .sheetBar(name, onClose: { dismiss() }) {
                ConfirmCircleButton {
                    onDone(item)
                    dismiss()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// The library, to add an exercise or swap one: general exercises and the
/// athlete's own sport's drills, searchable, with good swaps first.
struct ExercisePickerView: View {
    let catalogue: Catalogue
    let sportSlug: String?
    var suggestions: [CatalogueItem] = []
    let onPick: (CatalogueItem) -> Void
    @State private var search = ""
    @Environment(\.dismiss) private var dismiss

    private var results: [CatalogueItem] {
        let usable = catalogue.itemsBySlug.values.filter { $0.itemSportSlug == nil || $0.itemSportSlug == sportSlug }
        let query = search.trimmingCharacters(in: .whitespaces)
        if query.isEmpty { return usable.filter { $0.variant == nil }.sorted { $0.name < $1.name } }
        return CatalogueSearch.rank(Array(usable), query: query)
    }

    var body: some View {
        NavigationStack {
            List {
                if !suggestions.isEmpty, search.isEmpty {
                    Section("Good swaps") {
                        ForEach(suggestions, id: \.slug) { pickRow($0) }
                    }
                    .listRowBackground(AppTheme.card)
                }
                Section(search.isEmpty ? "All exercises" : "Results") {
                    ForEach(results.prefix(300), id: \.slug) { pickRow($0) }
                }
                .listRowBackground(AppTheme.card)
            }
            // The same mist and glass rows as the workout editor it opens from.
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .searchable(text: $search, prompt: "Search exercises")
            .navigationTitle(suggestions.isEmpty ? "Add an exercise" : "Swap for…")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                CloseToolbarItem { dismiss() }
            }
            .overlay {
                if catalogue.itemsBySlug.isEmpty {
                    EmptyNote(systemImage: "arrow.down.circle", title: "Your exercise library is still downloading.")
                }
            }
        }
    }

    /// Tapping an exercise opens its preview (animation, how to do it); the
    /// button at the bottom of the preview adds it.
    private func pickRow(_ item: CatalogueItem) -> some View {
        NavigationLink {
            ItemDetailView(item: item)
                .safeAreaInset(edge: .bottom) {
                    Button { onPick(item) } label: {
                        Label(suggestions.isEmpty ? "Add to workout" : "Swap in", systemImage: suggestions.isEmpty ? "plus" : "arrow.left.arrow.right")
                    }
                    .buttonStyle(.primary)
                    .padding(.horizontal, Layout.page)
                    .padding(.top, Space.s)
                    .padding(.bottom, Layout.actionBottom)
                    .background(AppTheme.background.opacity(0.96))
                }
        } label: {
            HStack(spacing: Space.s) {
                ItemThumbnail(item: item, size: 44)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(item.name).scaledFont(size: 17, weight: .medium, relativeTo: .body).foregroundStyle(AppTheme.ink)
                    Text(DoseFormatter.text(item.defaultDose)).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
    }
}

// MARK: - The week's shape

/// How many gym days, on which days, and how long — or let the app decide.
struct PlanSettingsSheet: View {
    let onChanged: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var settings = PlanCustomizationStore.load().settings
    @State private var chooseDays = !PlanCustomizationStore.load().settings.weekdays.isEmpty

    /// Monday first.
    private let weekdays: [(number: Int, letter: String)] = [(2, "M"), (3, "T"), (4, "W"), (5, "T"), (6, "F"), (7, "S"), (1, "S")]

    var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → first section 24, sections 32 apart.
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.strong("Your week."), .soft(" Pick your gym days and how long each one is — or leave it to the app, which works around your practices, games and season.")], size: 30)

                    VStack(alignment: .leading, spacing: Layout.section) {
                        VStack(alignment: .leading, spacing: Space.s) {
                            SectionHeader("Gym days")
                            SegmentSwitch(options: [false, true], selection: $chooseDays) { $0 ? "I choose" : "Automatic" }
                            if chooseDays {
                                HStack(spacing: Space.xs) {
                                    ForEach(weekdays, id: \.number) { day in
                                        let on = settings.weekdays.contains(day.number)
                                        Button {
                                            if on { settings.weekdays.removeAll { $0 == day.number } } else { settings.weekdays.append(day.number) }
                                        } label: {
                                            Text(day.letter)
                                                .font(.headline)
                                                .foregroundStyle(on ? AppTheme.onAccent : AppTheme.ink)
                                                .frame(maxWidth: .infinity, minHeight: 48)
                                                .background(on ? AppTheme.accent : AppTheme.glass, in: Circle())
                                                .overlay { Circle().strokeBorder(on ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
                                        }
                                        .buttonStyle(.pressable)
                                        .accessibilityLabel(Calendar.current.weekdaySymbols[day.number - 1])
                                        .accessibilityAddTraits(on ? .isSelected : [])
                                    }
                                }
                                Text(settings.weekdays.isEmpty ? "Tap the days you want to train in the gym." : (settings.weekdays.count == 1 ? tr("\(settings.weekdays.count) gym day a week, always on these days.") : tr("\(settings.weekdays.count) gym days a week, always on these days.")))
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                            } else {
                                Stepper(value: Binding(get: { settings.sessionsPerWeek ?? 0 }, set: { settings.sessionsPerWeek = $0 == 0 ? nil : $0 }), in: 0...6) {
                                    Text(settings.sessionsPerWeek.map { ($0 == 1 ? tr("\($0) gym day a week") : tr("\($0) gym days a week")) } ?? "As many as your season calls for")
                                        .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                                        .foregroundStyle(AppTheme.ink)
                                }
                                .frame(minHeight: 56)
                                .scheduleRowCard()
                                Text("The app places them on days without practice or games.")
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        }

                        VStack(alignment: .leading, spacing: Space.s) {
                            SectionHeader("Free time on a gym day", subtitle: settings.freeMinutes.map {
                                tr("A \(PlanSettings.sessionMinutes(freeMinutes: $0))-min session, with time to get there, warm up and cool down.")
                            })
                            WrapLayout(spacing: Space.xs) {
                                chip("Automatic", selected: settings.effectiveMinutesPerSession == nil) {
                                    settings.freeMinutes = nil
                                    settings.minutesPerSession = nil
                                }
                                ForEach(PlanSettings.freeChoices, id: \.self) { minutes in
                                    chip(minutes < 120 ? tr("\(minutes) min") : "2 h+", selected: settings.freeMinutes == minutes) {
                                        settings.freeMinutes = minutes
                                        settings.minutesPerSession = nil
                                    }
                                }
                            }
                        }
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() }) {
                ConfirmCircleButton(enabled: !(chooseDays && settings.weekdays.isEmpty)) {
                    var saved = settings
                    if !chooseDays { saved.weekdays = [] } else { saved.sessionsPerWeek = nil }
                    PlanCustomizationStore.setSettings(saved)
                    onChanged()
                    dismiss()
                }
            }
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, Space.m)
                .frame(minHeight: 44)
                .foregroundStyle(selected ? AppTheme.onAccent : AppTheme.ink)
                .background(selected ? AppTheme.accent : AppTheme.glass, in: Capsule())
                .overlay { Capsule().strokeBorder(selected ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
                .contentShape(Capsule())
        }
        .buttonStyle(.pressable)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - Sharing a workout (Pro)

/// Shares a workout under a code (a Pro feature), then shows the code, the
/// link and the QR code to pass on.
struct ShareWorkoutSheet: View {
    let workout: CustomWorkout
    let athlete: Athlete
    /// Called with the code once it exists (to remember it on the workout).
    var onShared: (String) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @State private var code: String?
    @State private var working = false
    @State private var message: String?
    @State private var showingPaywall = false

    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    Headline([.strong(tr("Share “\(workout.title)”.")), .soft(tr(" Anyone with the code, link or QR code gets a copy — \(workout.items.count) exercises, about \(workout.estimatedMinutes) min."))], size: 30)
                    if let code {
                        CodeShareView(link: .workout(code), message: tr("Try my workout “\(workout.title)” in ATHLE"))
                    } else if !ProAccess.isPro {
                        VStack(alignment: .leading, spacing: Space.s) {
                            Label("Sharing workouts is part of ATHLE Pro", systemImage: "square.and.arrow.up")
                                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                                .foregroundStyle(AppTheme.ink)
                            Text("Anyone can open a shared workout for free — sharing your own takes Pro.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                            Button("See Pro") { showingPaywall = true }
                                .buttonStyle(.primary)
                                .padding(.top, Space.xs)
                        }
                        .cardStyle()
                    } else {
                        if let message {
                            Text(message).font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.danger)
                        }
                        Button {
                            Task { await share() }
                        } label: {
                            if working { ProgressView() } else { Label("Create the code", systemImage: "qrcode") }
                        }
                        .buttonStyle(.primary)
                        .disabled(working)
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .onAppear { code = workout.shareCode }
            .proFeature(isPresented: $showingPaywall, athlete: athlete, feature: .shareWorkouts)
        }
    }

    private func share() async {
        guard let token = try? KeychainTokenStore().read() else {
            message = "Sign in first (Me → Account) — shared workouts live on your account."
            return
        }
        working = true
        defer { working = false }
        do {
            let new = try await apiClient.shareWorkout(workout, sportSlug: athlete.activeSport?.sportSlug, sessionToken: token)
            code = new
            onShared(new)
        } catch {
            message = "Couldn't share it — check your connection and try again."
        }
    }
}

// MARK: - Getting a shared workout

/// Enter (or scan, or open a link to) a workout code: see the workout, then
/// keep it in My workouts or start it now. Free for everyone.
struct SharedWorkoutSheet: View {
    var initialCode: String? = nil
    let onSaved: (CustomWorkout) -> Void
    let onStart: (CustomWorkout) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var code = ""
    @State private var shared: APIClient.SharedWorkout?
    @State private var loading = false
    @State private var message: String?
    @State private var catalogue = Catalogue()
    @State private var showingPaywall = false
    @State private var reported = false
    @State private var confirmReport = false
    @Environment(\.workoutContext) private var context

    private let apiClient = APIClient(baseURL: AppConfig.backendBaseURL)

    /// Free keeps a couple of own workouts; starting one is always free.
    private var canKeep: Bool {
        ProGate.canKeepAnotherWorkout(isPro: ProAccess.isPro, myWorkoutCount: MyWorkoutsStore.load().count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Title block → 24 → the field; the field, message and action 12 apart.
                VStack(alignment: .leading, spacing: Space.s) {
                    Headline([.strong("Add a workout."), .soft(" Got a code from a teammate or coach? Enter it, paste the link or scan the QR code.")], size: 30)
                        .padding(.bottom, Space.s)
                    CodeField(placeholder: "ABC234", text: $code)
                    if let message {
                        Text(message).font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.danger)
                    }
                    if let shared {
                        preview(shared)
                    } else {
                        Button {
                            Task { await load() }
                        } label: {
                            if loading { ProgressView() } else { Text("Open") }
                        }
                        .buttonStyle(.primary)
                        .disabled(DeepLink.normalize(code) == nil || loading)
                    }
                }
                .pageMargins()
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .sheetBar(onClose: { dismiss() })
            .task {
                catalogue = CatalogueLoader.load(from: AppConfig.packsDirectory())
                if let initialCode, shared == nil {
                    code = initialCode
                    await load()
                }
            }
            .onChange(of: code) {
                if DeepLink.normalize(code) != shared?.code { shared = nil }
            }
            .proFeature(isPresented: $showingPaywall, athlete: context?.athlete, feature: .myWorkouts)
        }
    }

    private func preview(_ shared: APIClient.SharedWorkout) -> some View {
        let workout = shared.workout
        return VStack(alignment: .leading, spacing: Space.s) {
            // V8: the workout on the training (ember) card, its minutes big.
            AuraCard(.training, focus: UnitPoint(x: 0.22, y: 0.5), radius: 190) {
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(shared.title)
                        .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    BigFigure("\(workout.estimatedMinutes)", unit: "min", size: 56)
                    Text(countedNoun(workout.items.count, "exercise"))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: Space.s) {
                ForEach(Array(workout.items.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: Space.s) {
                        Text("\(index + 1)").font(.headline.monospacedDigit()).foregroundStyle(AppTheme.secondaryText).frame(width: 24)
                        ItemThumbnail(item: catalogue.item(item.itemSlug), size: 44)
                        VStack(alignment: .leading, spacing: Space.xxs) {
                            Text(catalogue.item(item.itemSlug)?.name ?? displayName(forSlug: item.itemSlug))
                                .scaledFont(size: 17, weight: .medium, relativeTo: .body).foregroundStyle(AppTheme.ink)
                            Text(DoseFormatter.text(item.dose)).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
            .cardStyle()
            ButtonRow {
                Button {
                    if canKeep {
                        onSaved(workout)
                        dismiss()
                    } else {
                        showingPaywall = true
                    }
                } label: { Label("Save to My workouts", systemImage: "square.and.arrow.down") }
                .buttonStyle(.secondary)
                Button {
                    onStart(workout)
                    dismiss()
                } label: { Label("Start now", systemImage: "play.fill") }
                .buttonStyle(.primary)
            }
            // Guideline 1.2: anything someone else wrote can be reported.
            Button(reported ? "Reported — thank you" : "Report this workout") { confirmReport = true }
                .buttonStyle(.quiet)
                .disabled(reported)
                .confirmationDialog("Report this workout?", isPresented: $confirmReport, titleVisibility: .visible) {
                    Button("Report", role: .destructive) {
                        Task {
                            try? await apiClient.report(kind: "workout", target: shared.code, sessionToken: try? KeychainTokenStore().read())
                            reported = true
                        }
                    }
                } message: {
                    Text("We look at every report within 24 hours and remove anything that breaks the community rules.")
                }
        }
    }

    private func load() async {
        guard let normalized = DeepLink.normalize(code) else { return }
        loading = true
        message = nil
        defer { loading = false }
        do {
            shared = try await apiClient.sharedWorkout(code: normalized)
        } catch APIClient.APIError.http(status: 404, _) {
            message = "No workout has that code. Check it and try again."
        } catch {
            message = "Couldn't reach ATHLE — check your connection."
        }
    }
}
