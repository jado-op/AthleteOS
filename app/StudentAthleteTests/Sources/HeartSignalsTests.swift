import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Heart data the careful way: the athlete's own usual, two nights not one,
/// the athlete asked instead of guessed, never a diagnosis.
final class HeartSignalsTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // 2027-01-15 12:00 UTC

    private func nights(_ values: [Int: Double]) -> [HeartNight] {
        values.map { back, value in
            HeartNight(date: calendar.startOfDay(for: calendar.date(byAdding: .day, value: -back, to: now)!), value: value)
        }.sorted { $0.date < $1.date }
    }

    /// 28 usual nights at 52 bpm before the last two.
    private func usualPlus(_ recent: [Int: Double]) -> [HeartNight] {
        var values: [Int: Double] = [:]
        for back in 2...29 { values[back] = 52 }
        for (back, value) in recent { values[back] = value }
        return nights(values)
    }

    /// HRV at 60 for weeks, then 50 on the three days up to yesterday.
    private var lowVariability: [HeartNight] {
        var hrv: [Int: Double] = [:]
        for back in 4...31 { hrv[back] = 60 }
        for back in 1...3 { hrv[back] = 50 }
        return nights(hrv)
    }

    func testTwoRaisedNightsAreASignOneIsNot() {
        // Raised alone: quiet, but no "normal" guess either.
        let alone = HeartSignals.morning(restingHeartRate: usualPlus([1: 57, 0: 58]), variability: [], now: now, calendar: calendar)
        XCTAssertTrue(alone.raised)
        XCTAssertEqual(alone.usual, 52)
        XCTAssertNil(alone.note, "one sign is not enough to say anything (T8)")
        XCTAssertNil(HeartSignals.energyPrefill(alone), "raised: the athlete is asked, not guessed for")

        // Raised and variability low: two signs agree, the note shows.
        let two = HeartSignals.morning(restingHeartRate: usualPlus([1: 57, 0: 58]), variability: lowVariability, now: now, calendar: calendar)
        XCTAssertTrue(two.variabilityLow)
        XCTAssertTrue(two.note?.contains("58, usually 52") ?? false)
        XCTAssertFalse(two.note?.lowercased().contains("sick") ?? true, "never a diagnosis")

        let one = HeartSignals.morning(restingHeartRate: usualPlus([1: 52, 0: 60]), variability: [], now: now, calendar: calendar)
        XCTAssertFalse(one.raised)
        XCTAssertNil(one.note)
        XCTAssertEqual(HeartSignals.energyPrefill(one), 4)
    }

    func testSmallRiseIsNotASign() {
        // +2 bpm is under max(3 bpm, 5%).
        let morning = HeartSignals.morning(restingHeartRate: usualPlus([1: 54, 0: 54]), variability: [], now: now, calendar: calendar)
        XCTAssertFalse(morning.raised)
    }

    func testEarlyMorningUsesTheTwoDaysBefore() {
        // No value today yet: yesterday and the day before are the two nights.
        var values: [Int: Double] = [:]
        for back in 3...30 { values[back] = 52 }
        values[2] = 58
        values[1] = 58
        let morning = HeartSignals.morning(restingHeartRate: nights(values), variability: [], now: now, calendar: calendar)
        XCTAssertTrue(morning.raised)
    }

    func testNoUsualBeforeFourteenNights() {
        var values: [Int: Double] = [:]
        for back in 0...10 { values[back] = 52 }
        let morning = HeartSignals.morning(restingHeartRate: nights(values), variability: [], now: now, calendar: calendar)
        XCTAssertNil(morning.usual)
        XCTAssertNil(HeartSignals.energyPrefill(morning), "no usual, no guess (T1)")
    }

    func testLowVariabilityHoldsBackTheGuess() {
        let morning = HeartSignals.morning(restingHeartRate: usualPlus([1: 52, 0: 52]), variability: lowVariability, now: now, calendar: calendar)
        XCTAssertTrue(morning.variabilityLow)
        XCTAssertNil(HeartSignals.energyPrefill(morning))
    }

    func testTwinLineSaysTheUsualAndHowItMoved() {
        var values: [Int: Double] = [:]
        for back in 0...90 { values[back] = back > 56 ? 58 : 53 }
        let input = KnowledgeInput(base: TwinInput(now: now), restingHeart: nights(values))
        let line = TwinKnowledgeEngine.build(input, calendar: calendar).lines.first { $0.id == "body.heart" }
        XCTAssertEqual(line?.text, "Your usual resting heart rate is about 53 beats a minute. It has come down from about 58 two months ago — that often goes with getting fitter.")

        let few = KnowledgeInput(base: TwinInput(now: now), restingHeart: nights([1: 52, 2: 52]))
        let learning = TwinKnowledgeEngine.build(few, calendar: calendar).learning.first { $0.id == "body.heart" }
        XCTAssertEqual(learning?.progress, "2 of 14 nights from your watch so far")

        let none = TwinKnowledgeEngine.build(KnowledgeInput(base: TwinInput(now: now)), calendar: calendar)
        XCTAssertNil(none.learning.first { $0.id == "body.heart" }, "no watch: nothing to learn here")
    }

    func testNoRecentReadingNoGuess() {
        // Twenty nights two weeks ago, then the watch stayed in a drawer.
        var values: [Int: Double] = [:]
        for back in 14...34 { values[back] = 52 }
        let morning = HeartSignals.morning(restingHeartRate: nights(values), variability: [], now: now, calendar: calendar)
        XCTAssertNil(HeartSignals.energyPrefill(morning))
        XCTAssertFalse(morning.raised)
    }

    func testANewWatchIsNotAChangeOfHeart() {
        // Months on a ring reading 51; an Apple Watch reads 58 from two days ago.
        var all: [HeartNight] = []
        for back in 2...60 {
            all.append(HeartNight(date: calendar.startOfDay(for: calendar.date(byAdding: .day, value: -back, to: now)!), value: 51, source: "ring"))
        }
        for back in 0...1 {
            all.append(HeartNight(date: calendar.startOfDay(for: calendar.date(byAdding: .day, value: -back, to: now)!), value: 58, source: "watch"))
        }
        let morning = HeartSignals.morning(restingHeartRate: all, variability: [], now: now, calendar: calendar)
        XCTAssertFalse(morning.raised, "the ring still has most days this week, and the watch has no usual of its own yet")
        // A week later the watch is the device: it starts its own usual.
        let later = all + (2...8).map { back in
            HeartNight(date: calendar.startOfDay(for: calendar.date(byAdding: .day, value: -back, to: now)!), value: 58, source: "watch")
        }
        let switched = HeartSignals.morning(restingHeartRate: later.filter { !($0.source == "ring" && $0.date >= calendar.date(byAdding: .day, value: -8, to: now)!) },
                                            variability: [], now: now, calendar: calendar)
        XCTAssertNil(switched.usual, "a new device learns its own usual first")
        XCTAssertFalse(switched.raised)
    }

    // MARK: More body signs (owner, 2026-12-02, research D–F)

    /// 28 usual nights before the last two (dated by morning), then the last two as given.
    private func nightly(usual: Double, wobble: Double = 0, last: Double, before: Double) -> [HeartNight] {
        var values: [Int: Double] = [0: last, 1: before]
        for back in 2...29 { values[back] = usual + (back % 2 == 0 ? wobble : -wobble) }
        return nights(values)
    }

    func testBreathingAndTemperatureAreSignsButTemperatureNeverAlone() {
        let breathing = nightly(usual: 14, wobble: 0.3, last: 15.6, before: 15.5)
        let warm = nightly(usual: 35.0, wobble: 0.1, last: 35.7, before: 35.6)
        let both = HeartSignals.morning(restingHeartRate: [], variability: [], breathing: breathing, temperature: warm, now: now, calendar: calendar)
        XCTAssertTrue(both.breathingRaised)
        XCTAssertTrue(both.temperatureRaised)
        XCTAssertEqual(both.signs, 2)
        XCTAssertEqual(both.note, "Your watch saw your breathing rate higher and wrist temperature higher than your usual over the last few days. "
                       + "That often comes with hard training, short sleep, stress or a cold starting. How do you feel?")
        let warmOnly = HeartSignals.morning(restingHeartRate: [], variability: [], temperature: warm, now: now, calendar: calendar)
        XCTAssertEqual(warmOnly.signs, 0, "temperature alone changes nothing")
        XCTAssertNil(warmOnly.note, "temperature alone never makes the note")
        // One warm night is not a sign.
        let oneNight = HeartSignals.morning(restingHeartRate: [], variability: [], temperature: nightly(usual: 35.0, wobble: 0.1, last: 35.8, before: 35.0),
                                            now: now, calendar: calendar)
        XCTAssertFalse(oneNight.temperatureRaised)
        // Under the fixed floor of one breath a minute: no sign.
        XCTAssertFalse(HeartSignals.morning(restingHeartRate: [], variability: [], breathing: nightly(usual: 14, wobble: 0.3, last: 14.8, before: 14.9),
                                            now: now, calendar: calendar).breathingRaised)
    }

    func testRollingVariabilityIsAnExtraWayToTheSameSign() {
        // A whole week about 15 % under a usual that wobbles a little: low, even with yesterday back up.
        var hrv: [Int: Double] = [:]
        for back in 8...35 { hrv[back] = back % 2 == 0 ? 62 : 58 }
        for back in 2...7 { hrv[back] = 50 }
        hrv[1] = 60
        let morning = HeartSignals.morning(restingHeartRate: [], variability: nights(hrv), now: now, calendar: calendar)
        XCTAssertTrue(morning.variabilityLow)
        // A few percent under: nothing.
        for back in 2...7 { hrv[back] = 58 }
        XCTAssertFalse(HeartSignals.morning(restingHeartRate: [], variability: nights(hrv), now: now, calendar: calendar).variabilityLow)
    }

    func testFlatDaysNeedTheBodyAndTheAthlete() {
        let signs = HeartSignals.morning(restingHeartRate: [], variability: [], breathing: nightly(usual: 14, wobble: 0.3, last: 15.6, before: 15.5),
                                         temperature: nightly(usual: 35.0, wobble: 0.1, last: 35.7, before: 35.6), now: now, calendar: calendar)
        func day(_ back: Int) -> Date { calendar.date(byAdding: .day, value: -back, to: now)! }
        let usual = (6...20).map { (date: day($0), value: 4) }
        let flat = usual + [(day(4), 2), (day(3), 3), (day(2), 4), (day(1), 2), (day(0), 3)].map { (date: $0.0, value: $0.1) }
        XCTAssertTrue(HeartSignals.flat(signs, energies: flat, now: now, calendar: calendar))
        // The athlete feels fine: never, whatever the watch says.
        let fine = usual + (0...4).map { (date: day($0), value: 4) }
        XCTAssertFalse(HeartSignals.flat(signs, energies: fine, now: now, calendar: calendar))
        // Flat, but no body signs: the check-in handles it, no line.
        let quiet = HeartSignals.morning(restingHeartRate: [], variability: [], now: now, calendar: calendar)
        XCTAssertFalse(HeartSignals.flat(quiet, energies: flat, now: now, calendar: calendar))
    }

    func testVariabilityKnowledgeIsOwnUsualOnly() {
        var hrv: [Int: Double] = [:]
        for back in 1...90 { hrv[back] = back > 56 ? 50 : 60 }
        let known = HeartSignals.variabilityKnowledge(nights(hrv), now: now, calendar: calendar)
        XCTAssertEqual(known.usual, 60)
        XCTAssertEqual(known.was, 50)
        XCTAssertNil(HeartSignals.variabilityKnowledge(nights([1: 60, 2: 61]), now: now, calendar: calendar).usual)
    }
}
