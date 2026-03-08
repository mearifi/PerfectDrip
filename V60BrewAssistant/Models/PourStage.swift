import Foundation

struct PourStage: Identifiable {
    let id = UUID()
    let name: String
    let instruction: String
    /// Cumulative water target in grams at the end of this stage
    let cumulativeTarget: Double
    /// When the timer should trigger the start of this stage (seconds from brew start)
    let triggerTime: TimeInterval
    /// How long this stage lasts before the next one begins (seconds)
    let duration: TimeInterval

    var formattedTarget: String {
        "\(Int(cumulativeTarget))g"
    }

    var formattedTriggerTime: String {
        let m = Int(triggerTime) / 60
        let s = Int(triggerTime) % 60
        return String(format: "%d:%02d", m, s)
    }
}
