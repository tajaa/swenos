import Foundation
import StoreKit

@MainActor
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
        isCheckingStatus = true

        defer {
            isCheckingStatus = false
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
    }

    // Update premium status
    func updatePremiumStatus(isPremium: Bool) {
        self.isPremium = isPremium
        UserDefaults.standard.set(isPremium, forKey: premiumStatusKey)

        // Sync to iCloud
        iCloudSyncManager.shared.syncPremiumStatus(isPremium: isPremium)

        print("✅ Premium status: \(isPremium ? "Active" : "Not Active")")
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

// Extension to make checkVerified accessible to PremiumManager
extension StoreKitManager {
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw PurchaseError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}
