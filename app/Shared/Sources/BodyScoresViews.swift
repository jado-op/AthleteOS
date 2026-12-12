import SwiftUI

// The owner's notebook (2026-12-08): Recovery %, Strain and muscle readiness on the twin's body and on Home's
// second screen, each with the dotted glass bar. The scores are worked out in `BodyScores` (Foundation, harness);
// this file gathers the athlete's data once and draws the bar.

/// Today's three scores and last night's sleep, gathered once from the stores (Home and the Twin read the same).
struct BodyToday: Equatable {
    var sleepLast: Double?
    var sleepUsual: Double?
    var recovery: BodyScores.Recovery?
    var strain: BodyScores.Strain
    var muscles: [BodyScores.Muscle]

    static let empty = BodyToday(sleepLast: nil, sleepUsual: nil, recovery: nil, strain: BodyScores.strain([]), muscles: [])
}

enum BodyScoresStore {
    /// `history` is the gym planner's own (`GymHistoryBuilder`), nil until the catalogue has loaded.
    @MainActor
    static func today(_ athlete: Athlete, history: GymHistory?, now: Date = .now, calendar: Calendar = .current) -> BodyToday {
        let sleep = sleepNights(athlete, now: now, calendar: calendar)
        let todayKey = DayKey.of(now, calendar: calendar)
        let last = sleep[todayKey]
        let usual = TwinBand.sleep(sleep.filter { $0.key < todayKey }.sorted { $0.key < $1.key }.map(\.value))?.usual

        let morning = HeartStore.morning(now: now, calendar: calendar)
        var input = BodyScores.RecoveryInput()
        input.hrvRecent = morning.variabilityRecent
        input.hrvUsual = morning.variabilityUsual
        // Resting heart only from the latest two mornings (the same rule the check-in note reads).
        input.restingLatest = morning.usual == nil ? nil : morning.lastTwo.last
        input.restingUsual = morning.usual
        input.sleepLast = last
        input.sleepUsual = usual
        input.checkInZ = athlete.checkIns.first { calendar.isDate($0.date, inSameDayAs: now) }?.readinessZ
        input.breathingRaised = morning.breathingRaised
        input.temperatureRaised = morning.temperatureRaised
        var recovery = BodyScores.recovery(input)
        // Sick or concussed: the body is busy getting well, whatever the watch says.
        let status = DayStatusStore.status()
        if status == .sick || status == .concussion, var r = recovery, r.percent > 33 {
            r.percent = 33
            r.band = .low
            r.parts.insert(.init(name: status == .sick ? "You're ill" : "Head injury", value: "rest first", pull: -1), at: 0)
            recovery = r
        }

        var efforts: [BodyScores.Effort] = athlete.sessions
            .filter { calendar.isDate($0.startedAt, inSameDayAs: now) && ($0.endedAt != nil || !$0.sets.isEmpty) }
            .map { BodyScores.Effort(minutes: $0.minutes, rpe: $0.sessionRPE, name: SessionKinds.kind(of: $0.clientId) == .mobility ? "Mobility" : "Workout") }
        if let practice = PracticeLogStore.log(on: todayKey, sportSlug: athlete.activeSport?.sportSlug), practice.went != 0 || practice.minutes != nil {
            let minutes = practice.minutes ?? PracticeSchedule.time(on: now, calendar: calendar).map { $0.end - $0.start }.flatMap { $0 > 0 ? $0 : nil }
            if let minutes {
                efforts.append(.init(minutes: minutes, rpe: practice.rpe ?? (practice.hard > 0 ? practice.hard * 2 : nil), name: "Practice"))
            }
        }
        let games = HealthWorkoutInbox.gameWorkouts
        for game in athlete.competitions where calendar.isDate(game.date, inSameDayAs: now) {
            if let measured = games[game.id], measured.count >= 2, measured[0] > 0 {
                efforts.append(.init(minutes: measured[0], rpe: measured[1] > 0 ? measured[1] : nil, name: "Game"))
            }
        }

        var tired: Set<GymRegion> = []
        for (region, level) in AthleteContextStore.signals(on: now).fatigue where level >= 2 { tired.insert(region) }
        let muscles = history.map { BodyScores.muscles($0, tired: tired) } ?? []
        return BodyToday(sleepLast: last, sleepUsual: usual, recovery: recovery, strain: BodyScores.strain(efforts), muscles: muscles)
    }

