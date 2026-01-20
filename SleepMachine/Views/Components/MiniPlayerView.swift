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
        if isProgressiveMode {
            if let currentPhase = audioManager.playbackState.progressiveNoiseSettings.currentPhase {
                return currentPhase.sound.name
            }
            return "Progressive Sleep"
        }

        if activeSounds.isEmpty {
            return "Not Playing"
        } else if activeSounds.count == 1 {
            return activeSounds[0].sound.name
        } else {
            return "Mix (\(activeSounds.count))"
        }
    }

    var body: some View {
        Button(action: {
            selectedTab = 1
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: isProgressiveMode ? [.indigo, .purple] : [.blue, .cyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)

                    Image(systemName: isProgressiveMode ? "moon.stars.fill" : (activeSounds.first?.sound.category.icon ?? "music.note"))
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .symbolEffect(.bounce, value: isPlaying)
                }
                .shadow(color: (isProgressiveMode ? Color.indigo : Color.blue).opacity(0.3), radius: 8, x: 0, y: 4)

                // Text Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(displayText)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Group {
                        if isProgressiveMode {
                            Text(audioManager.playbackState.progressiveNoiseSettings.formattedRemainingTime)
                        } else if !activeSounds.isEmpty {
                             Text(isPlaying ? "Playing" : "Paused")
                        } else {
                            Text("Select a sound")
                        }
                    }
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                }

                Spacer()

                // Controls
                HStack(spacing: 16) {
                    Button(action: {
                        if isPlaying {
                            audioManager.pause()
                        } else {
                            audioManager.resume()
                        }
                    }) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        audioManager.stopAll()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.leading, 12)
            .padding(.trailing, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 16)
            .padding(.bottom, 8) // Lift up from the tab bar slightly
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

fileprivate struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}