import Foundation

// MARK: - Subscription Period
enum SubscriptionPeriod: String, CaseIterable {
    case monthly = "Monthly"
    case yearly = "Yearly"

    var displayName: String {
        return self.rawValue
    }

    var productIdentifier: String {
        switch self {
        case .monthly:
            return "com.sleepmachine.pro.monthly"
        case .yearly:
            return "com.sleepmachine.pro.yearly"
        }
    }

    var savingsPercentage: Int? {
        switch self {
        case .monthly:
            return nil
        case .yearly:
            return 40 // Customize based on your pricing
        }
    }
}

// MARK: - Subscription Tier
enum SubscriptionTier: String {
    case free = "Free"
    case pro = "Pro"

    var displayName: String {
        return self.rawValue
    }

    var entitlementIdentifier: String {
        switch self {
        case .free:
            return ""
        case .pro:
            return "pro" // Must match RevenueCat entitlement ID
        }
    }
}

// MARK: - Subscription Package
struct SubscriptionPackage: Identifiable {
    let id: String
    let period: SubscriptionPeriod
    let price: String
    let pricePerMonth: String?
    let isPopular: Bool

    init(id: String, period: SubscriptionPeriod, price: String, pricePerMonth: String? = nil, isPopular: Bool = false) {
        self.id = id
        self.period = period
        self.price = price
        self.pricePerMonth = pricePerMonth
        self.isPopular = isPopular
    }
}

// MARK: - Premium Subscription Status
struct PremiumSubscriptionStatus {
    let isActive: Bool
    let tier: SubscriptionTier
    let expirationDate: Date?
    let willRenew: Bool
    let period: SubscriptionPeriod?

    static var free: PremiumSubscriptionStatus {
        return PremiumSubscriptionStatus(
            isActive: false,
            tier: .free,
            expirationDate: nil,
            willRenew: false,
            period: nil
        )
    }
}

// MARK: - Premium Features
struct PremiumFeature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
}

extension PremiumFeature {
    static let allFeatures: [PremiumFeature] = [
        PremiumFeature(
            icon: "waveform.circle.fill",
            title: "All Premium Sounds",
            description: "Unlock 50+ exclusive sleep sounds"
        ),
        PremiumFeature(
            icon: "speaker.wave.3.fill",
            title: "Mix Multiple Sounds",
            description: "Create custom soundscapes"
        ),
        PremiumFeature(
            icon: "clock.fill",
            title: "Unlimited Listening",
            description: "No time limits on playback"
        ),
        PremiumFeature(
            icon: "moon.zzz.fill",
            title: "Advanced Sleep Timer",
            description: "Precise control over fade-out"
        ),
        PremiumFeature(
            icon: "icloud.fill",
            title: "iCloud Sync",
            description: "Sync favorites across devices"
        ),
        PremiumFeature(
            icon: "sparkles",
            title: "Ad-Free Experience",
            description: "No interruptions, ever"
        )
    ]
}
