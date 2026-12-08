import Foundation

/// Sleep that Health measured (a watch, a ring, the phone), by local day.
/// Written when the check-in reads Health; read by readiness and the gym
/// advisor, which trust it more than a guess.
enum MeasuredSleepStore {
    private static let key = "sleep.measured"

    static func all() -> [String: Double] {
        UserDefaults.standard.dictionary(forKey: key) as? [String: Double] ?? [:]
    }

    static func save(_ hours: Double, on date: Date = .now, calendar: Calendar = .current) {
        guard hours > 0, hours < 16 else { return }
        var values = all()
        values[DayKey.of(date, calendar: calendar)] = hours
        // Keep four months: the twin's longer patterns read one source, not
        // measured nights for the last weeks and typed ones before.
        if values.count > 120 {
            for old in values.keys.sorted().prefix(values.count - 120) { values.removeValue(forKey: old) }
        }
        UserDefaults.standard.set(values, forKey: key)
        // The twin's sleep widget says where the numbers come from.
        UserDefaults.standard.set(true, forKey: "sleep.fromHealth")
    }

    /// The nights Apple Health already has (the last four weeks), read once a
    /// day: the twin knows the athlete's usual sleep on day one instead of
    /// after a week of check-ins (first-two-weeks plan). Nothing is asked for.
    static func backfill(now: Date = .now, calendar: Calendar = .current) async {
        let today = DayKey.of(now, calendar: calendar)
        guard UserDefaults.standard.string(forKey: "sleep.backfilledDay") != today else { return }
        let known = all()
        // Finished nights only: tonight's (this morning's) may still be going or
        // not synced yet — the check-in reads it.
        let first = calendar.date(byAdding: .day, value: -27, to: calendar.startOfDay(for: now)) ?? now
        let health = ((try? await HealthKitManager.shared.healthNights(from: first, to: now, calendar: calendar)) ?? [])
            .filter { $0.morning < calendar.startOfDay(for: now) && $0.morning >= first }
        let nights = health.map { TwinPoint(date: $0.morning, value: $0.asleepHours) }
        // Nothing back (no permission yet, no watch): try again next open.
        guard !nights.isEmpty else { return }
        UserDefaults.standard.set(today, forKey: "sleep.backfilledDay")
        // When each night started (the twin's bedtime line, research G), and steps per finished day (I).
        var beds = bedtimes()
        for night in health where night.asleepHours >= 3 {
            // A real night: falling asleep between 18:00 and 06:00 (a long afternoon nap is no bedtime).
            let minutes = night.fellAsleep.timeIntervalSince(calendar.startOfDay(for: night.morning)) / 60
            if minutes >= -360, minutes <= 360 { beds[DayKey.of(night.morning, calendar: calendar)] = minutes }
        }
        UserDefaults.standard.set(trimmed(beds), forKey: bedtimeKey)
        if let series = try? await HealthKitManager.shared.dailySeries(.steps, days: 56, calendar: calendar) {
            var steps = UserDefaults.standard.dictionary(forKey: stepsKey) as? [String: Double] ?? [:]
            for day in series.days where day.date < calendar.startOfDay(for: now) { steps[DayKey.of(day.date, calendar: calendar)] = day.value.rounded() }
            UserDefaults.standard.set(trimmed(steps), forKey: stepsKey)
        }
        // Health's own nights win (one definition of a night since 2026-12-02: naps never add hours).
        for night in nights where known[DayKey.of(night.date, calendar: calendar)] != night.value {
            save(night.value, on: night.date, calendar: calendar)
        }
    }

