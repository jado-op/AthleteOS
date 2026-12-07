import SwiftUI

/// The Sunday look back on Home (roadmap #25; rules in `WeekReview`, harness):
/// one quiet card in the notices from Sunday 12:00 until it's opened or closed
/// on Monday morning, and the sheet behind it. Counts are Home's "This week"
/// numbers (`WeekSummary`) and the training calendar's days; the week ahead is
/// the plan of record, read — never worked out again.
@MainActor
enum WeekReviewStore {
    /// The Monday key of the last review the athlete opened or closed.
    static let seenKey = "home.weekReview.seen"

    static func seen(_ monday: Date, calendar: Calendar = .current) {
        UserDefaults.standard.set(WeekReview.key(monday, calendar: calendar), forKey: seenKey)
    }

    /// The Monday of the week to review now, or nil (not Sunday afternoon or
    /// Monday morning, already seen, or fewer than three days of data).
    static func due(athlete: Athlete, sessions: [Session], now: Date = .now, calendar: Calendar = .current) -> Date? {
        var days = Set(athlete.checkIns.map { DayKey.of($0.date, calendar: calendar) })
        days.formUnion(sessions.map { DayKey.of($0.startedAt, calendar: calendar) })
        days.formUnion(PracticeLogStore.logs.map(\.day))
        return WeekReview.due(now: now, daysWithData: days.count,
                              seenKey: UserDefaults.standard.string(forKey: seenKey), calendar: calendar)
    }

    /// Everything the sheet shows, gathered once when it opens.
    static func content(athlete: Athlete, sessions: [Session], monday: Date, now: Date = .now) -> WeekReviewContent {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let words = SportLanguage.of(athlete.activeSport?.sportSlug, format: athlete.activeSport?.formatSlug)
        let sunday = calendar.date(byAdding: .day, value: 6, to: monday) ?? monday
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }

        // The same counts as Home's "This week" tile, for that Monday-to-Sunday.
        let summary = WeekSummary.make(
            now: sunday,
            sessions: sessions.map { (date: $0.startedAt, mobility: SessionKinds.kind(of: $0.clientId) == .mobility) },
            practiceDays: PracticeLogStore.logs.map(\.day),
            checkInDates: athlete.checkIns.map(\.date),
            calendar: calendar
        )
        // The days as the training calendar and the Workout tab's strip show them.
        let source = CalendarSource(athlete: athlete, sessions: sessions, week: nil, catalogue: Catalogue(), calendar: calendar, ahead: [])
        let dayItems = days.map { source.items(on: $0) }
        let done = WeekReview.Done(workouts: summary.workouts, mobility: summary.mobility, practices: summary.practices,
                                   games: WeekReview.games(in: dayItems), checkIns: summary.checkIns)

        // One highlight, from the athlete's own data only.
        let state = AcademyStore.load()
        let twin = TwinInputBuilder.input(athlete: athlete, state: state, now: now, calendar: calendar)
        var input = WeekReview.Inputs(monday: monday)
        input.records = Performances.records(lifts: twin.lifts, tests: twin.tests, custom: state.performances, calendar: calendar)
        input.games = athlete.competitions.filter { $0.date < now }.map { game in
            WeekReview.Game(date: game.date, title: game.kind == .game ? words.Event : game.kind.rawValue.capitalized,
                            rating: CompetitionStore.rating(for: game.id))
        }
        // Training minutes: workouts, and practice only when its length is known (a minute is never made up).
        var minutes: [(date: Date, minutes: Int)] = twin.loads.map { load in (date: load.date, minutes: load.minutes) }
        for practice in twin.practices {
            if let length = practice.minutes { minutes.append((date: practice.date, minutes: length)) }
        }
        input.minutes = minutes
        let firstSeen = state.knowledgeFirstSeen ?? [:]
        let knowledge = TwinKnowledgeStore.current(athlete, state: state, now: now, calendar: calendar)
        // Never a pain line, and the heart never leads (same rule as the twin's hero).
        input.learned = TwinKnowledgeStore.visible(knowledge, state: state)
            .filter { !$0.safety && !["body.heart", "body.hrv", "body.easyRuns"].contains($0.id) }
            .compactMap { line in firstSeen[line.id].map { WeekReview.LearnedLine(text: line.text, firstSeen: $0) } }
        let highlight = WeekReview.highlight(input, calendar: calendar).map { highlight in
            WeekReview.line(highlight, event: words.event, calendar: calendar) { value, unit in
                unit == "kg" ? WeightUnit.current.format(kg: value)
                    : unit.isEmpty ? Performances.number(value, unit: unit) : "\(Performances.number(value, unit: unit)) \(unit)"
            }
        }

