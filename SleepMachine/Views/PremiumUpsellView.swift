import SwiftUI

struct PremiumUpsellView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var storeKitManager: StoreKitManager
    @EnvironmentObject var premiumManager: PremiumManager

    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    header

                    // Features
                    features

                    // Purchase button
                    purchaseButton

                    // Restore button
                    restoreButton

                    // Footer
                    footer
                }
                .padding()
            }
            .navigationTitle("Unlock Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Purchase Failed", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)

            Text("Upgrade to Premium")
                .font(.title)
                .fontWeight(.bold)

            Text("Unlock all features for a one-time payment")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var features: some View {
        VStack(spacing: 16) {
            FeatureRow(
                icon: "music.note.list",
                title: "20+ Premium Sounds",
                description: "Access our complete library of premium sounds"
            )

            FeatureRow(
                icon: "waveform.path",
                title: "Mix Multiple Sounds",
                description: "Combine sounds to create your perfect ambience"
            )

            FeatureRow(
                icon: "timer",
                title: "Extended Sleep Timer",
                description: "Set timers up to 12 hours"
            )

            FeatureRow(
                icon: "waveform.path.ecg",
                title: "Fade In/Out Controls",
                description: "Smooth transitions for better sleep"
            )

            FeatureRow(
                icon: "icloud",
                title: "iCloud Sync",
                description: "Sync your preferences across devices"
            )

            FeatureRow(
                icon: "infinity",
                title: "Lifetime Access",
                description: "Pay once, use forever"
            )
        }
    }

    private var purchaseButton: some View {
        Button(action: {
            purchase()
        }) {
            HStack {
                if isPurchasing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Unlock Premium for \(storeKitManager.formattedPrice)")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(isPurchasing)
    }

    private var restoreButton: some View {
        Button(action: {
            restore()
        }) {
            Text("Restore Purchases")
                .font(.subheadline)
                .foregroundColor(.blue)
        }
        .disabled(isPurchasing)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Text("One-time purchase • No subscription • No ads")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Text("Your purchase supports ongoing development")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Actions

    private func purchase() {
        isPurchasing = true

        Task {
            do {
                try await storeKitManager.purchase()
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }

    private func restore() {
        isPurchasing = true

        Task {
            do {
                try await storeKitManager.restorePurchases()
                if premiumManager.isPremium {
                    dismiss()
                }
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.blue)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}
