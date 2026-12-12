import Foundation

// Food logging (owner, 2026-12-11: "baue komplettes Ernährungs-Tracking … production ready"; decisions the same day):
// - Fuel-first for every athlete, and the only view under 18: carbohydrate and protein against the training day,
//   timing around practice and games, water. No calories, no weight goals, no good/bad words under 18.
//   18+ may switch calories on and set their own number (never a computed deficit).
// - Everything stays on the phone (health data never goes to the server). The food database ships in the app
//   (USDA FoodData Central, public domain); a barcode lookup sends only the barcode number to Open Food Facts.
// - Logging is free; recognition is Pro (barcode, "2 eggs and toast" typed or dictated). No photo recognition.
// - Always in the code, switched per build (`FoodFeature.isEnabled`; off by default, FOOD_LOGGING=1 turns it on). Never delete it.
// Evidence: AND/DC/ACSM 2016 joint position (Thomas, Erdman & Burke): carbohydrate 3–5 / 5–7 / 6–10 / 8–12 g/kg/day
// by load, protein 1.2–2.0 g/kg/day and ~0.3 g/kg per meal, 5–10 mL/kg in the 2–4 h before exercise. These positions
// are for adults; for under-18s the app shows ranges to fuel *enough*, never limits.

/// The build's switch (owner, 2026-12-11: "Standard aus, aber im nächsten Build an"): off unless the build says YES
/// (FOOD_LOGGING=1 locally, testflight.yml's food_logging input). Missing key = off.
public enum FoodFeature {
    public static var isEnabled: Bool {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "FoodLoggingEnabled") as? String else { return false }
        return ["YES", "1", "TRUE"].contains(raw.uppercased())
    }
}

/// Per 100 g (or per entry once scaled).
public struct Nutrients: Codable, Sendable, Equatable, Hashable {
    public var kcal: Double
    public var protein: Double
    public var carbs: Double
    public var fat: Double
    public var fiber: Double?
    public var sugar: Double?

    public init(kcal: Double, protein: Double, carbs: Double, fat: Double, fiber: Double? = nil, sugar: Double? = nil) {
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
        self.sugar = sugar
    }

    public static let zero = Nutrients(kcal: 0, protein: 0, carbs: 0, fat: 0)

    /// These per-100 g values for `grams`.
    public func scaled(grams: Double) -> Nutrients {
        let f = max(0, grams) / 100
        return Nutrients(kcal: kcal * f, protein: protein * f, carbs: carbs * f, fat: fat * f,
                         fiber: fiber.map { $0 * f }, sugar: sugar.map { $0 * f })
    }

    public static func + (a: Nutrients, b: Nutrients) -> Nutrients {
        Nutrients(kcal: a.kcal + b.kcal, protein: a.protein + b.protein, carbs: a.carbs + b.carbs, fat: a.fat + b.fat,
                  fiber: (a.fiber ?? 0) + (b.fiber ?? 0), sugar: (a.sugar ?? 0) + (b.sugar ?? 0))
    }
}

/// A household measure: "1 cup", "1 slice" with its weight.
public struct FoodPortion: Codable, Sendable, Equatable, Hashable {
    public var label: String
    public var grams: Double
    public init(label: String, grams: Double) {
        self.label = label
        self.grams = grams
    }
}

public struct FoodItem: Codable, Sendable, Equatable, Hashable, Identifiable {
    public enum Source: String, Codable, Sendable { case usda, barcode, custom }

    /// "usda:171287", "barcode:4000417025005", "custom:<uuid>".
    public var id: String
    public var name: String
    public var brand: String?
    /// The database's group ("fruit", "grains", …); nil for barcodes and the athlete's own foods.
    public var group: String?
    public var per100: Nutrients
    public var portions: [FoodPortion]
    public var source: Source

    public init(id: String, name: String, brand: String? = nil, group: String? = nil, per100: Nutrients,
                portions: [FoodPortion] = [], source: Source) {
        self.id = id
        self.name = name
        self.brand = brand
        self.group = group
        self.per100 = per100
        self.portions = portions
        self.source = source
    }

    /// The name people read: USDA's "Bread, white, commercially prepared" stays recognisable but loses its
    /// cataloguing tail after the third part.
    public var displayName: String {
        guard source == .usda else { return name }
        let parts = name.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        return parts.prefix(3).joined(separator: ", ")
    }

