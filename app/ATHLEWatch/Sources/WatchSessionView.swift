import Observation
import SwiftData
import SwiftUI
import WatchKit

/// The Watch's live session: every set is written to the Watch's own
/// SwiftData store the moment it's logged (§16: "an app that silently loses
/// a logged set is worse than no Watch app"), then drained straight to the
/// backend with the same clientId idempotency as the phone.
///
/// V9 Watch (2026-12-11), after the phone's live screen rules (W1–W12): one hero and one action per state — the
/// set's values (reps and weight on the Digital Crown, a timed set runs its own clock and saves itself at zero),
/// "Saved · Undo" for 6 s after every set, rest as a ring with −15/+15 and the next set's values, "Something hurts?"
/// always one tap away (the area, then the stop prompt; the head ends the workout), skip an exercise, pause.
@MainActor
@Observable
final class WatchSessionModel {
    enum Page: Hashable { case current, list, metrics }
    enum Field: Hashable { case amount, weight }

    let items: [WatchPlanItem]
    let workout = WorkoutManager()
    let reps = RepCounter()
    let usesPounds: Bool
    var index = 0
    var page: Page = .current
    var value: Double = 0
    /// The weight on the crown, in the athlete's unit.
    var weight: Double = 0
    var setsLogged: [Int]
    var skipped: Set<Int> = []
    var restRemaining = 0
    var restTotal = 0
    var isFinishing = false
    var summary: Summary?
    var rpe: Double = 6
    /// The last set, for 6 s of Undo.
    var undoable: (set: SetLog, item: Int)?
    /// A timed set's clock: when it started (read from the clock, so a dropped wrist keeps it right).
    var holdStartedAt: Date?
    var painPrompt: PainArea?
    var askingPain = false

    struct Summary: Equatable {
        var minutes: Int
        var sets: Int
        var averageHeart: Int?
        var kcal: Int
    }

    private var session: Session?
    private var restTask: Task<Void, Never>?
    private var holdTask: Task<Void, Never>?
    private var undoTask: Task<Void, Never>?

    init(items: [WatchPlanItem], usesPounds: Bool) {
        self.items = items
        self.usesPounds = usesPounds
        self.setsLogged = Array(repeating: 0, count: items.count)
        if let first = items.first { load(first) }
    }

    /// Nil once every set is logged or skipped (the "All done" page).
    var current: WatchPlanItem? { !allDone && items.indices.contains(index) ? items[index] : nil }
    var allDone: Bool { !items.isEmpty && items.indices.allSatisfy { setsLogged[$0] >= items[$0].sets || skipped.contains($0) } }
    var isResting: Bool { restRemaining > 0 }
    var totalSets: Int { max(items.reduce(0) { $0 + $1.sets }, 1) }
    var loggedSets: Int { setsLogged.reduce(0, +) }
    var weightUnit: String { usesPounds ? "lb" : "kg" }

    /// The next open set after this one, for the rest screen ("Then: …").
    var nextLine: String? {
        guard let current else { return nil }
        let amount = "\(Int(value)) \(current.unitLabel)"
        let load = current.showsWeight == true && weight > 0 ? " · \(Self.trim(weight)) \(weightUnit)" : ""
        return "\(current.name): \(amount)\(load)"
    }

    static func trim(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
    }

    private func load(_ item: WatchPlanItem) {
        value = item.targetValue
        if let kg = item.weightKg {
            weight = usesPounds ? (kg / 0.45359237).rounded() : (kg * 2).rounded() / 2
        } else {
            weight = 0
        }
    }

    func start(athlete: Athlete, sportSlug: String, context: ModelContext) {
        guard session == nil else { return }
        session = try? SessionLogger(modelContext: context).startSession(athlete: athlete, source: .watch)
        workout.age = Calendar.current.dateComponents([.year], from: athlete.birthDate, to: .now).year ?? 16
        workout.start(activity: WorkoutManager.activityType(forSport: sportSlug, hasSportDrills: items.contains { $0.isDrill }))
    }

    func jump(to position: Int) {
        guard items.indices.contains(position) else { return }
        stopHold()
        index = position
        skipped.remove(position)
        load(items[position])
        page = .current
    }

    func skipExercise() {
        stopHold()
        skipped.insert(index)
        moveToNextOpen()
        WKInterfaceDevice.current().play(.directionUp)
    }

