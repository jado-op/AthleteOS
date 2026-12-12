import SwiftUI

/// What the athlete answered about practice on Home (`PracticeRoutine`).
@MainActor
enum PracticeAnswers {
    static let answeredKey = "schedule.practiceAsked"
    static let declinedKey = "schedule.routineDeclinedUntil"

    static func answered(_ day: String) -> Bool {
        (UserDefaults.standard.stringArray(forKey: answeredKey) ?? []).contains(day)
    }

    /// Went: a practice log (how it went stays "not said", 0); didn't go: no
    /// practice that day, so the calendar stops showing it from the schedule.
    static func save(_ answer: PracticeRoutine.Answer, on date: Date, sportSlug: String?, kind: String? = nil, calendar: Calendar = .current) {
        let day = DayKey.of(date, calendar: calendar)
        if let hard = answer.hard {
            if let sportSlug {
                // The kind it was on the schedule (on snow, dry land) goes on the log.
                var log = PracticeLog(day: day, sportSlug: sportSlug, types: [], hard: hard, went: 0, mood: 0,
                                      note: "Confirmed the next morning")
                log.kind = kind
                PracticeLogStore.save(log)
            }
        } else {
            PracticeOverride.set(false, on: day)
        }
        let kept = ((UserDefaults.standard.stringArray(forKey: answeredKey) ?? []) + [day]).suffix(30)
        UserDefaults.standard.set(Array(kept), forKey: answeredKey)
        NotificationCenter.default.post(name: WeeklyPlan.inputsChanged, object: nil)
    }

    static var routineDeclinedUntil: Date? {
        UserDefaults.standard.object(forKey: declinedKey) as? Date
    }

    /// "No": the same offer stays away for six weeks (P16).
    static func declineRoutine(now: Date = .now) {
        UserDefaults.standard.set(now.addingTimeInterval(Double(PracticeRoutine.declineDays) * 86_400), forKey: declinedKey)
    }
}

/// "Yesterday's practice?" — one tap, the next morning only (P17).
struct PracticeAskCard: View {
    let day: Date
    /// The sport's word, or the day's kind ("dry land"), for the title.
    var noun: String = "practice"
    let answer: (PracticeRoutine.Answer) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label(tr("Yesterday's \(noun)"), systemImage: "person.3")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text("It was on your schedule. How was it?")
                .font(.body)
                .foregroundStyle(AppTheme.ink)
            HStack(spacing: Space.xs) {
                ForEach(PracticeRoutine.Answer.allCases, id: \.self) { option in
                    Button { answer(option) } label: {
                        Text(option.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.secondary)
                }
            }
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface()
    }
}

/// "Practice on Tuesday and Thursday?" — offered from the logs, never assumed (P14).
struct RoutineOfferCard: View {
    let weekdays: Set<Int>
    let decide: (Bool) -> Void
    let adjust: () -> Void

    var body: some View {
        AuraCard(.body, focus: UnitPoint(x: 0.85, y: 0.2), radius: 180) {
            VStack(alignment: .leading, spacing: Space.s) {
                Headline([.icon("person.3.fill"), .strong(tr(" Practice on \(PracticeRoutine.names(weekdays))?")),
                          .soft(" You've logged it there most weeks.")], size: 24)
                Text("Say yes and your gym days plan around it.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                HStack(spacing: Space.xs) {
                    Button("Yes") { decide(true) }
                        .buttonStyle(.primary)
                    Button("Not quite") { adjust() }
                        .buttonStyle(.secondary)
                    Button("No") { decide(false) }
                        .buttonStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}


/// Morning reminders are off by default: offered once on Home, after a couple
/// of check-ins. Calm, one tap either way, never asked again.
struct ReminderOfferCard: View {
    static let answeredKey = "reminder.offerAnswered"
    let time: String
    let answer: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Label("Morning check-in", systemImage: "bell")
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
            Text("Want one reminder in the morning? Tap it and the check-in opens.")
                .font(.body)
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Space.xs) {
                // V9: the one action is the charcoal pill, the other glass.
                Button(tr("Yes, at \(time)")) { answer(true) }
                    .buttonStyle(.primary)
                Button("No thanks") { answer(false) }
                    .buttonStyle(.secondary)
            }
            Text("Change the time any time in Me → Reminders.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface()
    }
}
