#if os(iOS)
import Charts
import SwiftUI

/// Reads a full Campus lesson from the evidence pack (`CampusPackStore`): our own
/// teaching, made-up examples, product rules and research kept visibly apart. Research
/// shows its plain line first and opens to the claims, who was studied and the limits;
/// every chart can be read as a table. Works offline; nothing typed here is saved.
struct CampusReader: View {
    let lesson: CampusRichLesson
    /// The athlete learned this lesson before (an updated lesson says what changed).
    var learnedBefore = false
    var related: [CampusLesson] = []
    var onRead: ((CampusLesson) -> Void)? = nil
    let onFinish: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showingSupport = false
    @State private var confirmQuit = false

    private var sources: [CampusSource] { CampusPackStore.sources(for: lesson) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                header
                ForEach(Array(lesson.blocks.enumerated()), id: \.offset) { _, block in
                    CampusBlockView(block: block, onRoute: route)
                }
                finish
                sourceList
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xl)
            .padding(.bottom, Space.xxl)
            .frame(maxWidth: ReadableWidth.maxWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(MistBackground().ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            Button { confirmQuit = true } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(AppTheme.glass))
            }
            .accessibilityLabel("Close lesson")
            .padding(.trailing, Layout.page)
        }
        .confirmationDialog("Close this lesson?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("Close") { dismiss() }
            Button("Keep reading", role: .cancel) {}
        } message: {
            Text("It counts as learned when you reach the end.")
        }
        .sheet(isPresented: $showingSupport) { SupportSheet() }
        .onAppear { CampusRevisionSeen.markSeen(lesson.id, revision: lesson.revision) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(tr("\(lesson.subcategoryTitle) · \(lesson.minutes) min"))
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text(lesson.title)
                .font(.largeTitle.weight(.regular))
                .foregroundStyle(AppTheme.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.trailing, 52)
            if learnedBefore, lesson.merged, let change = lesson.changeSummary {
                Text(tr("Updated: \(change)"))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.top, Space.xxs)
            }
        }
    }

    @ViewBuilder
    private var finish: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            if !related.isEmpty, let onRead {
                Text("Read next")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                CampusListCard {
                    ForEach(Array(related.enumerated()), id: \.element.id) { index, next in
                        if index > 0 { CampusRowDivider() }
                        Button {
                            onFinish()
                            onRead(next)
                            dismiss()
                        } label: {
                            ListRow(systemImage: GrowArea.of(lesson: next.id)?.symbol ?? "book", color: AppTheme.secondaryText,
                                    title: next.title, detail: tr("\(GrowArea.of(lesson: next.id)?.title ?? "Campus") · \(next.minutes) min"))
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
            // The athlete's own numbers for what this lesson explains live in the twin (spec §8.4): the lesson
            // explains, the twin's reading keeps its own data and evidence.
            if let twin = twinReading {
                Button {
                    onFinish()
                    dismiss()
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(500))
                        AcademyNavigation.shared.openTwin(twin.part)
                    }
                } label: {
                    ListRow(systemImage: "figure.stand", color: AppTheme.secondaryText, title: twin.title,
                            detail: "Your own numbers against your usual")
                }
                .buttonStyle(.pressable)
            }
            Button("Done") {
                onFinish()
                dismiss()
            }
            .buttonStyle(.primary)
        }
    }

    @ViewBuilder
    private var sourceList: some View {
        if !sources.isEmpty {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Sources")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(sources) { source in
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(source.shortCitation)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.ink)
                        Text(source.title)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                        if let design = source.design {
                            Text(design)
                                .font(.caption)
                                .foregroundStyle(AppTheme.quietText)
                        }
                        if let url = URL(string: source.url) {
                            Link("Open the source", destination: url)
                                .font(.caption.weight(.medium))
                        }
                    }
                }
                Text(CampusPackStore.shared.reviewNote)
                    .font(.caption)
                    .foregroundStyle(AppTheme.quietText)
                    .padding(.top, Space.xxs)
            }
        }
    }

    /// "This is happening to me": the check-in, someone to talk to, or the emergency number.
    /// Lessons about sleep or the body's signals link to the matching twin reading.
    private var twinReading: (part: String, title: String)? {
        switch lesson.subcategory {
        case "sleep": ("reading.sleep", "See your sleep in your twin")
        case "body-signals": ("reading.recovery", "See your recovery in your twin")
        default: nil
        }
    }

    private func route(_ route: CampusRoute) {
        switch route {
        case .checkin:
            if let url = URL(string: "athle://checkin") {
                _ = IntentRoute.open(url)
            }
            dismiss()
        case .support, .emergency:
            showingSupport = true
        }
    }
}