    private func moveToNextOpen() {
        let open = items.indices.filter { setsLogged[$0] < items[$0].sets && !skipped.contains($0) }
        if let next = open.first(where: { $0 > index }) ?? open.first {
            index = next
            load(items[next])
        }
    }

    // MARK: Timed sets

    func startHold() {
        guard let current, current.doseKind == "time" else { return }
        let target = Int(value)
        holdStartedAt = .now
        WKInterfaceDevice.current().play(.start)
        holdTask?.cancel()
        holdTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(target))
            guard !Task.isCancelled, let self, self.holdStartedAt != nil else { return }
            self.value = Double(target)
            self.holdStartedAt = nil
            if let context = self.pendingContext { self.logSet(context: context) }
        }
    }

    /// "Done" during a hold: saves the time actually held.
    func finishHold(context: ModelContext) {
        guard let started = holdStartedAt else { return }
        value = Double(max(1, Int(Date.now.timeIntervalSince(started))))
        stopHold()
        logSet(context: context)
    }

    private func stopHold() {
        holdTask?.cancel()
        holdStartedAt = nil
    }

    /// The context a hold that ends by itself saves into.
    var pendingContext: ModelContext?

    // MARK: Sets

    func logSet(context: ModelContext) {
        guard let current, let session else { return }
        if reps.isCounting {
            reps.stop()
            if reps.count > 0 { value = Double(reps.count) }
        }
        let setIndex = setsLogged[index]
        let amount = value
        let kg: Double? = current.showsWeight == true && weight > 0 ? (usesPounds ? weight * 0.45359237 : weight) : nil
        let set = try? SessionLogger(modelContext: context).logSet(
            session: session, itemSlug: current.itemSlug, setIndex: setIndex,
            reps: current.doseKind == "reps" ? Int(amount) : nil,
            weightKg: kg,
            seconds: current.doseKind == "time" ? Int(amount) : nil,
            distanceM: current.doseKind == "distance" ? amount : nil,
            contacts: current.doseKind == "contacts" ? Int(amount) : nil
        )
        setsLogged[index] = setIndex + 1
        WKInterfaceDevice.current().play(.click)
        if let set { offerUndo(set, item: index) }

        let finishedItem = setIndex + 1 >= current.sets
        let rest = current.restSec
        if finishedItem {
            let keepWeight = weight
            moveToNextOpen()
            if items[index].weightKg == nil, items[index].itemSlug == current.itemSlug { weight = keepWeight }
        }
        // Every set done: no rest, the done page shows Finish.
        if !allDone { startRest(rest) }
    }

    private func offerUndo(_ set: SetLog, item: Int) {
        undoable = (set, item)
        undoTask?.cancel()
        undoTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            self?.undoable = nil
        }
    }

    func undo(context: ModelContext) {
        guard let undo = undoable, let session else { return }
        let item = undo.item
        try? SessionLogger(modelContext: context).removeSet(undo.set, from: session)
        setsLogged[item] = max(0, setsLogged[item] - 1)
        index = item
        skipped.remove(item)
        undoable = nil
        skipRest()
        WKInterfaceDevice.current().play(.retry)
    }

    // MARK: Rest

    private func startRest(_ seconds: Int) {
        restTask?.cancel()
        restTotal = max(seconds, 1)
        restRemaining = seconds
        page = .current
        restTask = Task { [weak self] in
            while let model = self, model.restRemaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                model.restRemaining -= 1
                if (1...3).contains(model.restRemaining) { WKInterfaceDevice.current().play(.click) }
            }
            // §16: "distinct haptic at zero" — the notification pattern is
            // the one that is unmistakable on a moving wrist.
            WKInterfaceDevice.current().play(.notification)
        }
    }

    func addRest(_ seconds: Int) {
        restRemaining = max(0, restRemaining + seconds)
        restTotal = max(restTotal, restRemaining)
        if restRemaining == 0 { skipRest() }
    }

    func skipRest() {
        restTask?.cancel()
        restRemaining = 0
    }

    // MARK: Pain

    /// "Something hurts": the exercise stops (never "train through it"); the head ends the whole workout.
    func reportPain(_ area: PainArea) {
        askingPain = false
        painPrompt = area
        stopHold()
        skipRest()
        if area != .head { skipped.insert(index); moveToNextOpen() }
        PhoneWatchBridge.shared.sendToPhone(day: DayKey.of(.now), pain: true, painAreas: [area], painLevel: .some)
        WKInterfaceDevice.current().play(.notification)
    }

    // MARK: Finish

    func finish(context: ModelContext, onDone: @escaping @MainActor () -> Void) {
        restTask?.cancel()
        stopHold()
        guard let session else {
            onDone()
            return
        }
        if loggedSets == 0 {
            context.delete(session)
            try? context.save()
            workout.discard()
            onDone()
            return
        }
        let minutes = max(1, workout.elapsed() / 60)
        let result = Summary(minutes: minutes, sets: loggedSets,
                             averageHeart: workout.averageHeartRate > 0 ? Int(workout.averageHeartRate) : nil,
                             kcal: Int(workout.activeEnergy))
        try? SessionLogger(modelContext: context).finishSession(session, sessionRPE: Int(rpe.rounded()))
        workout.end { workoutId in
            session.healthKitWorkoutId = workoutId
            try? context.save()
            WKInterfaceDevice.current().play(.success)
            self.summary = result
            onDone()
        }
    }
}

