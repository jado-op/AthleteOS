import SwiftUI

/// A briefing: a long read from the coach, laid out like a good magazine —
/// a reading serif, chapters, the athlete's own chart where the text talks
/// about it, a worked example, and one protocol for the week.
struct BriefingReaderView: View {
    let briefing: Briefing
    /// The insight that made the coach assign it (its "why" and chart).
    let insight: TwinInsight?
    let alreadyRead: Bool
    /// The athlete's sport family: its examples and its words.
    let familyID: String

    @Environment(\.dismiss) private var dismiss

    private var family: SportFamily { AcademyContent.pack.families[familyID] ?? .general }
    private func words(_ text: String?) -> String { family.fill(text ?? "") }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    ForEach(Array(briefing.chapters.enumerated()), id: \.offset) { index, chapter in
                        chapterView(index, chapter)
                    }
                    ending
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                // A comfortable measure for the reading serif: about 65–70 characters a line on a wide screen.
                .frame(maxWidth: 600, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .background(MistBackground().ignoresSafeArea())
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                // The same 36 pt glass circle as every other ✕ in the app, in a 44 pt target.
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.glass, in: Circle())
                    .overlay { Circle().strokeBorder(AppTheme.glassEdge, lineWidth: 1) }
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Close")
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    /// V8: the title on the mind (magenta) card — the one place the eye lands
    /// before the reading starts; the dek and the "why" stay in the reading serif.
    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            heroCard
            Text(words(briefing.dek))
                .font(.reading(20))
                .lineSpacing(6)
                .foregroundStyle(AppTheme.ink.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
            if let insight { whyBlock(insight) }
            Text("AthleteOS Coach\(briefing.sources.isEmpty ? "" : " · with sources")")
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
        }
        .padding(.top, 14)
    }

    private var heroCard: some View {
        AuraCard(.mind, focus: UnitPoint(x: 0.85, y: 0.18), radius: 240) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Briefing · \(briefing.topic.title)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text(words(briefing.title))
                    .scaledFont(size: 34, weight: .regular, relativeTo: .largeTitle)
                    .tracking(-0.8)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("\(briefing.minutes) min read · \(countedNoun(briefing.chapters.count, "chapter"))")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func whyBlock(_ insight: TwinInsight) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Why AthleteOS Coach gave you this")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.ink)
            Text(insight.why)
                .font(.reading(17))
                .lineSpacing(5)
                .foregroundStyle(AppTheme.ink.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, 14)
        .overlay(alignment: .leading) { Rectangle().fill(AuraTone.mind.mark).frame(width: 2) }
    }

    private func chapterView(_ index: Int, _ chapter: BriefingChapter) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Chapter \(index + 1)")
                    .font(.footnote.weight(.medium).monospacedDigit())
                    .foregroundStyle(AppTheme.quietText)
                Text(words(chapter.title))
                    .scaledFont(size: 26, weight: .regular, relativeTo: .title2)
                    .tracking(-0.5)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(Array(chapter.blocks.enumerated()), id: \.offset) { _, block in
                blockView(block)
            }
        }
        .padding(.top, 48)
    }

    @ViewBuilder
    private func blockView(_ block: BriefingBlock) -> some View {
        let resolved = block.resolved(for: familyID)
        switch block.kind {
        case .p:
            Text(words(resolved.text))
                .font(.reading(18))
                .lineSpacing(7)
                .foregroundStyle(AppTheme.ink.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
        case .h:
            Text(words(resolved.text))
                .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                .foregroundStyle(AppTheme.ink)
                .padding(.top, 10)
                .fixedSize(horizontal: false, vertical: true)
        case .quote:
            Text(words(resolved.text))
                .scaledFont(size: 24, weight: .regular, relativeTo: .title2)
                .tracking(-0.4)
                .lineSpacing(5)
                .foregroundStyle(AppTheme.ink)
                .padding(.vertical, 14)
                .padding(.leading, 16)
                .overlay(alignment: .leading) { Rectangle().fill(briefing.topic.color).frame(width: 2) }
                .fixedSize(horizontal: false, vertical: true)
        case .example:
            VStack(alignment: .leading, spacing: 8) {
                Text("Example")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(briefing.topic.color)
                Text(words(resolved.title))
                    .scaledFont(size: 17, weight: .medium, relativeTo: .headline)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(words(resolved.text))
                    .font(.reading(17))
                    .lineSpacing(6)
                    .foregroundStyle(AppTheme.ink.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: 22)
        case .yourData:
            if let evidence = insight?.evidence {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Your data")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTone.mind.mark)
                    TwinEvidenceChart(evidence: evidence).frame(height: 110)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(cornerRadius: 22)
            }
        case .protocol:
            VStack(alignment: .leading, spacing: 14) {
                Text(words(block.title ?? "Your week"))
                    .scaledFont(size: 20, weight: .medium, relativeTo: .title3)
                    .foregroundStyle(AppTheme.ink)
                ForEach(Array((block.steps ?? []).enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        // A quiet numbered disc (colour stays for data; the topic lights the card's edge).
                        Text("\(index + 1)")
                            .font(.subheadline.weight(.medium).monospacedDigit())
                            .foregroundStyle(AppTheme.ink)
                            .frame(width: 26, height: 26)
                            .background(AppTheme.fill, in: Circle())
                            .accessibilityLabel("Step \(index + 1)")
                        Text(words(step))
                            .font(.body)
                            .lineSpacing(3)
                            .foregroundStyle(AppTheme.ink.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: 22, tint: briefing.topic.color)
        }
    }

    private var ending: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !briefing.sources.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sources")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    ForEach(briefing.sources, id: \.url) { source in
                        Text(source.detail)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            followUps
            Text("This briefing teaches; it doesn't diagnose. If something hurts, or something feels heavy for a while, talk to a parent, your coach or a doctor.")
                .font(.footnote)
                .foregroundStyle(AppTheme.quietText)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if !alreadyRead {
                    AcademyStore.save(AcademyStore.reading(briefing.id, in: AcademyStore.load(), at: .now))
                    AcademyEvent.log(.lessonCompleted)
                }
                dismiss()
            } label: {
                HeroCTALabel(alreadyRead ? "Close" : "I've read it")
            }
            .buttonStyle(.primary)
        }
        .padding(.top, 48)
    }
}

// MARK: - Short follow-ups

extension BriefingReaderView {
    /// The Campus area that goes with each briefing topic.
    static func campusArea(for topic: BriefingTopic) -> String {
        switch topic {
        case .recovery: "sleep"
        case .strength: "training-science"
        case .mind: "psychology"
        case .fuel: "nutrition"
        }
    }

    /// Two short lessons from the matching Campus area, not yet learned:
    /// the briefing is the main read, these are the quick follow-ups.
    @ViewBuilder
    var followUps: some View {
        let learned = CampusProgress.learned(UserDefaults.standard.string(forKey: CampusProgress.learnedKey) ?? "")
        let lessons = campusTopics.first { $0.id == Self.campusArea(for: briefing.topic) }?
            .lessons.filter { !learned.contains($0.id) }.prefix(2) ?? []
        if !lessons.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Short follow-ups")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                ForEach(Array(lessons)) { lesson in
                    Button {
                        CampusLaunch.shared.pendingLessonID = lesson.id
                        dismiss()
                        // Open the lessons once the reader has gone.
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(600))
                            AcademyNavigation.shared.showingLessons = true
                        }
                    } label: {
                        ListRow(systemImage: "book.closed", color: AppTheme.secondaryText, title: lesson.title,
                                detail: "\(lesson.minutes) min lesson")
                    }
                    .buttonStyle(.pressable)
                }
            }
        }
    }
}