// MARK: - Blocks

private struct CampusBlockView: View {
    let block: CampusBlock
    let onRoute: (CampusRoute) -> Void

    var body: some View {
        switch block {
        case .opening(let text):
            Text(text)
                .font(.title3)
                .foregroundStyle(AppTheme.ink)
        case .explanation(let heading, let text, let productRule):
            VStack(alignment: .leading, spacing: Space.xs) {
                if productRule {
                    Label("How ATHLE works", systemImage: "gearshape")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if let heading { CRBlockHeading(heading) }
                Text(text)
                    .font(.body)
                    .foregroundStyle(AppTheme.ink)
            }
        case .example(let heading, let text):
            VStack(alignment: .leading, spacing: Space.xs) {
                Label("A made-up example", systemImage: "person.crop.circle.dashed")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                if let heading { CRBlockHeading(heading) }
                Text(text)
                    .font(.body)
                    .foregroundStyle(AppTheme.ink)
            }
            .padding(Layout.tile)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(AppTheme.tile))
        case .evidence(let heading, let text, let simple, let claimIDs, let guidance):
            CREvidenceBlockView(heading: heading, text: text, simple: simple, claimIDs: claimIDs, guidance: guidance)
        case .visual(let id):
            if let visual = CampusPackStore.visual(id) { CampusVisualView(visual: visual) }
        case .scenario(let nodes, let personalRoute):
            CRScenarioView(nodes: nodes, personalRoute: personalRoute, onRoute: onRoute)
        case .retrieval(let prompt, let reveal, let misconception):
            CRRetrievalView(prompt: prompt, reveal: reveal, misconception: misconception)
        case .reflection(let prompt, _):
            CRReflectionView(prompt: prompt)
        case .safety(let text, let route):
            CRSafetyBlockView(text: text, route: route, onRoute: onRoute)
        case .closing(let text):
            Text(text)
                .font(.title3.weight(.medium))
                .foregroundStyle(AppTheme.ink)
        }
    }
}

