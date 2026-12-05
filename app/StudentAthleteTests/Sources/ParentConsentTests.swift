import XCTest
#if canImport(Engine)
@testable import Engine
#endif

final class ParentConsentTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func freshDefaults() -> UserDefaults {
        let name = "consent-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testUnderSixteenInTheEUNeedsAParent() {
        let now = day(2026, 12, 5)
        XCTAssertTrue(ParentConsent.needsConsent(birthDate: day(2011, 3, 1), regionCode: "DE", now: now, calendar: calendar))
        XCTAssertTrue(ParentConsent.needsConsent(birthDate: day(2011, 3, 1), regionCode: "no", now: now, calendar: calendar), "EEA, any case")
        XCTAssertTrue(ParentConsent.needsConsent(birthDate: day(2011, 3, 1), regionCode: "CH", now: now, calendar: calendar))
    }

    func testSixteenOrOutsideTheRegionIsNeverAsked() {
        let now = day(2026, 12, 5)
        XCTAssertFalse(ParentConsent.needsConsent(birthDate: day(2010, 12, 5), regionCode: "DE", now: now, calendar: calendar), "16 today")
        XCTAssertTrue(ParentConsent.needsConsent(birthDate: day(2010, 12, 6), regionCode: "DE", now: now, calendar: calendar), "16 tomorrow")
        XCTAssertFalse(ParentConsent.needsConsent(birthDate: day(2012, 1, 1), regionCode: "US", now: now, calendar: calendar))
        XCTAssertFalse(ParentConsent.needsConsent(birthDate: day(2012, 1, 1), regionCode: "GB", now: now, calendar: calendar))
        XCTAssertFalse(ParentConsent.needsConsent(birthDate: day(2012, 1, 1), regionCode: nil, now: now, calendar: calendar))
    }

    func testOnlyAYesOrTheBirthdayOpensTheServer() {
        let until = day(2027, 3, 1)
        XCTAssertFalse(ParentConsent.allowsServer(neededUntil: until, approved: false, now: day(2026, 12, 5)))
        XCTAssertTrue(ParentConsent.allowsServer(neededUntil: until, approved: true, now: day(2026, 12, 5)))
        XCTAssertTrue(ParentConsent.allowsServer(neededUntil: until, approved: false, now: day(2027, 3, 2)), "turned 16")
        XCTAssertTrue(ParentConsent.allowsServer(neededUntil: nil, approved: false))
    }

    func testTheRequestGateLetsReadingDeletingAndAskingThrough() {
        let blocked = { (method: String, path: String) in !ParentConsent.allows(method: method, path: path, serverAllowed: false) }
        XCTAssertTrue(blocked("POST", "/athleteos/auth/apple"))
        XCTAssertTrue(blocked("PUT", "/athleteos/sync/state"))
        XCTAssertTrue(blocked("POST", "/athleteos/sync/sessions"))
        XCTAssertTrue(blocked("POST", "/athleteos/teams/join"))
        XCTAssertTrue(blocked("POST", "/athleteos/parent-email"))
        XCTAssertTrue(blocked("POST", "/athleteos/push/devices"))
        XCTAssertFalse(blocked("GET", "/athleteos/packs/core.json"))
        XCTAssertFalse(blocked("DELETE", "/athleteos/athlete/me"))
        XCTAssertFalse(blocked("POST", "/athleteos/consent/requests"))
        XCTAssertFalse(blocked("POST", "/athleteos/reports"))
        XCTAssertTrue(ParentConsent.allows(method: "POST", path: "/athleteos/auth/apple", serverAllowed: true))
    }

    func testTheStoreFollowsTheParentsAnswer() {
        let defaults = freshDefaults()
        let now = day(2026, 12, 5)
        ParentConsentStore.refresh(birthDate: day(2012, 6, 1), regionCode: "AT", now: now, calendar: calendar, defaults: defaults)
        XCTAssertTrue(ParentConsentStore.isNeeded(now: now, defaults: defaults))
        XCTAssertEqual(ParentConsentStore.status(defaults: defaults), .notAsked)
        XCTAssertFalse(ParentConsentStore.shouldCheck(now: now, defaults: defaults), "nothing to ask about yet")

        ParentConsentStore.saveRequest(id: "r1", secret: "s1", parentEmail: "mum@example.com", defaults: defaults)
        XCTAssertTrue(ParentConsentStore.shouldCheck(now: now, defaults: defaults))
        ParentConsentStore.record(.pending, now: now, defaults: defaults)
        XCTAssertFalse(ParentConsentStore.shouldCheck(now: now.addingTimeInterval(60), defaults: defaults), "not a tight loop")
        XCTAssertTrue(ParentConsentStore.shouldCheck(now: now.addingTimeInterval(301), defaults: defaults))

        ParentConsentStore.record(.approved, now: now, defaults: defaults)
        XCTAssertFalse(ParentConsentStore.isNeeded(now: now, defaults: defaults))
        XCTAssertEqual(ParentConsentStore.request(defaults: defaults)?.id, "r1")

        // Carried over a log-out.
        let kept = ParentConsentStore.snapshot(defaults: defaults)
        let after = freshDefaults()
        ParentConsentStore.restore(kept, defaults: after)
        XCTAssertFalse(ParentConsentStore.isNeeded(now: now, defaults: after))

        ParentConsentStore.record(.declined, now: now, defaults: defaults)
        XCTAssertTrue(ParentConsentStore.isNeeded(now: now, defaults: defaults), "a withdrawn yes closes it again")
    }

    func testOutsideTheRegionTheStoreNeverBlocks() {
        let defaults = freshDefaults()
        ParentConsentStore.refresh(birthDate: day(2012, 6, 1), regionCode: "US", now: day(2026, 12, 5), calendar: calendar, defaults: defaults)
        XCTAssertFalse(ParentConsentStore.isNeeded(now: day(2026, 12, 5), defaults: defaults))
    }
}
