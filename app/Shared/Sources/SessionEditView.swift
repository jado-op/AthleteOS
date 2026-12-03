import SwiftData
import SwiftUI

/// The pencil on a logged workout (owner, 2026-12-03: "add an edit button like a pencil at the side of a logged
/// workout where you can change stuff"): effort, minutes, every set's reps, weight and time, or a set removed. Saved
/// in place, sent again to the backup (the server upserts by clientId and drops sets that are gone), and the plan and
/// the twin read it again. Nothing is preset that wasn't logged.
struct SessionEditSheet: View {
    let session: Session
    let catalogue: Catalogue

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var effort: Int?
    @State private var minutes: Int
    @State private var rows: [Row]
    private let unit = WeightUnit.current

    struct Row: Identifiable, Equatable {
        let id: String
        let slug: String
        var reps: Int?
        /// In the athlete's own unit (kg or lb), as typed.
        var weight: Double?
        var seconds: Int?
        var removed = false
    }

    init(session: Session, catalogue: Catalogue) {
        self.session = session
        self.catalogue = catalogue
        let unit = WeightUnit.current
        _effort = State(initialValue: session.sessionRPE)
        _minutes = State(initialValue: session.minutes)
        _rows = State(initialValue: session.sets.sorted { $0.setIndex < $1.setIndex }.map { set in
            Row(id: set.id, slug: set.itemSlug, reps: set.reps, weight: set.weightKg.map { (unit.value(kg: $0) * 10).rounded() / 10 },
                seconds: set.seconds)
        })
    }

    /// Exercises in the order they were done, each with its sets still kept.
    private var groups: [(slug: String, indices: [Int])] {
        var order: [String] = []
        var grouped: [String: [Int]] = [:]
        for (index, row) in rows.enumerated() where !row.removed {
            if grouped[row.slug] == nil { order.append(row.slug) }
            grouped[row.slug, default: []].append(index)
        }
        return order.map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Headline([.strong("Edit"), .soft(" · " + session.startedAt.formatted(.dateTime.weekday(.wide).month().day()))], size: 30)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("How hard was it?").font(.headline).foregroundStyle(AppTheme.ink)
                        EffortScale(rating: $effort)
                    }
                    minutesRow
                    ForEach(groups, id: \.slug) { group in exercise(group.slug, group.indices) }
                    if rows.contains(where: \.removed) {
                        Button("Bring back removed sets") {
                            withAnimation { for index in rows.indices { rows[index].removed = false } }
                        }
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(minHeight: 44)
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .appScreen()
            .navigationTitle("Edit workout")
            .navigationBarTitleDisplayModeInline()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save).fontWeight(.semibold) }
            }
        }
    }

    private var minutesRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Minutes").font(.headline).foregroundStyle(AppTheme.ink)
                Text("\(minutes) min").font(.subheadline).monospacedDigit().foregroundStyle(AppTheme.secondaryText)
                    .contentTransition(.numericText())
            }
            Spacer()
            Stepper("Minutes", value: $minutes, in: 0...300, step: 5).labelsHidden()
        }
        .padding(16)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func exercise(_ slug: String, _ indices: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ItemThumbnail(item: catalogue.item(slug), size: 40)
                Text(catalogue.item(slug)?.name ?? displayName(forSlug: slug))
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
            }
            ForEach(Array(indices.enumerated()), id: \.element) { number, index in
                setRow(number + 1, index)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func setRow(_ number: Int, _ index: Int) -> some View {
        HStack(spacing: 10) {
            Text("Set \(number)")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 48, alignment: .leading)
            if rows[index].seconds != nil {
                field(intBinding(\.seconds, index), unit: "s")
            } else {
                field(intBinding(\.reps, index), unit: "reps")
            }
            if rows[index].weight != nil || rows[index].seconds == nil {
                field(Binding(get: { rows[index].weight }, set: { rows[index].weight = $0.map { max(0, $0) } }),
                      unit: unit == .kg ? "kg" : "lb", decimal: true)
            }
            Spacer(minLength: 0)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { rows[index].removed = true }
            } label: {
                Image(systemName: "minus.circle")
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove set \(number)")
        }
    }

    private func intBinding(_ key: WritableKeyPath<Row, Int?>, _ index: Int) -> Binding<Double?> {
        Binding(get: { rows[index][keyPath: key].map(Double.init) },
                set: { rows[index][keyPath: key] = $0.map { max(0, Int($0.rounded())) } })
    }

    private func field(_ value: Binding<Double?>, unit: String, decimal: Bool = false) -> some View {
        HStack(spacing: 4) {
            TextField("–", value: value, format: .number.precision(.fractionLength(0...(decimal ? 1 : 0))))
                #if os(iOS)
                .keyboardType(decimal ? .decimalPad : .numberPad)
                #endif
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: decimal ? 56 : 44)
            Text(unit).font(.footnote).foregroundStyle(AppTheme.secondaryText)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 40)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func save() {
        for row in rows {
            guard let set = session.sets.first(where: { $0.id == row.id }) else { continue }
            if row.removed {
                PushUpStore.removeWorkoutSet(id: set.clientId)
                modelContext.delete(set)
                continue
            }
            let kg = row.weight.map { unit.kg(from: $0) }
            let weightChanged = abs((kg ?? -1) - (set.weightKg ?? -1)) > 0.05
            if set.reps != row.reps {
                set.reps = row.reps
                // The push-up counter follows the set's new count (taken back, counted again).
                PushUpStore.removeWorkoutSet(id: set.clientId)
                PushUpStore.addWorkoutSet(id: set.clientId, slug: set.itemSlug, reps: row.reps, setIndex: set.setIndex, date: session.startedAt)
            }
            if weightChanged { set.weightKg = kg }
            if set.seconds != row.seconds { set.seconds = row.seconds }
        }
        if session.sessionRPE != effort {
            session.sessionRPE = effort
            HealthWorkoutInbox.changeRating(effort, for: session)
        }
        if session.minutes != minutes {
            session.minutes = minutes
            if session.endedAt != nil { session.endedAt = session.startedAt.addingTimeInterval(Double(minutes) * 60) }
        }
        // Changed since its last upload: send it again.
        session.syncedAt = nil
        try? modelContext.save()
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
        dismiss()
    }
}
