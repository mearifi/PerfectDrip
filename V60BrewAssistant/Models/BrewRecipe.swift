import Foundation

struct BrewRecipe: Equatable {
    let waterGrams: Double      // total drink volume
    let coffeeGrams: Double
    let ratioValue: Double      // e.g. 16.0 or 15.5
    let isIced: Bool
    let waterTempC: Int
    let stages: [PourStage]

    static func == (lhs: BrewRecipe, rhs: BrewRecipe) -> Bool {
        lhs.waterGrams  == rhs.waterGrams  &&
        lhs.coffeeGrams == rhs.coffeeGrams &&
        lhs.ratioValue  == rhs.ratioValue  &&
        lhs.isIced      == rhs.isIced
    }

    // MARK: - Display helpers

    /// "1:16" or "1:15.5"
    var ratioLabel: String {
        ratioValue.truncatingRemainder(dividingBy: 1) == 0
            ? "1:\(Int(ratioValue))"
            : String(format: "1:%.1f", ratioValue)
    }

    /// Hot water actually poured during brew (60% of total for iced, all for hot)
    var brewingWaterGrams: Double {
        isIced ? (waterGrams * 0.60).rounded() : waterGrams
    }

    var iceGrams: Double? {
        guard isIced else { return nil }
        return waterGrams - brewingWaterGrams
    }

    var formattedCoffee: String       { String(format: "%.1fg", coffeeGrams) }
    var formattedWater: String        { "\(Int(waterGrams))g" }
    var formattedBrewingWater: String { "\(Int(brewingWaterGrams))g" }
    var formattedIce: String?         { iceGrams.map { "\(Int($0))g" } }
    var formattedTemp: String         { "\(waterTempC)°C" }

    var grindRecommendation: String { "Medium–Coarse" }

    // MARK: - Internal settings carrier

    private struct BrewSettings {
        var ratio: Double
        var isIced: Bool
        var waterTempC: Int
        var bloomDuration: Int
        var bloomMultiplier: Double
    }

    // MARK: - Public factory methods

    static func calculate(waterGrams: Double, ratio: BrewRatio) -> BrewRecipe {
        calculate(waterGrams: waterGrams, settings: BrewSettings(
            ratio: ratio.rawValue,
            isIced: ratio.isIced,
            waterTempC: 94,
            bloomDuration: 45,
            bloomMultiplier: 2.5
        ))
    }

    static func calculate(people: Int, ratio: BrewRatio) -> BrewRecipe {
        calculate(waterGrams: Double(people) * 200, ratio: ratio)
    }

    static func calculate(waterGrams: Double, profile: BrewProfile) -> BrewRecipe {
        calculate(waterGrams: waterGrams, settings: BrewSettings(
            ratio: profile.ratio,
            isIced: profile.isIced,
            waterTempC: profile.waterTempC,
            bloomDuration: profile.bloomDuration,
            bloomMultiplier: profile.bloomMultiplier
        ))
    }

    static func calculate(people: Int, profile: BrewProfile) -> BrewRecipe {
        calculate(waterGrams: Double(people) * 200, profile: profile)
    }

    // MARK: - Core calculation

    private static func calculate(waterGrams: Double, settings: BrewSettings) -> BrewRecipe {
        let brewingWater = settings.isIced
            ? (waterGrams * 0.60).rounded()
            : waterGrams

        let coffee = (brewingWater / settings.ratio * 10).rounded() / 10
        let bloom  = (coffee * settings.bloomMultiplier * 10).rounded() / 10

        let first  = (brewingWater * 0.60).rounded()
        let second = (brewingWater * 0.80).rounded()
        let final  = brewingWater

        let bloomEnd = TimeInterval(settings.bloomDuration)

        let finalInstruction = settings.isIced
            ? "Add remaining hot water. The brew will drip onto the ice below."
            : "Add remaining water. Stop pouring and allow full drawdown."

        let stages: [PourStage] = [
            PourStage(
                name: "Bloom",
                instruction: "Pour slowly and evenly to wet all grounds. Start in the center, spiral outward.",
                cumulativeTarget: bloom,
                triggerTime: 0,
                duration: bloomEnd
            ),
            PourStage(
                name: "First Pour",
                instruction: "Pour in a slow, steady circular motion from center outward.",
                cumulativeTarget: first,
                triggerTime: bloomEnd,
                duration: 30
            ),
            PourStage(
                name: "Second Pour",
                instruction: "Continue pouring in a circular motion. Keep the bed saturated.",
                cumulativeTarget: second,
                triggerTime: bloomEnd + 30,
                duration: 30
            ),
            PourStage(
                name: "Final Pour",
                instruction: finalInstruction,
                cumulativeTarget: final,
                triggerTime: bloomEnd + 60,
                duration: 75
            )
        ]

        return BrewRecipe(
            waterGrams: waterGrams,
            coffeeGrams: coffee,
            ratioValue: settings.ratio,
            isIced: settings.isIced,
            waterTempC: settings.waterTempC,
            stages: stages
        )
    }
}
