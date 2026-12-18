import Foundation

struct SharedShelfItem: Codable, Identifiable {
    let id: UUID
    let title: String
    let type: String
    let createdAt: Date
}

enum ShelfSharedStore {
    static let suiteName = "group.com.example.notchyx"
    private static let key = "notchyx_shelf_items_v1"

    static func load() -> [SharedShelfItem] {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: key),
              let items = try? JSONDecoder().decode([SharedShelfItem].self, from: data) else { return [] }
        return items
    }

    static func save(_ items: [SharedShelfItem]) {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = try? JSONEncoder().encode(items) else { return }
        defaults.set(data, forKey: key)
    }

    static func append(title: String, type: String) {
        var current = load()
        current.insert(SharedShelfItem(id: UUID(), title: title, type: type, createdAt: Date()), at: 0)
        save(Array(current.prefix(50)))
    }
}
