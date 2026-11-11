import Foundation

enum PlantHealthStatus: String, Codable, Hashable, CaseIterable {
    case healthy
    case attention
}

enum CareGrowSpace: String, Codable, Hashable, CaseIterable, Identifiable {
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

struct CareGardenPlant: Identifiable, Hashable, Codable {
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
        CareGardenPlantMatcher.visibleGardenName(common: name, scientific: scientificName)
    }

    var statusLabel: String {
        status == .healthy ? "Healthy" : "Attention"
    }
}

struct CareCatalogPlant: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var scientificName: String
    var imageName: String
    var tags: [String]
    var suitability: Int
    var summary: String
    var purposes: [PlantPurpose]
    var spaces: [CareGrowSpace]
    var indoorOutdoor: String

    var suggestedRoom: String {
        tags.last ?? "Living room"
    }
}
