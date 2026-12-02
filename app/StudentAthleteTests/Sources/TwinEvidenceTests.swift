import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The twin rework's ground (owner, 2026-12-02): every line hands its own data to the evidence screen, and every
/// chart's band is the athlete's own usual with the engine's own line — never a population value.
final class TwinEvidenceTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // 2027-01-15 12:00 UTC

    private func day(_ offset: Int, hour: Int = 8) -> Date {
        calendar.date(byAdding: .hour, value: offset * 24 + hour - 12, to: now)!
    }

    private func build(_ input: KnowledgeInput) -> TwinKnowledge { TwinKnowledgeEngine.build(input, calendar: calendar) }

    func testUsualSleepCarriesEveryNightMarkedOnlyWhenShortForTheAthlete() {
        let mornings = (1...16).map { TwinInput.Morning(date: day(-$0), sleepHours: $0 == 1 ? 4 : 7.67, energy: 3, soreness: 2) }
        let line = build(KnowledgeInput(base: TwinInput(mornings: mornings, now: now))).lines.first { $0.id == "habits.sleep" }
        XCTAssertEqual(line?.evidence?.points.count, 16)
        XCTAssertEqual(line?.evidence?.points.filter(\.marked).count, 1, "only the 4 h night is an hour under her usual")
        // Before 14 nights there is no real usual: the line is said, nothing is marked short.
        let early = build(KnowledgeInput(base: TwinInput(mornings: Array(mornings.prefix(10)), now: now))).lines.first { $0.id == "habits.sleep" }
        XCTAssertEqual(early?.evidence?.points.filter(\.marked).count, 0)
        XCTAssertEqual(line?.evidence?.points.map(\.date), line?.evidence?.points.map(\.date).sorted(), "oldest first")
    }

    func testShortNightsEvidenceIsBothGroupsWithEveryPractice() {
        var mornings: [TwinInput.Morning] = []
        var practices: [TwinInput.Practice] = []
        for index in 0..<24 {
            let offset = -48 + index * 2
            let short = index % 4 == 0
            mornings.append(TwinInput.Morning(date: day(offset), sleepHours: short ? 6 : 8, energy: 3, soreness: 2))
            practices.append(TwinInput.Practice(date: day(offset, hour: 17), went: short ? 2 : 4, hard: 3, minutes: 90))
        }
        let line = build(KnowledgeInput(base: TwinInput(mornings: mornings, practices: practices, now: now))).lines.first { $0.id == "training.sleep" }
        let groups = line?.evidence?.groups
        XCTAssertEqual(groups?.count, 2)
        XCTAssertEqual(groups?.map(\.values.count).reduce(0, +), 24, "every practice is a point")
        XCTAssertEqual(groups?.last?.values, Array(repeating: 2, count: 6))
        XCTAssertEqual(line?.evidence?.halvesAgree, true)
    }

    func testBestGamesEvidenceShowsBothSidesOfTheFactor() {
        var mornings: [TwinInput.Morning] = []
        var rated: [KnowledgeInput.RatedGame] = []
        for index in 0..<15 {
            let gameDay = -(15 - index) * 5
            let best = index % 3 == 0
            let sleep = best ? 8.3 : 7.0
            mornings.append(TwinInput.Morning(date: day(gameDay - 1), sleepHours: sleep, energy: 3, soreness: 2))
            mornings.append(TwinInput.Morning(date: day(gameDay), sleepHours: sleep, energy: 3, soreness: 2))
            rated.append(KnowledgeInput.RatedGame(date: day(gameDay, hour: 15), rating: best ? 5 : 3))
        }
        let line = build(KnowledgeInput(base: TwinInput(mornings: mornings, now: now), ratedGames: rated)).lines.first { $0.id == "games.best.sleep" }
        let groups = line?.evidence?.groups
        XCTAssertEqual(groups?.first?.values.count, 5)
        XCTAssertEqual(groups?.last?.values.count, 10)
        XCTAssertTrue(groups?.first?.values.allSatisfy { $0 >= 8 } ?? false)
        XCTAssertEqual(line?.evidence?.unit, "h")
    }

    func testPainLinesNeverCarryAChart() {
        let pains = [KnowledgeInput.Pain(date: day(-30), areas: ["knee"]), KnowledgeInput.Pain(date: day(-6), areas: ["knee"])]
        let knee = build(KnowledgeInput(base: TwinInput(now: now), pains: pains)).lines.first { $0.id == "body.pain.knee" }
        XCTAssertNotNil(knee)
        XCTAssertNil(knee?.evidence)
    }

    func testEvidenceIsNeverStoredWithTheLine() throws {
        let line = KnowledgeLine(id: "habits.sleep", area: .habits, text: "x", basis: "y",
                                 evidence: TwinEvidence(style: .bars, points: [TwinPoint(date: now, value: 7)], unit: "h", caption: ""))
        let decoded = try JSONDecoder().decode(KnowledgeLine.self, from: JSONEncoder().encode(line))
        XCTAssertEqual(decoded.id, "habits.sleep")
        XCTAssertNil(decoded.evidence)
    }

    func testBandIsTheAthletesOwnMiddleHalf() {
        let band = TwinBand.of([1, 2, 3, 4, 5], need: 5)
        XCTAssertEqual(band?.usual, 3)
        XCTAssertEqual(band?.low, 2)
        XCTAssertEqual(band?.high, 4)
        XCTAssertNil(TwinBand.of([1, 2, 3], need: 5), "nothing before its minimum")
        XCTAssertEqual(band?.isLit(100), false, "a plain band never lights up")
    }

    func testSleepBandLightsOnlyAnHourUnderTheAthletesUsual() {
        // A teen who usually sleeps 6 h 30: 6 h is not short for her, 5 h 20 is.
        let band = TwinBand.sleep(Array(repeating: 6.5, count: 20))
        XCTAssertEqual(band?.limit, 5.5)
        XCTAssertEqual(band?.isLit(6), false)
        XCTAssertEqual(band?.isLit(5.33), true)
        XCTAssertNil(TwinBand.sleep(Array(repeating: 8, count: 13)), "14 nights needed")
    }

    func testHeartBandUsesTheMorningRule() {
        let band = TwinBand.restingHeart(Array(repeating: 52, count: 20))
        XCTAssertEqual(band?.limit, HeartSignals.raisedLine(usual: 52))
        XCTAssertEqual(band?.limit, 55)
        XCTAssertEqual(band?.isLit(55), true)
        XCTAssertEqual(band?.isLit(54), false)
        XCTAssertEqual(HeartSignals.raisedLine(usual: 80), 84, "5 % when that is more than 3 bpm")
    }

    func testSleepStrengthIsSteadinessAroundTheAthletesOwnUsual() {
        // 6 h 30 every night: steady for her — no "8 h" needed.
        let steady = (1...20).map { TwinInput.Morning(date: day(-$0), sleepHours: 6.5, energy: 3, soreness: 2) }
        let report = TwinAnalysis.report(TwinInput(mornings: steady.reversed(), now: now), calendar: calendar)
        XCTAssertTrue(report.strengths.contains { $0.kind == .sleepBase })
        // 9 h nights but all over the place: not steady.
        let jumpy = (1...20).map { TwinInput.Morning(date: day(-$0), sleepHours: $0 % 2 == 0 ? 9.5 : 7.5, energy: 3, soreness: 2) }
        let other = TwinAnalysis.report(TwinInput(mornings: jumpy.reversed(), now: now), calendar: calendar)
        XCTAssertFalse(other.strengths.contains { $0.kind == .sleepBase })
    }
}
