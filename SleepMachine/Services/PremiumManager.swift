import Foundation
import StoreKit

class PremiumManager: ObservableObject {
    static let shared = PremiumManager()

    @Published private(set) var isPremium: Bool = false
    @Published private(set) var isCheckingStatus: Bool = false

    private let premiumStatusKey = "isPremiumUnlocked"

    private init() {
        // Load cached premium status
        isPremium = UserDefaults.standard.bool(forKey: premiumStatusKey)
    }

    // Check premium status on app launch
    func checkPremiumStatus() async {
        await MainActor.run {
            isCheckingStatus = true
        }

        // Check for valid transactions
        var hasPremium = false

        for await result in Transaction.currentEntitlements {
            if let transaction = try? StoreKitManager.shared.checkVerified(result) {
                if transaction.productID == StoreKitManager.premiumProductID {
                    hasPremium = true
                    await transaction.finish()
                    break
                }
            }
        }

        updatePremiumStatus(isPremium: hasPremium)

        await MainActor.run {
            isCheckingStatus = false
        }
    }

    // Update premium status
    func updatePremiumStatus(isPremium: Bool) {
        Task { @MainActor in
            self.isPremium = isPremium
            UserDefaults.standard.set(isPremium, forKey: premiumStatusKey)

            print("✅ Premium status: \(isPremium ? "Active" : "Not Active")")
        }

        // Sync to iCloud (can happen async in background)
        Task { @MainActor in
            iCloudSyncManager.shared.syncPremiumStatus(isPremium: isPremium)
        }
    }

    // Check if a sound can be played
    func canPlaySound(_ sound: Sound) -> Bool {
        if !sound.isPremium {
            return true // Free sounds always available
        }
        return isPremium
    }

    // Check if feature is available
    func canAccessFeature(_ feature: PremiumFeature) -> Bool {
        switch feature {
        case .basicSounds:
            return true
        case .premiumSounds, .soundMixing, .extendedTimer, .fadeControls:
            return isPremium
        }
    }
}

enum PremiumFeature {
    case basicSounds
    case premiumSounds
    case soundMixing
    case extendedTimer
    case fadeControls
}
