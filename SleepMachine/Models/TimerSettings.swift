import Foundation

struct TimerSettings: Codable {
    var isEnabled: Bool = false
    var startDate: Date?
    var maxDuration: TimeInterval = 300 // 5 minutes for free users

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

    mutating func start() {
        isEnabled = true
        startDate = Date()
    }

    mutating func stop() {
        isEnabled = false
        startDate = nil
    }
}
