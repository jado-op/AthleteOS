import Foundation
import SwiftData

/// App Store screenshots and App Review need a believable, lived-in account
/// without anyone signing in. Only ever active when the process is launched
/// with `-demoData` (the screenshots workflow does this in a simulator); a
/// normal launch never passes that argument, so this can't touch real users.
@MainActor
public enum DemoData {
    public static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-demoData")
    }

    /// `-paywall` opens the Pro paywall (the subscriptions' review screenshot).
    static var showsPaywall: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains("-paywall")
    }

    /// `-tab workout|progress|campus|academy|me` picks the starting tab for a screenshot.
    static var initialTab: AppTab {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-tab"), args.indices.contains(index + 1) else { return .today }
        switch args[index + 1] {
        case "workout", "improve": return .workout
        case "progress", "plan": return .progress
        case "campus", "library": return .campus
        case "academy", "twin": return .academy
        case "me": return .me
        default: return .today
        }
    }

    /// `-sheet <name>` opens one of the starting tab's sheets (Home's or Me's,
    /// by its name), so the screenshots can cover every screen.
    static var initialSheet: String? {
        let args = ProcessInfo.processInfo.arguments
        guard isEnabled, let index = args.firstIndex(of: "-sheet"), args.indices.contains(index + 1) else { return nil }
        return args[index + 1]
    }

    /// Seeds one soccer midfielder with three weeks of check-ins, logged
    /// sessions and two upcoming games — only if the store is empty.
    public static func seedIfNeeded(context: ModelContext, now: Date = .now) {
        guard isEnabled, ((try? context.fetchCount(FetchDescriptor<Athlete>())) ?? 0) == 0 else { return }
        let calendar = Calendar.current

        let athlete = Athlete(
            appleUserId: "demo", displayName: "Maya", birthDate: calendar.date(byAdding: .year, value: -16, to: now) ?? now,
            trainsUnderCoach: true, equipmentAvailable: ["ball", "cones", "band", "med-ball", "box", "dumbbell", "goal"]
        )
        context.insert(athlete)
        let seasonStart = calendar.date(byAdding: .day, value: -20, to: now) ?? now
        let seasonEnd = calendar.date(byAdding: .day, value: 60, to: now) ?? now
        context.insert(AthleteSport(sportSlug: "soccer", positionSlug: "midfielder", seasonStart: seasonStart, seasonEnd: seasonEnd, isPrimary: true, athlete: athlete))

        for days in [3, 10] {
            if let date = calendar.date(byAdding: .day, value: days, to: now) {
                context.insert(Competition(sportSlug: "soccer", date: date, kind: .game, isHome: days == 3, notes: days == 3 ? "vs. Central" : "Away at Westfield", athlete: athlete))
            }
        }
        // Games already played, so the Academy's twin has patterns to find.
        let playedGames = [4, 11, 18]
        for days in playedGames {
            if let date = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now))?.addingTimeInterval(16 * 3600) {
                let game = Competition(sportSlug: "soccer", date: date, kind: .game, isHome: days != 11, notes: nil, athlete: athlete)
                context.insert(game)
                // Rated by the athlete, so the twin counts them ("3 of 10 rated games").
                CompetitionStore.save(CompetitionResult(id: game.id, outcome: days == 11 ? .loss : .win, rating: days == 18 ? 3 : 4, savedAt: date))
            }
        }

        // Check-ins: a realistic personal baseline, so readiness is live.
        let sleep = [4, 3, 4, 5, 3, 4, 4, 3, 5, 4, 4, 3, 4, 4, 5, 3, 4, 4, 3, 4]
        for (offset, value) in sleep.enumerated() {
            guard let date = calendar.date(byAdding: .day, value: -(offset + 1), to: calendar.startOfDay(for: now)) else { continue }
            let back = offset + 1
            let gameMorning = playedGames.contains(back), afterGame = playedGames.contains(back + 1)
            let soreness: Int = afterGame ? 4 : 1 + offset % 2
            let energy: Int = 3 + (offset + 1) % 3
            let stress: Int = 2 + offset % 2
            let checkIn = CheckIn(
                date: date, sleepQuality: value, sleepHours: gameMorning ? 7.0 : [8.5, 8.0, 8.5, 9.0][offset % 4], soreness: soreness, energy: energy,
                stress: stress, readinessBand: soreness >= 4 ? .amber : .green, athlete: athlete
            )
            context.insert(checkIn)
        }

        // Logged sessions with sets and a rising squat, for the charts.
        let plan: [DemoSession] = [
            DemoSession(daysAgo: 2, minutes: 48, rpe: 7, sets: [
                DemoSet("goblet-squat", 8, 16), DemoSet("goblet-squat", 8, 16),
                DemoSet("soccer-plant-and-strike", 6), DemoSet("soccer-plant-and-strike", 6),
            ]),
            DemoSession(daysAgo: 5, minutes: 42, rpe: 6, sets: [
                DemoSet("soccer-cone-dribble-slalom", 4), DemoSet("soccer-arrowhead-agility", 4), DemoSet("goblet-squat", 8, 14),
            ]),
            DemoSession(daysAgo: 7, minutes: 55, rpe: 8, sets: [
                DemoSet("goblet-squat", 8, 14), DemoSet("soccer-finishing-under-fatigue", 6), DemoSet("soccer-repeated-40-yard-sprints", 6),
            ]),
            DemoSession(daysAgo: 9, minutes: 38, rpe: 5, sets: [
                DemoSet("soccer-first-touch-wall-rebounds", nil), DemoSet("soccer-driven-pass-gates", 10),
            ]),
            DemoSession(daysAgo: 12, minutes: 50, rpe: 7, sets: [
                DemoSet("goblet-squat", 8, 12), DemoSet("soccer-instep-drive-progression", 8),
            ]),
            DemoSession(daysAgo: 14, minutes: 45, rpe: 6, sets: [
                DemoSet("soccer-target-corner-shooting", 10), DemoSet("goblet-squat", 8, 12),
            ]),
            DemoSession(daysAgo: 16, minutes: 40, rpe: 6, sets: [DemoSet("soccer-one-v-one-channel", 6)]),
            DemoSession(daysAgo: 19, minutes: 52, rpe: 7, sets: [
                DemoSet("goblet-squat", 8, 10), DemoSet("soccer-crossing-from-wide", 8),
            ]),
        ]
        for entry in plan {
            guard let start = calendar.date(byAdding: .day, value: -entry.daysAgo, to: now).flatMap({
                calendar.date(bySettingHour: 16, minute: 30, second: 0, of: $0)
            }) else { continue }
            let session = Session(
                startedAt: start, endedAt: start.addingTimeInterval(Double(entry.minutes) * 60),
                sessionRPE: entry.rpe, minutes: entry.minutes, source: .phone, syncedAt: start, athlete: athlete
            )
            context.insert(session)
            for (index, set) in entry.sets.enumerated() {
                context.insert(SetLog(itemSlug: set.slug, setIndex: index, reps: set.reps, weightKg: set.weightKg, session: session))
            }
        }
        try? context.save()
        seedProgress(now: now, calendar: calendar)
        // Colours on the Progress calendar: gym, after-practice and mobility sessions.
        let logged = (try? context.fetch(FetchDescriptor<Session>(sortBy: [SortDescriptor(\.startedAt)]))) ?? []
        for (index, session) in logged.enumerated() {
            SessionKinds.record(session.clientId, index % 3 == 1 ? .afterPractice : (index % 3 == 2 ? .mobility : .gym))
        }
    }

    /// The twin's interview, two briefings read, and a performance added by hand.
    private static func seedAcademy(now: Date, calendar: Calendar) {
        let day = { (back: Int) in calendar.date(byAdding: .day, value: -back, to: now) ?? now }
        var state = AcademyStore.answering([
            "drive": "mastery", "pressure": "tense", "mistake": "replay", "confidence": "form", "feedback": "ask",
            "teammates": "worker", "sleep": "seven", "gameFood": "small",
            "goal": "Start every game by spring", "injuries": "Left ankle sprain, 2025",
        ], in: AcademyState(), at: day(20))
        state = AcademyStore.reading("recovery-after-games", in: state, at: day(6))
        for (back, level) in [(40, 16.2), (19, 16.8), (3, 17.4)] {
            state = AcademyStore.recording("Yo-Yo IR1", unit: "level", higherIsBetter: true, value: level, at: day(back), in: state)
        }
        for (back, kg) in [(30, 62.5), (16, 67.5), (4, 72.5)] {
            state = AcademyStore.recording("Bench press", unit: "kg", higherIsBetter: true, value: kg, at: day(back), in: state)
        }
        AcademyStore.save(state)
    }

    /// Campus, Mindset, tests and the schedule, so every screen looks lived-in.
    private static func seedProgress(now: Date, calendar: Calendar) {
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: "home.introSeen")
        defaults.set(true, forKey: "appTourSeen")
        defaults.set(true, forKey: "healthPermissionAsked")
        PracticeSchedule.weekdays = [2, 4, 5]
        PracticeTimes.all = [2: PracticeTime(start: 16 * 60, end: 18 * 60), 4: PracticeTime(start: 16 * 60, end: 18 * 60),
                             5: PracticeTime(start: 15 * 60 + 30, end: 17 * 60 + 30)]
        Struggles.selected = [.acceleration, .strength]
        let types = SportPractice.types(for: "soccer")
        for back in 1...35 {
            guard let day = calendar.date(byAdding: .day, value: -back, to: now),
                  [2, 4, 5].contains(calendar.component(.weekday, from: day)) else { continue }
            let picked = [types[back % types.count], types[(back * 3 + 1) % types.count]]
            PracticeLogStore.save(PracticeLog(day: DayKey.of(day, calendar: calendar), sportSlug: "soccer", types: Array(Set(picked)).sorted(),
                                              hard: 2 + back % 3, went: 3 + back % 2, mood: 3 + back % 3, minutes: 120,
                                              ratings: back % 2 == 0 ? ["Passing": 3, "First touch": 4, "Shooting": 2] : [:]))
        }

        // Push-ups for three weeks, a few days skipped, slowly more.
        var pushUps = PushUpLog()
        for back in 0...21 where back % 5 != 3 {
            guard let day = calendar.date(byAdding: .day, value: -back, to: now) else { continue }
            pushUps.add(10 * (2 + (21 - back) / 5 + back % 2), on: PushUpLog.key(day, calendar: calendar))
        }
        PushUpStore.save(pushUps)

        let lessons = campusTopics.prefix(2).flatMap(\.lessons).prefix(5).map(\.id)
        defaults.set(lessons.sorted().joined(separator: ","), forKey: CampusProgress.learnedKey)
        CampusLog.recordLesson(on: now)
        for id in lessons { CampusReview.schedule(id, today: calendar.date(byAdding: .day, value: -4, to: now) ?? now) }

        seedAcademy(now: now, calendar: calendar)

        let wins = [("Won every header in the second half", "Scan before the ball arrives"),
                    ("Stayed calm after missing the penalty", "Pick my spot early"),
                    ("Finished all my sprints", "Eat something before practice")]
        for (offset, entry) in wins.enumerated() {
            if let day = calendar.date(byAdding: .day, value: -(offset + 1), to: now) {
                MindsetStore.saveReflection(win: entry.0, lesson: entry.1, feeling: 4, on: day)
            }
        }
        MindsetStore.logRoutine(.breathing, on: now)

        // The twin's heart line and the check-in's careful note: 90 nights
        // from a watch, the usual coming down over the season, the last two raised.
        var resting: [String: [String: Double]] = [:], variability: [String: [String: Double]] = [:]
        for back in 0..<90 {
            guard let day = calendar.date(byAdding: .day, value: -back, to: now) else { continue }
            let base = back > 56 ? 58.0 : 53.0
            let restingValue: Double = back <= 1 ? 58.0 : base + Double(back % 3) - 1.0
            let variabilityValue: Double = (1...3).contains(back) ? 52.0 : 60.0 + Double(back % 5)
            let key = DayKey.of(day, calendar: calendar)
            resting[key] = ["com.apple.health.demo": restingValue]
            variability[key] = ["com.apple.health.demo": variabilityValue]
        }
        defaults.set(resting, forKey: "health.heart.resting.v2")  // HeartStore.restingKey
        defaults.set(variability, forKey: "health.heart.variability.v2")  // HeartStore.variabilityKey
        // A knee that hurt twice: the twin's "show it to someone" line.
        for back in [30, 9] {
            if let day = calendar.date(byAdding: .day, value: -back, to: now) {
                PainStore.set(PainReport(day: DayKey.of(day, calendar: calendar), areas: [.knee], level: .little), on: day, calendar: calendar)
            }
        }

        let firstTest = calendar.date(byAdding: .day, value: -44, to: now) ?? now
        let secondTest = calendar.date(byAdding: .day, value: -2, to: now) ?? now
        let results: [(BenchmarkTest, Double, Double)] = [
            (BenchmarkCatalog.jump, 38, 42), (BenchmarkCatalog.sprint10, 1.92, 1.86), (BenchmarkCatalog.sprint30, 4.61, 4.49),
            (BenchmarkCatalog.plank, 75, 96), (BenchmarkCatalog.pushUps, 24, 29), (BenchmarkCatalog.sportTest(for: "soccer"), 41, 57),
        ]
        for (test, before, after) in results {
            BenchmarkStore.record(before, for: test, on: firstTest)
            BenchmarkStore.record(after, for: test, on: secondTest)
        }
    }
}

private struct DemoSet {
    let slug: String
    let reps: Int?
    let weightKg: Double?

    init(_ slug: String, _ reps: Int?, _ weightKg: Double? = nil) {
        self.slug = slug
        self.reps = reps
        self.weightKg = weightKg
    }
}

private struct DemoSession {
    let daysAgo: Int
    let minutes: Int
    let rpe: Int
    let sets: [DemoSet]
}
