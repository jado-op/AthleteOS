import XCTest

/// Short screen recordings for the website: each test opens one place in the demo app
/// and taps through it at a calm pace while the `app-videos` workflow records the
/// simulator screen. Only runs from that workflow (`AOS_VIDEO`); the normal check skips it.
/// Every step is "tap if it's there" — a missing button never fails the run, it only
/// makes that video shorter. Start and end are written to /tmp/aos-video/<name>.json
/// so the workflow can cut the launch off the recording.
final class WebsiteVideoUITests: XCTestCase {
    override func setUpWithError() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["AOS_VIDEO"] != nil, "videos only run from the app-videos workflow")
        continueAfterFailure = true
    }

    /// Home, then the Workout tab: what today is and the week.
    func testVideoHome() {
        let app = open(["-tab", "today"])
        record("home") {
            pause(1.6)
            scroll(app, up: true, times: 2)
            pause(1.2)
            scroll(app, up: false, times: 2)
            pause(1.0)
        }
    }

    /// The Workout tab: today's training, push-ups counted, then Start.
    func testVideoWorkout() {
        let app = open(["-tab", "workout"])
        record("workout") {
            pause(1.4)
            scroll(app, up: true, times: 1)
            pause(0.8)
            if tap(app, label: "Add 10 push-ups") { pause(1.0); tap(app, label: "Add 10 push-ups"); pause(1.4) }
            scroll(app, up: false, times: 1)
            pause(0.8)
            tap(app, label: "Start")
            pause(2.6)
        }
    }

    /// A live workout: complete a set, the rest ring, skip rest, the next set.
    func testVideoLive() {
        let app = open(["-tab", "workout", "-sheet", "live"])
        record("live") {
            pause(1.6)
            tap(app, label: "Complete set")
            pause(3.2)
            tap(app, label: "Skip rest")
            pause(1.4)
            tap(app, label: "Complete set")
            pause(2.6)
        }
    }

    /// The morning check-in: one question at a time, then today's readiness.
    func testVideoCheckIn() {
        let app = open(["-tab", "today", "-sheet", "checkIn"])
        record("checkin") {
            pause(1.4)
            tap(app, label: "No")          // pain
            pause(1.3)
            tap(app, label: "No")          // ill
            pause(1.4)
            tap(app, contains: "Nothing else")
            pause(3.0)
        }
    }

    /// The twin: the stage builds, then a reading opens its chart.
    func testVideoTwin() {
        let app = open(["-tab", "academy"])
        record("twin") {
            pause(3.0)
            let sleep = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Sleep'")).firstMatch
            if sleep.waitForExistence(timeout: 2), sleep.isHittable { sleep.tap(); pause(3.0); close(app); pause(1.2) }
            scroll(app, up: true, times: 1)
            pause(1.4)
        }
    }

    /// Gym by focus: pick upper body, 60 minutes, see the session.
    func testVideoGym() {
        let app = open(["-tab", "workout", "-sheet", "gym"])
        record("gym") {
            pause(1.4)
            tap(app, contains: "Upper body")
            pause(1.2)
            tap(app, contains: "Standard")
            pause(1.4)
            scroll(app, up: true, times: 1)
            pause(1.8)
        }
    }

    /// The training calendar: the month, then a day.
    func testVideoCalendar() {
        let app = open(["-tab", "progress"])
        record("calendar") {
            pause(1.6)
            let day = app.buttons.matching(NSPredicate(format: "label CONTAINS 'workout' OR label CONTAINS 'practice'")).firstMatch
            if day.waitForExistence(timeout: 2), day.isHittable { day.tap(); pause(2.6); close(app); pause(1.0) }
            scroll(app, up: true, times: 1)
            pause(1.4)
        }
    }

    /// Coach mode: the teams, then a team's board.
    func testVideoCoach() {
        let app = open(["-tab", "me", "-sheet", "coach"])
        record("coach") {
            pause(1.4)
            tap(app, contains: "Varsity Soccer")
            pause(2.0)
            scroll(app, up: true, times: 1)
            pause(1.8)
        }
    }

    // MARK: Helpers

    /// Campus: the four areas, one opened, then a full lesson read for a few screens.
    func testVideoCampus() {
        let app = open(["-tab", "campus"])
        record("campus") {
            pause(1.4)
            scroll(app, up: true, times: 1)
            pause(1.0)
            if tapFirst(app.buttons["Recovery"].firstMatch) {
                pause(1.4)
                if tapFirst(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Sleep")).firstMatch) { pause(1.4) }
                close(app)
                pause(0.8)
            }
            let start = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ OR label BEGINSWITH %@ OR label BEGINSWITH %@",
                                                         "Continue", "Start here", "Read recommended")).firstMatch
            if tapFirst(start) {
                pause(2.0)
                scroll(app, up: true, times: 3)
                pause(1.6)
            }
        }
    }

    /// The twin's Sleep reading: the body zooms to the head and the chart against the athlete's own usual.
    func testVideoReading() {
        let app = open(["-tab", "academy"])
        record("reading") {
            pause(1.6)
            if tap(app, contains: "Sleep") { pause(2.4); scroll(app, up: true, times: 1); pause(1.4) }
        }
    }

    private func open(_ args: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-demoData"] + args
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 25)
        pause(4.0)
        return app
    }

    private func record(_ name: String, _ steps: () -> Void) {
        let start = Date().timeIntervalSince1970
        steps()
        let end = Date().timeIntervalSince1970
        let dir = URL(fileURLWithPath: "/tmp/aos-video", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let json = "{\"start\":\(start),\"end\":\(end)}"
        try? json.data(using: .utf8)?.write(to: dir.appendingPathComponent("\(name).json"))
        let note = XCTAttachment(string: json)
        note.name = "times-\(name)"
        note.lifetime = .keepAlways
        add(note)
    }

    @discardableResult
    private func tap(_ app: XCUIApplication, label: String) -> Bool {
        tapFirst(app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch)
    }

    @discardableResult
    private func tap(_ app: XCUIApplication, contains text: String) -> Bool {
        tapFirst(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch)
    }

    private func tapFirst(_ el: XCUIElement) -> Bool {
        guard el.waitForExistence(timeout: 3), el.isHittable else { return false }
        el.tap()
        return true
    }

    private func close(_ app: XCUIApplication) {
        for label in ["Close", "Done", "Back"] where tap(app, label: label) { return }
        app.swipeDown(velocity: .fast)
    }

    private func scroll(_ app: XCUIApplication, up: Bool, times: Int) {
        let window = app.windows.firstMatch
        for _ in 0..<times {
            let from = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.72 : 0.32))
            let to = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.32 : 0.72))
            from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.1)
            pause(0.6)
        }
    }

    private func pause(_ seconds: TimeInterval) {
        let e = expectation(description: "pause")
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { e.fulfill() }
        wait(for: [e], timeout: seconds + 5)
    }
}
