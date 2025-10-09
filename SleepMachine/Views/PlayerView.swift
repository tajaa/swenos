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
                .font(.title2)
                .fontWeight(.semibold)

            Text("Select a sound from the library to start")
                .font(.subheadline)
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
                    .font(.headline)
                Spacer()
                if viewModel.activeSounds.count > 1 {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                        Text("Mixing")
                            .font(.caption)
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
                .font(.headline)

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
                    .font(.headline)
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
        VStack(spacing: 12) {
            Text("Stop playback after:")
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 12) {
                ForEach([1, 2, 3, 4, 5], id: \.self) { minutes in
                    Button(action: {
                        viewModel.setSleepTimer(minutes: minutes)
                    }) {
                        VStack(spacing: 4) {
                            Text("\(minutes)")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("min")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.purple.opacity(0.15))
                        )
                        .foregroundColor(.purple)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }

    private var activeSleepTimerView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .foregroundColor(.purple)
                Text(viewModel.sleepTimerRemaining)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.purple)
                Spacer()
            }

            Button(action: {
                viewModel.cancelSleepTimer()
            }) {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                    Text("Cancel Timer")
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.red)
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.purple.opacity(0.1))
        )
    }

    private var listeningTimeLimitView: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(.orange)
                Text("Listening Time: \(viewModel.timerSettings.formattedElapsedTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("5m limit")
                    .font(.caption)
                    .foregroundColor(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.orange.opacity(0.2))
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.orange.opacity(0.1))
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
        VStack(spacing: 12) {
            HStack {
                Image(systemName: activeSound.sound.category.icon)
                    .foregroundColor(.blue)

                Text(activeSound.sound.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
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
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}
