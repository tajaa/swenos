import SwiftUI

struct PlayerView: View {
    @StateObject private var viewModel = PlayerViewModel()
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var premiumManager: PremiumManager

    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color.indigo.opacity(0.1),
                        Color.purple.opacity(0.05),
                        Color.blue.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if viewModel.activeSounds.isEmpty {
                    emptyState
                } else {
                    playerContent
                }
            }
            .navigationTitle("Now Playing")
            .navigationBarTitleDisplayMode(.large)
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
        VStack(spacing: 32) {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 160, height: 160)
                
                Image(systemName: "music.note")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.gray.opacity(0.5), .gray.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 12) {
                Text("No sounds playing")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)

                Text("Select a sound from the library to start creating your mix")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }

    private var playerContent: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header / Active Sounds
                activeSoundsSection

                Divider()
                    .background(Color.secondary.opacity(0.2))

                // Master Controls
                VStack(spacing: 40) {
                    masterVolumeSection
                    playbackControls
                    timerSection
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 40)
            }
            .padding(20)
        }
    }

    private var activeSoundsSection: some View {
        VStack(spacing: 20) {
            HStack {
                Label("Current Mix", systemImage: "waveform")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if viewModel.activeSounds.count > 1 {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 12))
                        Text("\(viewModel.activeSounds.count) Sounds")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                }
            }

            LazyVStack(spacing: 16) {
                ForEach(viewModel.activeSounds) { activeSound in
                    ActiveSoundCard(
                        activeSound: activeSound,
                        onRemove: { viewModel.removeSound(activeSound) },
                        onVolumeChange: { volume in viewModel.updateVolume(for: activeSound, volume: volume) }
                    )
                }
            }
        }
    }

    private var masterVolumeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Master Volume")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.secondary)
            }

            VolumeControlView(
                title: "Total Output",
                volume: Binding(
                    get: { viewModel.masterVolume },
                    set: { viewModel.updateMasterVolume($0) }
                ),
                icon: "dial.high.fill"
            )
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 40) {
            // Stop Button
            Button(action: { viewModel.stop() }) {
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color.red.opacity(0.1))
                            .frame(width: 64, height: 64)
                        
                        Image(systemName: "stop.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.red)
                    }
                    Text("Stop")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.red)
                }
            }
            .buttonStyle(ScaleButtonStyle())

            // Play/Pause Button
            Button(action: { viewModel.togglePlayPause() }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 88, height: 88)
                        .shadow(color: .blue.opacity(0.4), radius: 20, x: 0, y: 10)
                    
                    Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    private var timerSection: some View {
        VStack(spacing: 20) {
            HStack {
                Label("Sleep Timer", systemImage: "moon.zzz.fill")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Spacer()
            }

            if viewModel.isSleepTimerActive {
                activeSleepTimerView
            } else {
                sleepTimerPicker
            }
            
            // Listening time limit view (for non-premium)
             if viewModel.isTimerActive && !viewModel.isPremium {
                HStack {
                    Image(systemName: "clock.badge.exclamationmark")
                    Text("Free listening limit active")
                    Spacer()
                    Text("5m remaining")
                        .monospacedDigit()
                }
                .font(.caption.bold())
                .foregroundColor(.orange)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
    }

    private var sleepTimerPicker: some View {
        VStack(spacing: 16) {
            Text("Stop playback automatically")
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 12) {
                ForEach([1, 15, 30, 60], id: \.self) { minutes in
                    Button(action: { viewModel.setSleepTimer(minutes: minutes) }) {
                        VStack(spacing: 4) {
                            Text("\(minutes)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                            Text("min")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(Color.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.primary.opacity(0.05))
                        )
                    }
                }
            }
        }
    }

    private var activeSleepTimerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Time Remaining")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(viewModel.sleepTimerRemaining)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.indigo)
            }

            Spacer()

            Button(action: { viewModel.cancelSleepTimer() }) {
                Text("Cancel")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.red.opacity(0.1)))
            }
        }
    }
}

// MARK: - Active Sound Card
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
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 48, height: 48)
                Image(systemName: activeSound.sound.category.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.blue)
            }

            // Controls
            VStack(spacing: 8) {
                HStack {
                    Text(activeSound.sound.name)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    Spacer()
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.secondary.opacity(0.5))
                    }
                }

                CustomVolumeSlider(value: Binding(
                    get: { localVolume },
                    set: { newValue in
                        localVolume = newValue
                        onVolumeChange(newValue)
                    }
                ))
                .frame(height: 16)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

fileprivate struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}