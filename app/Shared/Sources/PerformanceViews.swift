import Charts
import SwiftUI

extension PerformanceRecord {
    /// A value in the athlete's units: weights in kg or lb, the rest as recorded.
    func formatted(_ value: Double) -> String {
        if unit == "kg" { return WeightUnit.current.format(kg: value) }
        let number = Performances.number(value, unit: unit)
        return unit.isEmpty ? number : "\(number) \(unit)"
    }

    var sourceLine: String {
        switch source {
        case .lift: "From your logged sets — the heaviest set each day."
        case .test: "From your tests in Progress."
        case .custom: "Added by you."
        }
    }
}

/// One performance on the twin: the best, how it moved in six weeks, a line.
struct PerformanceTile: View {
    let record: PerformanceRecord
    /// Every tile in the performances grid is this tall (the "Add" tile too), so a row never steps.
    static let height: CGFloat = 132

    private var change: String? {
        guard let since = Calendar.current.date(byAdding: .day, value: -42, to: .now),
              let delta = record.improvement(since: since), abs(delta) > 0.0001 else { return nil }
        let amount = record.unit == "kg" ? WeightUnit.current.format(kg: abs(delta))
            : "\(Performances.number(abs(delta), unit: record.unit))\(record.unit.isEmpty ? "" : " \(record.unit)")"
        return delta > 0 ? tr("+\(amount) in 6 weeks") : tr("−\(amount) in 6 weeks")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Text(record.name)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
            BigFigure(record.best.map { record.formatted($0.value) } ?? "–", size: 30)
            Text(change ?? "Personal best")
                .font(.caption)
                .foregroundStyle(change == nil ? AppTheme.quietText : (change?.hasPrefix("+") == true ? AppTheme.green : AppTheme.secondaryText))
            Spacer(minLength: Space.xs)
            if record.history.count >= 2 {
                // A word-sized line, straight segments, its newest result as a dot.
                Chart(Array(record.history.enumerated()), id: \.offset) { index, point in
                    LineMark(x: .value("Day", point.date), y: .value("Value", point.value))
                        .foregroundStyle(AuraTone.training.mark)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    if index == record.history.count - 1 {
                        PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                            .foregroundStyle(AuraTone.training.mark)
                            .symbolSize(16)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(height: 26)
            }
        }
        .padding(Layout.tile)
        .frame(maxWidth: .infinity, minHeight: Self.height, alignment: .topLeading)
        // V9: a tile you can press is frosted glass with its bright edge.
        .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tr("\(record.name): best \(record.best.map { record.formatted($0.value) } ?? "none")"))
    }
}

/// A performance up close: its best, its history, every result.
struct PerformanceDetailSheet: View {
    let record: PerformanceRecord
    @Environment(\.dismiss) private var dismiss
    @State private var addingResult = false
    @State private var confirmDelete = false

    /// V8: the best, big on the training (ember) card — the number the eye lands on.
    private var bestCard: some View {
        AuraCard(.training, focus: UnitPoint(x: 0.25, y: 0.55), radius: 200) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text("Your best")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                BigFigure(record.best.map { record.formatted($0.value) } ?? "–", size: 64)
                if let best = record.best {
                    Text(best.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    bestCard
                    if record.history.count >= 2 {
                        Chart(Array(record.history.enumerated()), id: \.offset) { _, point in
                            LineMark(x: .value("Day", point.date), y: .value("Value", point.value))
                                .foregroundStyle(AuraTone.training.mark.opacity(0.6))
                                .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                            PointMark(x: .value("Day", point.date), y: .value("Value", point.value))
                                .foregroundStyle(AuraTone.training.mark)
                                .symbolSize(24)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .chartYAxis {
                            AxisMarks(position: .trailing) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1, 4]))
                                    .foregroundStyle(AppTheme.ink.opacity(0.18))
                                AxisValueLabel().foregroundStyle(AppTheme.quietText)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel().foregroundStyle(AppTheme.quietText)
                            }
                        }
                        .frame(height: 180)
                        .drawIn()
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(record.history.reversed().enumerated()), id: \.offset) { _, point in
                            HStack {
                                Text(point.date.formatted(date: .abbreviated, time: .omitted))
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Text(record.formatted(point.value))
                                    .monospacedDigit()
                                    .foregroundStyle(AppTheme.ink)
                            }
                            .font(.subheadline)
                            .padding(.vertical, Space.s)
                            .overlay(alignment: .bottom) { Rectangle().fill(AppTheme.hairline).frame(height: 1) }
                        }
                    }
                    Text(record.sourceLine)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.quietText)
                    if case .custom(let id) = record.source {
                        Button { addingResult = true } label: { HeroCTALabel("Add a result") }
                            .buttonStyle(.primary)
                        Button("Remove this performance", role: .destructive) { confirmDelete = true }
                            .font(.subheadline)
                            .frame(maxWidth: .infinity)
                            .confirmationDialog("Remove \(record.name) and all its results?", isPresented: $confirmDelete, titleVisibility: .visible) {
                                Button("Remove", role: .destructive) {
                                    AcademyStore.save(AcademyStore.removingPerformance(id, in: AcademyStore.load()))
                                    dismiss()
                                }
                            }
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.vertical, Space.xl)
            }
            .appScreen()
            .navigationTitle(record.name)
            .sheetBar(record.name, onClose: { dismiss() })
            .sheet(isPresented: $addingResult, onDismiss: { dismiss() }) {
                AddPerformanceSheet(fixedName: record.name, fixedUnit: record.unit, fixedHigherIsBetter: record.higherIsBetter)
            }
        }
    }
}

