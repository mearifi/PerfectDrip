import Foundation

struct BrewProfile: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var ratio: Double           // ratio divisor e.g. 15.5 means 1:15.5
    var waterTempC: Int         // 80–100°C
    var bloomDuration: Int      // 20–60 seconds
    var bloomMultiplier: Double // bloom water = coffee × this (default 2.5)
    var isIced: Bool            // iced method (60% hot water, 40% ice)
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        ratio: Double = 16,
        waterTempC: Int = 94,
        bloomDuration: Int = 45,
        bloomMultiplier: Double = 2.5,
        isIced: Bool = false,
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.ratio = ratio
        self.waterTempC = waterTempC
        self.bloomDuration = bloomDuration
        self.bloomMultiplier = bloomMultiplier
        self.isIced = isIced
        self.notes = notes
        self.createdAt = createdAt
    }

    /// "1:16" or "1:15.5"
    var ratioLabel: String {
        ratio.truncatingRemainder(dividingBy: 1) == 0
            ? "1:\(Int(ratio))"
            : String(format: "1:%.1f", ratio)
    }

    var tempLabel: String { "\(waterTempC)°C" }
    var bloomLabel: String { "\(bloomDuration)s" }
}
