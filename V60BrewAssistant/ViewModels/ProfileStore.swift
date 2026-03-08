import Foundation

@MainActor
final class ProfileStore: ObservableObject {

    @Published private(set) var profiles: [BrewProfile] = []

    private let storageKey = "brew_profiles_v1"

    init() { load() }

    // MARK: - Public API

    func save(_ profile: BrewProfile) {
        if let idx = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[idx] = profile
        } else {
            profiles.append(profile)
        }
        persist()
    }

    func delete(_ profile: BrewProfile) {
        profiles.removeAll { $0.id == profile.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        profiles.remove(atOffsets: offsets)
        persist()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([BrewProfile].self, from: data)
        else { return }
        profiles = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(profiles) else { return }
        UserDefaults.standard.set(encoded, forKey: storageKey)
    }
}