/// Add a performance (or a new result for one): name, unit, which way is
/// better, the value and the day.
struct AddPerformanceSheet: View {
    var fixedName: String? = nil
    var fixedUnit: String? = nil
    var fixedHigherIsBetter: Bool? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var unit = "weight"
    @State private var customUnit = ""
    @State private var higherIsBetter = true
    @State private var valueText = ""
    @State private var date = Date.now

    private var units: [(id: String, title: String)] {
        [("weight", WeightUnit.current.rawValue), ("s", "seconds"), ("cm", "cm"), ("m", "metres"), ("reps", "reps"), ("level", "level"), ("other", "other")]
    }

    private var value: Double? { Double(valueText.replacingOccurrences(of: ",", with: ".")) }

    private var storedUnit: String {
        if let fixedUnit { return fixedUnit }
        switch unit {
        case "weight": return "kg"
        case "other": return customUnit.trimmingCharacters(in: .whitespaces)
        default: return unit
        }
    }

    private var canSave: Bool {
        value != nil && !(fixedName ?? name).trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    if fixedName == nil {
                        field("What", TextField("Bench press, 5 km run, beep test…", text: $name))
                        VStack(alignment: .leading, spacing: Space.s) {
                            Text("Measured in").font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.xs), count: 4), spacing: Space.xs) {
                                ForEach(units, id: \.id) { option in
                                    Button {
                                        unit = option.id
                                        higherIsBetter = option.id != "s"
                                    } label: {
                                        chip(option.title, on: unit == option.id)
                                    }
                                    .buttonStyle(.pressable)
                                    .accessibilityAddTraits(unit == option.id ? .isSelected : [])
                                }
                            }
                            if unit == "other" { field("Unit", TextField("e.g. km/h", text: $customUnit)) }
                        }
                        VStack(alignment: .leading, spacing: Space.s) {
                            Text("Better when it's").font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
                            HStack(spacing: Space.xs) {
                                ForEach([true, false], id: \.self) { higher in
                                    Button { higherIsBetter = higher } label: {
                                        chip(higher ? "Higher" : "Lower", on: higherIsBetter == higher)
                                    }
                                    .buttonStyle(.pressable)
                                    .accessibilityAddTraits(higherIsBetter == higher ? .isSelected : [])
                                }
                            }
                        }
                    }
                    field(fixedUnit == "kg" || (fixedUnit == nil && unit == "weight") ? tr("Result (\(WeightUnit.current.rawValue))") : "Result",
                          valueField)
                    DatePicker("Day", selection: $date, in: ...Date.now, displayedComponents: .date)
                        .foregroundStyle(AppTheme.ink)
                    Button(action: save) { HeroCTALabel("Save") }
                        .buttonStyle(.primary)
                        .disabled(!canSave)
                }
                .padding(.horizontal, Layout.page)
                .padding(.vertical, Space.xl)
            }
            .appScreen()
            .navigationTitle(fixedName ?? "Add a performance")
            .sheetBar(fixedName ?? "Add a performance", onClose: { dismiss() })
        }
    }

    @ViewBuilder
    private var valueField: some View {
        #if os(iOS)
        TextField("0", text: $valueText).keyboardType(.decimalPad)
        #else
        TextField("0", text: $valueText)
        #endif
    }

    /// A compact value choice: charcoal when picked, glass when not (V9 compact value grids).
    private func chip(_ title: String, on: Bool) -> some View {
        Text(title)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(on ? AppTheme.onAccent : AppTheme.ink)
            .frame(maxWidth: .infinity, minHeight: Layout.barButton)
            .background(Capsule().fill(on ? AppTheme.accent : AppTheme.glass))
            .overlay { Capsule().strokeBorder(on ? Color.clear : AppTheme.glassEdge, lineWidth: 1) }
            .contentShape(Capsule())
            .animation(.easeOut(duration: 0.15), value: on)
    }

    private func field(_ title: String, _ content: some View) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(title).font(.subheadline.weight(.medium)).foregroundStyle(AppTheme.secondaryText)
            content
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fieldSurface()
        }
    }

    private func save() {
        guard var number = value else { return }
        if storedUnit == "kg" { number = WeightUnit.current.kg(from: number) }
        let state = AcademyStore.recording(fixedName ?? name, unit: storedUnit, higherIsBetter: fixedHigherIsBetter ?? higherIsBetter,
                                           value: number, at: date, in: AcademyStore.load())
        AcademyStore.save(state)
        dismiss()
    }
}
