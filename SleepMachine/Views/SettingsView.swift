import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject var premiumManager: PremiumManager

    var body: some View {
        NavigationView {
            List {
                // Premium section
                premiumSection

                // iCloud section
                iCloudSection

                // App info
                appInfoSection

                // Support
                supportSection
            }
            .navigationTitle("Settings")
            .alert("Purchase Restored", isPresented: $viewModel.showRestoreSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your premium purchase has been restored successfully!")
            }
            .alert("Restore Failed", isPresented: $viewModel.showRestoreError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }

    private var premiumSection: some View {
        Section(header: Text("Premium")) {
            if viewModel.isPremium {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                    Text("Premium Active")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Unlock Premium")
                        .font(.headline)
                    Text("Get access to 20+ premium sounds, sound mixing, extended timers, and more!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Button(action: {
                Task {
                    await viewModel.restorePurchases()
                }
            }) {
                HStack {
                    if viewModel.isRestoring {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text("Restore Purchases")
                }
            }
            .disabled(viewModel.isRestoring)
        }
    }

    private var iCloudSection: some View {
        Section(header: Text("iCloud Sync")) {
            HStack {
                Image(systemName: "icloud")
                Text("iCloud Status")
                Spacer()
                Text(viewModel.isCloudAvailable ? "Connected" : "Not Available")
                    .foregroundColor(viewModel.isCloudAvailable ? .green : .secondary)
            }

            if viewModel.isCloudAvailable {
                Button(action: {
                    viewModel.forceiCloudSync()
                }) {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Force Sync")
                    }
                }
            }

            Text("Settings automatically sync across your devices via iCloud")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var appInfoSection: some View {
        Section(header: Text("App Information")) {
            HStack {
                Text("Version")
                Spacer()
                Text(viewModel.appVersion)
                    .foregroundColor(.secondary)
            }

            HStack {
                Text("Build")
                Spacer()
                Text(viewModel.buildNumber)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var supportSection: some View {
        Section(header: Text("Support")) {
            Button(action: {
                viewModel.rateApp()
            }) {
                HStack {
                    Image(systemName: "star")
                    Text("Rate App")
                }
            }

            Button(action: {
                viewModel.contactSupport()
            }) {
                HStack {
                    Image(systemName: "envelope")
                    Text("Contact Support")
                }
            }

            Button(action: {
                viewModel.openPrivacyPolicy()
            }) {
                HStack {
                    Image(systemName: "hand.raised")
                    Text("Privacy Policy")
                }
            }

            Button(action: {
                viewModel.openTermsOfService()
            }) {
                HStack {
                    Image(systemName: "doc.text")
                    Text("Terms of Service")
                }
            }
        }
    }
}
