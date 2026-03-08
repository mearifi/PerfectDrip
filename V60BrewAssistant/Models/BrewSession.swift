import Foundation

struct BrewSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    let waterGrams: Double
    let coffeeGrams: Double
    let ratioValue: Double
    var rating: Int?   // 1–5 stars, optional
    var beanId: UUID?  // linked bean from Bean Stash

    init(recipe: BrewRecipe) {
        self.id = UUID()
        self.date = Date()
        self.waterGrams = recipe.waterGrams
        self.coffeeGrams = recipe.coffeeGrams
        self.ratioValue = recipe.ratioValue
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }

    var ratioLabel: String { "1:\(Int(ratioValue))" }
    var formattedWater: String { "\(Int(waterGrams))g" }
    var formattedCoffee: String { String(format: "%.1fg", coffeeGrams) }
}
