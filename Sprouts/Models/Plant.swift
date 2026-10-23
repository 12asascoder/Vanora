import Foundation

struct CareGlanceItem: Identifiable, Hashable {
    var id: UUID
    var label: String
    var value: String
    var caption: String
    var symbolName: String
    var tint: CareGlanceTint
}

struct PlantHomeInfo: Hashable {
    var alert: String
    var alertSymbol: String
    var isUrgent: Bool
    var action: String
    var actionSymbol: String
}

struct PlantDetailInfo: Hashable {
    var scientificName: String
    var plantedSince: String
    var summary: String
    var lightInfo: String
    var category: String
    var nextDrink: String
    var idealTemp: String
    var careTips: [CareGlanceItem]
}

struct Plant: Identifiable, Hashable {
    var id: UUID
    var name: String
    var location: String
    var status: PlantStatus
    var imageName: String
    var symbolName: String
    var fallbackHue: Double
    var home: PlantHomeInfo?
    var detail: PlantDetailInfo
}
