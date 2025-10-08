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
            .sheet(isPresented: $viewModel.showTimerPicker) {
                TimerPickerView { duration in
                    viewModel.startTimer(duration: duration)
                }
            }
            .sheet(isPresented: $viewModel.showPremiumUpsell) {
                PremiumUpsellView()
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
                Text("Sleep Timer")
                    .font(.headline)
                Spacer()
            }

            if viewModel.isTimerActive {
                activeTimerView
            } else {
                Button(action: {
                    viewModel.showTimerPicker = true
                }) {
                    HStack {
                        Image(systemName: "timer")
                        Text("Set Timer")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
    }

    private var activeTimerView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "timer")
                    .foregroundColor(.blue)
                Text(viewModel.timerSettings.formattedTimeRemaining)
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.1))
            )

            Button(action: {
                viewModel.stopTimer()
            }) {
                Text("Cancel Timer")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.2))
                    .foregroundColor(.red)
                    .cornerRadius(12)
            }
        }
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
