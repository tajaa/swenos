import Foundation
import Combine

@MainActor
class iCloudSyncManager: ObservableObject {
    static let shared = iCloudSyncManager()

    @Published private(set) var isSyncing = false
    @Published private(set) var isCloudAvailable = false

    private let cloudStore = NSUbiquitousKeyValueStore.default

    // Keys for iCloud storage
    private enum CloudKey: String {
        case favorites = "favorites"
        case lastPlayedSounds = "lastPlayedSounds"
        case volume = "volume"
        case timerDuration = "timerDuration"
        case premiumStatus = "premiumStatus"
    }

    private init() {
        checkCloudAvailability()
    }

    // Start observing iCloud changes
    func startObserving() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(cloudStoreDidChange),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: cloudStore
        )

        // Sync initial data
        cloudStore.synchronize()
        isCloudAvailable = true

        print("✅ iCloud sync started")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Cloud availability

    private func checkCloudAvailability() {
        // Check if iCloud is available
        if FileManager.default.ubiquityIdentityToken != nil {
            isCloudAvailable = true
            print("✅ iCloud available")
        } else {
            isCloudAvailable = false
            print("⚠️ iCloud not available")
        }
    }

    // MARK: - Sync methods

    func syncFavorites(_ favorites: [UUID]) {
        guard isCloudAvailable else { return }

        let favoriteStrings = favorites.map { $0.uuidString }
        cloudStore.set(favoriteStrings, forKey: CloudKey.favorites.rawValue)
        cloudStore.synchronize()
    }

    func getFavorites() -> [UUID] {
        guard isCloudAvailable else { return [] }

        guard let favoriteStrings = cloudStore.array(forKey: CloudKey.favorites.rawValue) as? [String] else {
            return []
        }

        return favoriteStrings.compactMap { UUID(uuidString: $0) }
    }

    func syncPlaybackState(sounds: [ActiveSound]) {
        guard isCloudAvailable else { return }

        let soundIDs = sounds.map { $0.sound.id.uuidString }
        cloudStore.set(soundIDs, forKey: CloudKey.lastPlayedSounds.rawValue)
        cloudStore.synchronize()
    }

    func getLastPlayedSounds() -> [UUID] {
        guard isCloudAvailable else { return [] }

        guard let soundIDs = cloudStore.array(forKey: CloudKey.lastPlayedSounds.rawValue) as? [String] else {
            return []
        }

        return soundIDs.compactMap { UUID(uuidString: $0) }
    }

    func syncVolume(volume: Float) {
        guard isCloudAvailable else { return }

        cloudStore.set(volume, forKey: CloudKey.volume.rawValue)
        cloudStore.synchronize()
    }

    func getVolume() -> Float? {
        guard isCloudAvailable else { return nil }

        let volume = cloudStore.double(forKey: CloudKey.volume.rawValue)
        return volume > 0 ? Float(volume) : nil
    }

    func syncTimerSettings(_ settings: TimerSettings) {
        guard isCloudAvailable else { return }

        cloudStore.set(settings.duration, forKey: CloudKey.timerDuration.rawValue)
        cloudStore.synchronize()
    }

    func getTimerDuration() -> TimeInterval? {
        guard isCloudAvailable else { return nil }

        let duration = cloudStore.double(forKey: CloudKey.timerDuration.rawValue)
        return duration > 0 ? duration : nil
    }

    func syncPremiumStatus(isPremium: Bool) {
        guard isCloudAvailable else { return }

        cloudStore.set(isPremium, forKey: CloudKey.premiumStatus.rawValue)
        cloudStore.synchronize()
    }

    func getPremiumStatus() -> Bool {
        guard isCloudAvailable else { return false }

        return cloudStore.bool(forKey: CloudKey.premiumStatus.rawValue)
    }

    // MARK: - Change handling

    @objc private func cloudStoreDidChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let changeReason = userInfo[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int else {
            return
        }

        // Handle different change reasons
        switch changeReason {
        case NSUbiquitousKeyValueStoreServerChange,
             NSUbiquitousKeyValueStoreInitialSyncChange:
            print("☁️ iCloud data changed, syncing...")
            cloudStore.synchronize()

        case NSUbiquitousKeyValueStoreQuotaViolationChange:
            print("⚠️ iCloud quota exceeded")

        case NSUbiquitousKeyValueStoreAccountChange:
            print("⚠️ iCloud account changed")
            checkCloudAvailability()

        default:
            break
        }
    }

    // Force sync
    func forceSync() {
        guard isCloudAvailable else { return }

        isSyncing = true
        cloudStore.synchronize()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isSyncing = false
        }
    }
}