private struct CRBlockHeading: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(AppTheme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Research: the plain line, then (on a tap) what was studied, in whom, and its limits.
private struct CREvidenceBlockView: View {
    let heading: String?
    let text: String
    let simple: String?
    let claimIDs: [String]
    let guidance: Bool
    @State private var open = false

    private var claims: [CampusClaim] { claimIDs.compactMap(CampusPackStore.claim) }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label(guidance ? "Official guidance" : "What research says", systemImage: guidance ? "building.columns" : "doc.text.magnifyingglass")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            if let heading { CRBlockHeading(heading) }
            Text(text)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            if let simple {
                Text(simple)
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            if !claims.isEmpty {
                Button {
                    withAnimation(Motion.reduced ? nil : .easeOut(duration: 0.2)) { open.toggle() }
                } label: {
                    HStack(spacing: Space.xxs) {
                        Text(open ? "Hide the details" : "The details and the limits")
                        Image(systemName: open ? "chevron.up" : "chevron.down")
                    }
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .frame(minHeight: 44)
                }
                .accessibilityHint("Shows who was studied, what was found and what it can't tell you")
                if open {
                    VStack(alignment: .leading, spacing: Space.m) {
                        ForEach(claims) { claim in CRClaimDetail(claim: claim) }
                    }
                }
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
    }
}

private struct CRClaimDetail: View {
    let claim: CampusClaim

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Text(claim.statement)
                .font(.callout.weight(.medium))
                .foregroundStyle(AppTheme.ink)
            if let population = claim.population {
                Text(tr("Who was studied: \(population)"))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            ForEach(claim.limitations, id: \.self) { limit in
                Text(tr("Limit: \(limit)"))
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            let cited = claim.sourceIDs.compactMap(CampusPackStore.source).map(\.shortCitation)
            if !cited.isEmpty {
                Text(cited.joined(separator: "; "))
                    .font(.caption)
                    .foregroundStyle(AppTheme.quietText)
            }
        }
    }
}

/// A decision scenario: pick, see why, then see every option's reasoning.
private struct CRScenarioView: View {
    let nodes: [CampusScenarioNode]
    let personalRoute: CampusRoute?
    let onRoute: (CampusRoute) -> Void
    @State private var currentID: String?
    @State private var picks: [String: Int] = [:]
    @State private var showAll: Set<String> = []

    private var shown: [CampusScenarioNode] {
        // The first node, then each picked node's next one.
        var out: [CampusScenarioNode] = []
        var node = nodes.first
        for _ in 0..<nodes.count {
            guard let current = node else { break }
            out.append(current)
            guard picks[current.id] != nil, let next = current.next else { break }
            node = nodes.first { $0.id == next }
        }
        return out
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            Label("Your call", systemImage: "arrow.triangle.branch")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            ForEach(shown, id: \.id) { node in nodeView(node) }
            if let personalRoute {
                Button { onRoute(personalRoute) } label: {
                    Text(personalRoute == .checkin ? "This is happening to me: open my check-in" : "This is happening to me: someone to talk to")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.ink)
                        .frame(minHeight: 44)
                }
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
    }

    @ViewBuilder
    private func nodeView(_ node: CampusScenarioNode) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text(node.prompt)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            ForEach(Array(node.choices.enumerated()), id: \.offset) { index, choice in
                let picked = picks[node.id] == index
                let reveal = picked || showAll.contains(node.id)
                Button {
                    picks[node.id] = index
                } label: {
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(choice.text)
                            .font(.callout)
                            .foregroundStyle(AppTheme.ink)
                            .multilineTextAlignment(.leading)
                        if reveal {
                            Text("\(Self.word(choice.verdict)). \(choice.why)")
                                .font(.footnote)
                                .foregroundStyle(choice.verdict == .unsafe ? AppTheme.danger : AppTheme.secondaryText)
                        }
                    }
                    .padding(Layout.tile)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                        .fill(picked ? AppTheme.glass : AppTheme.tile))
                    .overlay(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                        .strokeBorder(picked ? AppTheme.ink.opacity(0.4) : AppTheme.hairline))
                }
                .buttonStyle(.plain)
                .disabled(picks[node.id] != nil)
                .accessibilityValue(reveal ? "\(Self.word(choice.verdict)). \(choice.why)" : "")
            }
            if picks[node.id] != nil, !showAll.contains(node.id) {
                Button("See the reasoning for every option") { showAll.insert(node.id) }
                    .font(.footnote.weight(.medium))
                    .frame(minHeight: 44)
            }
        }
        .sensoryFeedback(.selection, trigger: picks[node.id])
    }

    static func word(_ verdict: CampusScenarioChoice.Verdict) -> String {
        switch verdict {
        case .best: "The strongest choice"
        case .reasonable: "Reasonable"
        case .moreInfo: "Ask for more information first"
        case .unsafe: "Not a safe choice"
        }
    }
}

/// Retrieval: think first, then reveal. Nothing is scored.
private struct CRRetrievalView: View {
    let prompt: String
    let reveal: String
    let misconception: String?
    @State private var revealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("From memory", systemImage: "brain")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text(prompt)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            if revealed {
                Text(reveal)
                    .font(.callout)
                    .foregroundStyle(AppTheme.ink)
                if let misconception {
                    Text(misconception)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            } else {
                Button("Think of your answer, then show it") {
                    withAnimation(Motion.reduced ? nil : .easeOut(duration: 0.2)) { revealed = true }
                }
                .font(.footnote.weight(.medium))
                .frame(minHeight: 44)
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
    }
}

/// An optional reflection: a private scratch field. Nothing typed here is saved.
private struct CRReflectionView: View {
    let prompt: String
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("If you like", systemImage: "pencil.line")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text(prompt)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            TextField("Think it through here, or just in your head", text: $text, axis: .vertical)
                .lineLimit(2...6)
                .focused($focused)
                .padding(Layout.tile)
                .background(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(AppTheme.tile))
            Text("Nothing you type here is saved or sent anywhere.")
                .font(.caption)
                .foregroundStyle(AppTheme.quietText)
        }
    }
}

