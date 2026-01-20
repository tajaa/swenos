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
        VStack(spacing: 20) {
            // --- Header ---
            HStack(alignment: .center, spacing: 16) {
                // Icon container
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.indigo.opacity(0.2), .purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)

                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.indigo, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Progressive Sleep")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)

                    Text("8-hour smart cycle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // PRO badge
                if !premiumManager.isPremium {
                    Text("PRO")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .orange.opacity(0.4), radius: 4, x: 0, y: 2)
                        )
                }
            }

            // --- Phase Visualization ---
            HStack(spacing: 8) {
                PhasePill(
                    label: "Brown",
                    color: .brown,
                    hours: "0-6h",
                    state: getPhaseState(phaseName: "brown_noise")
                )
                PhasePill(
                    label: "Pink",
                    color: .pink,
                    hours: "6-7h",
                    state: getPhaseState(phaseName: "pink_noise")
                )
                PhasePill(
                    label: "White",
                    color: .gray,
                    hours: "7-8h",
                    state: getPhaseState(phaseName: "white_noise")
                )
            }
            .padding(.vertical, 8)

            // --- Content ---
            if isActive {
                ActiveControlView(
                    settings: settings,
                    onStop: { audioManager.stopProgressiveNoise() }
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)).animation(.spring(response: 0.4, dampingFraction: 0.8)))
            } else {
                StartControlView(
                    onStart: {
                        if premiumManager.canAccessFeature(.progressiveNoise) {
                            audioManager.startProgressiveNoise()
                        } else {
                            showPremiumUpsell = true
                        }
                    }
                )
                .transition(.opacity.combined(with: .move(edge: .top)).animation(.spring(response: 0.4, dampingFraction: 0.8)))
            }
        }
        .padding(24)
        .background(
            ZStack {
                // Glass effect
                Rectangle()
                    .fill(.ultraThinMaterial)

                // Subtle tint
                Rectangle()
                    .fill(Color.indigo.opacity(0.05))
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous)) // iOS 17 style rounded corners
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.4), .white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10) // Soft shadow
        .sheet(isPresented: $showPremiumUpsell) {
            PremiumUpsellView()
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isActive)
    }

    private func getPhaseState(phaseName: String) -> PhaseState {
        guard isActive else { return .inactive }
        guard let current = settings.currentPhase else { return .inactive }

        if current.sound.filename == phaseName {
            return .active
        } else {
            // Check if passed or upcoming
            let phases = ["brown_noise", "pink_noise", "white_noise"]
            let currentIndex = phases.firstIndex(of: current.sound.filename) ?? 0
            let targetIndex = phases.firstIndex(of: phaseName) ?? 0

            return targetIndex < currentIndex ? .completed : .upcoming
        }
    }
}

// MARK: - Subviews

enum PhaseState {
    case active, completed, upcoming, inactive
}

struct PhasePill: View {
    let label: String
    let color: Color
    let hours: String
    let state: PhaseState

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Capsule()
                    .fill(backgroundColor)
                    .frame(height: 36)

                if state == .active {
                    Capsule()
                        .stroke(color.opacity(0.6), lineWidth: 2)
                        .padding(-2)
                }

                Text(label)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
            }
            .overlay(
                // Glow for active state
                Group {
                    if state == .active {
                        Capsule()
                            .fill(color.opacity(0.4))
                            .blur(radius: 8)
                    }
                }
            )

            Text(hours)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .active: return color
        case .completed: return color.opacity(0.3)
        case .upcoming, .inactive: return Color.secondary.opacity(0.1)
        }
    }

    private var textColor: Color {
        switch state {
        case .active: return .white
        case .completed: return color
        case .upcoming, .inactive: return .secondary
        }
    }
}

struct StartControlView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Transitions through brown → pink → white noise over 8 hours with smooth crossfades")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)

            Button(action: onStart) {
                HStack(spacing: 10) {
                    Image(systemName: "moon.zzz.fill")
                    Text("Start 8-Hour Sleep")
                }
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    ZStack {
                        // Main gradient
                        LinearGradient(
                            colors: [.indigo, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        // Glow overlay
                        LinearGradient(
                            colors: [.white.opacity(0.2), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                )
                .clipShape(Capsule())
                .shadow(color: .indigo.opacity(0.4), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }
}

struct ActiveControlView: View {
    let settings: ProgressiveNoiseSettings
    let onStop: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Progress Bar
            VStack(spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Track
                        Capsule()
                            .fill(Color.secondary.opacity(0.1))
                            .frame(height: 12)

                        // Progress
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.indigo, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(12, geometry.size.width * settings.progress), height: 12)
                            .shadow(color: .purple.opacity(0.5), radius: 6, x: 0, y: 0) // Glowing rail
                    }
                }
                .frame(height: 12)

                // Time labels
                HStack {
                    if let currentPhase = settings.currentPhase {
                        Label {
                            Text(currentPhase.sound.name)
                                .font(.caption.bold())
                        } icon: {
                            Image(systemName: "waveform")
                                .font(.caption)
                        }
                        .foregroundColor(.indigo)
                    }

                    Spacer()

                    Label {
                        Text(settings.formattedRemainingTime)
                            .font(.caption.monospacedDigit().bold())
                    } icon: {
                        Image(systemName: "timer")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
            }

            // Stop Button
            Button(action: onStop) {
                HStack {
                    Image(systemName: "stop.fill")
                    Text("Stop Progressive Sleep")
                }
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(.red.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .strokeBorder(Color.red.opacity(0.3), lineWidth: 1.5)
                        .background(Capsule().fill(Color.red.opacity(0.1)))
                )
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}