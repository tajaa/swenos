import Foundation

struct TimerSettings: Codable {
    var isEnabled: Bool = false
    var duration: TimeInterval = 1800 // 30 minutes default
    var fadeOutDuration: TimeInterval = 60 // 1 minute fade out
    var endDate: Date?

    static let presetDurations: [(String, TimeInterval)] = [
        ("15 min", 900),
        ("30 min", 1800),
        ("45 min", 2700),
        ("1 hour", 3600),
        ("1.5 hours", 5400),
        ("2 hours", 7200),
        ("3 hours", 10800),
        ("4 hours", 14400),
        ("8 hours", 28800),
    ]

    static let premiumDurations: [(String, TimeInterval)] = [
        ("5 hours", 18000),
        ("6 hours", 21600),
        ("7 hours", 25200),
        ("8 hours", 28800),
        ("10 hours", 36000),
        ("12 hours", 43200),
    ]

    var timeRemaining: TimeInterval {
        guard let endDate = endDate, isEnabled else { return 0 }
        return max(0, endDate.timeIntervalSinceNow)
    }

    var formattedTimeRemaining: String {
        let remaining = timeRemaining
        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60
        let seconds = Int(remaining) % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m \(seconds)s"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }

    mutating func start() {
        isEnabled = true
        endDate = Date().addingTimeInterval(duration)
    }

    mutating func stop() {
        isEnabled = false
        endDate = nil
    }
}