private struct CRSafetyBlockView: View {
    let text: String
    let route: CampusRoute
    let onRoute: (CampusRoute) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("Safety first", systemImage: "cross.case")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.danger)
            Text(text)
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            Button { onRoute(route) } label: {
                Text(route == .checkin ? "Open my check-in" : route == .support ? "Someone to talk to" : "Emergency help")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.ink)
                    .frame(minHeight: 44)
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
    }
}

// MARK: - Visuals

/// A chart or diagram with its caption, its limits and a table to read instead.
struct CampusVisualView: View {
    let visual: CampusVisual
    @State private var asTable = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            if visual.isIllustrative {
                Label("Illustrative: made-up numbers", systemImage: "person.crop.circle.dashed")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            CRBlockHeading(visual.title)
            Group {
                if asTable || typeSize.isAccessibilitySize && isDataChart {
                    CampusTableView(table: visual.table)
                } else {
                    chart
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(visual.altText)
                }
            }
            Text(visual.caption)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
            if let population = visual.populationLabel {
                Text(tr("Who: \(population)"))
                    .font(.caption)
                    .foregroundStyle(AppTheme.quietText)
            }
            if let limit = visual.limitationLabel {
                Text(tr("Limit: \(limit)"))
                    .font(.caption)
                    .foregroundStyle(AppTheme.quietText)
            }
            Button(asTable ? "Show as a chart" : "Show as a table") { asTable.toggle() }
                .font(.footnote.weight(.medium))
                .frame(minHeight: 44)
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: Radius.card)
    }

    private var isDataChart: Bool { ["interval", "guidance", "counts", "series"].contains(visual.chartType) }

    @ViewBuilder
    private var chart: some View {
        switch visual.chartType {
        case "interval": CRIntervalChart(panels: visual.panels ?? [])
        case "guidance": CRGuidanceChart(rows: visual.rows ?? [], units: visual.units ?? "")
        case "counts": CRCountsChart(rows: visual.rows ?? [])
        case "series": CRSeriesChart(points: visual.points ?? [], units: visual.units ?? "")
        case "iconArray": CRIconArray(panels: visual.panels ?? [])
        case "flow": CRFlowDiagram(steps: visual.steps ?? [], branches: visual.branches ?? [])
        case "columns": CRColumnsDiagram(columns: visual.columns ?? [])
        case "circles": CRCirclesDiagram(labels: visual.labels ?? [])
        case "cards": CRCardsDiagram(cards: visual.cards ?? [])
        case "pitch": CRPitchDiagram(players: visual.players ?? [], space: visual.space)
        default: CampusTableView(table: visual.table)
        }
    }
}

struct CampusTableView: View {
    let table: CampusVisual.Table

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: Space.s, verticalSpacing: Space.xs) {
            GridRow {
                ForEach(Array(table.columns.enumerated()), id: \.offset) { _, column in
                    Text(column).font(.caption.weight(.semibold)).foregroundStyle(AppTheme.ink)
                }
            }
            Divider()
            ForEach(Array(table.rows.enumerated()), id: \.offset) { _, row in
                GridRow {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                        Text(cell).font(.caption).foregroundStyle(AppTheme.secondaryText)
                    }
                }
            }
        }
    }
}

/// Estimates with their intervals against the "no difference" line; ratios on a log scale.
private struct CRIntervalChart: View {
    let panels: [CampusVisual.Panel]

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            ForEach(Array(panels.enumerated()), id: \.offset) { _, panel in
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text([panel.label, panel.units].compactMap { $0 }.joined(separator: " · "))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    let rows = panel.rows ?? []
                    let chart = Chart {
                        if let null = panel.nullValue {
                            RuleMark(x: .value("No difference", null))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                                .foregroundStyle(AppTheme.mutedText)
                        }
                        ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                            RuleMark(xStart: .value("Lower", row.lower), xEnd: .value("Upper", row.upper), y: .value("Estimate", row.label))
                                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                .foregroundStyle(row.sensitivity == true ? AppTheme.mutedText : AppTheme.ink.opacity(0.55))
                            PointMark(x: .value("Value", row.value), y: .value("Estimate", row.label))
                                .symbolSize(70)
                                .foregroundStyle(AppTheme.ink)
                        }
                    }
                    .chartYAxis { AxisMarks { _ in AxisValueLabel().font(.caption2) } }
                    .frame(height: CGFloat(max(rows.count, 1)) * 44 + 28)
                    if panel.scale == "log" {
                        chart.chartXScale(type: .log)
                    } else {
                        chart
                    }
                }
            }
        }
    }
}

