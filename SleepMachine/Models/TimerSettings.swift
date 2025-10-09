import Foundation

struct TimerSettings: Codable {
    // Elapsed time tracking (for premium limits)
    var isEnabled: Bool = false
    var startDate: Date?
    var maxDuration: TimeInterval = 300 // 5 minutes for free users

    // Sleep timer (user-configurable countdown)
    var sleepTimerEndDate: Date?
    var sleepTimerDuration: TimeInterval = 0

    var elapsedTime: TimeInterval {
        guard let startDate = startDate, isEnabled else { return 0 }
        return Date().timeIntervalSince(startDate)
    }

    var formattedElapsedTime: String {
        let elapsed = elapsedTime
        let hours = Int(elapsed) / 3600
        let minutes = (Int(elapsed) % 3600) / 60
        let seconds = Int(elapsed) % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m \(seconds)s"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }

    var hasReachedLimit: Bool {
        return elapsedTime >= maxDuration
    }

    // Sleep timer properties
    var isSleepTimerActive: Bool {
        return sleepTimerEndDate != nil
    }

    var sleepTimerRemainingTime: TimeInterval {
        guard let endDate = sleepTimerEndDate else { return 0 }
        let remaining = endDate.timeIntervalSinceNow
        return max(0, remaining)
    }

    var formattedSleepTimerRemaining: String {
        let remaining = sleepTimerRemainingTime
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var hasSleepTimerExpired: Bool {
        guard let endDate = sleepTimerEndDate else { return false }
        return Date() >= endDate
    }

    mutating func start() {
        isEnabled = true
        startDate = Date()
    }

    mutating func stop() {
        isEnabled = false
        startDate = nil
    }

    mutating func setSleepTimer(minutes: Int) {
        sleepTimerDuration = TimeInterval(minutes * 60)
        sleepTimerEndDate = Date().addingTimeInterval(sleepTimerDuration)
    }

    mutating func cancelSleepTimer() {
        sleepTimerEndDate = nil
        sleepTimerDuration = 0
    }
}
