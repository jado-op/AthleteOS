import Foundation

/// Gathers what the twin reads from the athlete's own data — check-ins,
/// games, logged sessions and sets, tests, evening reflections and the
/// interview — into the plain `TwinInput` the analysis works on. Nothing
/// leaves the phone.
@MainActor
enum TwinInputBuilder {
    static func input(athlete: Athlete, state: AcademyState, now: Date = .now, calendar: Calendar = .current) -> TwinInput {
        // Sleep: the hours Health measured that night when it has them (exact, the same nights the plan reads),
        // else what the check-in said.
        let measured = MeasuredSleepStore.all()
        let mornings = athlete.checkIns.map {
            TwinInput.Morning(date: $0.date, sleepHours: measured[DayKey.of($0.date, calendar: calendar)] ?? $0.sleepHours.flatMap { $0 > 0 ? $0 : nil },
                              energy: $0.energy, soreness: $0.soreness,
                              stress: $0.stress, assumed: OneTapCheckIns.isWholeDay($0.date, calendar: calendar),
                              assumedItems: OneTapCheckIns.items(on: $0.date, calendar: calendar))
        }
        let lifts = athlete.sessions.flatMap { session in
            session.sets.compactMap { set -> TwinInput.Lift? in
                guard let weight = set.weightKg, weight > 0, let reps = set.reps, reps > 0 else { return nil }
                return TwinInput.Lift(date: session.startedAt, slug: set.itemSlug, weightKg: weight, reps: reps)
            }
        }
        var tests: [String: BenchmarkTest] = [:]
        for test in BenchmarkCatalog.tests(for: nil) { tests[test.id] = test }
        for sport in athlete.sports {
            for test in BenchmarkCatalog.tests(for: sport.sportSlug) { tests[test.id] = test }
        }
        let results = BenchmarkStore.results.compactMap { result -> TwinInput.Test? in
            guard let test = tests[result.testID] else { return nil }
            return TwinInput.Test(date: result.date, testID: result.testID, name: test.name, value: result.value,
                                  higherIsBetter: test.higherIsBetter, unit: unit(test.unit))
        }
        let reflections = MindsetStore.reflections.compactMap { reflection -> TwinInput.Reflect? in
            guard let date = day(reflection.day, calendar: calendar) else { return nil }
            return TwinInput.Reflect(date: date.addingTimeInterval(20 * 3600), feeling: reflection.feeling, needsWork: reflection.needsWork ?? [])
        }
        let practices = PracticeLogStore.logs.compactMap { log -> TwinInput.Practice? in
            guard let date = day(log.day, calendar: calendar) else { return nil }
            // Minutes the athlete or watch gave, else the schedule's length for that day.
            let scheduled = PracticeSchedule.time(on: date, calendar: calendar).map { $0.end - $0.start }.flatMap { $0 > 0 ? $0 : nil }
            return TwinInput.Practice(date: date.addingTimeInterval(17 * 3600), went: log.saidWent, hard: log.hard,
                                      minutes: log.minutes ?? scheduled, rpe: log.rpe)
        }
        let loads = athlete.sessions.map { TwinInput.Load(date: $0.startedAt, minutes: $0.minutes, rpe: $0.sessionRPE) }
        let evenings = CompetitionStore.evenings()
        // A game the watch recorded gives its real minutes and measured effort; the athlete's own effort wins,
        // and "didn't play" stays 0.
        let watched = HealthWorkoutInbox.gameWorkouts
        let gameLoads = athlete.competitions.compactMap { game -> TwinInput.Load? in
            let watch = watched[game.id].flatMap { $0.count == 2 ? (minutes: $0[0], effort: $0[1]) : nil }
            if let evening = evenings[game.id], evening.rpe != nil || evening.played == GameEvening.Played.benched {
                let minutes = evening.played == GameEvening.Played.benched ? 0 : (watch?.minutes ?? evening.minutes)
                return TwinInput.Load(date: game.date, minutes: minutes, rpe: evening.rpe ?? watch?.effort)
            }
            guard let watch else { return nil }
            return TwinInput.Load(date: game.date, minutes: watch.minutes, rpe: watch.effort)
        }
        var built = TwinInput(mornings: mornings, games: athlete.competitions.map(\.date), sessions: athlete.sessions.map(\.startedAt),
                         lifts: lifts, tests: results, reflections: reflections, practices: practices, loads: loads, intake: state.intake,
                         sportSlug: athlete.activeSport?.sportSlug, now: now)
        built.gameLoads = gameLoads
        return built
    }

    static func unit(_ unit: BenchmarkUnit) -> String {
        switch unit {
        case .centimeters: "cm"
        case .seconds: "s"
        case .reps: "reps"
        case .outOf10: "/10"
        }
    }

    /// "2026-11-18" → that day at midnight.
    static func day(_ key: String, calendar: Calendar) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