    /// The portion a log starts from: the first household measure, else 100 g.
    public var defaultPortion: FoodPortion { portions.first ?? FoodPortion(label: "100 g", grams: 100) }
}

/// When in the day a food was eaten. Training slots exist because timing is the point for an athlete.
public enum MealSlot: String, Codable, Sendable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack, beforeTraining, duringTraining, afterTraining
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .snack: "Snack"
        case .beforeTraining: "Before training"
        case .duringTraining: "During training"
        case .afterTraining: "After training"
        }
    }

    /// The slot a new entry starts in, from the clock and today's training (the athlete can change it).
    public static func suggested(at date: Date, trainingStart: Date?, trainingMinutes: Int?, calendar: Calendar = .current) -> MealSlot {
        if let start = trainingStart {
            let end = start.addingTimeInterval(Double(max(trainingMinutes ?? 60, 1)) * 60)
            if date >= start.addingTimeInterval(-3 * 3600), date < start { return .beforeTraining }
            if date >= start, date < end { return .duringTraining }
            if date >= end, date < end.addingTimeInterval(2 * 3600) { return .afterTraining }
        }
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 4..<11: return .breakfast
        case 11..<15: return .lunch
        case 17..<22: return .dinner
        default: return .snack
        }
    }
}

public struct FoodEntry: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    /// "yyyy-MM-dd" (`DayKey`).
    public var day: String
    public var time: Date
    public var slot: MealSlot
    public var foodID: String
    /// Copied in, so an entry never changes when the database does.
    public var name: String
    public var grams: Double
    public var portionLabel: String?
    public var nutrients: Nutrients

    public init(id: String = UUID().uuidString, day: String, time: Date, slot: MealSlot, food: FoodItem, grams: Double,
                portionLabel: String? = nil) {
        self.id = id
        self.day = day
        self.time = time
        self.slot = slot
        self.foodID = food.id
        self.name = food.displayName
        self.grams = grams
        self.portionLabel = portionLabel
        self.nutrients = food.per100.scaled(grams: grams)
    }

    /// "2 slices · 60 g", "150 g".
    public var amountText: String {
        let g = "\(Int(grams.rounded())) g"
        return portionLabel.map { "\($0) · \(g)" } ?? g
    }
}

// MARK: - The day's targets

/// How hard the day is for fuelling, from what the plan and the watch know.
public enum FuelLoad: String, Codable, Sendable, CaseIterable {
    case rest, light, moderate, high, veryHigh

    /// Minutes of training and whether a game is in it (a game day is at least `high`).
    public static func from(trainingMinutes: Int, hardMinutes: Int = 0, game: Bool = false) -> FuelLoad {
        let minutes = max(0, trainingMinutes)
        var load: FuelLoad
        switch minutes {
        case 0: load = .rest
        case ..<45: load = .light
        case ..<90: load = .moderate
        case ..<240: load = .high
        default: load = .veryHigh
        }
        if hardMinutes >= 60, load == .moderate { load = .high }
        if game, load.rank < FuelLoad.high.rank { load = .high }
        return load
    }

    var rank: Int { FuelLoad.allCases.firstIndex(of: self) ?? 0 }

    public var word: String {
        switch self {
        case .rest: "Rest day"
        case .light: "Light day"
        case .moderate: "Training day"
        case .high: "Big day"
        case .veryHigh: "Very big day"
        }
    }

    /// Carbohydrate, g per kg body weight per day (AND/DC/ACSM 2016; rest uses the light band).
    public var carbsPerKg: ClosedRange<Double> {
        switch self {
        case .rest, .light: 3...5
        case .moderate: 5...7
        case .high: 6...10
        case .veryHigh: 8...12
        }
    }
}

public struct FuelTargets: Sendable, Equatable {
    public struct Band: Sendable, Equatable {
        public var low: Double
        public var high: Double
        public var unit: String
    }

    public var load: FuelLoad
    /// Nil without a body weight: the plate model speaks instead of grams.
    public var carbs: Band?
    public var protein: Band?
    /// Grams of protein a meal should bring (~0.3 g/kg).
    public var proteinPerMeal: Double?
    /// Water to aim for today, millilitres (a base plus training).
    public var waterML: Double
    /// Only when the athlete is 18+ and chose to see calories, their own number.
    public var calorieGoal: Double?
    public var showsCalories: Bool