/// Guidance ranges, one band per group; a band with no upper limit fades out.
private struct CRGuidanceChart: View {
    let rows: [CampusVisual.Row]
    let units: String

    var body: some View {
        Chart {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                let lower = row.lower ?? 0
                let upper = row.upper ?? (lower + 2)
                BarMark(xStart: .value("From", lower), xEnd: .value("To", upper), y: .value("Group", row.label), height: .fixed(18))
                    .foregroundStyle(row.highlight == true ? AppTheme.ink : AppTheme.ink.opacity(row.upper == nil ? 0.15 : 0.3))
                    .annotation(position: .trailing) {
                        Text(row.upper.map { "\(Self.format(lower))–\(Self.format($0)) \(units)" } ?? "\(Self.format(lower))+ \(units)")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
            }
        }
        .frame(height: CGFloat(rows.count) * 44 + 28)
    }

    static func format(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...1))) }
}

/// Counts of people out of one denominator.
private struct CRCountsChart: View {
    let rows: [CampusVisual.Row]

    var body: some View {
        Chart {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                BarMark(x: .value("People", row.value ?? 0), y: .value("Step", row.label), height: .fixed(18))
                    .foregroundStyle(AppTheme.ink.opacity(0.55))
                    .annotation(position: .trailing) {
                        Text((row.value ?? 0).formatted())
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
            }
        }
        .frame(height: CGFloat(rows.count) * 44 + 28)
    }
}

/// A short series; a missing value breaks the line rather than being guessed.
private struct CRSeriesChart: View {
    let points: [CampusVisual.Point]
    let units: String

    private var segments: [(index: Int, label: String, value: Double, segment: Int)] {
        var out: [(Int, String, Double, Int)] = []
        var segment = 0
        for (i, point) in points.enumerated() {
            if let value = point.value { out.append((i, point.label, value, segment)) } else { segment += 1 }
        }
        return out
    }

    var body: some View {
        Chart {
            ForEach(segments, id: \.index) { point in
                LineMark(x: .value("Day", point.label), y: .value(units, point.value), series: .value("Run", point.segment))
                    .foregroundStyle(AppTheme.ink.opacity(0.6))
                PointMark(x: .value("Day", point.label), y: .value(units, point.value))
                    .foregroundStyle(AppTheme.ink)
            }
            ForEach(Array(points.enumerated()).filter { $0.element.note != nil }, id: \.offset) { _, point in
                RuleMark(x: .value("Day", point.label))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    .foregroundStyle(AppTheme.mutedText)
                    .annotation(position: .top) {
                        Text(point.note ?? "").font(.caption2).foregroundStyle(AppTheme.secondaryText)
                    }
            }
        }
        .chartXScale(domain: points.map(\.label))
        .frame(height: 180)
    }
}

/// Marks out of a total, so a relative change can be seen as an absolute one.
private struct CRIconArray: View {
    let panels: [CampusVisual.Panel]

