import Foundation

struct NoisePhase: Identifiable, Equatable {
    let id: UUID
    let sound: Sound
    let startHour: Double
    let endHour: Double

    init(sound: Sound, startHour: Double, endHour: Double) {
        self.id = UUID()
        self.sound = sound
        self.startHour = startHour
        self.endHour = endHour
    }

    var durationHours: Double {
        endHour - startHour
    }

    var durationSeconds: TimeInterval {
        durationHours * 3600
    }

    static func == (lhs: NoisePhase, rhs: NoisePhase) -> Bool {
        lhs.sound.id == rhs.sound.id &&
        lhs.startHour == rhs.startHour &&
        lhs.endHour == rhs.endHour
    }
}

struct ProgressiveNoiseSettings {
    var isEnabled: Bool = false
    var startDate: Date?
    var pausedElapsedTime: TimeInterval = 0

    // Default 8-hour schedule: Brown (0-6), Pink (6-7), White (7-8)
    var phases: [NoisePhase] = ProgressiveNoiseSettings.defaultPhases

    static let totalDurationHours: Double = 8.0
    static let totalDurationSeconds: TimeInterval = 8.0 * 3600
    static let crossfadeDurationSeconds: TimeInterval = 120.0 // 2 minutes

    static var defaultPhases: [NoisePhase] {
        [
            NoisePhase(
                sound: Sound.allSounds.first(where: { $0.filename == "brown_noise" })!,
                startHour: 0,
                endHour: 6
            ),
            NoisePhase(
                sound: Sound.allSounds.first(where: { $0.filename == "pink_noise" })!,
                startHour: 6,
                endHour: 7
            ),
            NoisePhase(
                sound: Sound.allSounds.first(where: { $0.filename == "white_noise" })!,
                startHour: 7,
                endHour: 8
            )
        ]
    }

    var elapsedTime: TimeInterval {
        guard isEnabled else { return pausedElapsedTime }
        guard let start = startDate else { return pausedElapsedTime }
        return pausedElapsedTime + Date().timeIntervalSince(start)
    }

    var elapsedHours: Double {
        elapsedTime / 3600.0
    }

    var currentPhase: NoisePhase? {
        let hours = elapsedHours
        return phases.first { hours >= $0.startHour && hours < $0.endHour }
    }

    var currentPhaseIndex: Int? {
        let hours = elapsedHours
        return phases.firstIndex { hours >= $0.startHour && hours < $0.endHour }
    }

    var nextPhase: NoisePhase? {
        guard let currentIndex = currentPhaseIndex else { return nil }
        let nextIndex = currentIndex + 1
        guard nextIndex < phases.count else { return nil }
        return phases[nextIndex]
    }

    var isInCrossfade: Bool {
        guard let current = currentPhase else { return false }
        let phaseRemaining = current.endHour - elapsedHours
        let crossfadeHours = Self.crossfadeDurationSeconds / 3600.0

        // Check if we're in the last 2 minutes of the current phase
        // and there's a next phase to crossfade to
        return phaseRemaining <= crossfadeHours && nextPhase != nil
    }

    var crossfadeProgress: Double {
        guard isInCrossfade, let current = currentPhase else { return 0 }
        let crossfadeHours = Self.crossfadeDurationSeconds / 3600.0
        let phaseRemaining = current.endHour - elapsedHours
        // Progress goes from 0 (start of crossfade) to 1 (end of crossfade)
        return 1.0 - (phaseRemaining / crossfadeHours)
    }

    var remainingTime: TimeInterval {
        max(0, Self.totalDurationSeconds - elapsedTime)
    }

    var progress: Double {
        min(1.0, elapsedTime / Self.totalDurationSeconds)
    }

    var isComplete: Bool {
        elapsedTime >= Self.totalDurationSeconds
    }

    var formattedRemainingTime: String {
        let hours = Int(remainingTime) / 3600
        let minutes = (Int(remainingTime) % 3600) / 60
        let seconds = Int(remainingTime) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    mutating func start() {
        isEnabled = true
        startDate = Date()
        pausedElapsedTime = 0
    }

    mutating func pause() {
        guard isEnabled, let start = startDate else { return }
        pausedElapsedTime += Date().timeIntervalSince(start)
        startDate = nil
        isEnabled = false
    }

    mutating func resume() {
        isEnabled = true
        startDate = Date()
    }

    mutating func stop() {
        isEnabled = false
        startDate = nil
        pausedElapsedTime = 0
    }
}
