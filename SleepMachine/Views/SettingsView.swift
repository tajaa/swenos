import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject var premiumManager: PremiumManager

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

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
                .scrollContentBackground(.hidden) // Cleaner iOS 17 look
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
    }

    private var premiumSection: some View {
        Section {
            if !premiumManager.isPremium {
                Button(action: {
                    // This button is mainly informative here, actual action might open upsell
                }) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 40, height: 40)
                            
                            Image(systemName: "crown.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 20))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Unlock Premium")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text("Get access to all sounds & features")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Premium Active")
                            .font(.headline)
                        Text("Thank you for your support!")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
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
                            .padding(.trailing, 8)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.blue)
                    }
                    Text("Restore Purchases")
                        .foregroundColor(.blue)
                }
            }
            .disabled(viewModel.isRestoring)
        } header: {
            Text("Premium Status")
        }
    }

    private var iCloudSection: some View {
        Section {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.blue)
                        .frame(width: 32, height: 32)
                    Image(systemName: "icloud.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }
                
                Text("iCloud Sync")
                
                Spacer()
                
                Text(viewModel.isCloudAvailable ? "On" : "Off")
                    .foregroundColor(.secondary)
            }

            if viewModel.isCloudAvailable {
                Button(action: {
                    viewModel.forceiCloudSync()
                }) {
                    Text("Force Sync Now")
                        .foregroundColor(.blue)
                }
            }
            
        } header: {
            Text("Sync")
        } footer: {
            Text("Settings automatically sync across your devices via iCloud.")
        }
    }

    private var appInfoSection: some View {
        Section {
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
        } header: {
            Text("About")
        }
    }

    private var supportSection: some View {
        Section {
            SettingsRow(icon: "star.fill", color: .yellow, title: "Rate App", action: viewModel.rateApp)
            SettingsRow(icon: "envelope.fill", color: .blue, title: "Contact Support", action: viewModel.contactSupport)
            SettingsRow(icon: "hand.raised.fill", color: .gray, title: "Privacy Policy", action: viewModel.openPrivacyPolicy)
            SettingsRow(icon: "doc.text.fill", color: .gray, title: "Terms of Service", action: viewModel.openTermsOfService)
        } header: {
            Text("Support")
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
    }
}