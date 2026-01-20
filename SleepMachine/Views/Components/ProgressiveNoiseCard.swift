import SwiftUI

struct ProgressiveNoiseCard: View {
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var premiumManager: PremiumManager
    @State private var showPremiumUpsell = false

    private var settings: ProgressiveNoiseSettings {
        audioManager.playbackState.progressiveNoiseSettings
    }

    private var isActive: Bool {
        audioManager.playbackState.isProgressiveModeActive
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.indigo)

                Text("Progressive Sleep")
                    .font(.system(size: 18, weight: .bold, design: .rounded))

                Spacer()

                // PRO badge
                if !premiumManager.isPremium {
                    Text("PRO")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.yellow.opacity(0.2))
                        )
                }
            }

            // Phase visualization
            HStack(spacing: 4) {
                PhaseBar(
                    label: "Brown",
                    color: .brown,
                    hours: "0-6h",
                    isActive: settings.currentPhase?.sound.filename == "brown_noise"
                )
                PhaseBar(
                    label: "Pink",
                    color: .pink,
                    hours: "6-7h",
                    isActive: settings.currentPhase?.sound.filename == "pink_noise"
                )
                PhaseBar(
                    label: "White",
                    color: .gray,
                    hours: "7-8h",
                    isActive: settings.currentPhase?.sound.filename == "white_noise"
                )
            }

            if isActive {
                // Active state - show progress
                VStack(spacing: 12) {
                    // Progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 8)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [.indigo, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * settings.progress, height: 8)
                        }
                    }
                    .frame(height: 8)

                    // Status info
                    HStack {
                        if let currentPhase = settings.currentPhase {
                            Label {
                                Text(currentPhase.sound.name)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                            } icon: {
                                Image(systemName: "waveform")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(.secondary)
                        }

                        Spacer()

                        Label {
                            Text(settings.formattedRemainingTime)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .monospacedDigit()
                        } icon: {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.secondary)
                    }

                    // Stop button
                    Button(action: {
                        audioManager.stopProgressiveNoise()
                    }) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("Stop Progressive Sleep")
                        }
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.red)
                        )
                    }
                    .buttonStyle(.plain)
                }
            } else {
                // Inactive state - show start button
                Text("Transitions through brown → pink → white noise over 8 hours with smooth crossfades")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Button(action: {
                    if premiumManager.canAccessFeature(.progressiveNoise) {
                        audioManager.startProgressiveNoise()
                    } else {
                        showPremiumUpsell = true
                    }
                }) {
                    HStack {
                        Image(systemName: "moon.zzz.fill")
                        Text("Start 8-Hour Sleep")
                    }
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [.indigo, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Material.regularMaterial)
                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isActive ? Color.indigo.opacity(0.5) : Color.clear, lineWidth: 2)
        )
        .sheet(isPresented: $showPremiumUpsell) {
            PremiumUpsellView()
        }
    }
}

struct PhaseBar: View {
    let label: String
    let color: Color
    let hours: String
    let isActive: Bool

    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 4)
                .fill(isActive ? color : color.opacity(0.3))
                .frame(height: 24)
                .overlay(
                    Text(label)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(isActive ? .white : color)
                )

            Text(hours)
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
    }
}
