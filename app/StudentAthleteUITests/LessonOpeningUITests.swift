import XCTest

/// On a phone (build 78) tapping a lesson opened the Me tab instead of the
/// lesson. This taps the real buttons in the real app and checks the lesson
/// player comes up.
final class LessonOpeningUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(tab: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-demoData", "-tab", tab]
        app.launch()
        return app
    }

    private func screenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// The short-lesson player ("Quit lesson") or the full-lesson reader ("Close lesson", Campus spec 2026-12-09).
    private func lessonOpened(_ app: XCUIApplication) -> Bool {
        let close = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "Quit lesson", "Close lesson")).firstMatch
        return close.waitForExistence(timeout: 10)
    }

    func testTheRecommendedLessonOpensTheLessonPlayer() {
        let app = launch(tab: "campus")
        // Campus's first card: the twin's recommended read, or the next lesson on the path.
        let start = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ OR label BEGINSWITH %@ OR label BEGINSWITH %@",
                                                     "Continue", "Start here", "Read recommended")).firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 20), "Campus shows a lesson to start")
        screenshot(app, "campus")
        start.tap()
        let opened = lessonOpened(app)
        screenshot(app, "after-tap")
        XCTAssertTrue(opened, "the lesson player opened")
        XCTAssertFalse(app.staticTexts["Training Setup"].exists, "not the Me tab")
    }

    func testALessonFromALearningAreaOpensTheLessonPlayer() {
        let app = launch(tab: "campus")
        // V10: the Training section of the 2×2 grid, then its area row.
        let section = app.buttons["Training"].firstMatch
        XCTAssertTrue(section.waitForExistence(timeout: 20), "Campus shows its four sections")
        section.tap()
        let area = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Training science")).firstMatch
        XCTAssertTrue(area.waitForExistence(timeout: 20))
        area.tap()
        let lesson = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "How training makes you better")).firstMatch
        XCTAssertTrue(lesson.waitForExistence(timeout: 10), "the area lists its lessons")
        lesson.tap()
        let opened = lessonOpened(app)
        screenshot(app, "area-lesson")
        XCTAssertTrue(opened, "the lesson player opened")
    }
}
