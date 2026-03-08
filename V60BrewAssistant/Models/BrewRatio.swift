import Foundation

enum BrewRatio: Double, CaseIterable, Identifiable, Codable {
    case iced     = 13
    case strong   = 15
    case standard = 16
    case light    = 17

    var id: Double { rawValue }

    var label: String {
        switch self {
        case .iced:     return "1:13 — Iced"
        case .strong:   return "1:15 — Strong"
        case .standard: return "1:16 — Standard"
        case .light:    return "1:17 — Light"
        }
    }

    var shortLabel: String { "1:\(Int(rawValue))" }

    var isIced: Bool { self == .iced }
}