    /// Nights from the Google Health API (Fitbit, Pixel Watch), only where Apple Health has none for that morning:
    /// finished nights, the same 18:00–06:00 bedtime rule. Health's own nights still win on its next read.
    static func merge(google nights: [GoogleHealth.Night], now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)
        let known = all()
        var beds = bedtimes()
        var added = false
        for night in nights where night.morning < today {
            let day = DayKey.of(night.morning, calendar: calendar)
            guard known[day] == nil else { continue }
            save(night.asleepHours, on: night.morning, calendar: calendar)
            added = true
            let minutes = night.fellAsleep.timeIntervalSince(night.morning) / 60
            if night.asleepHours >= 3, minutes >= -360, minutes <= 360, beds[day] == nil { beds[day] = minutes }
        }
        // Last night (this morning) too, so the check-in and the plan see it like a watch night.
        if let last = nights.first(where: { $0.morning == today }), known[DayKey.of(today, calendar: calendar)] == nil {
            save(last.asleepHours, on: today, calendar: calendar)
            added = true
        }
        if added { UserDefaults.standard.set(trimmed(beds), forKey: bedtimeKey) }
    }

    private static let bedtimeKey = "sleep.bedtime"
    private static let stepsKey = "health.steps.daily"

    /// When the athlete fell asleep, by morning: minutes from that morning's midnight (negative = the evening before).
    static func bedtimes() -> [String: Double] { UserDefaults.standard.dictionary(forKey: bedtimeKey) as? [String: Double] ?? [:] }
    /// Steps per finished day from Health (never training load; the twin's active-days line only).
    static func steps() -> [String: Double] { UserDefaults.standard.dictionary(forKey: stepsKey) as? [String: Double] ?? [:] }

    private static func trimmed(_ values: [String: Double]) -> [String: Double] {
        guard values.count > 120 else { return values }
        return Dictionary(uniqueKeysWithValues: values.sorted { $0.key < $1.key }.suffix(120).map { ($0.key, $0.value) })
    }

    /// Last night and the average of the last three measured nights.
    static func recent(now: Date = .now, calendar: Calendar = .current) -> MeasuredSleep? {
        let values = all()
        guard !values.isEmpty else { return nil }
        let today = calendar.startOfDay(for: now)
        let lastNight = values[DayKey.of(today, calendar: calendar)]
        var nights: [Double] = []
        for back in 0..<3 {
            guard let day = calendar.date(byAdding: .day, value: -back, to: today), let hours = values[DayKey.of(day, calendar: calendar)] else { continue }
            nights.append(hours)
        }
        let average = nights.count >= 2 ? nights.reduce(0, +) / Double(nights.count) : nil
        guard lastNight != nil || average != nil else { return nil }
        return MeasuredSleep(lastNight: lastNight, average: average)
    }
}

/// What the athlete picked on the gym sheet, for one day: the focus (or
/// "you pick") and the length. The athlete's choice always wins; the advisor
/// only fills in what they left to ATHLE.
enum GymChoiceStore {
    private static let key = "gym.choice"
    private static let lengthKey = "gym.lastLength"

    struct Choice: Equatable {
        var focus: GymFocus
        var length: GymLength?
    }

    static func choice(on date: Date, calendar: Calendar = .current) -> Choice? {
        guard let raw = UserDefaults.standard.string(forKey: key) else { return nil }
        let parts = raw.split(separator: "|").map(String.init)
        guard parts.count >= 2, parts[0] == DayKey.of(date, calendar: calendar), let focus = GymFocus(rawValue: parts[1]) else { return nil }
        let length = parts.count >= 3 ? Int(parts[2]).flatMap(GymLength.init(rawValue:)) : nil
        return Choice(focus: focus, length: length)
    }

    static func save(_ choice: Choice, on date: Date = .now, calendar: Calendar = .current) {
        var raw = "\(DayKey.of(date, calendar: calendar))|\(choice.focus.rawValue)"
        if let length = choice.length {
            raw += "|\(length.rawValue)"
            UserDefaults.standard.set(length.rawValue, forKey: lengthKey)
        }
        UserDefaults.standard.set(raw, forKey: key)
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
    }

    /// The length the athlete picked last time (nil: never picked).
    static var lastLength: GymLength? {
        let raw = UserDefaults.standard.integer(forKey: lengthKey)
        return raw == 0 ? nil : GymLength(rawValue: raw)
    }

