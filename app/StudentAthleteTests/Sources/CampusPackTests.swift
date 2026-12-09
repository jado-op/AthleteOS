import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Campus's evidence pack: it decodes offline, every reference resolves, made-up
/// numbers say so, and recommendations only explain today's plan.
final class CampusPackTests: XCTestCase {
    private var pack: CampusPackContent { CampusPackStore.shared }

    func testBundledPackDecodes() {
        XCTAssertFalse(pack.lessons.isEmpty, "the bundled pack decodes and has lessons")
        XCTAssertFalse(pack.reviewNote.isEmpty)
        XCTAssertFalse(pack.reviewNote.localizedCaseInsensitiveContains("expert reviewed"), "never claims a review that didn't happen")
        for lesson in pack.lessons {
            XCTAssertFalse(lesson.blocks.isEmpty, lesson.id)
            guard case .opening = lesson.blocks.first else { return XCTFail("\(lesson.id) starts with an opening") }
            guard case .closing = lesson.blocks.last else { return XCTFail("\(lesson.id) ends with a closing") }
        }
    }

    func testEveryReferenceResolves() {
        for lesson in pack.lessons {
            for block in lesson.blocks {
                switch block {
                case .evidence(_, _, _, let claimIDs, _):
                    XCTAssertFalse(claimIDs.isEmpty, lesson.id)
                    for id in claimIDs {
                        guard let claim = CampusPackStore.claim(id) else { XCTFail("\(lesson.id): claim \(id)"); continue }
                        for source in claim.sourceIDs { XCTAssertNotNil(CampusPackStore.source(source), "\(id): source \(source)") }
                    }
                case .visual(let id):
                    XCTAssertNotNil(CampusPackStore.visual(id), "\(lesson.id): visual \(id)")
                case .scenario(let nodes, _):
                    let ids = Set(nodes.map(\.id))
                    for node in nodes {
                        XCTAssertGreaterThanOrEqual(node.choices.count, 2)
                        XCTAssertTrue(node.choices.allSatisfy { !$0.why.isEmpty }, "every choice explains itself")
                        if let next = node.next { XCTAssertTrue(ids.contains(next), "\(lesson.id): \(node.id) → \(next)") }
                    }
                default: break
                }
            }
            for id in lesson.sourceIDs { XCTAssertNotNil(CampusPackStore.source(id), "\(lesson.id) lists \(id)") }
        }
    }

    func testVisualsHaveATableAndHonestLabels() {
        for visual in pack.visuals {
            XCTAssertFalse(visual.altText.isEmpty, visual.id)
            XCTAssertFalse(visual.table.columns.isEmpty, "\(visual.id) can be read as a table")
            for row in visual.table.rows { XCTAssertEqual(row.count, visual.table.columns.count, visual.id) }
            if visual.evidenceClass == "illustrative" {
                XCTAssertEqual(visual.synthetic, true, visual.id)
                XCTAssertTrue(visual.caption.localizedCaseInsensitiveContains("illustrative"), visual.id)
            }
            if visual.chartType == "interval" {
                for panel in visual.panels ?? [] {
                    for row in panel.rows ?? [] {
                        XCTAssertLessThanOrEqual(row.lower, row.value, visual.id)
                        XCTAssertLessThanOrEqual(row.value, row.upper, visual.id)
                    }
                    if panel.scale == "log" { XCTAssertEqual(panel.nullValue, 1, "a ratio's no-difference line is 1") }
                }
            }
        }
    }

