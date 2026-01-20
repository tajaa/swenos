import Foundation
import StoreKit
import Combine

class PremiumManager: ObservableObject {
    static let shared = PremiumManager()

    @Published private(set) var isPremium: Bool = false
    @Published private(set) var isCheckingStatus: Bool = false
    // TODO: Uncomment after adding RevenueCat files to Xcode project
    // @Published var subscriptionStatus: PremiumSubscriptionStatus = .free

    private let premiumStatusKey = "isPremiumUnlocked"
    private let revenueCatMigratedKey = "hasCompletedRevenueCatMigration"
    private var cancellables = Set<AnyCancellable>()

    private init() {
        // Load cached premium status
        isPremium = UserDefaults.standard.bool(forKey: premiumStatusKey)

        // TODO: Uncomment after adding RevenueCat files to Xcode project
        // Subscribe to RevenueCat status changes
        // RevenueCatManager.shared.$subscriptionStatus
        //     .receive(on: DispatchQueue.main)
        //     .sink { [weak self] status in
        //         self?.subscriptionStatus = status
        //         self?.updatePremiumStatus(isPremium: status.isActive && status.tier == .pro)
        //     }
        //     .store(in: &cancellables)
    }

    // Check premium status on app launch
    func checkPremiumStatus() async {
        await MainActor.run {
            isCheckingStatus = true
        }

        // TODO: Uncomment after adding RevenueCat files to Xcode project
        // First, check if we need to migrate from StoreKit to RevenueCat
        // let needsMigration = !UserDefaults.standard.bool(forKey: revenueCatMigratedKey)
        //
        // if needsMigration {
        //     await migrateFromStoreKit()
        // }
        //
        // // Refresh RevenueCat customer info
        // await RevenueCatManager.shared.refreshCustomerInfo()
        //
        // // Update status from RevenueCat
        // let hasPremium = RevenueCatManager.shared.isPremiumActive

        // TEMPORARY: Check StoreKit until RevenueCat is integrated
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

    // TODO: Uncomment after adding RevenueCat files to Xcode project
    // Migrate existing StoreKit purchases to RevenueCat
    // private func migrateFromStoreKit() async {
    //     print("🔄 Checking for existing StoreKit purchases to migrate...")
    //
    //     var hasPremium = false
    //
    //     for await result in Transaction.currentEntitlements {
    //         if let transaction = try? StoreKitManager.shared.checkVerified(result) {
    //             if transaction.productID == StoreKitManager.premiumProductID {
    //                 hasPremium = true
    //                 await transaction.finish()
    //                 print("✅ Found existing StoreKit purchase")
    //                 break
    //             }
    //         }
    //     }
    //
    //     if hasPremium {
    //         // User had StoreKit purchase - trigger restore in RevenueCat
    //         print("🔄 Restoring purchases in RevenueCat...")
    //         do {
    //             let restored = try await RevenueCatManager.shared.restorePurchases()
    //             if restored {
    //                 print("✅ Successfully migrated to RevenueCat")
    //             } else {
    //                 print("⚠️ No active subscription found in RevenueCat after restore")
    //             }
    //         } catch {
    //             print("❌ Error restoring purchases: \(error.localizedDescription)")
    //         }
    //     }
    //
    //     // Mark migration as complete
    //     UserDefaults.standard.set(true, forKey: revenueCatMigratedKey)
    // }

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
        case .premiumSounds, .soundMixing, .extendedTimer, .fadeControls, .progressiveNoise:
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
    case progressiveNoise
}