    /// Under 18 the protein band is the position stand's lower part (growing athletes need enough, not more).
    public static func make(load: FuelLoad, weightKg: Double?, age: Int, trainingMinutes: Int,
                            caloriesOptIn: Bool, calorieGoal: Double?) -> FuelTargets {
        let adult = age >= 18
        let weight = weightKg.flatMap { (25...250).contains($0) ? $0 : nil }
        let carbs = weight.map { Band(low: (load.carbsPerKg.lowerBound * $0).rounded(), high: (load.carbsPerKg.upperBound * $0).rounded(), unit: "g") }
        let proteinPerKg: ClosedRange<Double> = adult ? 1.2...2.0 : 1.2...1.6
        let protein = weight.map { Band(low: (proteinPerKg.lowerBound * $0).rounded(), high: (proteinPerKg.upperBound * $0).rounded(), unit: "g") }
        // ~2 L base, +0.5 L per 30 minutes of training (sweat 0.3–2.4 L/h), capped at 5 L.
        let water = min(5000, 2000 + Double((max(0, trainingMinutes) + 29) / 30) * 500)
        let calories = adult && caloriesOptIn
        return FuelTargets(load: load, carbs: carbs, protein: protein,
                           proteinPerMeal: weight.map { (0.3 * $0).rounded() }, waterML: water,
                           calorieGoal: calories ? calorieGoal.flatMap { (1000...6000).contains($0) ? $0 : nil } : nil,
                           showsCalories: calories)
    }
}

/// What the athlete has logged against the targets, in calm words. Never "over", never "bad": past the top of a
/// range is just "covered"; under it, it only ever says what is still open — and only what was *logged*, because an
/// unlogged meal isn't an uneaten one.
public enum FuelReading {
    public enum State: String, Sendable { case open, close, covered }

    public static func state(_ value: Double, _ band: FuelTargets.Band) -> State {
        if value >= band.low { return .covered }
        if value >= band.low * 0.75 { return .close }
        return .open
    }

    /// 0 … 1 of the way to the band's low end (the dotted bar).
    public static func share(_ value: Double, _ band: FuelTargets.Band) -> Double {
        band.low > 0 ? min(1, max(0, value / band.low)) : 0
    }

    public static func line(name: String, value: Double, band: FuelTargets.Band) -> String {
        switch state(value, band) {
        case .covered: tr("\(name): enough for today")
        case .close: tr("\(name): about \(Int((band.low - value).rounded())) g still to go")
        case .open: tr("\(name): \(Int(value.rounded())) of \(Int(band.low))–\(Int(band.high)) g so far")
        }
    }
}

// MARK: - Search

public enum FoodSearch {
    /// Words people type that the USDA names spell differently.
    static let synonyms: [String: String] = [
        "fries": "french fried potatoes", "chips": "potato chips", "soda": "carbonated beverage", "coke": "cola",
        "oatmeal": "oats", "porridge": "oats", "pb": "peanut butter", "yoghurt": "yogurt", "ketchup": "catsup",
        "burger": "hamburger", "toast": "bread toasted", "pasta": "pasta cooked", "rice": "rice white cooked",
        "egg": "egg whole cooked", "eggs": "egg whole cooked", "banana": "bananas raw", "apple": "apples raw",
    ]

