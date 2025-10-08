import Foundation
import SwiftUI

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var isRestoring = false
    @Published var showRestoreSuccess = false
    @Published var showRestoreError = false
    @Published var errorMessage = ""

    private let storeKitManager = StoreKitManager.shared
    private let premiumManager = PremiumManager.shared
    private let iCloudSync = iCloudSyncManager.shared

    var isPremium: Bool {
        premiumManager.isPremium
    }

    var isCloudAvailable: Bool {
        iCloudSync.isCloudAvailable
    }

    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    // MARK: - Actions

    func restorePurchases() async {
        isRestoring = true
        errorMessage = ""
        showRestoreError = false
        showRestoreSuccess = false

        do {
            try await storeKitManager.restorePurchases()

            if premiumManager.isPremium {
                showRestoreSuccess = true
            } else {
                errorMessage = "No purchases found to restore"
                showRestoreError = true
            }
        } catch {
            errorMessage = "Failed to restore purchases: \(error.localizedDescription)"
            showRestoreError = true
        }

        isRestoring = false
    }

    func forceiCloudSync() {
        iCloudSync.forceSync()
    }

    func openPrivacyPolicy() {
        // Open privacy policy URL
        if let url = URL(string: "https://yourapp.com/privacy") {
            UIApplication.shared.open(url)
        }
    }

    func openTermsOfService() {
        // Open terms of service URL
        if let url = URL(string: "https://yourapp.com/terms") {
            UIApplication.shared.open(url)
        }
    }

    func contactSupport() {
        // Open email client
        if let url = URL(string: "mailto:support@yourapp.com") {
            UIApplication.shared.open(url)
        }
    }

    func rateApp() {
        // Open App Store review page
        if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}
