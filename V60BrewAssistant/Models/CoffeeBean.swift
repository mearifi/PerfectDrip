import Foundation

// MARK: - Enums

enum RoastLevel: String, Codable, CaseIterable, Identifiable {
    case light  = "Light"
    case medium = "Medium"
    case dark   = "Dark"

    var id: String { rawValue }
}

enum ProcessType: String, Codable, CaseIterable, Identifiable {
    case washed   = "Washed"
    case natural  = "Natural"
    case honey    = "Honey"
    case anaerobic = "Anaerobic"
    case wetHulled = "Wet Hulled"
    case other    = "Other"

    var id: String { rawValue }
}

// MARK: - CoffeeBean

struct CoffeeBean: Identifiable, Codable, Equatable {
    var id: UUID         = UUID()
    var roaster: String  = ""
    var name: String     = ""
    var origin: String   = ""
    var process: ProcessType  = .washed
    var roastLevel: RoastLevel = .medium
    var flavorNotes: [String] = []
    var altitude: String = ""
    var variety: String  = ""
    var roastDate: Date? = nil
    var notes: String    = ""
    var photoData: Data? = nil
    var createdAt: Date  = Date()

    // MARK: Computed helpers

    var displayName: String {
        if !name.isEmpty    { return name }
        if !roaster.isEmpty { return roaster }
        return "Unknown Bean"
    }

    var shortDescription: String {
        var parts: [String] = []
        if !origin.isEmpty { parts.append(origin) }
        parts.append(roastLevel.rawValue)
        parts.append(process.rawValue)
        return parts.joined(separator: " · ")
    }

    var flavorLabel: String {
        flavorNotes.prefix(3).joined(separator: ", ")
    }
}
