import Foundation
import Observation
import WatchColorCore

@Observable
@MainActor
final class AppViewModel {
    private let store: ProgressStore
    private(set) var savedByArtwork: [String: [String: String]]

    init(store: ProgressStore = ProgressStore()) {
        self.store = store
        self.savedByArtwork = store.loadAll()
    }

    func colors(for artworkId: String) -> [String: String] {
        savedByArtwork[artworkId] ?? [:]
    }

    func save(colors: [String: String], for artworkId: String) {
        if colors.isEmpty {
            savedByArtwork.removeValue(forKey: artworkId)
        } else {
            savedByArtwork[artworkId] = colors
        }
        store.saveColors(colors, for: artworkId)
    }

    func completionRatio(for artwork: ColoringArtwork) -> Double {
        guard !artwork.regions.isEmpty else { return 0 }
        let colored = colors(for: artwork.id).count
        return min(1.0, Double(colored) / Double(artwork.regions.count))
    }

    func isComplete(_ artwork: ColoringArtwork) -> Bool {
        !artwork.regions.isEmpty && colors(for: artwork.id).count >= artwork.regions.count
    }
}