        // The week ahead from the plan of record (today … a week on).
        let today = calendar.startOfDay(for: now)
        let planned = (0...8).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today).flatMap { PlanStore.shared.day(on: $0, calendar: calendar) }
        }
        let ahead = WeekReview.ahead(planned, now: now, calendar: calendar)

        return WeekReviewContent(monday: monday, days: zip(days, dayItems).map { WeekReviewContent.Day(date: $0, items: $1) },
                                 done: done, doneLine: WeekReview.doneLine(done, practice: words.practice, event: words.event, events: words.events),
                                 highlight: highlight, ahead: ahead,
                                 aheadLine: ahead.map { WeekReview.aheadLine($0, event: words.event, events: words.events) },
                                 practiceWord: words.Practice, eventsWord: words.Events)
    }
}

struct WeekReviewContent: Identifiable {
    struct Day: Identifiable {
        let date: Date
        let items: [TrainingCalendar.Item]
        var id: Double { date.timeIntervalSince1970 }
    }

    let monday: Date
    let days: [Day]
    let done: WeekReview.Done
    let doneLine: String
    let highlight: String?
    let ahead: WeekReview.Ahead?
    let aheadLine: String?
    let practiceWord: String
    let eventsWord: String

    var id: Double { monday.timeIntervalSince1970 }
}

/// Home's notice: "Your week", one line, open or close.
struct WeekReviewCard: View {
    let onOpen: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .center) {
                Label("Your week", systemImage: "calendar")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer(minLength: Space.xs)
                CircleIconButton(systemImage: "xmark", accessibilityLabel: "Not now", action: onClose)
            }
            Text("A look back at what you did, and the week ahead.")
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onOpen) {
                Text("See your week")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.secondary)
        }
        .padding(.horizontal, Layout.card)
        // Optical: the 44 pt ✕ brings its own air, so the top is 12, not 20.
        .padding(.top, Space.s)
        .padding(.bottom, Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface()
    }
}

/// The look back: what you did, one highlight, the week ahead. No score.
struct WeekReviewSheet: View {
    let content: WeekReviewContent
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                // Page rhythm: title → first section 24, sections 32 apart, each section's title → content 12.
                VStack(alignment: .leading, spacing: Space.xl) {
                    ScreenTitle("Your week", subtitle: range)
                    VStack(alignment: .leading, spacing: Layout.section) {
                        doneSection
                        if let highlight = content.highlight {
                            VStack(alignment: .leading, spacing: Space.s) {
                                SpaceSection(2, "One thing to keep")
                                Text(highlight)
                                    .font(.system(size: 22, weight: .regular))
                                    .foregroundStyle(AppTheme.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        aheadSection
                    }
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xl)
            }
            .appScreen()
            .toolbar { CloseToolbarItem { dismiss() } }
        }
        .presentationDetents([.large])
    }

    private var range: String {
        let sunday = Calendar.current.date(byAdding: .day, value: 6, to: content.monday) ?? content.monday
        return "\(content.monday.formatted(.dateTime.month(.abbreviated).day())) – \(sunday.formatted(.dateTime.month(.abbreviated).day()))"
    }

    private var doneSection: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            SpaceSection(1, "What you did")
            HStack(alignment: .top, spacing: Space.s) {
                figure(content.done.workouts, "Workouts")
                figure(content.done.practices, content.practiceWord)
                figure(content.done.games, content.eventsWord)
                figure(content.done.checkIns, "Check-ins")
            }
            // The seven days with the calendar's own marks.
            HStack(spacing: Space.xs) {
                ForEach(content.days) { day in
                    VStack(spacing: Space.xs) {
                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                        HStack(spacing: 2) {
                            ForEach(TrainingCalendar.marks(day.items)) { CalendarMark(item: $0, size: 7) }
                        }
                        .frame(height: 8)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(TrainingCalendar.line(day.items))")
                }
            }
            .padding(.vertical, Space.s)
            .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            if content.done.mobility > 0 {
                Text("Plus \(countedNoun(content.done.mobility, "mobility session")).")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func figure(_ value: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            BigFigure("\(value)", size: 40)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var aheadSection: some View {
        if let ahead = content.ahead {
            VStack(alignment: .leading, spacing: Space.s) {
                SpaceSection(content.highlight == nil ? 2 : 3, "The week ahead")
                if let line = content.aheadLine {
                    Text(line)
                        .scaledFont(size: 18, weight: .regular, relativeTo: .headline)
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: 0) {
                    ForEach(ahead.days, id: \.date) { day in
                        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                            Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 44, alignment: .leading)
                            HStack(spacing: 2) {
                                ForEach(TrainingCalendar.marks(day.items)) { CalendarMark(item: $0, size: 7) }
                            }
                            .frame(width: 30, alignment: .leading)
                            Text(day.title)
                                .font(.subheadline)
                                .foregroundStyle(day.main == nil ? AppTheme.secondaryText : AppTheme.ink)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, Space.s)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
}
