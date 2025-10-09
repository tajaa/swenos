import SwiftUI

struct PlayerView: View {
    @StateObject private var viewModel = PlayerViewModel()
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var premiumManager: PremiumManager

    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.activeSounds.isEmpty {
                    emptyState
                } else {
                    playerContent
                }
            }
            .navigationTitle("Now Playing")
            .sheet(isPresented: $viewModel.showPremiumUpsell) {
                PremiumUpsellView()
            }
            .onChange(of: audioManager.shouldShowPremiumUpsell) { shouldShow in
                if shouldShow {
                    viewModel.showPremiumUpsell = true
                    audioManager.shouldShowPremiumUpsell = false // Reset
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "music.note")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No sounds playing")
                .font(.system(size: 24, weight: .bold, design: .rounded))

            Text("Select a sound from the library to start")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var playerContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Active sounds
                activeSoundsSection

                // Master volume
                masterVolumeSection

                // Playback controls
                playbackControls

                // Timer section
                timerSection
            }
            .padding()
        }
    }

    private var activeSoundsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Playing")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Spacer()
                if viewModel.activeSounds.count > 1 {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 11, design: .rounded))
                        Text("Mixing")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.yellow.opacity(0.2))
                    )
                }
            }

            ForEach(viewModel.activeSounds) { activeSound in
                ActiveSoundCard(
                    activeSound: activeSound,
                    onRemove: {
                        viewModel.removeSound(activeSound)
                    },
                    onVolumeChange: { volume in
                        viewModel.updateVolume(for: activeSound, volume: volume)
                    }
                )
            }
        }
    }

    private var masterVolumeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Master Volume")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            CompactVolumeControl(volume: Binding(
                get: { viewModel.masterVolume },
                set: { viewModel.updateMasterVolume($0) }
            ))
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 30) {
            Button(action: {
                viewModel.stop()
            }) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.red)
            }

            Button(action: {
                viewModel.togglePlayPause()
            }) {
                Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical)
    }

    private var timerSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .foregroundColor(.purple)
                Text("Sleep Timer")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Spacer()
            }

            if viewModel.isSleepTimerActive {
                activeSleepTimerView
            } else {
                sleepTimerPicker
            }

            // Listening time section (for premium limit tracking)
            if viewModel.isTimerActive && !viewModel.isPremium {
                listeningTimeLimitView
            }
        }
    }

    private var sleepTimerPicker: some View {
        VStack(spacing: 16) {
            Text("Stop playback after:")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)

            HStack(spacing: 10) {
                ForEach([1, 2, 3, 4, 5], id: \.self) { minutes in
                    Button(action: {
                        viewModel.setSleepTimer(minutes: minutes)
                    }) {
                        VStack(spacing: 6) {
                            Text("\(minutes)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                            Text("min")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.purple.opacity(0.15))
                        )
                        .foregroundColor(.purple)
                    }
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Material.thinMaterial)
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
    }

    private var activeSleepTimerView: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .font(.title3)
                    .foregroundColor(.purple)
                Text(viewModel.sleepTimerRemaining)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.purple)
                Spacer()
            }

            Button(action: {
                viewModel.cancelSleepTimer()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "xmark.circle.fill")
                    Text("Cancel Timer")
                }
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.red)
                        .shadow(color: Color.red.opacity(0.3), radius: 4, x: 0, y: 2)
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.purple.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Material.ultraThinMaterial)
                )
                .shadow(color: Color.purple.opacity(0.15), radius: 6, x: 0, y: 2)
        )
    }

    private var listeningTimeLimitView: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(.orange)
                Text("Listening Time: \(viewModel.timerSettings.formattedElapsedTime)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                Spacer()
                Text("5m limit")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(Color.orange.opacity(0.2))
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.orange.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Material.ultraThinMaterial)
                )
                .shadow(color: Color.orange.opacity(0.1), radius: 4, x: 0, y: 1)
        )
    }
}

struct ActiveSoundCard: View {
    let activeSound: ActiveSound
    let onRemove: () -> Void
    let onVolumeChange: (Float) -> Void

    @State private var localVolume: Float

    init(activeSound: ActiveSound, onRemove: @escaping () -> Void, onVolumeChange: @escaping (Float) -> Void) {
        self.activeSound = activeSound
        self.onRemove = onRemove
        self.onVolumeChange = onVolumeChange
        _localVolume = State(initialValue: activeSound.volume)
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: activeSound.sound.category.icon)
                    .font(.title3)
                    .foregroundColor(.blue)

                Text(activeSound.sound.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))

                Spacer()

                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }

            CompactVolumeControl(volume: Binding(
                get: { localVolume },
                set: { newValue in
                    localVolume = newValue
                    onVolumeChange(newValue)
                }
            ))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Material.regularMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
}
