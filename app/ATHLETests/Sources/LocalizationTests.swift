import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// The app's own translation layer (owner, 2026-12-11): keys are the English sentences, values fill `%@` in order.
final class LocalizationTests: XCTestCase {
    func testKeyKeepsAPlaceholderPerValue() {
        let hours = "7 h 40 min"
        let percent = 72
        let text: Tr = "You slept \(hours) and your recovery is \(percent) %."
        XCTAssertEqual(text.key, "You slept %@ and your recovery is %@ %%.")
        XCTAssertEqual(text.args, ["7 h 40 min", "72"])
        XCTAssertEqual(AppLanguage.fill(text.key, text.args), "You slept 7 h 40 min and your recovery is 72 %.")
    }

    func testTranslationsMayReorderValues() {
        XCTAssertEqual(AppLanguage.fill("%2$@ に %1$@", ["A", "B"]), "B に A")
        XCTAssertEqual(AppLanguage.fill("100%% sure", []), "100% sure")
        XCTAssertEqual(AppLanguage.fill("No values", ["x"]), "No values")
    }

    func testMissingTranslationFallsBackToEnglish() {
        XCTAssertEqual(AppLanguage.t("A sentence nobody translated"), "A sentence nobody translated")
        XCTAssertEqual(tr("Ready \("Sunday")"), "Ready Sunday")
    }

    func testEveryLanguageHasItsOwnName() {
        XCTAssertEqual(AppLanguage.supported.count, 7)
        for code in AppLanguage.supported { XCTAssertNotEqual(AppLanguage.nativeName(code), code) }
    }

    func testContentKeepsCodesAndTranslatesText() {
        XCTAssertFalse(ContentL10n.translatable(key: "slug", value: "Soccer"))
        XCTAssertFalse(ContentL10n.translatable(key: "text", value: "band-pull-apart"))
        XCTAssertFalse(ContentL10n.translatable(key: "name", value: "E001"))
        XCTAssertFalse(ContentL10n.translatable(key: "detail", value: "https://doi.org/10.1/x"))
        XCTAssertTrue(ContentL10n.translatable(key: "name", value: "Nordic hamstring curl"))
        XCTAssertTrue(ContentL10n.translatable(key: nil, value: "Arms long"))
    }

    func testContentInEnglishIsUnchanged() {
        let json = #"{"slug":"soccer","name":"Soccer","n":3,"ok":true}"#
        XCTAssertEqual(ContentL10n.localize(json), Data(json.utf8))
    }

    func testEveryBundledContentPackStillDecodes() {
        XCTAssertFalse(allSports.isEmpty)
        XCTAssertFalse(AcademyContent.pack.briefings.isEmpty)
        XCTAssertFalse(CampusPackStore.shared.lessons.isEmpty)
    }

    func testTellReadsOtherLanguages() {
        XCTAssertTrue(TellSpelling.translate("膝が痛い、土曜日に試合").contains("knee hurts"))
        XCTAssertTrue(TellSpelling.translate("膝が痛い、土曜日に試合").contains("saturday"))
        XCTAssertTrue(TellSpelling.translate("match samedi").contains("saturday"))
        XCTAssertEqual(TellSpelling.translate("legs are dead"), "legs are dead")
    }
}
