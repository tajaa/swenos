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

    private var displayText: String {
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
            Divider()

            HStack(spacing: 12) {
                // Sound info - tap to go to Player tab
                Button(action: {
                    selectedTab = 1 // Switch to Player tab
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: activeSounds.first?.sound.category.icon ?? "music.note")
                            .font(.title3)
                            .foregroundColor(.blue)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(displayText)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                                .lineLimit(1)

                            if audioManager.playbackState.timerSettings.isSleepTimerActive {
                                HStack(spacing: 4) {
                                    Image(systemName: "moon.zzz.fill")
                                        .font(.caption2)
                                    Text(audioManager.playbackState.timerSettings.formattedSleepTimerRemaining)
                                        .font(.caption)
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
                        .foregroundColor(.gray)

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
                        .foregroundColor(.gray)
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
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(
                Color(.systemBackground)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, y: -2)
            )
        }
    }
}
