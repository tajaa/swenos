import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject var audioManager: AudioManager
    @Binding var selectedTab: Int

    private var activeSounds: [ActiveSound] {
        audioManager.playbackState.activeSounds
    }

    private var isPlaying: Bool {
        audioManager.playbackState.isPlaying
    }

    private var isProgressiveMode: Bool {
        audioManager.playbackState.isProgressiveModeActive
    }

    private var displayText: String {
        // Show progressive mode status
        if isProgressiveMode {
            if let currentPhase = audioManager.playbackState.progressiveNoiseSettings.currentPhase {
                return "Progressive: \(currentPhase.sound.name)"
            }
            return "Progressive Sleep"
        }

        if activeSounds.isEmpty {
            return "No sounds playing"
        } else if activeSounds.count == 1 {
            return activeSounds[0].sound.name
        } else {
            return "\(activeSounds.count) sounds playing"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                // Sound info - tap to go to Player tab
                Button(action: {
                    selectedTab = 1 // Switch to Player tab
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: isProgressiveMode ? "moon.stars.fill" : (activeSounds.first?.sound.category.icon ?? "music.note"))
                            .font(.title3)
                            .foregroundColor(isProgressiveMode ? .indigo : .blue)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(displayText)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                                .lineLimit(1)

                            if isProgressiveMode {
                                HStack(spacing: 4) {
                                    Image(systemName: "clock")
                                        .font(.system(size: 10, design: .rounded))
                                    Text(audioManager.playbackState.progressiveNoiseSettings.formattedRemainingTime)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .monospacedDigit()
                                }
                                .foregroundColor(.secondary)
                            } else if audioManager.playbackState.timerSettings.isSleepTimerActive {
                                HStack(spacing: 4) {
                                    Image(systemName: "moon.zzz.fill")
                                        .font(.system(size: 10, design: .rounded))
                                    Text(audioManager.playbackState.timerSettings.formattedSleepTimerRemaining)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .monospacedDigit()
                                }
                                .foregroundColor(.secondary)
                            }
                        }

                        Spacer()
                    }
                }
                .buttonStyle(.plain)

                // Volume control
                HStack(spacing: 8) {
                    Image(systemName: "speaker.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Slider(
                        value: Binding(
                            get: { audioManager.playbackState.masterVolume },
                            set: { audioManager.updateMasterVolume($0) }
                        ),
                        in: 0...1
                    )
                    .frame(width: 80)
                    .tint(.blue)

                    Image(systemName: "speaker.wave.2.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                // Play/Pause button
                Button(action: {
                    if isPlaying {
                        audioManager.pause()
                    } else {
                        audioManager.resume()
                    }
                }) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)

                // Stop button
                Button(action: {
                    audioManager.stopAll()
                }) {
                    Image(systemName: "stop.circle.fill")
                        .font(.title3)
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Material.regularMaterial)
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: -2)
        }
    }
}
