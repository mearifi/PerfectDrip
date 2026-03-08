import Foundation

@MainActor
final class HistoryStore: ObservableObject {

    @Published private(set) var sessions: [BrewSession] = []

    private let storageKey = "brew_history_v1"

    init() {
        load()
    }

    // MARK: - Public API

    func save(_ session: BrewSession) {
        sessions.insert(session, at: 0)
        persist()
    }

    func rate(_ session: BrewSession, stars: Int) {
        guard let idx = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[idx].rating = stars
        persist()
    }

    func delete(at offsets: IndexSet) {
        sessions.remove(atOffsets: offsets)
        persist()
    }

    func deleteAll() {
        sessions = []
        persist()
    }

    func update(_ session: BrewSession) {
        guard let idx = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[idx] = session
        persist()
    }

    func linkBean(_ beanId: UUID?, to session: BrewSession) {
        guard let idx = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[idx].beanId = beanId
        persist()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([BrewSession].self, from: data)
        else { return }
        sessions = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(encoded, forKey: storageKey)
    }
}
