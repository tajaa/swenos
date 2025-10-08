import Foundation
import StoreKit

enum PurchaseError: Error {
    case failedVerification
    case userCancelled
    case productNotFound
    case purchaseFailed
}

@MainActor
class StoreKitManager: ObservableObject {
    static let shared = StoreKitManager()

    // Product identifier - Replace with your actual product ID from App Store Connect
    static let premiumProductID = "com.sleepmachine.premium.lifetime"

    @Published private(set) var products: [Product] = []
    @Published private(set) var purchaseState: PurchaseState = .idle
    @Published private(set) var isPurchasing = false

    private var updateListenerTask: Task<Void, Error>?

    enum PurchaseState {
        case idle
        case purchasing
        case success
        case failed(Error)
        case restored
    }

    nonisolated private init() {
        // Start listening for transaction updates
        updateListenerTask = listenForTransactions()
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // Load products from App Store
    func loadProducts() async {
        do {
            let productIDs = [StoreKitManager.premiumProductID]
            let loadedProducts = try await Product.products(for: productIDs)
            self.products = loadedProducts
            print("✅ Loaded \(loadedProducts.count) products")
        } catch {
            print("❌ Failed to load products: \(error)")
        }
    }

    // Purchase premium
    func purchase() async throws {
        guard let product = products.first else {
            throw PurchaseError.productNotFound
        }

        isPurchasing = true
        purchaseState = .purchasing

        defer {
            isPurchasing = false
        }

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                // Verify the purchase
                let transaction = try checkVerified(verification)

                // Notify premium manager
                PremiumManager.shared.updatePremiumStatus(isPremium: true)

                // Finish the transaction
                await transaction.finish()

                purchaseState = .success
                print("✅ Purchase successful")

            case .userCancelled:
                purchaseState = .idle
                throw PurchaseError.userCancelled

            case .pending:
                purchaseState = .idle
                print("⏳ Purchase pending approval")

            @unknown default:
                purchaseState = .failed(PurchaseError.purchaseFailed)
                throw PurchaseError.purchaseFailed
            }
        } catch {
            purchaseState = .failed(error)
            throw error
        }
    }

    // Restore purchases
    func restorePurchases() async throws {
        isPurchasing = true

        defer {
            isPurchasing = false
        }

        do {
            try await AppStore.sync()

            // Check for existing transactions
            var hasPremium = false

            for await result in Transaction.currentEntitlements {
                let transaction = try checkVerified(result)

                if transaction.productID == StoreKitManager.premiumProductID {
                    hasPremium = true
                    await transaction.finish()
                }
            }

            PremiumManager.shared.updatePremiumStatus(isPremium: hasPremium)

            if hasPremium {
                purchaseState = .restored
                print("✅ Purchases restored")
            } else {
                purchaseState = .idle
                print("ℹ️ No purchases to restore")
            }

        } catch {
            purchaseState = .failed(error)
            throw error
        }
    }

    // Listen for transaction updates
    nonisolated private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)

                    // Update premium status
                    PremiumManager.shared.updatePremiumStatus(isPremium: true)

                    // Finish the transaction
                    await transaction.finish()
                } catch {
                    print("❌ Transaction verification failed: \(error)")
                }
            }
        }
    }

    // Verify transaction
    nonisolated func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw PurchaseError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // Get premium product for display
    var premiumProduct: Product? {
        products.first
    }

    // Format price for display
    var formattedPrice: String {
        premiumProduct?.displayPrice ?? "$4.99"
    }
}