    func testUnknownBlocksAreSkippedNotFatal() {
        let json = #"""
        {"contentVersion":"9.9.9","schemaVersion":1,"checked":"2026-12-09","reviewNote":"Test.","claims":[],"visuals":[],"sources":[],
         "lessons":[{"id":"t","title":"T","subcategory":"digital","blocks":[
           {"type":"opening","class":"original_writing","text":"Hi."},
           {"type":"hologram","text":"From a future build."},
           {"type":"closing","class":"original_writing","text":"Bye."}]}]}
        """#
        let decoded = CampusPackStore.decode(json)
        XCTAssertEqual(decoded?.lessons.first?.blocks.count, 2)
        XCTAssertNil(CampusPackStore.decode("{not json"), "a broken pack decodes to nothing, never a crash")
    }

    func testScenarioStepsBecomeReviewQuestions() throws {
        let lesson = try XCTUnwrap(pack.lessons.first { lesson in
            lesson.blocks.contains { if case .scenario = $0 { return true } else { return false } }
        })
        let questions = CampusPackStore.questions(for: lesson.id)
        XCTAssertFalse(questions.isEmpty)
        for question in questions {
            guard case .choice(_, let options, let answer, let explain) = question else { return XCTFail("a choice") }
            XCTAssertTrue(options.indices.contains(answer))
            XCTAssertFalse(explain.isEmpty)
        }
    }

    func testNewLessonsJoinTheirTopicAndKeepOldIDs() {
        let all = campusTopics.flatMap(\.lessons)
        XCTAssertEqual(Set(all.map(\.id)).count, all.count, "no lesson twice")
        for lesson in pack.lessons {
            XCTAssertTrue(all.contains { $0.id == lesson.id }, "\(lesson.id) is reachable in the library")
            // A new lesson joins its own topic; an upgraded one stays where the athlete learned it.
            if !lesson.merged {
                XCTAssertTrue(campusTopics.first { $0.id == lesson.subcategory }?.lessons.contains { $0.id == lesson.id } ?? false,
                              "\(lesson.id) sits in \(lesson.subcategory)")
            }
        }
        // An upgraded lesson keeps the id the athlete already learned.
        for lesson in pack.lessons where lesson.merged { XCTAssertGreaterThanOrEqual(lesson.revision, 2, lesson.id) }
    }

    func testUpdatedLabelOnlyForLearnedMergedLessons() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "CampusPackTests"))
        defaults.removePersistentDomain(forName: "CampusPackTests")
        guard let merged = pack.lessons.first(where: \.merged) else { return }
        XCTAssertFalse(CampusRevisionSeen.isUpdated(merged.id, learned: false, defaults: defaults), "a lesson never read isn't 'updated'")
        XCTAssertTrue(CampusRevisionSeen.isUpdated(merged.id, learned: true, defaults: defaults))
        CampusRevisionSeen.markSeen(merged.id, revision: merged.revision, defaults: defaults)
        XCTAssertFalse(CampusRevisionSeen.isUpdated(merged.id, learned: true, defaults: defaults))
    }

    func testPracticeReasonExplainsThePlanAfterPain() {
        var day = LessonPicker.Context(planReasons: ["PRACTICE_COVERED_CONDITIONING"])
        XCTAssertEqual(LessonPicker.forToday(day)?.id, "tr-practice-counts")
        day.pain = true
        XCTAssertEqual(LessonPicker.forToday(day)?.id, "pain", "pain is always first")
        day.pain = false
        day.learned = ["tr-practice-counts"]
        XCTAssertNotEqual(LessonPicker.forToday(day)?.id, "tr-practice-counts", "a learned lesson isn't pushed again")
        XCTAssertNotEqual(LessonPicker.forToday(LessonPicker.Context(planReasons: ["GAME_TOMORROW"]))?.id, "tr-practice-counts")
    }

    /// A downloaded pack is used only when newer, intact and readable; anything else keeps the bundled pack.
    func testADownloadedPackIsUsedOnlyWhenNewerAndIntact() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("campus-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let data = Data(campusPackJSON.utf8)
        guard let hash = CampusPackCache.sha256Hex(data) else { return } // no CryptoKit (Linux): never downloaded
        let newer = CampusPackCache.Info(release: campusPackRelease + 1, sha256: hash, schemaVersion: CampusPackCache.schemaVersion)
        try CampusPackCache.install(data, info: newer, in: dir)
        XCTAssertNotNil(CampusPackCache.load(from: dir), "newer and intact")
        try CampusPackCache.install(data, info: .init(release: campusPackRelease, sha256: hash, schemaVersion: 1), in: dir)
        XCTAssertNil(CampusPackCache.load(from: dir), "not newer than the bundled pack")
        try CampusPackCache.install(data, info: .init(release: campusPackRelease + 1, sha256: String(repeating: "0", count: 64), schemaVersion: 1), in: dir)
        XCTAssertNil(CampusPackCache.load(from: dir), "the file doesn't match its record")
        try CampusPackCache.install(data, info: .init(release: campusPackRelease + 1, sha256: hash, schemaVersion: 99), in: dir)
        XCTAssertNil(CampusPackCache.load(from: dir), "a schema this build can't read")
        XCTAssertTrue(FileManager.default.fileExists(atPath: dir.appendingPathComponent("pack.previous.json").path), "the last pack is kept")
    }
}