struct WatchSessionView: View {
    let items: [WatchPlanItem]
    let title: String
    let athlete: Athlete
    let sportSlug: String
    let onClose: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var model: WatchSessionModel
    @State private var saved = false

    init(items: [WatchPlanItem], title: String, athlete: Athlete, sportSlug: String, usesPounds: Bool, onClose: @escaping () -> Void) {
        self.items = items
        self.title = title
        self.athlete = athlete
        self.sportSlug = sportSlug
        self.onClose = onClose
        _model = State(initialValue: WatchSessionModel(items: items, usesPounds: usesPounds))
    }

    var body: some View {
        Group {
            if let summary = model.summary, saved {
                WatchSummaryView(title: title, summary: summary, onDone: onClose)
            } else if let area = model.painPrompt {
                WatchStopPrompt(area: area, headEnds: area == .head) {
                    model.painPrompt = nil
                    if area == .head || model.allDone { model.isFinishing = true }
                }
            } else if model.askingPain {
                WatchPainAreaPicker(onPick: { model.reportPain($0) }, onCancel: { model.askingPain = false })
            } else if model.isFinishing {
                WatchRPEView(model: model) {
                    model.finish(context: modelContext) {
                        Task { await WatchSync.drain(context: modelContext) }
                        if model.summary != nil { saved = true } else { onClose() }
                    }
                }
            } else {
                NavigationStack {
                TabView(selection: $model.page) {
                    WatchCurrentItemPage(model: model)
                        .tag(WatchSessionModel.Page.current)
                        .containerBackground(for: .tabView) { WatchTone.training.page }
                    WatchSessionListPage(model: model)
                        .tag(WatchSessionModel.Page.list)
                        .containerBackground(for: .tabView) { WatchTone.calm.page }
                    WatchMetricsPage(model: model, onEnd: { model.isFinishing = true })
                        .tag(WatchSessionModel.Page.metrics)
                        .containerBackground(for: .tabView) { WatchTone.body.page }
                }
                .tabViewStyle(.verticalPage)
                }
            }
        }
        .onAppear {
            model.pendingContext = modelContext
            model.start(athlete: athlete, sportSlug: sportSlug, context: modelContext)
        }
    }
}

struct WatchCurrentItemPage: View {
    @Bindable var model: WatchSessionModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var focus: WatchSessionModel.Field?

    private var maxValue: Double {
        switch model.current?.doseKind {
        case "time": 600
        case "distance": 2000
        default: 100
        }
    }

