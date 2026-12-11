import XCTest
#if canImport(Engine)
@testable import Engine
#endif

/// Food logging (owner, 2026-12-11): fuel-first targets, calm words, search, the sentence reader, barcodes.
final class FoodLogTests: XCTestCase {
    /// The bundled database: the app's own copy in Xcode, the repo's in the harness.
    private func database() throws -> [FoodItem] {
        if let url = Bundle.main.url(forResource: "usda-foods", withExtension: "json"), let data = try? Data(contentsOf: url) {
            return USDAFoodFile.decode(data)
        }
        if let dist = ProcessInfo.processInfo.environment["AOS_CONTENT_DIST"] {
            let url = URL(fileURLWithPath: dist).deletingLastPathComponent().deletingLastPathComponent()
                .appending(path: "app/ATHLE/Resources/Foods/usda-foods.json")
            if let data = try? Data(contentsOf: url) { return USDAFoodFile.decode(data) }
        }
        throw XCTSkip("food database not reachable here")
    }

    // MARK: Targets

    func testTeenTargetsHaveNoCaloriesEvenWhenAskedFor() {
        let targets = FuelTargets.make(load: .high, weightKg: 60, age: 16, trainingMinutes: 120, caloriesOptIn: true, calorieGoal: 2500)
        XCTAssertFalse(targets.showsCalories)
        XCTAssertNil(targets.calorieGoal)
        XCTAssertEqual(targets.carbs?.low, 360)   // 6 g/kg
        XCTAssertEqual(targets.carbs?.high, 600)  // 10 g/kg
        XCTAssertEqual(targets.protein?.high, 96) // 1.6 g/kg under 18
        XCTAssertEqual(targets.proteinPerMeal, 18)
    }

    func testAdultsChooseCalories() {
        let off = FuelTargets.make(load: .moderate, weightKg: 75, age: 22, trainingMinutes: 60, caloriesOptIn: false, calorieGoal: 2800)
        XCTAssertFalse(off.showsCalories)
        let on = FuelTargets.make(load: .moderate, weightKg: 75, age: 22, trainingMinutes: 60, caloriesOptIn: true, calorieGoal: 2800)
        XCTAssertTrue(on.showsCalories)
        XCTAssertEqual(on.calorieGoal, 2800)
        XCTAssertEqual(on.protein?.high, 150) // 2.0 g/kg for adults
    }

    func testNoWeightMeansNoGrams() {
        let targets = FuelTargets.make(load: .high, weightKg: nil, age: 15, trainingMinutes: 90, caloriesOptIn: false, calorieGoal: nil)
        XCTAssertNil(targets.carbs)
        XCTAssertNil(targets.protein)
        XCTAssertEqual(targets.waterML, 3500)
    }

