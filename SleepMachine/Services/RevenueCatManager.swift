import Foundation
import RevenueCat
import Combine

@MainActor
class RevenueCatManager: ObservableObject {
    static let shared = RevenueCatManager()

    // MARK: - Published Properties
    @Published var subscriptionStatus: PremiumSubscriptionStatus = .free
    @Published var availablePackages: [SubscriptionPackage] = []
    @Published var isLoading: Bool = false
    @Published var error: Error?

    // MARK: - Private Properties
    private let apiKey = "YOUR_REVENUECAT_PUBLIC_SDK_KEY_HERE" // Replace with actual key
    private var customerInfo: CustomerInfo?

    private init() {}

    // MARK: - Configuration
    func configure() {
        // Configure RevenueCat SDK
        Purchases.logLevel = .debug // Set to .info or .warn in production
        Purchases.configure(withAPIKey: apiKey)

        // Set up customer info listener
        Purchases.shared.delegate = self

        // Fetch initial customer info
        Task {
            await refreshCustomerInfo()
            await fetchAvailablePackages()
        }
    }

    // MARK: - Customer Info
    func refreshCustomerInfo() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            self.customerInfo = info
            updateSubscriptionStatus(from: info)
        } catch {
            self.error = error
            print("Error fetching customer info: \(error.localizedDescription)")
        }
    }

    private func updateSubscriptionStatus(from customerInfo: CustomerInfo) {
        // Check if user has active pro entitlement
        let hasProEntitlement = customerInfo.entitlements["pro"]?.isActive == true

        if hasProEntitlement {
            // User is subscribed
            let activeSubscription = customerInfo.entitlements["pro"]
            let expirationDate = activeSubscription?.expirationDate
            let willRenew = activeSubscription?.willRenew ?? false

            // Determine period from product identifier
            let productId = activeSubscription?.productIdentifier ?? ""
            let period: SubscriptionPeriod?
            if productId.contains("monthly") {
                period = .monthly
            } else if productId.contains("yearly") {
                period = .yearly
            } else {
                period = nil
            }

            subscriptionStatus = PremiumSubscriptionStatus(
                isActive: true,
                tier: .pro,
                expirationDate: expirationDate,
                willRenew: willRenew,
                period: period
            )
        } else {
            // User is on free tier
            subscriptionStatus = .free
        }
    }

    // MARK: - Offerings
    func fetchAvailablePackages() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let offerings = try await Purchases.shared.offerings()

            guard let currentOffering = offerings.current else {
                print("No current offering configured in RevenueCat")
                return
            }

            // Convert RevenueCat packages to our SubscriptionPackage model
            var packages: [SubscriptionPackage] = []

            for package in currentOffering.availablePackages {
                let storeProduct = package.storeProduct

                // Determine period from identifier
                let period: SubscriptionPeriod
                if package.identifier.contains("monthly") || package.packageType == .monthly {
                    period = .monthly
                } else if package.identifier.contains("annual") || package.packageType == .annual {
                    period = .yearly
                } else {
                    continue // Skip unknown package types
                }

                // Format price
                let price = storeProduct.localizedPriceString

                // Calculate price per month for annual plans
                var pricePerMonth: String?
                if period == .yearly {
                    let monthlyPrice = storeProduct.price.doubleValue / 12.0
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .currency
                    formatter.locale = storeProduct.priceFormatter?.locale
                    pricePerMonth = formatter.string(from: NSNumber(value: monthlyPrice))
                }

                // Mark yearly as popular
                let isPopular = period == .yearly

                let subscriptionPackage = SubscriptionPackage(
                    id: package.identifier,
                    period: period,
                    price: price,
                    pricePerMonth: pricePerMonth,
                    isPopular: isPopular
                )

                packages.append(subscriptionPackage)
            }

            // Sort: yearly first (popular), then monthly
            packages.sort { $0.isPopular && !$1.isPopular }

            self.availablePackages = packages

        } catch {
            self.error = error
            print("Error fetching offerings: \(error.localizedDescription)")
        }
    }

    // MARK: - Purchase
    func purchase(packageId: String) async throws -> Bool {
        isLoading = true
        defer { isLoading = false }

        // Find the package
        let offerings = try await Purchases.shared.offerings()
        guard let currentOffering = offerings.current,
              let package = currentOffering.availablePackages.first(where: { $0.identifier == packageId }) else {
            throw NSError(domain: "RevenueCatManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Package not found"])
        }

        // Attempt purchase
        let result = try await Purchases.shared.purchase(package: package)

        // Update customer info
        self.customerInfo = result.customerInfo
        updateSubscriptionStatus(from: result.customerInfo)

        // Check if purchase was successful
        let hasProEntitlement = result.customerInfo.entitlements["pro"]?.isActive == true
        return hasProEntitlement
    }

    // MARK: - Restore Purchases
    func restorePurchases() async throws -> Bool {
        isLoading = true
        defer { isLoading = false }

        let customerInfo = try await Purchases.shared.restorePurchases()
        self.customerInfo = customerInfo
        updateSubscriptionStatus(from: customerInfo)

        let hasProEntitlement = customerInfo.entitlements["pro"]?.isActive == true
        return hasProEntitlement
    }

    // MARK: - Manage Subscription
    func openManageSubscriptions() async {
        do {
            if let url = try await Purchases.shared.showManageSubscriptions() {
                #if os(iOS)
                await UIApplication.shared.open(url)
                #endif
            }
        } catch {
            self.error = error
            print("Error opening manage subscriptions: \(error.localizedDescription)")
        }
    }

    // MARK: - Helper Methods
    var isPremiumActive: Bool {
        return subscriptionStatus.isActive && subscriptionStatus.tier == .pro
    }

    var hasActiveSubscription: Bool {
        return subscriptionStatus.isActive
    }
}

// MARK: - PurchasesDelegate
extension RevenueCatManager: PurchasesDelegate {
    nonisolated func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        // Handle customer info updates (e.g., subscription renewal, expiration)
        Task { @MainActor in
            self.customerInfo = customerInfo
            updateSubscriptionStatus(from: customerInfo)
        }
    }
}
