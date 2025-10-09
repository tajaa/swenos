import Foundation
import Combine

// TEMPORARY STUB: This file provides placeholder functionality until RevenueCat SDK is added.
// Once you add the RevenueCat SDK package via Xcode:
// 1. Delete this file (RevenueCatManagerStub.swift)
// 2. The real RevenueCatManager.swift will work with the actual SDK
// 3. Rebuild the project

#if !canImport(RevenueCat)

@MainActor
class RevenueCatManager: ObservableObject {
    static let shared = RevenueCatManager()

    @Published var subscriptionStatus: PremiumSubscriptionStatus = .free
    @Published var availablePackages: [SubscriptionPackage] = []
    @Published var isLoading: Bool = false
    @Published var error: Error?

    private init() {}

    func configure() {
        print("⚠️ RevenueCat SDK not installed - using stub. Add SDK to enable subscriptions.")
    }

    func refreshCustomerInfo() async {
        print("⚠️ RevenueCat stub: refreshCustomerInfo called")
    }

    func fetchAvailablePackages() async {
        print("⚠️ RevenueCat stub: fetchAvailablePackages called")
        isLoading = true
        // Simulate loading delay
        try? await Task.sleep(nanoseconds: 500_000_000)

        // Provide mock packages for UI testing
        availablePackages = [
            SubscriptionPackage(
                id: "mock_yearly",
                period: .yearly,
                price: "$29.99",
                pricePerMonth: "$2.49",
                isPopular: true
            ),
            SubscriptionPackage(
                id: "mock_monthly",
                period: .monthly,
                price: "$4.99",
                pricePerMonth: nil,
                isPopular: false
            )
        ]
        isLoading = false
    }

    func purchase(packageId: String) async throws -> Bool {
        print("⚠️ RevenueCat stub: purchase called for \(packageId)")
        throw NSError(
            domain: "RevenueCatStub",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "RevenueCat SDK not installed. Add the SDK to enable purchases."]
        )
    }

    func restorePurchases() async throws -> Bool {
        print("⚠️ RevenueCat stub: restorePurchases called")
        throw NSError(
            domain: "RevenueCatStub",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "RevenueCat SDK not installed. Add the SDK to restore purchases."]
        )
    }

    func openManageSubscriptions() async {
        print("⚠️ RevenueCat stub: openManageSubscriptions called")
    }

    var isPremiumActive: Bool {
        return subscriptionStatus.isActive && subscriptionStatus.tier == .pro
    }

    var hasActiveSubscription: Bool {
        return subscriptionStatus.isActive
    }
}

#endif