    func testLoadFollowsTheDay() {
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 0), .rest)
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 30), .light)
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 60), .moderate)
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 60, hardMinutes: 60), .high)
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 30, game: true), .high)
        XCTAssertEqual(FuelLoad.from(trainingMinutes: 300), .veryHigh)
    }

    // MARK: Words

    func testNeverSaysOver() {
        let band = FuelTargets.Band(low: 300, high: 500, unit: "g")
        XCTAssertEqual(FuelReading.state(800, band), .covered)
        XCTAssertEqual(FuelReading.line(name: "Carbs", value: 800, band: band), "Carbs: enough for today")
        XCTAssertEqual(FuelReading.state(240, band), .close)
        XCTAssertEqual(FuelReading.state(100, band), .open)
        for value in [0.0, 100, 240, 299, 300, 500, 2000] {
            let line = FuelReading.line(name: "Carbs", value: value, band: band).lowercased()
            for banned in ["over", "too much", "bad", "limit", "exceed"] {
                XCTAssertFalse(line.contains(banned), line)
            }
        }
        XCTAssertEqual(FuelReading.share(150, band), 0.5)
        XCTAssertEqual(FuelReading.share(900, band), 1)
    }

    // MARK: Entries

    func testEntryScalesAndKeepsItsCopy() {
        let food = FoodItem(id: "usda:1", name: "Bananas, raw", per100: Nutrients(kcal: 89, protein: 1.1, carbs: 22.8, fat: 0.3),
                            portions: [FoodPortion(label: "1 medium", grams: 118)], source: .usda)
        let entry = FoodEntry(day: "2026-12-11", time: .now, slot: .snack, food: food, grams: 118, portionLabel: "1 medium")
        XCTAssertEqual(entry.nutrients.carbs, 22.8 * 1.18, accuracy: 0.01)
        XCTAssertEqual(entry.amountText, "1 medium · 118 g")
        XCTAssertEqual(entry.name, "Bananas, raw")
    }

    func testSlotFollowsTraining() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let day = calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 0))!
        func at(_ h: Int, _ m: Int = 0) -> Date { calendar.date(byAdding: .minute, value: h * 60 + m, to: day)! }
        let practice = at(16)
        XCTAssertEqual(MealSlot.suggested(at: at(14), trainingStart: practice, trainingMinutes: 90, calendar: calendar), .beforeTraining)
        XCTAssertEqual(MealSlot.suggested(at: at(16, 30), trainingStart: practice, trainingMinutes: 90, calendar: calendar), .duringTraining)
        XCTAssertEqual(MealSlot.suggested(at: at(18), trainingStart: practice, trainingMinutes: 90, calendar: calendar), .afterTraining)
        XCTAssertEqual(MealSlot.suggested(at: at(8), trainingStart: nil, trainingMinutes: nil, calendar: calendar), .breakfast)
        XCTAssertEqual(MealSlot.suggested(at: at(19), trainingStart: nil, trainingMinutes: nil, calendar: calendar), .dinner)
    }

    // MARK: Search and sentences

    func testSearchFindsPlainFoodsFirst() throws {
        let foods = try database()
        XCTAssertGreaterThan(foods.count, 5000)
        let banana = FoodSearch.search("banana", in: foods).first
        XCTAssertTrue(banana?.name.lowercased().hasPrefix("bananas") ?? false, banana?.name ?? "nothing")
        XCTAssertFalse(FoodSearch.search("peanut butter", in: foods).isEmpty)
        XCTAssertFalse(FoodSearch.search("chicken breast", in: foods).isEmpty)
        XCTAssertTrue(FoodSearch.search("zzzqqq", in: foods).isEmpty)
    }

    func testRecentFoodsComeFirst() throws {
        let foods = try database()
        let rice = FoodSearch.search("rice", in: foods)
        guard rice.count > 3 else { return XCTFail("no rice") }
        let picked = rice[3]
        XCTAssertEqual(FoodSearch.search("rice", in: foods, recent: [picked.id: 3]).first?.id, picked.id)
    }

    func testSentenceSplitsAndReadsAmounts() {
        XCTAssertEqual(FoodSentence.parts("2 eggs and toast with butter"), ["2 eggs", "toast", "butter"])
        let amount = FoodSentence.amount("two slices of toast")
        XCTAssertEqual(amount.count, 2)
        XCTAssertEqual(amount.unit, "slices")
        XCTAssertEqual(amount.rest, "toast")
        let grams = FoodSentence.amount("200g rice")
        XCTAssertEqual(grams.count, 200)
        XCTAssertEqual(grams.unit, "g")
    }

    func testSentenceFindsFoods() throws {
        let foods = try database()
        let lines = FoodSentence.read("2 eggs, a banana and 200 g rice", foods: foods)
        XCTAssertEqual(lines.count, 3)
        XCTAssertNotNil(lines[0].food)
        XCTAssertNotNil(lines[1].food)
        XCTAssertEqual(lines[2].grams, 200)
        XCTAssertTrue(lines.allSatisfy { $0.grams > 0 })
    }

    // MARK: Barcodes

    func testBarcodeURLSendsOnlyTheNumber() {
        XCTAssertEqual(OpenFoodFacts.url(barcode: "4000417025005")?.path, "/api/v2/product/4000417025005.json")
        XCTAssertNil(OpenFoodFacts.url(barcode: "123"))
    }

    func testBarcodeProduct() {
        let json = """
        {"status":1,"product":{"product_name":"Oat drink","brands":"Oatly, Inc","serving_quantity":"250","serving_size":"1 glass (250 ml)",
        "nutriments":{"energy-kcal_100g":46,"carbohydrates_100g":6.7,"proteins_100g":1,"fat_100g":1.5,"sugars_100g":4}}}
        """.data(using: .utf8)!
        let food = OpenFoodFacts.food(barcode: "7394376616037", json: json)
        XCTAssertEqual(food?.name, "Oat drink")
        XCTAssertEqual(food?.brand, "Oatly")
        XCTAssertEqual(food?.per100.carbs, 6.7)
        XCTAssertEqual(food?.portions.first?.grams, 250)
        XCTAssertEqual(food?.id, "barcode:7394376616037")
        XCTAssertNil(OpenFoodFacts.food(barcode: "1", json: Data("{\"status\":0}".utf8)))
    }

}