    private var step: Double {
        switch model.current?.doseKind {
        case "time", "distance": 5
        default: 1
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if model.isResting {
                rest
            } else if let current = model.current {
                set(current)
            } else {
                done
            }
            if let undo = model.undoable {
                Button {
                    model.undo(context: modelContext)
                } label: {
                    Label("Saved · Undo", systemImage: "arrow.uturn.backward")
                        .font(.system(size: 13, weight: .semibold))
                }
                .buttonStyle(.glass)
                .padding(.horizontal, 18)
                .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                .id(undo.set.clientId)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: model.undoable?.set.clientId)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    model.askingPain = true
                } label: {
                    Image(systemName: "bandage.fill")
                }
                .accessibilityLabel("Something hurts")
            }
        }
    }

    private func set(_ current: WatchPlanItem) -> some View {
        ScrollView {
            VStack(spacing: 6) {
                Text(current.name)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                HStack(spacing: 6) {
                    if current.sets > 1 {
                        Text(tr("Set \(min(model.setsLogged[model.index] + 1, current.sets)) of \(current.sets)"))
                    }
                    if model.workout.heartRate > 0 {
                        Label("\(Int(model.workout.heartRate))", systemImage: "heart.fill")
                            .foregroundStyle(Color(rgb: 0xFF6B6B))
                    }
                }
                .font(.system(size: 12))
                .foregroundStyle(WatchInk.secondary)

                if let started = model.holdStartedAt {
                    hold(started, target: Int(model.value))
                } else {
                    values(current)
                }

                if model.holdStartedAt == nil {
                    if current.doseKind == "reps", model.reps.isAvailable {
                        // Counting from wrist movement: an estimate to confirm.
                        Button {
                            if model.reps.isCounting {
                                model.reps.stop()
                                if model.reps.count > 0 { model.value = Double(model.reps.count) }
                            } else {
                                model.reps.start()
                            }
                        } label: {
                            Text(model.reps.isCounting ? tr("Counted \(model.reps.count) · stop") : "Count my reps")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .buttonStyle(.glass)
                    }
                    if current.doseKind == "time" {
                        Button(tr("Start \(Int(model.value)) s")) { model.startHold() }
                            .buttonStyle(.spark)
                        Button("Log without the clock") { model.logSet(context: modelContext) }
                            .font(.system(size: 13))
                            .buttonStyle(.plain)
                            .foregroundStyle(WatchInk.secondary)
                    } else {
                        Button("Log set") { model.logSet(context: modelContext) }
                            .buttonStyle(.spark)
                    }
                    Button("Skip exercise") { model.skipExercise() }
                        .font(.system(size: 13))
                        .buttonStyle(.plain)
                        .foregroundStyle(WatchInk.tertiary)
                        .padding(.top, 2)
                }
            }
            .padding(.bottom, model.undoable == nil ? 0 : 44)
        }
    }

    @ViewBuilder
    private func values(_ current: WatchPlanItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(spacing: 0) {
                WatchFigure(value: "\(Int(model.value))", unit: current.unitLabel, size: 46)
            }
            .padding(.horizontal, 6)
            .background(focusRing(focus == .amount || current.showsWeight != true))
            .focusable()
            .focused($focus, equals: .amount)
            .digitalCrownRotation(
                $model.value, from: 0, through: maxValue, by: step,
                sensitivity: .medium, isContinuous: false, isHapticFeedbackEnabled: true
            )
            .onTapGesture { focus = .amount }
            .accessibilityLabel("\(Int(model.value)) \(current.unitLabel)")

            if current.showsWeight == true {
                WatchFigure(value: model.weight > 0 ? WatchSessionModel.trim(model.weight) : "—", unit: model.weightUnit, size: 30)
                    .padding(.horizontal, 6)
                    .background(focusRing(focus == .weight))
                    .focusable()
                    .focused($focus, equals: .weight)
                    .digitalCrownRotation(
                        $model.weight, from: 0, through: model.usesPounds ? 600 : 300, by: model.usesPounds ? 5 : 2.5,
                        sensitivity: .medium, isContinuous: false, isHapticFeedbackEnabled: true
                    )
                    .onTapGesture { focus = .weight }
                    .accessibilityLabel(model.weight > 0 ? "\(WatchSessionModel.trim(model.weight)) \(model.weightUnit)" : "No weight")
            }
        }
        .onAppear { if focus == nil { focus = .amount } }
        if current.showsWeight == true {
            Text(focus == .weight ? "Turn the crown for the weight" : "Tap the weight to change it")
                .font(.system(size: 11))
                .foregroundStyle(WatchInk.tertiary)
        }
    }

    private func focusRing(_ lit: Bool) -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .strokeBorder(lit ? AppTheme.spark.opacity(0.7) : Color.white.opacity(0.12), lineWidth: lit ? 1.5 : 0.5)
    }

    private func hold(_ started: Date, target: Int) -> some View {
        TimelineView(.periodic(from: started, by: 1)) { context in
            let held = Int(context.date.timeIntervalSince(started))
            VStack(spacing: 6) {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.15), lineWidth: 7)
                    Circle()
                        .trim(from: 0, to: target > 0 ? min(1, Double(held) / Double(target)) : 0)
                        .stroke(AppTheme.spark, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    WatchFigure(value: "\(max(0, target - held))", unit: "s", size: 36)
                }
                .frame(width: 96, height: 96)
                Button("Done") { model.finishHold(context: modelContext) }
                    .buttonStyle(.glass)
            }
        }
    }

    private var rest: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.15), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: model.restTotal > 0 ? Double(model.restRemaining) / Double(model.restTotal) : 0)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion ? nil : .linear(duration: 1), value: model.restRemaining)
                VStack(spacing: 0) {
                    WatchFigure(value: WatchFormat.clock(model.restRemaining), size: 32)
                    Text("rest").font(.system(size: 11)).foregroundStyle(WatchInk.secondary)
                }
            }
            .frame(width: 104, height: 104)
            if let next = model.nextLine {
                Text(tr("Then: \(next)"))
                    .font(.system(size: 12))
                    .foregroundStyle(WatchInk.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 6) {
                Button("−15") { model.addRest(-15) }.buttonStyle(.glass)
                Button("Skip") { model.skipRest() }.buttonStyle(.spark)
                Button("+15") { model.addRest(15) }.buttonStyle(.glass)
            }
        }
    }

    private var done: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(AppTheme.spark)
            Text("All done")
                .font(.system(size: 18, weight: .semibold))
            Text(tr("\(model.loggedSets) sets logged"))
                .font(.system(size: 13))
                .foregroundStyle(WatchInk.secondary)
            Button("Finish") { model.isFinishing = true }
                .buttonStyle(.spark)
        }
    }
}

