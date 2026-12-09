import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The twin agent (owner, 2026-12-08: the twin steers on its own, with workout and body health).
final class TwinAgentTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()
    private lazy var now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 8))!

    private func nights(usual: Double, recent: [Double]) -> [(date: Date, hours: Double)] {
        var out: [(date: Date, hours: Double)] = []
        let today = calendar.startOfDay(for: now)
        for back in 3..<31 { out.append((calendar.date(byAdding: .day, value: -back, to: today)!, usual)) }
        for (index, hours) in recent.enumerated() { out.append((calendar.date(byAdding: .day, value: -(recent.count - 1 - index), to: today)!, hours)) }
        return out
    }

    private func decide(_ nights: [(date: Date, hours: Double)], flat: Bool = false) -> [TwinAgent.Decision] {
        TwinAgent.decide(TwinAgent.Input(insights: [], nights: nights, bodyFlat: flat, now: now), calendar: calendar)
    }

    func testShortNightsAgainstTheirOwnUsual() {
        // Two of three nights an hour under 8 h, last night one of them.
        let short = decide(nights(usual: 8, recent: [6.8, 8, 6.9]))
        XCTAssertEqual(short.map(\.steer), [.shortSleepRun])
        XCTAssertTrue(short[0].line.contains("2 of your last 3 nights"))
        XCTAssertTrue(short[0].line.contains("usual 8 h"))
        // Last night was fine: yesterday's short nights don't change today.
        XCTAssertTrue(decide(nights(usual: 8, recent: [6.8, 6.9, 8])).isEmpty)
        // One short night alone: nothing.
        XCTAssertTrue(decide(nights(usual: 8, recent: [8, 8, 6.5])).isEmpty)
        // Someone who usually sleeps 6½ h isn't short at 6½ h (never a fixed hour count).
        XCTAssertTrue(decide(nights(usual: 6.5, recent: [6.5, 6.4, 6.5])).isEmpty)
        // Not enough nights to know the usual: nothing.
        XCTAssertTrue(decide(Array(nights(usual: 8, recent: [6, 6, 6]).suffix(10))).isEmpty)
        // A night not known: nothing guessed.
        XCTAssertTrue(decide(nights(usual: 8, recent: [6, 6]).filter { !calendar.isDate($0.date, inSameDayAs: calendar.date(byAdding: .day, value: -2, to: now)!) }).isEmpty)
    }

    func testFlatDaysNeedTheBodyAndTheirOwnAnswers() {
        XCTAssertEqual(decide([], flat: true).map(\.steer), [.flatDays])
        XCTAssertTrue(decide([], flat: false).isEmpty)
    }

    func testLinesOnlyForWhatChangedToday() {
        let decisions = decide(nights(usual: 8, recent: [6.8, 8, 6.9]), flat: true)
        XCTAssertEqual(decisions.first?.steer, .flatDays, "the most protective first")
        XCTAssertEqual(TwinAgent.lines(decisions, reasons: [.twinShortSleep]).count, 1)
        XCTAssertTrue(TwinAgent.lines(decisions, reasons: []).isEmpty)
        XCTAssertEqual(TwinAgent.steers(decisions), [.flatDays, .shortSleepRun])
    }

    func testTheTwinPageSaysWhatItChanged() {
        let effects = TwinPage.effects(legRecoveryDays: nil, legsReadyIn: nil, steers: [.flatDays, .shortSleepRun], games: [],
                                       event: "game", now: now, calendar: calendar)
        XCTAssertEqual(Set(effects.map(\.id)), ["body.flat", "agent.sleep"])
        XCTAssertTrue(effects.allSatisfy(\.now))
    }
}
