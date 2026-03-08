import SwiftUI
import Combine

// MARK: - Input Mode

enum InputMode {
    case water, people
}

// MARK: - Brew Phase

enum BrewPhase: Equatable {
    case idle
    case running(stageIndex: Int)
    case complete
}

// MARK: - BrewViewModel

@MainActor
final class BrewViewModel: ObservableObject {

    // MARK: Input state
    @Published var inputMode: InputMode = .water
    @Published var waterInput: String = ""
    @Published var peopleCount: Int = 2
    @Published var selectedRatio: BrewRatio = .standard

    // MARK: Active profile (nil = use selectedRatio)
    @Published private(set) var activeProfile: BrewProfile?

    // MARK: Computed recipe
    @Published private(set) var recipe: BrewRecipe?

    // MARK: Brew guide state
    @Published private(set) var phase: BrewPhase = .idle
    @Published private(set) var elapsedSeconds: TimeInterval = 0
    @Published private(set) var currentStageIndex: Int = 0

    // MARK: - Profile management

    func selectProfile(_ profile: BrewProfile) {
        activeProfile = profile
    }

    func clearProfile() {
        activeProfile = nil
    }

    // MARK: - Effective settings (profile overrides manual ratio)

    /// True when iced, regardless of source
    var effectiveIsIced: Bool {
        activeProfile?.isIced ?? selectedRatio.isIced
    }

    /// Ratio value for display in InputView table etc.
    var effectiveRatioValue: Double {
        activeProfile?.ratio ?? selectedRatio.rawValue
    }

    // MARK: - Validation

    var waterValidationError: String? {
        guard !waterInput.isEmpty else { return nil }
        guard let w = Double(waterInput) else { return "Enter a number" }
        if w < 200  { return "Minimum 200g" }
        if w > 1200 { return "Maximum 1200g" }
        return nil
    }

    var canCalculate: Bool {
        switch inputMode {
        case .water:
            guard let w = Double(waterInput) else { return false }
            return w >= 200 && w <= 1200
        case .people:
            return peopleCount >= 1 && peopleCount <= 6
        }
    }

    // MARK: - Calculation

    func calculate() {
        switch inputMode {
        case .water:
            guard let w = Double(waterInput) else { return }
            if let profile = activeProfile {
                recipe = BrewRecipe.calculate(waterGrams: w, profile: profile)
            } else {
                recipe = BrewRecipe.calculate(waterGrams: w, ratio: selectedRatio)
            }
        case .people:
            if let profile = activeProfile {
                recipe = BrewRecipe.calculate(people: peopleCount, profile: profile)
            } else {
                recipe = BrewRecipe.calculate(people: peopleCount, ratio: selectedRatio)
            }
        }
    }

    // MARK: - Timer

    private var timerCancellable: AnyCancellable?
    private let tickInterval: TimeInterval = 0.1

    func startBrew() {
        guard recipe != nil else { return }
        elapsedSeconds = 0
        currentStageIndex = 0
        phase = .running(stageIndex: 0)
        scheduleTimer()
    }

    func stopBrew() {
        timerCancellable?.cancel()
        phase = .idle
        elapsedSeconds = 0
        currentStageIndex = 0
    }

    func resetBrew() { stopBrew() }

    private func scheduleTimer() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: tickInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                Task { @MainActor [weak self] in self?.tick() }
            }
    }

    private func tick() {
        guard case .running = phase, let recipe else { return }
        elapsedSeconds += tickInterval

        let stages = recipe.stages
        var newIndex = stages.count - 1
        for (i, stage) in stages.enumerated() {
            if i + 1 < stages.count, elapsedSeconds < stages[i + 1].triggerTime {
                newIndex = i; break
            }
        }

        if newIndex != currentStageIndex {
            currentStageIndex = newIndex
            phase = .running(stageIndex: newIndex)
            triggerHaptic()
        }

        let lastStage = stages[stages.count - 1]
        if elapsedSeconds >= lastStage.triggerTime + lastStage.duration {
            timerCancellable?.cancel()
            phase = .complete
            triggerCompletionHaptic()
        }
    }

    // MARK: - Haptics

    private func triggerHaptic() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    private func triggerCompletionHaptic() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    // MARK: - Convenience

    var currentStage: PourStage? {
        guard let recipe, currentStageIndex < recipe.stages.count else { return nil }
        return recipe.stages[currentStageIndex]
    }

    var elapsedFormatted: String { formatTime(elapsedSeconds) }

    var stageProgress: Double {
        guard let stage = currentStage else { return 0 }
        let elapsed = elapsedSeconds - stage.triggerTime
        return min(max(elapsed / stage.duration, 0), 1)
    }

    var overallProgress: Double {
        guard let recipe else { return 0 }
        let last = recipe.stages[recipe.stages.count - 1]
        return min(elapsedSeconds / (last.triggerTime + last.duration), 1.0)
    }

    var stageTimeRemaining: TimeInterval {
        guard let stage = currentStage else { return 0 }
        return max((stage.triggerTime + stage.duration) - elapsedSeconds, 0)
    }

    var stageTimeRemainingFormatted: String { formatTime(stageTimeRemaining) }

    var isJustEnteredStage: Bool {
        guard let stage = currentStage else { return false }
        return (elapsedSeconds - stage.triggerTime) < 2.0
    }

    var nextStage: PourStage? {
        guard let recipe else { return nil }
        let next = currentStageIndex + 1
        guard next < recipe.stages.count else { return nil }
        return recipe.stages[next]
    }

    private func formatTime(_ t: TimeInterval) -> String {
        let i = Int(t)
        return String(format: "%d:%02d", i / 60, i % 60)
    }
}