    /// Hours asleep by morning: the check-in's answer, a measured night over it (measured counts for more).
    private static func sleepNights(_ athlete: Athlete, now: Date, calendar: Calendar) -> [String: Double] {
        var nights: [String: Double] = [:]
        let since = calendar.date(byAdding: .day, value: -40, to: now) ?? now
        for checkIn in athlete.checkIns where checkIn.date >= since {
            if let hours = checkIn.sleepHours, hours > 0 { nights[DayKey.of(checkIn.date, calendar: calendar)] = hours }
        }
        let first = DayKey.of(since, calendar: calendar)
        for (day, hours) in MeasuredSleepStore.all() where day >= first && hours > 0 { nights[day] = hours }
        return nights
    }
}

// MARK: - The dotted glass bar

/// The owner's progress display: dots are checkpoints (one per tenth), and the part reached sits under a liquid-glass
/// bubble like a highlighter — the dots inside it lit, the ones ahead still open rings. It fills once when its value
/// arrives (data arriving is a reason to move); Reduce Motion shows it filled at once.
struct DotProgressBar: View {
    /// 0…1.
    var value: Double
    var dots: Int = 10
    /// Height of the bar; the dots scale with it.
    var height: CGFloat = 14
    /// A lit point (a spark), only where the engine says something matters.
    var lit = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Double = 0

    private var reached: Int { BodyScores.dots(shown, of: dots) }

    var body: some View {
        GeometryReader { proxy in
            let pitch = (proxy.size.width - height) / CGFloat(max(dots - 1, 1))
            let dot = max(3, height * 0.32)
            let cover = reached == 0 ? 0 : min(proxy.size.width, CGFloat(reached - 1) * pitch + height)
            ZStack(alignment: .leading) {
                // The track: faint, so the bar reads as a place with room left.
                Capsule().fill(AppTheme.ink.opacity(0.06))
                // The glass bubble over what's reached.
                if cover > 0 {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.12)],
                                                               startPoint: .top, endPoint: .bottom)))
                        .overlay(Capsule().strokeBorder(LinearGradient(colors: [Color.white.opacity(0.95), Color.white.opacity(0.25)],
                                                                       startPoint: .top, endPoint: .bottom), lineWidth: 0.75))
                        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1.5)
                        .frame(width: cover)
                }
                ForEach(0..<dots, id: \.self) { index in
                    let on = index < reached
                    Group {
                        if on {
                            Circle().fill(lit && index == reached - 1 ? AppTheme.spark : AppTheme.ink.opacity(0.85))
                        } else {
                            Circle().strokeBorder(AppTheme.ink.opacity(0.3), lineWidth: 1)
                        }
                    }
                    .frame(width: dot, height: dot)
                    .position(x: height / 2 + CGFloat(index) * pitch, y: proxy.size.height / 2)
                }
            }
        }
        .frame(height: height)
        .onAppear { fill(to: value) }
        .onChange(of: value) { _, new in fill(to: new) }
        .accessibilityElement()
        .accessibilityLabel(tr("\(BodyScores.dots(value, of: dots)) of \(dots)"))
    }

    private func fill(to target: Double) {
        let clamped = min(max(target, 0), 1)
        if reduceMotion { shown = clamped } else { withAnimation(.easeOut(duration: 0.7)) { shown = clamped } }
    }
}

/// A muscle readiness score as the owner drew it: a small square with the number (1 ready … 4 most tired).
struct MuscleScoreBox: View {
    let score: Int