struct WatchSessionListPage: View {
    @Bindable var model: WatchSessionModel

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                WatchEyebrow(text: tr("\(model.loggedSets) of \(model.totalSets) sets"))
                ForEach(Array(model.items.enumerated()), id: \.offset) { position, item in
                    Button {
                        model.jump(to: position)
                    } label: {
                        WatchRow(
                            icon: icon(position, item),
                            title: item.name,
                            detail: model.skipped.contains(position) ? "Skipped" : tr("\(model.setsLogged[position]) of \(countedNoun(item.sets, "set"))"),
                            tint: model.setsLogged[position] >= item.sets ? AppTheme.spark : WatchInk.secondary
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func icon(_ position: Int, _ item: WatchPlanItem) -> String {
        if model.setsLogged[position] >= item.sets { return "checkmark.circle.fill" }
        if model.skipped.contains(position) { return "forward.circle" }
        return position == model.index ? "play.circle.fill" : "circle"
    }
}

struct WatchMetricsPage: View {
    @Bindable var model: WatchSessionModel
    let onEnd: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    WatchFigure(value: WatchFormat.clock(model.workout.elapsed(at: context.date)), size: 38)
                }
                WatchHeartLine(workout: model.workout)
                if let problem = model.workout.problem {
                    Text(problem)
                        .font(.system(size: 11))
                        .foregroundStyle(WatchInk.secondary)
                        .multilineTextAlignment(.center)
                }
                WatchDotBar(value: Double(model.loggedSets) / Double(model.totalSets))
                Text(tr("\(model.loggedSets)/\(countedNoun(model.totalSets, "set")) · \(Int(model.workout.activeEnergy)) kcal"))
                    .font(.system(size: 12))
                    .foregroundStyle(WatchInk.secondary)
                Button(model.workout.isPaused ? "Resume" : "Pause") {
                    model.workout.isPaused ? model.workout.resume() : model.workout.pause()
                    WKInterfaceDevice.current().play(model.workout.isPaused ? .stop : .start)
                }
                .buttonStyle(.glass)
                Button(action: onEnd) {
                    Text("End workout").foregroundStyle(Color(rgb: 0xFF6B6B))
                }
                .buttonStyle(.glass)
            }
        }
    }
}

