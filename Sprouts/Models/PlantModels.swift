import Foundation
import SwiftData

enum PlantHealthStatus: String, Codable, Hashable, CaseIterable {
    case healthy
    case attention
}

enum GrowSpace: String, Codable, Hashable, CaseIterable, Identifiable {
    case indoor
    case outdoor
    case balcony
    case terrace

    var id: String { rawValue }

    var title: String {
        switch self {
        case .indoor: "Indoor Plants"
        case .outdoor: "Outdoor Plants"
        case .balcony: "Balcony Plants"
        case .terrace: "Terrace Plants"
        }
    }

    var subtitle: String {
        switch self {
        case .indoor: "Living room, bedroom, indoor spaces."
        case .outdoor: "Garden, yard, open spaces."
        case .balcony: "Open or covered balconies."
        case .terrace: "Terrace or rooftop gardens."
        }
    }
}

enum PlantPurpose: String, Codable, Hashable, CaseIterable, Identifiable {
    case airQuality
    case edible
    case decorative
    case flowering

    var id: String { rawValue }

    var title: String {
        switch self {
        case .airQuality: "Air Quality"
        case .edible: "Edible Plants"
        case .decorative: "Decorative Plants"
        case .flowering: "Flowering Plants"
        }
    }

    var subtitle: String {
        switch self {
        case .airQuality: "Plants selected for your surroundings and environment..."
        case .edible: "Grow vegetables, herbs, fruits and greens for consumption."
        case .decorative: "Beautify your home and create a calming green space."
        case .flowering: "Grow plants for colourful and beautiful blooms."
        }
    }

    var imageName: String {
        switch self {
        case .airQuality: "AirQualityPlant"
        case .edible: "EdiblePlant"
        case .decorative: "DecorativePlant"
        case .flowering: "FloweringPlant"
        }
    }
}

struct CareGuide: Hashable, Codable {
    var watering: String
    var wateringDetail: String
    var light: String
    var lightDetail: String
    var humidity: String
    var humidityDetail: String
    var cleaning: String
    var cleaningDetail: String
    var nextDrink: String
    var idealTemp: String
}

struct GardenPlant: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var scientificName: String
    var imageName: String
    var room: String
    var status: PlantHealthStatus
    var tags: [String]
    var suitability: Int
    var care: CareGuide
    var isSelected: Bool
    var isWishlisted: Bool
    var lastWatered: Date
    var lastWateredKnown: Bool = true
    var needsMist: Bool
    var photoData: Data?

    var displayTitle: String {
        GardenPlantMatcher.visibleGardenName(common: name, scientific: scientificName)
    }

    var statusLabel: String {
        status == .healthy ? "Healthy" : "Attention"
    }

    var leafSymbol: String {
        if name.localizedCaseInsensitiveContains("olive") {
            return "tree.fill"
        }
        return "leaf.fill"
    }

    var needsBrighterSpot: Bool {
        tags.contains { $0.localizedCaseInsensitiveContains("low light") }
    }

    var todayTask: HomeCareTask {
        if needsBrighterSpot { return .move }
        if status == .attention { return .water }
        return .none
    }
}

enum HomeCareTask: String, Hashable {
    case water
    case move
    case none
}

struct CatalogPlant: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var scientificName: String
    var imageName: String
    var tags: [String]
    var suitability: Int
    var summary: String
    var purposes: [PlantPurpose]
    var spaces: [GrowSpace]
    var indoorOutdoor: String

    var suggestedRoom: String {
        tags.last ?? "Living room"
    }
}

@Model
final class StoredGardenPlant {
    var id: UUID
    var name: String
    var scientificName: String
    var imageName: String
    var room: String
    var statusRaw: String
    var tagsData: Data
    var suitability: Int
    var careData: Data
    var isWishlisted: Bool
    var lastWatered: Date
    var lastWateredKnown: Bool
    var needsMist: Bool
    var photoData: Data?

    init(
        id: UUID,
        name: String,
        scientificName: String,
        imageName: String,
        room: String,
        statusRaw: String,
        tagsData: Data,
        suitability: Int,
        careData: Data,
        isWishlisted: Bool,
        lastWatered: Date,
        lastWateredKnown: Bool = true,
        needsMist: Bool,
        photoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.scientificName = scientificName
        self.imageName = imageName
        self.room = room
        self.statusRaw = statusRaw
        self.tagsData = tagsData
        self.suitability = suitability
        self.careData = careData
        self.isWishlisted = isWishlisted
        self.lastWatered = lastWatered
        self.lastWateredKnown = lastWateredKnown
        self.needsMist = needsMist
        self.photoData = photoData
    }
}

@Model
final class StoredProfile {
    var name: String
    var email: String
    var hasCompletedOnboarding: Bool
    var isSignedIn: Bool
    var dayStreak: Int
    var badgeCount: Int
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int
    var wateringOn: Bool
    var fertilizingOn: Bool
    var generalCareOn: Bool
    var locationName: String
    var locationLatitude: Double?
    var locationLongitude: Double?
    var locationTimeZone: String?
    var locationClimate: String?
    var locationSource: String?
    var fontScale: Double = 1.0

    init(
        name: String,
        email: String,
        hasCompletedOnboarding: Bool,
        isSignedIn: Bool,
        dayStreak: Int,
        badgeCount: Int,
        reminderEnabled: Bool,
        reminderHour: Int,
        reminderMinute: Int,
        wateringOn: Bool,
        fertilizingOn: Bool,
        generalCareOn: Bool,
        locationName: String,
        locationLatitude: Double? = nil,
        locationLongitude: Double? = nil,
        locationTimeZone: String? = nil,
        locationClimate: String? = nil,
        locationSource: String? = nil,
        fontScale: Double = 1.0
    ) {
        self.name = name
        self.email = email
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.isSignedIn = isSignedIn
        self.dayStreak = dayStreak
        self.badgeCount = badgeCount
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.wateringOn = wateringOn
        self.fertilizingOn = fertilizingOn
        self.generalCareOn = generalCareOn
        self.locationName = locationName
        self.locationLatitude = locationLatitude
        self.locationLongitude = locationLongitude
        self.locationTimeZone = locationTimeZone
        self.locationClimate = locationClimate
        self.locationSource = locationSource
        self.fontScale = fontScale
    }
}
