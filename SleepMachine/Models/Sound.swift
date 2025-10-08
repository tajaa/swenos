import Foundation

struct Sound: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let filename: String // Audio file name (without extension)
    let category: SoundCategory
    let isPremium: Bool
    let duration: TimeInterval? // nil for loops
    let description: String

    init(
        id: UUID = UUID(),
        name: String,
        filename: String,
        category: SoundCategory,
        isPremium: Bool = false,
        duration: TimeInterval? = nil,
        description: String = ""
    ) {
        self.id = id
        self.name = name
        self.filename = filename
        self.category = category
        self.isPremium = isPremium
        self.duration = duration
        self.description = description
    }

    // Sample sound library
    static let allSounds: [Sound] = [
        // Free sounds
        Sound(name: "Rain", filename: "rain", category: .nature, isPremium: false, description: "Gentle rainfall"),
        Sound(name: "Ocean Waves", filename: "ocean", category: .water, isPremium: false, description: "Calming ocean sounds"),
        Sound(name: "White Noise", filename: "white_noise", category: .whiteNoise, isPremium: false, description: "Classic white noise"),
        Sound(name: "Fan", filename: "fan", category: .fan, isPremium: false, description: "Box fan sound"),
        Sound(name: "Thunder", filename: "thunder", category: .nature, isPremium: false, description: "Distant thunderstorm"),
        Sound(name: "Stream", filename: "stream", category: .water, isPremium: false, description: "Babbling brook"),
        Sound(name: "Pink Noise", filename: "pink_noise", category: .whiteNoise, isPremium: false, description: "Balanced pink noise"),
        Sound(name: "Brown Noise", filename: "brown_noise", category: .whiteNoise, isPremium: false, description: "Deep brown noise"),

        // Premium sounds
        Sound(name: "Forest", filename: "forest", category: .nature, isPremium: true, description: "Birds and rustling leaves"),
        Sound(name: "Campfire", filename: "campfire", category: .nature, isPremium: true, description: "Crackling campfire"),
        Sound(name: "Wind", filename: "wind", category: .nature, isPremium: true, description: "Gentle wind through trees"),
        Sound(name: "Night Crickets", filename: "crickets", category: .nature, isPremium: true, description: "Summer night crickets"),
        Sound(name: "Waterfall", filename: "waterfall", category: .water, isPremium: true, description: "Powerful waterfall"),
        Sound(name: "Lake", filename: "lake", category: .water, isPremium: true, description: "Calm lake with gentle lapping"),
        Sound(name: "Underwater", filename: "underwater", category: .water, isPremium: true, description: "Submerged ambience"),
        Sound(name: "Ceiling Fan", filename: "ceiling_fan", category: .fan, isPremium: true, description: "Ceiling fan whoosh"),
        Sound(name: "Air Conditioner", filename: "air_conditioner", category: .fan, isPremium: true, description: "AC hum"),
        Sound(name: "Airplane Cabin", filename: "airplane", category: .ambient, isPremium: true, description: "Airplane white noise"),
        Sound(name: "Space Station", filename: "space", category: .ambient, isPremium: true, description: "Sci-fi ambient drone"),
        Sound(name: "City Rain", filename: "city_rain", category: .ambient, isPremium: true, description: "Urban rain ambience"),
        Sound(name: "Train", filename: "train", category: .ambient, isPremium: true, description: "Train journey sounds"),
        Sound(name: "Cafe Chatter", filename: "cafe", category: .ambient, isPremium: true, description: "Coffee shop ambience"),
        Sound(name: "Library", filename: "library", category: .ambient, isPremium: true, description: "Quiet library atmosphere"),
        Sound(name: "Cat Purring", filename: "cat_purr", category: .ambient, isPremium: true, description: "Soothing cat purr"),
        Sound(name: "Washing Machine", filename: "washing_machine", category: .ambient, isPremium: true, description: "Gentle washing cycle"),
        Sound(name: "Hair Dryer", filename: "hair_dryer", category: .fan, isPremium: true, description: "Hair dryer white noise"),
        Sound(name: "Vacuum", filename: "vacuum", category: .fan, isPremium: true, description: "Vacuum cleaner sound"),
        Sound(name: "Dishwasher", filename: "dishwasher", category: .ambient, isPremium: true, description: "Dishwasher cycle"),
        Sound(name: "Frogs", filename: "frogs", category: .nature, isPremium: true, description: "Night frogs chorus"),
    ]

    static var freeSounds: [Sound] {
        allSounds.filter { !$0.isPremium }
    }

    static var premiumSounds: [Sound] {
        allSounds.filter { $0.isPremium }
    }
}