    var body: some View {
        HStack(alignment: .top, spacing: Space.m) {
            ForEach(Array(panels.enumerated()), id: \.offset) { _, panel in
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(tr("\(panel.label): \(panel.marked ?? 0) in \(panel.total ?? 0)"))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 10), spacing: 2) {
                        ForEach(0..<(panel.total ?? 0), id: \.self) { i in
                            Circle()
                                .fill(i < (panel.marked ?? 0) ? AppTheme.ink : AppTheme.hairline)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
    }
}

private struct CRFlowDiagram: View {
    let steps: [CampusVisual.Step]
    let branches: [CampusVisual.Branch]

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                if index > 0 {
                    Image(systemName: "arrow.down").font(.caption).foregroundStyle(AppTheme.mutedText).padding(.leading, Space.m)
                }
                box(step.title, step.text)
            }
            if !branches.isEmpty {
                Image(systemName: "arrow.down").font(.caption).foregroundStyle(AppTheme.mutedText).padding(.leading, Space.m)
                ForEach(Array(branches.enumerated()), id: \.offset) { _, branch in
                    HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                        Text(branch.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(branch.safety == true ? AppTheme.danger : AppTheme.secondaryText)
                            .frame(minWidth: 56, alignment: .leading)
                        box(branch.title, nil)
                    }
                }
            }
        }
    }

    private func box(_ title: String, _ text: String?) -> some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Text(title).font(.callout.weight(.medium)).foregroundStyle(AppTheme.ink)
            if let text { Text(text).font(.footnote).foregroundStyle(AppTheme.secondaryText) }
        }
        .padding(Space.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(AppTheme.tile))
    }
}

private struct CRColumnsDiagram: View {
    let columns: [CampusVisual.Column]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: Space.s) { content }
            VStack(alignment: .leading, spacing: Space.s) { content }
        }
    }

    @ViewBuilder
    private var content: some View {
        ForEach(Array(columns.enumerated()), id: \.offset) { _, column in
            VStack(alignment: .leading, spacing: Space.xs) {
                Text(column.title).font(.callout.weight(.medium)).foregroundStyle(AppTheme.ink)
                ForEach(column.items, id: \.self) { item in
                    Text("• \(item)").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                }
            }
            .padding(Space.s)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(AppTheme.tile))
        }
    }
}

/// Equal circles, never ranked.
private struct CRCirclesDiagram: View {
    let labels: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: Space.s)], spacing: Space.s) {
            ForEach(labels, id: \.self) { label in
                Text(label)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.center)
                    .padding(Space.xs)
                    .frame(width: 96, height: 96)
                    .background(Circle().fill(AppTheme.tile))
                    .overlay(Circle().strokeBorder(AppTheme.hairline))
            }
        }
    }
}

/// Cards the athlete may type into. Kept in memory only, never saved.
private struct CRCardsDiagram: View {
    let cards: [CampusVisual.Card]
    @State private var texts: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                if index > 0 {
                    Image(systemName: "arrow.down").font(.caption).foregroundStyle(AppTheme.mutedText).padding(.leading, Space.m)
                }
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(card.title).font(.callout.weight(.medium)).foregroundStyle(AppTheme.ink)
                    TextField(card.placeholder ?? "", text: binding(index), axis: .vertical)
                        .font(.footnote)
                        .lineLimit(1...3)
                }
                .padding(Space.s)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(AppTheme.tile))
            }
        }
        .onAppear { if texts.count != cards.count { texts = Array(repeating: "", count: cards.count) } }
    }

    private func binding(_ index: Int) -> Binding<String> {
        Binding(get: { texts.indices.contains(index) ? texts[index] : "" },
                set: { if texts.indices.contains(index) { texts[index] = $0 } })
    }
}

/// A top-down freeze frame from no sport in particular.
private struct CRPitchDiagram: View {
    let players: [CampusVisual.Player]
    let space: CampusVisual.Player?

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(AppTheme.tile)
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(AppTheme.hairline)
                if let space {
                    Ellipse()
                        .fill(AppTheme.spark.opacity(0.45))
                        .frame(width: size.width * 0.22, height: size.height * 0.2)
                        .overlay(Text(space.label).font(.caption2).foregroundStyle(AppTheme.ink))
                        .position(x: space.x * size.width, y: space.y * size.height)
                }
                ForEach(Array(players.enumerated()), id: \.offset) { _, player in
                    VStack(spacing: 2) {
                        Circle()
                            .fill(player.side == "opponent" ? Color.clear : AppTheme.ink)
                            .overlay(Circle().strokeBorder(AppTheme.ink, lineWidth: 2))
                            .frame(width: player.side == "you" ? 20 : 14, height: player.side == "you" ? 20 : 14)
                        Text(player.label).font(.caption2).foregroundStyle(AppTheme.secondaryText)
                    }
                    .position(x: player.x * size.width, y: player.y * size.height)
                }
            }
        }
        .aspectRatio(1.4, contentMode: .fit)
    }
}
#endif