    var body: some View {
        Text("\(score)")
            .font(.footnote.weight(.semibold).monospacedDigit())
            .foregroundStyle(AppTheme.ink)
            .frame(width: 22, height: 22)
            .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(AppTheme.ink.opacity(score >= 3 ? 0.18 : 0.08)))
            .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(AppTheme.ink.opacity(0.45), lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// The detail of a score: what it was read from, each part's pull, and what the number means.
struct BodyScoreDetail: View {
    enum Kind: Hashable { case recovery, strain, muscles }
    let kind: Kind
    let today: BodyToday
    /// One level further: the chart this score sits on (resting heart and HRV, training this week, the legs).
    var moreTitle: String? = nil
    var onMore: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.section) {
                ScreenTitle(title)
                header
                switch kind {
                case .recovery: recoveryParts
                case .strain: strainParts
                case .muscles: muscleRows
                }
                Text(explanation)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                if let moreTitle, let onMore {
                    Button(action: onMore) {
                        HStack {
                            Text(moreTitle).font(.body).foregroundStyle(AppTheme.ink)
                            Spacer(minLength: Space.s)
                            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(AppTheme.secondaryText)
                        }
                        .padding(Layout.tile)
                        .frame(minHeight: Layout.barButton)
                        .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    }
                    .buttonStyle(.pressable)
                }
            }
            .padding(.horizontal, Layout.page)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xxxl)
        }
        .scrollIndicators(.hidden)
        .appScreen()
        .navigationTitle("")
        .navigationBarTitleDisplayModeInline()
        .toolbar(.visible, for: .navigationBar)
    }

    private var title: String {
        switch kind {
        case .recovery: "Recovery"
        case .strain: "Strain today"
        case .muscles: "Muscle readiness"
        }
    }

    @ViewBuilder
    private var header: some View {
        switch kind {
        case .recovery:
            if let recovery = today.recovery {
                VStack(alignment: .leading, spacing: Space.s) {
                    BigFigure("\(recovery.percent)", unit: "%")
                    Text(recovery.band.word).font(.title3).foregroundStyle(AppTheme.ink)
                    DotProgressBar(value: Double(recovery.percent) / 100, height: 18)
                }
            } else {
                Text("Check in this morning, or wear a watch to bed, and your twin reads your recovery.")
                    .font(.title3)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .strain:
            VStack(alignment: .leading, spacing: Space.s) {
                BigFigure(today.strain.text, unit: "of 10")
                Text(today.strain.word).font(.title3).foregroundStyle(AppTheme.ink)
                DotProgressBar(value: today.strain.value / 10, height: 18)
            }
        case .muscles:
            Text("1 is ready for hard work, 4 is just trained hard.")
                .font(.title3)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var recoveryParts: some View {
        if let recovery = today.recovery {
            VStack(alignment: .leading, spacing: Space.s) {
                Text("Read from").font(.headline).foregroundStyle(AppTheme.ink)
                ForEach(recovery.parts, id: \.self) { part in
                    partRow(part.name, part.value, note: part.pull <= -0.15 ? "pulls it down" : part.pull >= 0.15 ? "lifts it" : "as usual")
                }
            }
        }
    }

    @ViewBuilder
    private var strainParts: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text("Today").font(.headline).foregroundStyle(AppTheme.ink)
            if today.strain.parts.isEmpty {
                Text("Nothing logged yet today. A rest day reads 0, and that's fine.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            ForEach(Array(today.strain.parts.enumerated()), id: \.offset) { _, part in
                partRow(part.name, tr("\(part.minutes) min"), note: part.rpe.map { tr("effort \($0) of 10") } ?? "effort not rated")
            }
        }
    }

    private var muscleRows: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            ForEach(today.muscles) { muscle in
                HStack(spacing: Space.s) {
                    MuscleScoreBox(score: muscle.score)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text("\(muscle.label) · \(muscle.word)").font(.body).foregroundStyle(AppTheme.ink)
                        Text(muscle.reason).font(.footnote).foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer(minLength: 0)
                }
                .padding(Layout.tile)
                .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func partRow(_ name: String, _ value: String, note: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(name).font(.body).foregroundStyle(AppTheme.ink)
                Text(value).font(.footnote.monospacedDigit()).foregroundStyle(AppTheme.secondaryText)
            }
            Spacer(minLength: Space.s)
            Text(note).font(.footnote).foregroundStyle(AppTheme.secondaryText)
        }
        .padding(Layout.tile)
        .background(AppTheme.tile, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var explanation: String {
        switch kind {
        case .recovery:
            return "Your recovery compares this morning with your own usual: heart rate variability, resting heart, last night's sleep "
                + "and your check-in. 67 % and up is recovered, 34–66 % moderate, 33 % and under low. It describes your body; "
                + "your plan still decides from everything ATHLE knows, and pain always goes its own way."
        case .strain:
            return "Strain adds up minutes × effort for everything you did today — workouts, practice, games — on a curve where each "
                + tr("extra hour counts a bit less. Minutes nobody rated count as moderate (\(BodyScores.unratedEffort) of 10). ")
                + "It's not a target: rest days are part of training."
        case .muscles:
            return "Each region gets the rest your gym plan gives it after hard work (legs about three days, upper body two, core "
                + "a day), longer after a hard run or game on the legs, or when you said they're tired."
        }
    }
}

// MARK: - The twin's widgets

/// Under the body (owner's notebook): widgets with the important data on how the body changes — Sleep (wide), HRV,
/// Strength, and Improvements (wide), which rotates through the biggest changes (the owner's one loop; Reduce Motion
/// and VoiceOver hold it still). Each opens its one home one level down; none repeats a number the body shows.
struct TwinBodyWidgets: View {
    /// The last nights, oldest first (the Sleep reading's series).
    let sleep: [TwinPoint]
    let sleepUsual: Double?
    /// HRV per morning, one device, oldest first.
    let hrv: [TwinPoint]
    let hrvUsual: Double?
    /// The lift that moved most, with its name.
    let strength: (name: String, trend: LiftTrend)?
    let changes: [TwinChange]
    let onSleep: () -> Void
    let onHRV: () -> Void
    let onStrength: () -> Void
    let onChange: (TwinChange.Area) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var tick = 0

    /// The biggest changes, without the lift the Strength widget already shows.
    private var improvements: [TwinChange] {
        Array(changes.filter { change in strength.map { change.name != $0.name } ?? true }.sorted { $0.size > $1.size }.prefix(5))
    }

    var body: some View {
        VStack(spacing: Space.s) {
            HStack(spacing: Space.s) {
                sleepWidget.frame(maxWidth: .infinity)
                hrvWidget.frame(width: 128)
            }
            .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Space.s) {
                strengthWidget.frame(width: 128)
                improvementsWidget.frame(maxWidth: .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .task(id: reduceMotion || voiceOver) {
            guard !reduceMotion, !voiceOver else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.6)) { tick += 1 }
            }
        }
    }

    private var lastWeek: [TwinPoint] { Array(sleep.suffix(7)) }

    private var sleepWidget: some View {
        let week = lastWeek
        let average = week.isEmpty ? nil : week.map(\.value).reduce(0, +) / Double(week.count)
        return widget(title: "Sleep · 7 nights", action: onSleep) {
            Text(average.map(BodyScores.hours) ?? "–")
                .font(.system(size: 24, weight: .light)).monospacedDigit()
                .foregroundStyle(AppTheme.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(sleepUsual.map { tr("a night · usual \(BodyScores.hours($0))") } ?? (week.isEmpty ? "No nights yet" : "a night"))
                .font(.caption).foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1).minimumScaleFactor(0.8)
            if week.count > 1 { TwinSparkline(points: week, tone: AppTheme.ink).frame(height: 22) }
        }
        .accessibilityLabel(tr("Sleep, last 7 nights: \(average.map(BodyScores.hours) ?? "none") a night"))
    }

    private var hrvWidget: some View {
        let recent = Array(hrv.suffix(14))
        return widget(title: "HRV", action: onHRV) {
            Text(recent.last.map { "\(Int($0.value.rounded()))" } ?? "–")
                .font(.system(size: 24, weight: .light)).monospacedDigit()
                .foregroundStyle(AppTheme.ink)
            Text(hrvUsual.map { tr("ms · usual \(Int($0.rounded()))") } ?? (recent.isEmpty ? "Needs a watch" : "ms"))
                .font(.caption).foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1).minimumScaleFactor(0.8)
            if recent.count > 1 { TwinSparkline(points: recent, tone: AppTheme.ink).frame(height: 22) }
        }
        .accessibilityLabel(tr("Heart rate variability: \(recent.last.map { "\(Int($0.value.rounded())) milliseconds" } ?? "no data")"))
    }

    private var strengthWidget: some View {
        widget(title: "Strength", action: onStrength) {
            if let strength {
                Text(strength.trend.change >= 0 ? "+\(TwinChanges.value(strength.trend.change, "kg"))" : TwinChanges.value(strength.trend.change, "kg"))
                    .font(.system(size: 24, weight: .light)).monospacedDigit()
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(strength.name).font(.caption).foregroundStyle(AppTheme.secondaryText).lineLimit(2)
            } else {
                Text("–").font(.system(size: 24, weight: .light)).foregroundStyle(AppTheme.ink)
                Text("Log a lift twice to see it").font(.caption).foregroundStyle(AppTheme.secondaryText).lineLimit(2)
            }
        }
        .accessibilityLabel(strength.map { tr("Strength: \($0.name), \(TwinChanges.value($0.trend.change, "kg"))") } ?? "Strength: no lifts yet")
    }

    private var improvementsWidget: some View {
        let items = improvements
        let current = items.isEmpty ? nil : items[tick % items.count]
        return widget(title: "Improvements", action: { onChange(current?.area ?? .performing) }) {
            ZStack(alignment: .topLeading) {
                if items.isEmpty {
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text("Learning").font(.system(size: 20, weight: .light)).foregroundStyle(AppTheme.ink.opacity(0.6))
                        Text("Changes show after a few weeks").font(.caption).foregroundStyle(AppTheme.secondaryText)
                    }
                }
                ForEach(Array(items.enumerated()), id: \.element.id) { index, change in
                    let on = index == tick % items.count
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(change.change)
                            .font(.system(size: 24, weight: .light)).monospacedDigit()
                            .foregroundStyle(AppTheme.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Text(change.name).font(.caption).foregroundStyle(AppTheme.secondaryText).lineLimit(2)
                    }
                    .opacity(on ? 1 : 0)
                    .offset(y: on ? 0 : 6)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .topLeading)
            if items.count > 1 {
                HStack(spacing: Space.xxs) {
                    ForEach(0..<items.count, id: \.self) { index in
                        Circle().fill(AppTheme.ink.opacity(index == tick % items.count ? 0.85 : 0.25)).frame(width: 4, height: 4)
                    }
                }
                .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(current.map { tr("Improvements: \($0.name) \($0.change)") } ?? "Improvements: still learning")
    }

    private func widget<Content: View>(title: String, action: @escaping () -> Void, @ViewBuilder content: () -> Content) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(title).font(.footnote.weight(.medium)).foregroundStyle(AppTheme.secondaryText).lineLimit(1)
                content()
                Spacer(minLength: 0)
            }
            .padding(Layout.tile)
            .frame(maxWidth: .infinity, minHeight: 112, maxHeight: .infinity, alignment: .topLeading)
            .background(AppTheme.glass, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(AppTheme.glassEdge, lineWidth: 1))
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
    }
}