/// Heart rate with its zone in words and five dots (zone colours rise from calm to the spark).
struct WatchHeartLine: View {
    let workout: WorkoutManager

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "heart.fill").foregroundStyle(Color(rgb: 0xFF6B6B))
            Text(workout.heartRate > 0 ? "\(Int(workout.heartRate))" : "--")
                .font(.system(size: 20, weight: .light, design: .rounded).monospacedDigit())
            if let zone = workout.zone {
                HStack(spacing: 3) {
                    ForEach(1...5, id: \.self) { step in
                        Circle()
                            .fill(step <= zone ? (zone >= 4 ? AppTheme.spark : Color.white) : Color.white.opacity(0.2))
                            .frame(width: 5, height: 5)
                    }
                }
                Text(tr("Zone \(zone)")).font(.system(size: 11)).foregroundStyle(WatchInk.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// §15/§11: the session ends with the single effort question and nothing else.
struct WatchRPEView: View {
    @Bindable var model: WatchSessionModel
    let onSave: () -> Void

    private var word: String {
        switch Int(model.rpe.rounded()) {
        case ...2: "Easy"
        case 3...4: "Moderate"
        case 5...6: "Hard"
        case 7...8: "Very hard"
        default: "Max"
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            Text("How hard was that?")
                .font(.system(size: 16, weight: .semibold))
                .multilineTextAlignment(.center)
            WatchFigure(value: "\(Int(model.rpe.rounded()))", unit: "of 10", size: 50)
                .focusable()
                .digitalCrownRotation($model.rpe, from: 1, through: 10, by: 1, sensitivity: .low, isContinuous: false, isHapticFeedbackEnabled: true)
            Text(word)
                .font(.system(size: 13))
                .foregroundStyle(WatchInk.secondary)
            Button(model.loggedSets == 0 ? "Close" : "Save") { onSave() }
                .buttonStyle(.spark)
            // Ended by mistake: back to the session.
            if !model.allDone {
                Button("Keep training") { model.isFinishing = false }
                    .font(.system(size: 13))
                    .buttonStyle(.plain)
                    .foregroundStyle(WatchInk.secondary)
            }
        }
        .containerBackground(for: .navigation) { WatchTone.training.page }
    }
}

struct WatchSummaryView: View {
    let title: String
    let summary: WatchSessionModel.Summary
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(AppTheme.spark)
                Text(title).font(.system(size: 17, weight: .semibold))
                HStack(spacing: 14) {
                    VStack(alignment: .leading) { WatchEyebrow(text: "Time"); WatchFigure(value: "\(summary.minutes)", unit: "min", size: 28) }
                    VStack(alignment: .leading) { WatchEyebrow(text: "Sets"); WatchFigure(value: "\(summary.sets)", size: 28) }
                }
                HStack(spacing: 14) {
                    if let heart = summary.averageHeart {
                        VStack(alignment: .leading) { WatchEyebrow(text: "Avg heart"); WatchFigure(value: "\(heart)", unit: "bpm", size: 24) }
                    }
                    if summary.kcal > 0 {
                        VStack(alignment: .leading) { WatchEyebrow(text: "Active"); WatchFigure(value: "\(summary.kcal)", unit: "kcal", size: 24) }
                    }
                }
                Text("Saved. Your iPhone and your twin pick it up.")
                    .font(.system(size: 12))
                    .foregroundStyle(WatchInk.secondary)
                Button("Done", action: onDone).buttonStyle(.spark)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .containerBackground(for: .navigation) { WatchTone.training.page }
    }
}

/// Where it hurts: head first (a head knock is never trained through).
struct WatchPainAreaPicker: View {
    let onPick: (PainArea) -> Void
    let onCancel: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Where does it hurt?")
                    .font(.system(size: 16, weight: .semibold))
                ForEach(PainArea.allCases) { area in
                    Button { onPick(area) } label: {
                        Text(area.title)
                            .font(.system(size: 15, weight: area == .head ? .semibold : .regular))
                            .foregroundStyle(area == .head ? Color(rgb: 0xFF6B6B) : WatchInk.primary)
                            .frame(maxWidth: .infinity, minHeight: 34)
                    }
                    .buttonStyle(.plain)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Button("Cancel", action: onCancel)
                    .font(.system(size: 13))
                    .buttonStyle(.plain)
                    .foregroundStyle(WatchInk.secondary)
            }
        }
        .containerBackground(for: .navigation) { WatchTone.calm.page }
    }
}

/// Pain = stop and get checked, never a diagnosis (under-18 safety).
struct WatchStopPrompt: View {
    let area: PainArea
    let headEnds: Bool
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Color(rgb: 0xFF6B6B))
                Text(headEnds ? "Stop training now" : "Stop this exercise")
                    .font(.system(size: 17, weight: .semibold))
                    .multilineTextAlignment(.center)
                Text(headEnds
                     ? "A knock to the head or a headache after one: no more training today. Tell a coach, your trainer or a parent, and get it checked."
                     : "Nothing that hurts. If it's sharp or getting worse, stop and get it checked — tell your coach, trainer or a parent. Your iPhone will ask more.")
                    .font(.system(size: 13))
                    .foregroundStyle(WatchInk.secondary)
                    .multilineTextAlignment(.center)
                Button(headEnds ? "End workout" : "Continue", action: onContinue)
                    .buttonStyle(.spark)
            }
        }
        .containerBackground(for: .navigation) { WatchTone.mind.page }
    }
}
