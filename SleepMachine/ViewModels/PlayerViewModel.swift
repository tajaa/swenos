import Foundation
import SwiftUI
import Combine

@MainActor
class PlayerViewModel: ObservableObject {
    @Published var showTimerPicker = false
    @Published var showPremiumUpsell = false

    @ObservedObject private var audioManager = AudioManager.shared
    private let premiumManager = PremiumManager.shared

    var activeSounds: [ActiveSound] {
        audioManager.playbackState.activeSounds
    }

    var isPlaying: Bool {
        audioManager.playbackState.isPlaying
    }

    var masterVolume: Float {
        audioManager.playbackState.masterVolume
    }

    var timerSettings: TimerSettings {
        audioManager.playbackState.timerSettings
    }

    var isTimerActive: Bool {
        audioManager.isTimerActive
    }

    var canMixSounds: Bool {
        premiumManager.canAccessFeature(.soundMixing)
    }

    // MARK: - Playback controls

    func togglePlayPause() {
        if isPlaying {
            audioManager.pause()
        } else {
            audioManager.resume()
        }
    }

    func stop() {
        audioManager.stopAll()
    }

    func removeSound(_ activeSound: ActiveSound) {
        audioManager.stopSound(activeSound)
    }

    func updateVolume(for activeSound: ActiveSound, volume: Float) {
        audioManager.updateVolume(for: activeSound, volume: volume)
    }

    func updateMasterVolume(_ volume: Float) {
        audioManager.updateMasterVolume(volume)
    }

    // MARK: - Timer controls

    func startTimer(duration: TimeInterval) {
        // Check if extended timer is premium
        if duration > 7200 && !premiumManager.canAccessFeature(.extendedTimer) {
            showPremiumUpsell = true
            return
        }

        audioManager.startTimer(duration: duration)
    }

    func stopTimer() {
        audioManager.stopTimer()
    }

    // MARK: - Formatting

    func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
