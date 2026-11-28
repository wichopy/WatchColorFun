import Foundation

/// Persists kids' coloring progress locally on the Apple Watch so drawings stay saved.
public final class ProgressStore: @unchecked Sendable {
    private let defaults: UserDefaults
    private let storageKey = "watchColorFun.savedDrawings.v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func loadAll() -> [String: [String: String]] {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([String: [String: String]].self, from: data)
        else {
            return [:]
        }
        return decoded
    }

    public func loadColors(for artworkId: String) -> [String: String] {
        loadAll()[artworkId] ?? [:]
    }

    public func saveColors(_ colors: [String: String], for artworkId: String) {
        var all = loadAll()
        if colors.isEmpty {
            all.removeValue(forKey: artworkId)
        } else {
            all[artworkId] = colors
        }
        if let data = try? JSONEncoder().encode(all) {
            defaults.set(data, forKey: storageKey)
        }
    }

    public func clearAll() {
        defaults.removeObject(forKey: storageKey)
    }
}
