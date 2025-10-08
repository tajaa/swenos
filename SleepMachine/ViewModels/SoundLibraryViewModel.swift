import Foundation
import SwiftUI

@MainActor
class SoundLibraryViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedCategory: SoundCategory?
    @Published var favorites: Set<UUID> = []
    @Published var showPremiumUpsell = false

    private let premiumManager = PremiumManager.shared
    private let audioManager = AudioManager.shared
    private let iCloudSync = iCloudSyncManager.shared

    init() {
        loadFavorites()
    }

    // MARK: - Computed properties

    var filteredSounds: [Sound] {
        var sounds = Sound.allSounds

        // Filter by category
        if let category = selectedCategory {
            sounds = sounds.filter { $0.category == category }
        }

        // Filter by search text
        if !searchText.isEmpty {
            sounds = sounds.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }

        // Sort: free first, then by name
        return sounds.sorted { sound1, sound2 in
            if sound1.isPremium != sound2.isPremium {
                return !sound1.isPremium
            }
            return sound1.name < sound2.name
        }
    }

    var freeSounds: [Sound] {
        Sound.freeSounds
    }

    var premiumSounds: [Sound] {
        Sound.premiumSounds
    }

    var soundsByCategory: [SoundCategory: [Sound]] {
        Dictionary(grouping: Sound.allSounds) { $0.category }
    }

    // MARK: - Actions

    func playSound(_ sound: Sound) {
        // Check if sound is premium and user has access
        if sound.isPremium && !premiumManager.isPremium {
            showPremiumUpsell = true
            return
        }

        audioManager.playSound(sound)
    }

    func toggleFavorite(_ sound: Sound) {
        if favorites.contains(sound.id) {
            favorites.remove(sound.id)
        } else {
            favorites.insert(sound.id)
        }

        saveFavorites()
    }

    func isFavorite(_ sound: Sound) -> Bool {
        favorites.contains(sound.id)
    }

    // MARK: - Persistence

    private func loadFavorites() {
        // Load from iCloud if available
        let cloudFavorites = iCloudSync.getFavorites()
        if !cloudFavorites.isEmpty {
            favorites = Set(cloudFavorites)
            return
        }

        // Otherwise load from UserDefaults
        if let data = UserDefaults.standard.data(forKey: "favorites"),
           let savedFavorites = try? JSONDecoder().decode(Set<UUID>.self, from: data) {
            favorites = savedFavorites
        }
    }

    private func saveFavorites() {
        // Save to UserDefaults
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: "favorites")
        }

        // Sync to iCloud
        iCloudSync.syncFavorites(Array(favorites))
    }
}
