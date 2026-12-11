import Foundation

// Where the week's gym days go, and exam weeks (Foundation-only, so the
// engine harness and the developer portal's simulator run the same code as
// the app's `WeeklyPlan`).

public enum WeekPlacement {
    /// The same, for a schedule that changes week to week (a team calendar).
    /// `preferredDays` — days a practice was cancelled — get a gym session
    /// first: the gym day moves there.
    ///
    /// Where a gym day goes, best first (owner, 2026-11-27): a free day away
    /// from games; then a practice day two or more days from a game (the
    /// strength session follows practice, Part 2 A4); only then the day before
    /// or after a game, which would become a primer or recovery anyway. A team
    /// that practises Mon–Thu and plays Saturday used to get only those two —
    /// no real strength session all season.
    public static func align(_ week: GeneratedWeek?, isPracticeDay: (Date) -> Bool, preferredDays: [Date],
                             gameDays: [Date], isDryLandDay: (Date) -> Bool = { _ in false },
                             calendar: Calendar = .current) -> GeneratedWeek? {
        guard let week, !week.sessions.isEmpty else { return week }
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.weekStart) }
        let preferred = Set(preferredDays.map { calendar.startOfDay(for: $0) })
        guard days.contains(where: isPracticeDay) || !preferred.isEmpty else { return week }
        let games = Set(gameDays.map { calendar.startOfDay(for: $0) })
        func nextToGame(_ day: Date) -> Bool {
            let start = calendar.startOfDay(for: day)
            return games.contains { abs(calendar.dateComponents([.day], from: $0, to: start).day ?? 9) == 1 }
        }
        let open = days.filter { !games.contains(calendar.startOfDay(for: $0)) && !isDryLandDay($0) }
        let freeAway = open.filter { !isPracticeDay($0) && !nextToGame($0) }
        let practiceAway = open.filter { isPracticeDay($0) && !nextToGame($0) }
        let freeNext = open.filter { !isPracticeDay($0) && nextToGame($0) }
        let pool = freeAway + practiceAway + freeNext
        guard !pool.isEmpty else { return week }
        let count = min(week.sessions.count, pool.count)
        // Cancelled practices first, then the best kind of day, spread out within it.
        var chosen = Array(pool.filter { preferred.contains(calendar.startOfDay(for: $0)) }.prefix(count))
        for tier in [freeAway, practiceAway, freeNext] where chosen.count < count {
            let left = tier.filter { !chosen.contains($0) }
            let need = min(count - chosen.count, left.count)
            guard need > 0 else { continue }
            chosen += (0..<need).map { left[($0 * left.count) / need] }
        }
        chosen.sort()
        let sessions = week.sessions.prefix(chosen.count).enumerated().map { index, session in
            GeneratedSession(date: chosen[index], title: session.title, focusQualities: session.focusQualities,
                             estimatedMinutes: session.estimatedMinutes, items: session.items, slot: session.slot)
        }
        return GeneratedWeek(phase: week.phase, weekStart: week.weekStart, sessions: Array(sessions))
    }
}

// MARK: - Exam weeks

/// Exam weeks get fewer, shorter gym sessions: at most two, one set less of
/// everything. Enough to keep what was built, with time and sleep left for
/// studying.
public enum ExamWeek {
    /// Two sessions at most, as far apart as the week allows (the engine's own
    /// sessions are already shorter in an exam week: `examOrLongDay`).
    public static func fewer(_ week: GeneratedWeek) -> GeneratedWeek {
        guard week.sessions.count > 2 else { return week }
        return GeneratedWeek(phase: week.phase, weekStart: week.weekStart,
                             sessions: [week.sessions[0], week.sessions[week.sessions.count - 1]])
    }

    public static func lighten(_ week: GeneratedWeek) -> GeneratedWeek {
        guard !week.sessions.isEmpty else { return week }
        let kept = fewer(week).sessions
        let lighter = kept.map { session in
            GeneratedSession(
                date: session.date, title: session.title, focusQualities: session.focusQualities,
                estimatedMinutes: max(15, Int((Double(session.estimatedMinutes) * 0.7).rounded())),
                items: session.items.map { item in
                    var dose = item.dose
                    dose.sets = max(1, dose.sets - 1)
                    return GeneratedPlannedItem(itemSlug: item.itemSlug, order: item.order, dose: dose, restSec: item.restSec,
                                                rationale: item.rationale, quality: item.quality)
                },
                slot: session.slot
            )
        }
        return GeneratedWeek(phase: week.phase, weekStart: week.weekStart, sessions: lighter)
    }
}
