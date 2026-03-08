import Foundation

@MainActor
final class BeanStore: ObservableObject {

    @Published private(set) var beans: [CoffeeBean] = []

    private let storageKey = "beans_v1"

    init() { load() }

    // MARK: - Public API

    /// Insert a new bean or update an existing one (matched by id).
    func save(_ bean: CoffeeBean) {
        if let idx = beans.firstIndex(where: { $0.id == bean.id }) {
            beans[idx] = bean
        } else {
            beans.insert(bean, at: 0)
        }
        persist()
    }

    func delete(_ bean: CoffeeBean) {
        beans.removeAll { $0.id == bean.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        beans.remove(atOffsets: offsets)
        persist()
    }

    func bean(with id: UUID) -> CoffeeBean? {
        beans.first { $0.id == id }
    }

    // MARK: - Persistence

    private func load() {
        guard let data    = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([CoffeeBean].self, from: data)
        else { return }
        beans = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(beans) else { return }
        UserDefaults.standard.set(encoded, forKey: storageKey)
    }
}