    static func tokens(_ text: String) -> [String] {
        text.lowercased()
            .folding(options: .diacriticInsensitive, locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    /// Every query word must start a word of the food's name; earlier and fuller matches rank higher; foods the
    /// athlete logged before come first. Plain foods ("Bananas, raw") beat dishes that only mention them.
    public static func search(_ query: String, in foods: [FoodItem], recent: [String: Int] = [:], limit: Int = 40) -> [FoodItem] {
        var q = query.lowercased().trimmingCharacters(in: .whitespaces)
        if let mapped = synonyms[q], !mapped.isEmpty { q = mapped }
        let words = tokens(q).map { $0.hasSuffix("s") && $0.count > 3 ? String($0.dropLast()) : $0 }
        guard !words.isEmpty else { return [] }
        var scored: [(FoodItem, Double)] = []
        for food in foods {
            let nameWords = tokens(food.name + " " + (food.brand ?? ""))
            var score = 0.0
            var matchedAll = true
            for (i, word) in words.enumerated() {
                guard let position = nameWords.firstIndex(where: { $0.hasPrefix(word) }) else { matchedAll = false; break }
                score += 10 - Double(min(position, 8)) - (i == 0 && position == 0 ? -6 : 0)
                if nameWords[position] == word || nameWords[position] == word + "s" { score += 2 }
            }
            guard matchedAll else { continue }
            score -= Double(nameWords.count) * 0.35
            if food.name.lowercased().contains("raw") { score += 1 }
            if let uses = recent[food.id] { score += 20 + Double(min(uses, 10)) }
            scored.append((food, score))
        }
        return scored.sorted { $0.1 != $1.1 ? $0.1 > $1.1 : $0.0.name < $1.0.name }.prefix(limit).map(\.0)
    }
}

// MARK: - "2 eggs and a slice of toast" (Pro)

/// Reads a meal written or dictated in a sentence into foods and amounts, on the phone (no server, no model
/// download): split into parts, read a number and a unit, find the food. The athlete checks and edits every line
/// before anything is saved.
public enum FoodSentence {
    public struct Line: Sendable, Equatable {
        public var text: String
        public var food: FoodItem?
        public var grams: Double
        public var portionLabel: String?
    }

    static let numberWords: [String: Double] = [
        "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "half": 0.5, "a half": 0.5,
        "couple": 2, "few": 3, "some": 1,
    ]
    /// Units with grams when the food has no matching household measure.
    static let units: [String: Double] = [
        "g": 1, "gram": 1, "grams": 1, "kg": 1000, "ml": 1, "l": 1000, "oz": 28.35, "cup": 240, "cups": 240,
        "tbsp": 15, "tablespoon": 15, "tablespoons": 15, "tsp": 5, "teaspoon": 5, "teaspoons": 5, "glass": 250,
        "glasses": 250, "bowl": 300, "bowls": 300, "slice": 30, "slices": 30, "piece": 50, "pieces": 50,
        "handful": 30, "handfuls": 30, "scoop": 30, "scoops": 30, "bar": 50, "bars": 50, "can": 330, "bottle": 500,
    ]
    static let fillers: Set<String> = ["of", "with", "and", "some", "the", "had", "ate", "i", "for", "my", "big", "small"]

    public static func parts(_ sentence: String) -> [String] {
        var text = " " + sentence.lowercased() + " "
        for joiner in [" and ", " with ", " plus ", " & ", "+", ",", ";", "\n", " then "] {
            text = text.replacingOccurrences(of: joiner, with: "|")
        }
        return text.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// One part: "2 slices toast" → 2 × slice, "toast".
    public static func amount(_ part: String) -> (count: Double, unit: String?, rest: String) {
        var words = FoodSearch.tokens(part.replacingOccurrences(of: "½", with: " half "))
        var count = 1.0
        if let first = words.first {
            if let n = Double(first) { count = n; words.removeFirst() }
            else if let n = numberWords[first] { count = n; words.removeFirst() }
        }
        // "200g" typed together.
        if let first = words.first, first.hasSuffix("g"), let n = Double(first.dropLast()) {
            return (n, "g", words.dropFirst().filter { !fillers.contains($0) }.joined(separator: " "))
        }
        var unit: String?
        if let first = words.first, units[first] != nil { unit = first; words.removeFirst() }
        let rest = words.filter { !fillers.contains($0) }.joined(separator: " ")
        return (count, unit, rest)
    }

    public static func read(_ sentence: String, foods: [FoodItem], recent: [String: Int] = [:]) -> [Line] {
        parts(sentence).map { part in
            let (count, unit, rest) = amount(part)
            let food = FoodSearch.search(rest, in: foods, recent: recent, limit: 1).first
            guard let food else { return Line(text: part, food: nil, grams: 0, portionLabel: nil) }
            if let unit, let perUnit = units[unit] {
                // A food's own measure wins over the generic one ("1 cup" of cereal isn't 240 g).
                if let own = food.portions.first(where: { $0.label.lowercased().contains(unit.hasSuffix("s") ? String(unit.dropLast()) : unit) }) {
                    let ownCount = Double(own.label.split(separator: " ").first.flatMap { Double($0) } ?? 1)
                    return Line(text: part, food: food, grams: (own.grams / max(ownCount, 0.01) * count).rounded(),
                                portionLabel: "\(format(count)) \(unit)")
                }
                return Line(text: part, food: food, grams: (perUnit * count).rounded(), portionLabel: unit == "g" ? nil : "\(format(count)) \(unit)")
            }
            let portion = food.defaultPortion
            return Line(text: part, food: food, grams: (portion.grams * count).rounded(),
                        portionLabel: count == 1 ? portion.label : "\(format(count)) × \(portion.label)")
        }
    }

    static func format(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
    }
}

// MARK: - Barcodes

/// Open Food Facts' product answer → a food. Only the barcode number is ever sent (no account, nothing about the
/// athlete); its data is "indicative", so the athlete sees and can change the numbers before saving.
public enum OpenFoodFacts {
    public static func url(barcode: String) -> URL? {
        let digits = barcode.filter(\.isNumber)
        guard (8...14).contains(digits.count) else { return nil }
        return URL(string: "https://world.openfoodfacts.org/api/v2/product/\(digits).json?fields=product_name,brands,nutriments,serving_quantity,serving_size")
    }

    public static func food(barcode: String, json: Data) -> FoodItem? {
        guard let object = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              (object["status"] as? Int) == 1 || (object["status"] as? String) == "1" || object["product"] != nil,
              let product = object["product"] as? [String: Any],
              let n = product["nutriments"] as? [String: Any]
        else { return nil }
        func value(_ key: String) -> Double? {
            if let d = n[key] as? Double { return d }
            if let i = n[key] as? Int { return Double(i) }
            if let s = n[key] as? String { return Double(s) }
            return nil
        }
        guard let carbs = value("carbohydrates_100g"), let protein = value("proteins_100g") else { return nil }
        let fat = value("fat_100g") ?? 0
        let kcal = value("energy-kcal_100g") ?? (value("energy_100g").map { $0 / 4.184 }) ?? (carbs * 4 + protein * 4 + fat * 9)
        let name = (product["product_name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? tr("Product \(barcode)")
        let brand = (product["brands"] as? String)?.split(separator: ",").first.map { String($0).trimmingCharacters(in: .whitespaces) }
        var portions: [FoodPortion] = []
        if let grams = (product["serving_quantity"] as? Double) ?? (product["serving_quantity"] as? String).flatMap(Double.init), grams > 0 {
            portions.append(FoodPortion(label: (product["serving_size"] as? String) ?? "1 serving", grams: grams))
        }
        return FoodItem(id: "barcode:\(barcode.filter(\.isNumber))", name: name, brand: brand, group: nil,
                        per100: Nutrients(kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                                          fiber: value("fiber_100g"), sugar: value("sugars_100g")),
                        portions: portions, source: .barcode)
    }
}

// MARK: - The bundled database's file

/// The compact JSON `content/scripts/usdaFoods.mjs` writes.
public enum USDAFoodFile {
    struct File: Decodable {
        struct Row: Decodable {
            let id: Int
            let n: String
            let g: String?
            let k: Double
            let p: Double
            let c: Double
            let f: Double
            let fi: Double?
            let s: Double?
            let u: [[PortionValue]]?
        }
        let foods: [Row]
    }

    enum PortionValue: Decodable {
        case text(String), number(Double)
        init(from decoder: Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let d = try? c.decode(Double.self) { self = .number(d) } else { self = .text(try c.decode(String.self)) }
        }
    }

    public static func decode(_ data: Data) -> [FoodItem] {
        guard let file = try? JSONDecoder().decode(File.self, from: data) else { return [] }
        return file.foods.map { row in
            let portions: [FoodPortion] = (row.u ?? []).compactMap { pair in
                guard pair.count == 2, case .text(let label) = pair[0], case .number(let grams) = pair[1] else { return nil }
                return FoodPortion(label: label, grams: grams)
            }
            return FoodItem(id: "usda:\(row.id)", name: row.n, group: row.g,
                            per100: Nutrients(kcal: row.k, protein: row.p, carbs: row.c, fat: row.f, fiber: row.fi, sugar: row.s),
                            portions: portions, source: .usda)
        }
    }
}
