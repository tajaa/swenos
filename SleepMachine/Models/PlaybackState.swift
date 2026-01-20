import Foundation

enum PlaybackStatus {
    case stopped
    case playing
    case paused
}

struct ActiveSound: Identifiable, Codable {
    let id: UUID
    let sound: Sound
    var volume: Float // 0.0 to 1.0

    init(sound: Sound, volume: Float = 1.0) {
        self.id = UUID()
        self.sound = sound
        self.volume = volume
    }
}

struct PlaybackState {
    var status: PlaybackStatus = .stopped
    var activeSounds: [ActiveSound] = []
    var masterVolume: Float = 0.7
    var timerSettings: TimerSettings = TimerSettings()
    var progressiveNoiseSettings: ProgressiveNoiseSettings = ProgressiveNoiseSettings()

    var isPlaying: Bool {
        status == .playing
    }

    var isProgressiveModeActive: Bool {
        progressiveNoiseSettings.isEnabled || progressiveNoiseSettings.pausedElapsedTime > 0
    }

    var canMixSounds: Bool {
        // Mixing is a premium feature
        return true // Will be controlled by PremiumManager
    }
}