    /// For the session cache.
    static func fingerprint(on date: Date, calendar: Calendar = .current) -> String {
        guard let choice = choice(on: date, calendar: calendar) else { return "auto" }
        return "\(choice.focus.rawValue)\(choice.length?.rawValue ?? 0)"
    }
}

/// The athlete's own history, as the gym advisor reads it: when each region
/// last lifted, what stalled, what the last sessions' accessories were.
@MainActor
enum GymHistoryBuilder {
    private static var cache: (key: String, history: GymHistory)?

    static func history(_ athlete: Athlete, catalogue: Catalogue, now: Date = .now, calendar: Calendar = .current) -> GymHistory {
        let today = calendar.startOfDay(for: now)
        let pushUps = PushUpStore.load()
        // Today's own sessions count: a session finished this morning makes that region "trained today".
        let key = "\(DayKey.of(now, calendar: calendar))|\(athlete.checkIns.count)|\(athlete.sessions.count)|\(athlete.sessions.reduce(0) { $0 + $1.sets.count })|\(catalogue.itemsBySlug.count)|\(MeasuredSleepStore.all().count)|\(HealthWorkoutInbox.revision)|\(AthleteContextStore.revision)"
            // "Not right?" on the legs line takes the twin's leg rest out at once.
            + "|\(AcademyStore.load().knowledgeHidden?["body.legs"] == nil)"
            // A finished workout only sets its effort: it decides whether the last leg day was hard.
            + "|\(athlete.sessions.reduce(0) { $0 + ($1.sessionRPE ?? 0) })"
            // Push-ups counted on the Workout tab (a big day holds the upper body).
            + "|\(pushUps.days.count)|\(pushUps.total)"
        if let cache, cache.key == key { return cache.history }
        let twoWeeks = calendar.date(byAdding: .day, value: -14, to: today) ?? today.addingTimeInterval(-14 * 86_400)
        let sixWeeks = calendar.date(byAdding: .day, value: -42, to: today) ?? today.addingTimeInterval(-42 * 86_400)
        var daysSince: [GymRegion: Int] = [:]
        var weekCount: [GymRegion: Int] = [:]
        // Best estimated strength per lift, per session, oldest first.
        var bests: [String: [Double]] = [:]
        var regionOf: [String: GymRegion] = [:]
        // The days a region wants after its newest session: set by a Health
        // workout the athlete rated, the usual rule after a logged one.
        var recoveryOverride: [GymRegion: Int] = [:]
        // Whether the newest leg session was a hard one (effort 7+).
        var lastLegsHard = false
        // The newest hard run, ride or game from Health.
        var legCardio: LegCardio?
        let sessions = athlete.sessions.filter { $0.startedAt >= sixWeeks }.sorted { $0.startedAt < $1.startedAt }
        for session in sessions {
            let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: session.startedAt), to: today).day ?? 99
            // A day earlier in the week is planned with what happened up to it, never after it.
            guard days >= 0 else { continue }
            var regions: Set<GymRegion> = []
            var perLift: [String: Double] = [:]
            for set in session.sets {
                guard let item = catalogue.item(set.itemSlug) else { continue }
                let p = item.planProfile
                let strength = p.role == "primary" || p.role == "secondary"
                if strength, p.isLower { regions.insert(.lower) }
                if strength, p.isUpper, !p.isLower { regions.insert(.upper) }
                if p.role == "trunk" { regions.insert(.core) }
                guard strength, set.setIndex >= 0 else { continue }
                let reps = Double(set.reps ?? 0)
                let value = (set.weightKg ?? 0) > 0 ? (set.weightKg ?? 0) * (1 + reps / 30) : reps
                guard value > 0 else { continue }
                perLift[set.itemSlug] = max(perLift[set.itemSlug] ?? 0, value)
                regionOf[set.itemSlug] = p.isLower ? .lower : .upper
            }
            for (slug, value) in perLift { bests[slug, default: []].append(value) }
            // A workout from Health: the regions the athlete said it trained.
            var rated = HealthWorkoutInbox.regions(of: session)
            // A run, ride or game is leg *load*, not leg strength (owner, 2026-12-01): it holds heavy legs
            // for a day or two but never makes leg day less due. Legs the athlete ticked stay a leg session.
            if HealthWorkoutInbox.isLegCardio(session) {
                let measured = HealthWorkoutInbox.legCardio(session, daysAgo: days, rated: rated[.lower])
                rated[.lower] = nil
                // The one that holds the legs longest (the newer on a tie).
                if let measured, measured.daysLeft >= (legCardio?.daysLeft ?? 0) { legCardio = measured }
            }
            regions.formUnion(rated.keys)
            for region in regions { recoveryOverride[region] = rated[region] }
            if regions.contains(.lower) {
                let band = HealthWorkoutInbox.answer(for: session).flatMap { WorkoutTagging.effectiveBands($0, minutes: session.minutes)[.lower] }
                lastLegsHard = band.map { $0 == .veryHard } ?? ((session.sessionRPE ?? 0) >= 7)
            }
            guard session.startedAt >= twoWeeks else { continue }
            for region in regions {
                daysSince[region] = min(daysSince[region] ?? 99, days)
                if days <= 7 { weekCount[region, default: 0] += 1 }
            }
        }
        // Workouts the athlete told ATHLE about ("bench, rows and pull-ups yesterday").
        // A told workout is also a logged session (`HealthWorkoutInbox.logTold`): counted once.
        for (region, days) in AthleteContext.regionDays(AthleteContextStore.all, now: now, calendar: calendar) {
            guard daysSince[region] != days else { continue }
            daysSince[region] = min(daysSince[region] ?? 99, days)
            if days <= 7 { weekCount[region, default: 0] += 1 }
        }
        // The twin (T10): when this athlete's legs usually need longer than
        // the planner's 3 days after their hardest sessions, a hard leg
        // session gets that time. Only ever longer, never shorter.
        var legsUsual: Int?
        var legsTwin: Int?
        if lastLegsHard, let legDays = TwinKnowledgeStore.legRecoveryDays(athlete, now: now, calendar: calendar) {
            let usual = recoveryOverride[.lower] ?? GymRegion.lower.recoveryDays
            recoveryOverride[.lower] = max(usual, legDays)
            if legDays > usual { (legsUsual, legsTwin) = (usual, legDays) }
        }
        // Stalled: four or more sessions of a lift, and the last three never beat the best before them.
        var stalled: Set<String> = []
        for (slug, values) in bests where values.count >= 4 {
            let before = values.dropLast(3).max() ?? 0
            let recent = values.suffix(3).max() ?? 0
            if recent <= before { stalled.insert(slug) }
        }
        let lastTwo = athlete.sessions.filter { $0.startedAt < now }.sorted { $0.startedAt > $1.startedAt }.prefix(2)
        let recentSlugs = Set(lastTwo.flatMap { $0.sets.map(\.itemSlug) })
        var lastAccessories: [GymFocus: Set<String>] = [:]
        for focus in GymFocus.choices { lastAccessories[focus] = recentSlugs }
        let sleep = MeasuredSleepStore.recent(now: now, calendar: calendar)
        var history = GymHistory(daysSince: daysSince, weekCount: weekCount, stalledAnchors: stalled,
                                 stalledRegions: Set(stalled.compactMap { regionOf[$0] }), lastAccessories: lastAccessories,
                                 measuredSleepHours: sleep?.lastNight, measuredSleepAverage: sleep?.average,
                                 recoveryOverride: recoveryOverride.compactMapValues { $0 })
        history.legsUsualDays = legsUsual
        history.legsTwinDays = legsTwin
        history.legCardio = legCardio
        // The week so far (`WeekBalance`): pushing vs pulling and working sets per muscle group, over the
        // last 7 days with today. Logged sets, a Health strength workout's sets, and push-ups.
        var sides = WeekBalance.Sides()
        var weekSets: [(daysAgo: Int, muscles: [String: Double])] = []
        // Push-ups logged in a workout are its sets here; the counter adds only the taps on top.
        let inCounter = PushUpStore.workoutSets()
        var workoutReps: [String: Int] = [:]
        for session in sessions {
            let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: session.startedAt), to: today).day ?? 99
            guard days >= 0, days <= 6, session.startedAt <= now else { continue }
            if HealthWorkoutInbox.isImported(session), !HealthWorkoutInbox.isTold(session) {
                // Strength from Health counts by what the athlete said it trained; a run or a game is leg load, not sets.
                guard WorkoutTagging.kind(ofActivity: HealthWorkoutInbox.activity(of: session)) == .strength else { continue }
                weekSets += HealthWorkoutInbox.bodyMapSets(session, catalogue: catalogue).map { (daysAgo: days, muscles: $0.muscles) }
                continue
            }
            var counted = 0
            for set in session.sets where set.setIndex >= 0 {
                if let entry = inCounter[set.clientId], let day = entry.split(separator: "|").first,
                   let reps = entry.split(separator: "|").last.flatMap({ Int($0) }) {
                    workoutReps[String(day), default: 0] += reps
                }
                guard let item = catalogue.item(set.itemSlug) else { continue }
                let profile = item.planProfile
                guard WeekBalance.countsAsWorkSet(profile) else { continue }
                weekSets.append((daysAgo: days, muscles: item.muscles))
                counted += 1
                switch WeekBalance.side(profile) {
                case .push: sides.push += 1
                case .pull: sides.pull += 1
                case nil: break
                }
            }
            // A workout told to ATHLE without named exercises: what it said it trained.
            if counted == 0, HealthWorkoutInbox.isTold(session) {
                weekSets += HealthWorkoutInbox.bodyMapSets(session, catalogue: catalogue).map { (daysAgo: days, muscles: $0.muscles) }
            }
        }
        // Counter taps are pushing sets (one per ten) but not toward the set ceiling: a day under 100 changes
        // nothing (`PushUpLoad`), and a big day already rests the upper body there.
        var taps = pushUps
        for (day, reps) in workoutReps { taps.remove(reps, on: day) }
        for day in WeekBalance.pushUpWeek(taps, today: now, calendar: calendar) {
            sides.push += day.sets
            sides.pushUps += day.sets
        }
        history.sides = sides
        history.groupSets = WeekBalance.groupSets(weekSets)
        // A big push-up day is an upper-body session: only ever more rest (owner, 2026-12-01).
        if let push = PushUpLoad.exposure(pushUps, today: now, calendar: calendar) {
            history.gymUpperDaysSince = history.daysSince[.upper]
            history.gymUpperRecovery = history.recoveryDays(.upper)
            let merged = PushUpLoad.merge(daysSince: history.daysSince[.upper], recovery: history.recoveryDays(.upper), with: push)
            if push.daysAgo < (history.daysSince[.upper] ?? 99) { history.pushUps = push }
            history.daysSince[.upper] = merged.daysSince
            history.recoveryOverride[.upper] = merged.recovery
        }
        cache = (key, history)
        return history
    }

    /// Today's gym request: the athlete's pick when they made one, the
    /// advisor's otherwise.
    static func request(_ athlete: Athlete, day: TrainingDay, catalogue: Catalogue, calendar: Calendar = .current) -> (GymRequest, GymAdvice) {
        let history = self.history(athlete, catalogue: catalogue, now: calendar.isDateInToday(day.date) ? .now : day.date, calendar: calendar)
        let advice = GymAdvisor.advise(day: day, history: history)
        let choice = GymChoiceStore.choice(on: day.date, calendar: calendar)
        let focus = choice.map { $0.focus == .auto ? advice.focus : $0.focus } ?? advice.focus
        let length = choice?.length ?? GymChoiceStore.lastLength ?? advice.length
        let note: String? = focus == advice.focus ? advice.reason : nil
        let request = GymRequest(focus: focus, length: length,
                                 anchorSeed: "\(athlete.id)|\(GymRequest.block(for: day.date))",
                                 stalledAnchors: history.stalledAnchors,
                                 lastAccessories: history.lastAccessories[focus] ?? [], note: note)
        return (request, advice)
    }
}
