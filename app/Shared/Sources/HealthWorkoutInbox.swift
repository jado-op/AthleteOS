import Foundation
import SwiftData

/// Workouts from Apple Health become the athlete's own training (owner,
/// 2026-11-20: "I just did a workout, it shows in the app, but the app still
/// tells me to do another one"). Each counting workout is logged as a session
/// straight away, so Home and the Workout tab show training done; the next
/// time the app opens it asks how hard it was and what it trained
/// (`WorkoutCheckSheet`, rules in `WorkoutTagging`).
///
/// Stays on this phone like the rest of Health: imported sessions are never
/// pushed to the server (`syncedAt` is set when they are created).
@MainActor
enum HealthWorkoutInbox {
    private static let importedKey = "health.importedWorkouts"   // session clientId → Health workout UUID
    private static let answersKey = "health.workoutAnswers"      // session clientId → answer
    private static let skippedKey = "health.workoutSkipped"      // session clientIds not to ask about
    private static let removedKey = "health.workoutRemoved"      // Health UUIDs the athlete said weren't training

    // MARK: Store

    static var imported: [String: String] {
        get { (UserDefaults.standard.dictionary(forKey: importedKey) as? [String: String]) ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: importedKey) }
    }

    static var answers: [String: WorkoutTagging.Answer] {
        get {
            UserDefaults.standard.data(forKey: answersKey)
                .flatMap { try? JSONDecoder().decode([String: WorkoutTagging.Answer].self, from: $0) } ?? [:]
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: answersKey) }
    }

    private static var skipped: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: skippedKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(200)), forKey: skippedKey) }
    }

    private static let snoozedKey = "health.workoutSnoozed"     // session clientId → when "later" was tapped

    /// "Later": not asked again for a few hours (the next app open after that asks).
    private static var snoozed: [String: Date] {
        get { (UserDefaults.standard.dictionary(forKey: snoozedKey) as? [String: Date]) ?? [:] }
        set { UserDefaults.standard.set(newValue.filter { $0.value > Date.now.addingTimeInterval(-2 * 86_400) }, forKey: snoozedKey) }
    }

    private static var removed: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: removedKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(200)), forKey: removedKey) }
    }

    private static let forcedKey = "health.workoutForced"        // Health UUIDs the athlete said count as training

    /// Workouts the athlete counted by hand (Me → Apple Health): they count whatever their type or length.
    private static var forced: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: forcedKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(200)), forKey: forcedKey) }
    }

    /// "Count it as training": the next import logs it, even a short or practice-time one, or one removed before.
    static func countAnyway(_ workoutId: String) {
        forced.insert(workoutId)
        removed.remove(workoutId)
        asGame.remove(workoutId)
    }

    private static let practiceKey = "health.workoutPractice"   // Health UUIDs the athlete said were their practice

    private static let gameKey = "health.gameWorkouts"           // competition id → [minutes, effort] from the watch
    private static let asGameKey = "health.workoutGame"          // Health UUIDs that were a game

    /// A game the watch recorded (owner, 2026-12-02, research C): its real minutes and measured effort, read by the
    /// twin's weekly load instead of the usual hour at 8. Never imported as an extra workout.
    static var gameWorkouts: [String: [Int]] {
        get { (UserDefaults.standard.dictionary(forKey: gameKey) as? [String: [Int]]) ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: gameKey) }
    }

    private static var asGame: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: asGameKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(200)), forKey: asGameKey) }
    }

    /// The game a Health workout was, 20 minutes or more, never a gym or light session:
    /// - a game with a start time: the workout starts between 45 minutes before and an hour after it;
    /// - a game without one: a workout of that sport that day (any sport workout when the sport has no Health name).
    static func game(for workout: ExternalWorkout, in competitions: [Competition], calendar: Calendar = .current) -> Competition? {
        let kind = WorkoutTagging.kind(ofActivity: workout.activity)
        guard workout.minutes >= 20, kind == .sport || kind == .cardio else { return nil }
        return competitions.first { game in
            guard calendar.isDate(game.date, inSameDayAs: workout.start) else { return false }
            let timed = calendar.component(.hour, from: game.date) != 0 || calendar.component(.minute, from: game.date) != 0
            if timed {
                let offset = workout.start.timeIntervalSince(game.date)
                return offset >= -45 * 60 && offset <= 3600
            }
            guard kind == .sport else { return false }
            let name = sportActivityName(game.sportSlug)
            return name.map { $0 == workout.activity } ?? true
        }
    }

    /// The Health activity name of a sport ("Soccer"), nil when Health has none for it.
    private static func sportActivityName(_ sportSlug: String) -> String? {
        #if canImport(HealthKit)
        let name = HealthKitManager.activityName(HealthKitManager.activityType(for: sportSlug))
        return WorkoutTagging.kind(ofActivity: name) == .sport ? name : nil
        #else
        return nil
        #endif
    }

    // MARK: Runs and rides kept for the twin (research H)

    struct CardioEntry: Codable, Equatable {
        var session: String
        var date: Date
        var activity: String
        var minutes: Int
        var km: Double?
        var averageHeartRate: Double?
        /// The app or device that recorded it (heart rates are compared one device with itself).
        var source: String? = nil
        /// Elapsed seconds (pace without minute rounding).
        var seconds: Double? = nil
    }

    private static let cardioKey = "health.cardioLog.v1"

    /// Imported cardio workouts (runs, rides, swims, rows, hikes) of the last six months: date, minutes, distance,
    /// average heart rate. Phone only, never backed up. Read by the twin's distance and easy-run lines.
    static var cardioLog: [CardioEntry] {
        get { UserDefaults.standard.data(forKey: cardioKey).flatMap { try? JSONDecoder().decode([CardioEntry].self, from: $0) } ?? [] }
        set {
            let cutoff = Date.now.addingTimeInterval(-183 * 86_400)
            UserDefaults.standard.set(try? JSONEncoder().encode(newValue.filter { $0.date >= cutoff }), forKey: cardioKey)
        }
    }

    private static func logCardio(session: String, workout: ExternalWorkout, activity: String) {
        guard WorkoutTagging.kind(ofActivity: activity) == .cardio else { return }
        var log = cardioLog.filter { $0.session != session }
        log.append(CardioEntry(session: session, date: workout.start, activity: activity, minutes: workout.minutes,
                               km: workout.distanceKm, averageHeartRate: workout.averageHeartRate, source: workout.source,
                               seconds: workout.end.timeIntervalSince(workout.start)))
        cardioLog = log
    }

    /// Workouts the athlete said were their practice: a practice log, never a workout too.
    private static var asPractice: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: practiceKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(200)), forKey: practiceKey) }
    }

    /// How many days back Health workouts are logged: today and the two before (a watch app that syncs late,
    /// or an app opened a day later, still counts).
    static let importDays = 3

    /// Where a workout from Health stands, in a few words, and whether "Count it" can help.
    static func status(of workout: ExternalWorkout, sessions: [Session], age: Int, competitions: [Competition] = [], now: Date = .now,
                       calendar: Calendar = .current) -> (line: String, canCount: Bool) {
        guard let id = workout.id else { return ("Saved before this phone read it", false) }
        if sessions.contains(where: { $0.healthKitWorkoutId == id }) || Set(imported.values).contains(id) {
            return ("In your training", false)
        }
        if asGame.contains(id) || (game(for: workout, in: competitions, calendar: calendar) != nil && !forced.contains(id)) {
            return ("Game day: it counts as your game", true)
        }
        // The same session from another app or device, already in.
        let inIDs = Set(imported.values).union(sessions.compactMap(\.healthKitWorkoutId))
        if let twin = ExternalWorkoutStore.recent.first(where: { other in
            other.id != id && other.id.map(inIDs.contains) == true && overlapShare(other, workout) > 0.5
        }) {
            return (tr("Same session as your \(twin.activity.lowercased()) from \(twin.source ?? "Health")"), false)
        }
        guard let since = calendar.date(byAdding: .day, value: -(importDays - 1), to: calendar.startOfDay(for: now)),
              workout.start >= since else { return (tr("Older than \(importDays) days"), false) }
        if workout.end > now { return ("Still going", false) }
        // Practice time: it is the practice (never also a workout, so no "Count it").
        if duringPractice(workout, calendar: calendar) { return ("Practice time: it counts as your practice", false) }
        if sessions.contains(where: { abs($0.startedAt.timeIntervalSince(workout.start)) < 20 * 60 && $0.endedAt != nil }) {
            return ("Same time as a workout you logged here", false)
        }
        if asPractice.contains(id) { return ("You said it was your practice", false) }
        if removed.contains(id) { return ("You said it wasn't training", true) }
        if forced.contains(id) { return ("Counts next time the app opens", false) }
        let needs = WorkoutTagging.minimumMinutes(activity: workout.activity, averageHeartRate: workout.averageHeartRate, age: age)
        if workout.minutes < needs { return (tr("Not counted: under \(needs) min"), true) }
        return ("Not counted yet", true)
    }

    private static let revisionKey = "health.workoutRevision"

    /// Goes up whenever an answer is saved or a workout imported or removed
    /// (for caches keyed on it).
    static var revision: Int { UserDefaults.standard.integer(forKey: revisionKey) }

    private static func bump() { UserDefaults.standard.set(revision + 1, forKey: revisionKey) }

    static func isImported(_ session: Session) -> Bool { imported[session.clientId] != nil }

    static func answer(for session: Session) -> WorkoutTagging.Answer? { answers[session.clientId] }

    /// The athlete changed a workout's effort afterwards (edit pencil): its answer follows, so recovery reads the new one.
    static func changeRating(_ rating: Int?, for session: Session) {
        guard var answer = answers[session.clientId], answer.rating != rating else { return }
        answer.rating = rating
        var all = answers
        all[session.clientId] = answer
        answers = all
        bump()
    }

    /// "Strength training · from your Apple Watch" → "Strength training".
    static func activity(of session: Session) -> String {
        (session.notes ?? "Workout").components(separatedBy: " · ").first ?? "Workout"
    }

    /// What an imported workout did to the body map: the picked exercises
    /// (each counted as a few sets, the effort the athlete gave its region),
    /// plus every ticked region no exercise covered. Before an answer, the
    /// activity's usual regions, counted light (a run lights the legs).
    static func bodyMapSets(_ session: Session, catalogue: Catalogue) -> [MuscleTraining.LoggedSet] {
        let activity = activity(of: session)
        let answer = answers[session.clientId] ?? WorkoutTagging.guessedAnswer(activity: activity)
        let bands = WorkoutTagging.trainedBands(answer)
        var covered: Set<GymRegion> = []
        var sets: [MuscleTraining.LoggedSet] = []
        for slug in Set(session.sets.map(\.itemSlug)).sorted() {
            guard let item = catalogue.item(slug) else { continue }
            let regions = WorkoutCheckSheet.regions(of: item)
            covered.formUnion(regions)
            let band = regions.compactMap { bands[$0] }.max() ?? answer.rating.map(WorkoutTagging.band(forRating:)) ?? .solid
            let set = MuscleTraining.LoggedSet(date: session.startedAt, exercise: item.name, muscles: item.muscles,
                                               effort: WorkoutTagging.effort(of: band))
            sets += Array(repeating: set, count: WorkoutTagging.bodyMapSets(band))
        }
        return sets + MuscleTraining.regionSets(date: session.startedAt, label: activity,
                                                bands: bands.filter { !covered.contains($0.key) })
    }

    // MARK: Told in Tell ATHLE

    /// Marks a session the athlete told ATHLE about (no Health workout yet).
    private static let toldPrefix = "told:"
    private static let toldKey = "health.toldWorkouts"           // session clientIds told in Tell ATHLE

    private static var told: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: toldKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(300)), forKey: toldKey) }
    }

    /// A workout the athlete told ATHLE about ("chest, upper back and core, 1 h").
    static func isTold(_ session: Session) -> Bool { told.contains(session.clientId) }

    /// Logs a workout told in Tell ATHLE as the athlete's own training, so
    /// it shows in Training History, Home's "Training done", the body map and
    /// the gym planner — like a workout from Health, already answered with what
    /// they said (never asked again). Told twice for one day: one workout, merged.
    /// Minutes only when they said them; nothing is invented.
    @discardableResult
    static func logTold(day: Date, names: [String], patterns: [String], qualities: [String], level: Int, minutes: Int?,
                        athlete: Athlete, context: ModelContext, now: Date = .now, calendar: Calendar = .current) -> Session {
        var regions: [GymRegion: WorkoutTagging.Band] = [:]
        let band: WorkoutTagging.Band = level >= 3 ? .veryHard : level <= 1 ? .light : .solid
        if patterns.contains(where: { ["push", "pull"].contains($0) }) || qualities.contains("upperStrength") { regions[.upper] = band }
        if patterns.contains(where: { ["squat", "hinge", "lunge"].contains($0) }) || qualities.contains("lowerStrength") { regions[.lower] = band }
        if patterns.contains("core") || qualities.contains("core") { regions[.core] = band }
        let cardio = qualities.contains("conditioning")
        let rating = level >= 3 ? 8 : level <= 1 ? 3 : 5
        let isToday = calendar.isDate(day, inSameDayAs: now)
        let toldSet = told
        var answersMap = answers
        var map = imported

        // The watch already brought this workout in and it isn't answered yet: what
        // they told is its answer (no second session, and the check doesn't ask).
        if let health = athlete.sessions.first(where: { map[$0.clientId] != nil && !toldSet.contains($0.clientId) && answersMap[$0.clientId] == nil
                                                        && calendar.isDate($0.startedAt, inSameDayAs: day) }) {
            answersMap[health.clientId] = WorkoutTagging.Answer(rating: rating, regions: regions, cardio: cardio)
            answers = answersMap
            health.sessionRPE = rating
            if !regions.isEmpty { SessionKinds.record(health.clientId, .gym) }
            bump()
            try? context.save()
            return health
        }

        // The same day told again: the one workout grows instead of a second appearing.
        if let existing = athlete.sessions.first(where: { toldSet.contains($0.clientId) && calendar.isDate($0.startedAt, inSameDayAs: day) }) {
            var answer = answersMap[existing.clientId] ?? WorkoutTagging.Answer()
            var bands = answer.bands
            for (region, value) in regions { bands[region] = max(bands[region] ?? value, value) }
            answer = WorkoutTagging.Answer(rating: max(answer.rating ?? rating, rating), regions: bands, cardio: answer.cardio || cardio,
                                           hurt: answer.hurt, exercises: answer.exercises)
            answersMap[existing.clientId] = answer
            answers = answersMap
            if let minutes, minutes > 0, existing.healthKitWorkoutId == nil {
                existing.minutes = minutes
                existing.startedAt = max((existing.endedAt ?? existing.startedAt).addingTimeInterval(-Double(minutes) * 60),
                                         calendar.startOfDay(for: day))
            }
            existing.sessionRPE = answer.rating
            let old = activity(of: existing)
            let merged = merge(old == "Workout" ? [] : old.components(separatedBy: ", ").flatMap { $0.components(separatedBy: " and ") }, names)
            existing.notes = tr("\(toldTitle(merged)) · told ATHLE")
            if !regions.isEmpty { SessionKinds.record(existing.clientId, .gym) }
            bump()
            try? context.save()
            return existing
        }

        let length = max(0, minutes ?? 0)
        let end = isToday ? now : (calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? calendar.startOfDay(for: day))
        // Told for today, it stays today: just after midnight it never starts yesterday.
        let start = max(end.addingTimeInterval(-Double(length) * 60), calendar.startOfDay(for: day))
        let session = Session(startedAt: start, endedAt: end, sessionRPE: rating, minutes: length,
                              source: .phone, notes: tr("\(toldTitle(names)) · told ATHLE"), syncedAt: now, athlete: athlete)
        context.insert(session)
        if !regions.isEmpty { SessionKinds.record(session.clientId, .gym) }
        map[session.clientId] = toldPrefix + session.clientId
        imported = map
        answersMap[session.clientId] = WorkoutTagging.Answer(rating: rating, regions: regions, cardio: cardio)
        answers = answersMap
        var toldNow = toldSet
        toldNow.insert(session.clientId)
        told = toldNow
        bump()
        try? context.save()
        return session
    }

    /// "60 min · 3 sets · effort 6/10"; a Health or told workout without sets
    /// says what it was, and no minutes when none were told.
    static func historyLine(_ session: Session, effort: Bool) -> String {
        var parts: [String] = []
        if session.minutes > 0 { parts.append(tr("\(session.minutes) min")) }
        parts.append(session.sets.isEmpty && isImported(session) ? activity(of: session) : countedNoun(session.sets.count, "set"))
        if effort, let rpe = session.sessionRPE { parts.append(tr("effort \(rpe)/10")) }
        return parts.joined(separator: " · ")
    }

    /// ["chest", "upper back", "core", "arms"] → "Chest, upper back, core and arms".
    static func toldTitle(_ names: [String]) -> String {
        let clean = merge([], names)
        guard let first = clean.first else { return "Workout" }
        let list = clean.count == 1 ? first : clean.dropLast().joined(separator: ", ") + " and " + (clean.last ?? "")
        return list.prefix(1).uppercased() + list.dropFirst()
    }

    private static func merge(_ a: [String], _ b: [String]) -> [String] {
        var out: [String] = []
        for name in (a + b).map({ $0.trimmingCharacters(in: .whitespaces).lowercased() }) where !name.isEmpty && !out.contains(name) {
            out.append(name)
        }
        return out
    }

    // MARK: Import

    /// How much two time spans overlap, as a share of the shorter one.
    static func overlap(_ a: (Date, Date), _ b: (Date, Date)) -> Double {
        let shared = min(a.1, b.1).timeIntervalSince(max(a.0, b.0))
        let shorter = min(a.1.timeIntervalSince(a.0), b.1.timeIntervalSince(b.0))
        return shared > 0 && shorter > 0 ? shared / shorter : 0
    }

    static func overlapShare(_ a: ExternalWorkout, _ b: ExternalWorkout) -> Double { overlap((a.start, a.end), (b.start, b.end)) }

    /// Logs every counting Health workout of the last `importDays` days that isn't
    /// logged yet. Practice-time workouts stay practice (`ExternalWorkoutStore`
    /// logs those), and a workout the athlete removed never comes back.
    @discardableResult
    static func importNew(athlete: Athlete, context: ModelContext, workouts: [ExternalWorkout] = ExternalWorkoutStore.recent,
                          now: Date = .now, calendar: Calendar = .current) -> Int {
        guard !DemoData.isEnabled,
              let since = calendar.date(byAdding: .day, value: -(importDays - 1), to: calendar.startOfDay(for: now)) else { return 0 }
        let known = Set(imported.values).union(removed).union(asPractice).union(asGame)
        let counted = forced
        let age = PlanGenerator.ageInYears(birthDate: athlete.birthDate, now: now)
        // Never twice: also skip one the ATHLE Watch app already logged.
        let logged = Set(athlete.sessions.compactMap(\.healthKitWorkoutId))
        var added = 0
        var map = imported
        var games = gameWorkouts
        var gameIDs = asGame
        // One copy per session: the same run from a watch and again from another app counts once, the copy with
        // the most detail first (heart-rate series, distance, average). Also against workouts already in.
        var taken: [(Date, Date)] = athlete.sessions.compactMap { session in
            session.healthKitWorkoutId != nil ? session.endedAt.map { (session.startedAt, $0) } : nil
        }
        let richness = { (w: ExternalWorkout) in (w.heartRateByMinute != nil ? 4 : 0) + (w.distanceKm != nil ? 2 : 0) + (w.averageHeartRate != nil ? 1 : 0) }
        let ordered = workouts.sorted { richness($0) != richness($1) ? richness($0) > richness($1) : $0.start > $1.start }
        for workout in ordered {
            guard let id = workout.id, !known.contains(id), !logged.contains(id),
                  workout.start >= since, workout.end <= now,
                  counted.contains(id) || (WorkoutTagging.countsAsTraining(activity: workout.activity, minutes: workout.minutes,
                                                                           averageHeartRate: workout.averageHeartRate, age: age)
                                           && !duringPractice(workout, calendar: calendar)),
                  // A session the athlete logged in the app at the same time is the same workout.
                  !athlete.sessions.contains(where: { abs($0.startedAt.timeIntervalSince(workout.start)) < 20 * 60 && $0.endedAt != nil }),
                  counted.contains(id) || !taken.contains(where: { overlap($0, (workout.start, workout.end)) > 0.5 })
            else { continue }
            // A recorded game is the game: its minutes and effort go to the game, never an extra workout. The
            // richest copy comes first and keeps its numbers; a second copy only joins the game's ids.
            if !counted.contains(id), let game = game(for: workout, in: athlete.competitions, calendar: calendar) {
                if games[game.id] == nil { games[game.id] = [workout.minutes, workout.effort(age: age)] }
                gameIDs.insert(id)
                taken.append((workout.start, workout.end))
                continue
            }
            taken.append((workout.start, workout.end))
            // The athlete told ATHLE about this workout already: the told one gets
            // the watch's real times and minutes, and stays the one workout.
            let toldSet = told
            if let toldSession = athlete.sessions.first(where: { toldSet.contains($0.clientId) && $0.healthKitWorkoutId == nil
                                                                 && calendar.isDate($0.startedAt, inSameDayAs: workout.start) }) {
                toldSession.startedAt = workout.start
                toldSession.endedAt = workout.end
                toldSession.minutes = workout.minutes
                toldSession.healthKitWorkoutId = id
                logCardio(session: toldSession.clientId, workout: workout, activity: workout.activity)
                map[toldSession.clientId] = id
                added += 1
                continue
            }
            let session = Session(startedAt: workout.start, endedAt: workout.end,
                                  sessionRPE: workout.effort(age: age),
                                  minutes: workout.minutes, source: .watch, healthKitWorkoutId: id,
                                  notes: tr("\(workout.activity) · from your \(workout.device)"), syncedAt: now, athlete: athlete)
            context.insert(session)
            if WorkoutTagging.kind(ofActivity: workout.activity) == .strength { SessionKinds.record(session.clientId, .gym) }
            logCardio(session: session.clientId, workout: workout, activity: workout.activity)
            map[session.clientId] = id
            added += 1
        }
        if games != gameWorkouts || gameIDs != asGame {
            // Games of the last four months are plenty for the twin's weeks.
            gameWorkouts = games.count > 120 ? Dictionary(uniqueKeysWithValues: games.sorted { $0.key < $1.key }.suffix(120).map { ($0.key, $0.value) }) : games
            asGame = gameIDs
        }
        guard added > 0 else { return 0 }
        imported = map
        bump()
        try? context.save()
        return added
    }

    private static func duringPractice(_ workout: ExternalWorkout, calendar: Calendar) -> Bool {
        guard PracticeSchedule.hasPractice(on: workout.start, calendar: calendar),
              let practice = PracticeSchedule.time(on: workout.start, calendar: calendar) else { return false }
        return WearableLoad.overlaps(workout, practice: practice, day: workout.start, calendar: calendar)
    }

    // MARK: Asking

    /// The newest imported workout still waiting for an answer, asked only
    /// within a day of it (a later recall isn't trustworthy).
    static func pending(_ sessions: [Session], now: Date = .now) -> Session? {
        let answered = answers
        let skip = skipped
        let later = snoozed
        return sessions
            .filter { isImported($0) && answered[$0.clientId] == nil && !skip.contains($0.clientId) }
            .filter { later[$0.clientId].map { now.timeIntervalSince($0) > 3 * 3600 } ?? true }
            .filter { WorkoutTagging.stillAskable(workoutEnd: $0.endedAt ?? $0.startedAt, now: now) }
            .max { $0.startedAt < $1.startedAt }
    }

    /// Saves the answer: effort onto the session, picked exercises as sets
    /// (so the body map and the gym planner see them), pain into today's report.
    /// `replacing` (the pencil): the exercises become exactly the ones picked now (their logged reps and weights kept),
    /// and nothing is reported again (pain and very hard parts were told the first time).
    static func save(_ answer: WorkoutTagging.Answer, for session: Session, painAreas: [PainArea] = [], painLevel: PainLevel = .some,
                     context: ModelContext, replacing: Bool = false) {
        if let rating = answer.rating { session.sessionRPE = max(1, rating) }
        // "What did you do?": the session takes the activity the athlete named, so the leg-load, body-map and
        // gym rules read it like any workout of that kind.
        // The twin's runs and rides take what the athlete said: the activity they named, the distance they typed.
        if answer.activity != nil || answer.distanceKm != nil {
            var log = cardioLog
            let named = answer.activity ?? activity(of: session)
            if let index = log.firstIndex(where: { $0.session == session.clientId }) {
                log[index].activity = named
                if let km = answer.distanceKm { log[index].km = km }
                if WorkoutTagging.kind(ofActivity: named) != .cardio { log.remove(at: index) }
            } else if WorkoutTagging.kind(ofActivity: named) == .cardio {
                // What Health had about it (heart rate, source), with the athlete's own name and distance.
                let health = imported[session.clientId].flatMap { id in ExternalWorkoutStore.recent.first { $0.id == id } }
                log.append(CardioEntry(session: session.clientId, date: session.startedAt, activity: named, minutes: session.minutes,
                                       km: answer.distanceKm ?? health?.distanceKm, averageHeartRate: health?.averageHeartRate,
                                       source: health?.source, seconds: health.map { $0.end.timeIntervalSince($0.start) }))
            }
            cardioLog = log
        }
        if let named = answer.activity {
            let device = (session.notes ?? "").components(separatedBy: " · from your ").dropFirst().first ?? "watch"
            session.notes = tr("\(named) · from your \(device)")
            if WorkoutTagging.kind(ofActivity: named) == .strength {
                SessionKinds.record(session.clientId, .gym)
            } else if SessionKinds.kind(of: session.clientId) == .gym {
                // "Cross training" was filed as gym at import; it was a run or a ride after all.
                var kinds = SessionKinds.all
                kinds[session.clientId] = nil
                SessionKinds.all = kinds
            }
        }
        var kept = Set(session.sets.map(\.itemSlug))
        if replacing {
            for set in Array(session.sets) where !answer.exercises.contains(set.itemSlug) { context.delete(set) }
            kept.formIntersection(answer.exercises)
        }
        for (index, slug) in answer.exercises.enumerated() where !kept.contains(slug) {
            let set = SetLog(itemSlug: slug, setIndex: index, session: session)
            context.insert(set)
        }
        if answer.hurt == true, !replacing { reportPain(painAreas, level: painLevel) }
        var all = answers
        all[session.clientId] = answer
        answers = all
        // A very hard part (legs, upper body) is remembered: the next morning's
        // check-in asks how it feels, until it's back to normal (AthleteContext).
        let calendar = Calendar.current
        let tired = WorkoutTagging.trainedBands(answer).filter { $0.value == .veryHard }.map(\.key)
        if !replacing, !tired.isEmpty, let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: session.startedAt),
                                                              to: calendar.startOfDay(for: .now)).day, days <= 1 {
            let regions: [ContextRegion] = tired.sorted { $0.rawValue < $1.rawValue }.map { $0 == .lower ? .legs : $0 == .upper ? .upperBody : .core }
            AthleteContextStore.add(AthleteContextEvent(from: calendar.startOfDay(for: session.startedAt), kind: .fatigue, source: .healthWorkout,
                                                        reported: [tr("Very hard \(activity(of: session).lowercased())")], regions: regions, level: 2))
        }
        bump()
        try? context.save()
    }

    /// Into today's pain report, joined with anything already reported. The head pauses training at once.
    static func reportPain(_ painAreas: [PainArea], level painLevel: PainLevel) {
        let existing = PainStore.report(on: .now)
        let areas = Array(Set((existing?.areas ?? []) + (painAreas.isEmpty ? [.other] : painAreas))).sorted { $0.rawValue < $1.rawValue }
        let rank = { (level: PainLevel) in PainLevel.allCases.firstIndex(of: level) ?? 0 }
        let level = existing.map { rank($0.level) > rank(painLevel) ? $0.level : painLevel } ?? painLevel
        PainStore.set(PainReport(day: DayKey.of(.now), areas: areas, level: level))
        if painAreas.contains(.head), DayStatusStore.status() != .concussion {
            DayStatusStore.set(.concussion, days: nil)
            HealthShare.send(kind: "paused")
        }
    }

    // MARK: Was it practice?

    /// Whether to ask "Was this your practice?" (`PracticeRoutine.mightBePractice`): an imported workout, not one told
    /// to ATHLE, on a day that could have had practice and no other watch workout already stands for it.
    static func mightBePractice(_ session: Session, sportSlug: String?, calendar: Calendar = .current) -> Bool {
        guard isImported(session), !isTold(session) else { return false }
        let day = DayKey.of(session.startedAt, calendar: calendar)
        let watchPractice = sportSlug.flatMap { PracticeLogStore.log(on: day, sportSlug: $0) }
            .map { $0.minutes != nil && $0.note?.hasPrefix("From your ") == true } ?? false
        let gameDay = session.athlete?.competitions.contains { calendar.isDate($0.date, inSameDayAs: session.startedAt) } ?? false
        return PracticeRoutine.mightBePractice(activity: activity(of: session), minutes: session.minutes,
                                               hasSport: sportSlug != nil, dayHasWatchPractice: watchPractice,
                                               practiceDay: PracticeSchedule.hasPractice(on: session.startedAt, calendar: calendar),
                                               scheduleSet: PracticeSchedule.isSet, gameDay: gameDay)
    }

    /// "Yes, it was practice": the workout becomes that day's practice log and stops being a workout (never both,
    /// never added again). What the athlete already said about that practice stays; the watch adds its minutes,
    /// their effort the load, the kind only when they picked one.
    static func saveAsPractice(_ session: Session, sportSlug: String, kind: String?, rating: Int?, context: ModelContext,
                               calendar: Calendar = .current) {
        let day = DayKey.of(session.startedAt, calendar: calendar)
        let device = (session.notes ?? "").components(separatedBy: " · from your ").dropFirst().first ?? "watch"
        // The watch's own estimate stands in for "how hard" only until the athlete rates it.
        let effort = rating ?? session.sessionRPE ?? WearableLoad.effort(averageHeartRate: nil, minutes: session.minutes, age: 16)
        var log = PracticeLogStore.log(on: day, sportSlug: sportSlug)
            ?? PracticeLog(day: day, sportSlug: sportSlug, types: [], hard: PracticeLog.hard(fromRPE: effort), went: 0, mood: 0,
                           note: tr("From your \(device)"))
        if log.minutes == nil { log.minutes = session.minutes }
        if let rating {
            log.rpe = rating
            log.hard = PracticeLog.hard(fromRPE: rating)
        }
        if log.kind == nil, let kind { log.kind = kind }
        PracticeLogStore.save(log)
        // The plan reads the day's kind (dry land → easy movement that day).
        if let kind { PracticeSchedule.setKind(kind, on: session.startedAt, calendar: calendar) }
        // That day had practice: also when it wasn't on the schedule, or "Didn't go" was said before.
        if !PracticeSchedule.hasPractice(on: session.startedAt, calendar: calendar) { PracticeOverride.set(true, on: day) }
        if EveningPractice.skipped(on: day) { EveningPractice.setSkipped(false, on: day) }
        if let id = imported[session.clientId] { asPractice.insert(id) }
        var map = imported
        map[session.clientId] = nil
        imported = map
        bump()
        context.delete(session)
        try? context.save()
    }

    /// "Ask me later": asked again on an app open a few hours from now (still
    /// within the day after the workout); it counts either way.
    static func later(_ session: Session) {
        var all = snoozed
        all[session.clientId] = .now
        snoozed = all
    }

    /// Not asked again for this workout; it still counts.
    static func skip(_ session: Session) {
        skipped.insert(session.clientId)
    }

    /// "It wasn't training": the session goes, and the workout never comes back.
    static func remove(_ session: Session, context: ModelContext) {
        if let id = imported[session.clientId] { removed.insert(id) }
        var map = imported
        map[session.clientId] = nil
        imported = map
        bump()
        context.delete(session)
        try? context.save()
    }

    // MARK: For the planner

    /// A run, ride or game from Health whose leg work is load, not strength: an imported cardio or sport
    /// workout that works the legs (`WeekBalance.legImpact`). Its answer can't make it a leg lift — the check
    /// pre-ticks legs for every run — but leg exercises the athlete picked are sets and count as a lift.
    /// A workout told to ATHLE is never one: its title isn't an activity.
    static func isLegCardio(_ session: Session) -> Bool {
        guard isImported(session), !isTold(session) else { return false }
        let activity = activity(of: session)
        guard [.cardio, .sport].contains(WorkoutTagging.kind(ofActivity: activity)) else { return false }
        return WeekBalance.legImpact(activity: activity) != .none
    }

    /// What it did to the legs: the watch's measure (`WeekBalance.legBand`, effort from heart rate or the
    /// athlete's rating), or the athlete's answer (`rated`: days from their effort) when that is longer.
    /// Nil when it doesn't hold heavy legs at all.
    static func legCardio(_ session: Session, daysAgo: Int, rated: Int?) -> LegCardio? {
        let activity = activity(of: session)
        let effort = session.sessionRPE ?? WearableLoad.effort(averageHeartRate: nil, minutes: session.minutes, age: 16)
        let measured = WeekBalance.legBand(activity: activity, minutes: session.minutes, effort: effort)
            .map { WorkoutTagging.recoveryDays(.lower, after: $0) } ?? 0
        let days = max(measured, rated ?? 0)
        return days > 0 ? LegCardio(activity: activity, daysAgo: daysAgo, recoveryDays: days) : nil
    }

    /// Regions the athlete's answers say a session trained, with the days each wants.
    static func regions(of session: Session) -> [GymRegion: Int] {
        guard let answer = answers[session.clientId] else { return [:] }
        return WorkoutTagging.effectiveBands(answer, minutes: session.minutes)
            .reduce(into: [:]) { $0[$1.key] = WorkoutTagging.recoveryDays($1.key, after: $1.value) }
    }
}
