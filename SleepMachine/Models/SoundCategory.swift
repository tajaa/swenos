import Foundation

enum SoundCategory: String, CaseIterable, Codable {
    case nature = "Nature"
    case whiteNoise = "White Noise"
    case ambient = "Ambient"
    case fan = "Fan"
    case water = "Water"

    var icon: String {
        switch self {
        case .nature:
            return "leaf.fill"
        case .whiteNoise:
            return "waveform"
        case .ambient:
            return "sparkles"
        case .fan:
            return "fan.fill"
        case .water:
            return "drop.fill"
        }
    }
}
