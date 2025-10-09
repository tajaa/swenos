import Foundation
import SwiftUI
import Combine

@MainActor
class PlayerViewModel: ObservableObject {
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

    var isPremium: Bool {
        premiumManager.isPremium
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

    func stopTimer() {
        audioManager.stopTimer()
    }

    // MARK: - Sleep Timer controls

    var isSleepTimerActive: Bool {
        audioManager.playbackState.timerSettings.isSleepTimerActive
    }

    var sleepTimerRemaining: String {
        audioManager.playbackState.timerSettings.formattedSleepTimerRemaining
    }

    func setSleepTimer(minutes: Int) {
        audioManager.setSleepTimer(minutes: minutes)
    }

    func cancelSleepTimer() {
        audioManager.cancelSleepTimer()
    }
}
