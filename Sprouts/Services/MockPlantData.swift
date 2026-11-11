import Foundation

struct GardenSeed {
    var name: String
    var scientificName: String
    var imageName: String
    var room: String
    var status: PlantHealthStatus
    var wishlisted: Bool
}

struct CatalogSeed {
    var uuid: String
    var name: String
    var scientificName: String
    var imageName: String
    var tags: [String]
    var score: Int
    var summary: String
    var purposes: [PlantPurpose]
    var spaces: [CareGrowSpace]
    var indoorOutdoor: String
}

enum MockPlantData {
    static let defaultCare = CareGuide(
        watering: "2× weekly",
        wateringDetail: "Keep soil evenly moist in autumn",
        light: "Indirect",
        lightDetail: "Bright filtered east-facing light",
        humidity: "Moderate",
        humidityDetail: "50% – 60% ambient mist",
        cleaning: "As needed",
        cleaningDetail: "Wipe dusty foliage with damp cloth",
        nextDrink: "In 2 days",
        idealTemp: "18–26°C"
    )

    static func catalog() -> [CareCatalogPlant] {
        indoorSeeds().map(makeCatalog)
            + moreIndoorSeeds().map(makeCatalog)
            + outdoorSeeds().map(makeCatalog)
    }

    static func starterGarden() -> [CareGardenPlant] {
        gardenSeeds().map(makeCareGardenPlant)
    }

    private static func indoorSeeds() -> [CatalogSeed] {
        [
            CatalogSeed(
                uuid: "11111111-1111-1111-1111-111111111111",
                name: "Monstera",
                scientificName: "Swiss Cheese Plant",
                imageName: "Monstera",
                tags: ["Bright indirect", "Living room"],
                score: 72,
                summary: "A tropical plant with beautiful split leaves that thrives in bright, indirect light.",
                purposes: [.airQuality, .decorative],
                spaces: [.indoor, .balcony],
                indoorOutdoor: "Indoor Plant"
            ),
            CatalogSeed(
                uuid: "22222222-2222-2222-2222-222222222222",
                name: "Snake Plant",
                scientificName: "Sansevieria trifasciata",
                imageName: "SnakePlant",
                tags: ["Low – bright", "Bedroom"],
                score: 92,
                summary: "Loves Chennai heat, needs less water.",
                purposes: [.airQuality, .decorative],
                spaces: [.indoor, .balcony, .terrace],
                indoorOutdoor: "Indoor Plant"
            ),
            CatalogSeed(
                uuid: "33333333-3333-3333-3333-333333333333",
                name: "Peace Lily",
                scientificName: "Spathiphyllum wallisii",
                imageName: "PeaceLily",
                tags: ["Shade", "Bedroom"],
                score: 70,
                summary: "Elegant white blooms and a great humidity booster.",
                purposes: [.airQuality, .decorative, .flowering],
                spaces: [.indoor, .balcony],
                indoorOutdoor: "Indoor Plant"
            ),
            CatalogSeed(
                uuid: "55555555-5555-5555-5555-555555555555",
                name: "Money Plant",
                scientificName: "Pothos / Epipremnum aureum",
                imageName: "MoneyPlant",
                tags: ["Low Light", "Living room"],
                score: 68,
                summary: "A tropical plant with beautiful split leaves that thrives in bright, indirect light.",
                purposes: [.airQuality, .decorative],
                spaces: [.indoor, .balcony],
                indoorOutdoor: "Indoor Plant"
            )
        ]
    }

    private static func moreIndoorSeeds() -> [CatalogSeed] {
        [
            CatalogSeed(
                uuid: "77777777-7777-7777-7777-777777777777",
                name: "Areca Palm",
                scientificName: "Dypsis lutescens",
                imageName: "ArecaPalm",
                tags: ["Bright indirect", "Living room"],
                score: 88,
                summary: "Lush, airy fronds for humid rooms.",
                purposes: [.airQuality, .decorative],
                spaces: [.indoor],
                indoorOutdoor: "Indoor Plant"
            )
        ]
    }

    private static func outdoorSeeds() -> [CatalogSeed] {
        [
            CatalogSeed(
                uuid: "44444444-4444-4444-4444-444444444444",
                name: "Aloe Vera",
                scientificName: "Aloe barbadensis",
                imageName: "AloeVera",
                tags: ["Full sun", "Balcony"],
                score: 85,
                summary: "Sun-lover, soothing gel, easy care.",
                purposes: [.airQuality, .edible],
                spaces: [.indoor, .balcony, .terrace],
                indoorOutdoor: "Outdoor Plant"
            ),
            CatalogSeed(
                uuid: "66666666-6666-6666-6666-666666666666",
                name: "Baby Olive",
                scientificName: "Olea europaea",
                imageName: "BabyOlive",
                tags: ["Full sun", "Balcony"],
                score: 66,
                summary: "Mediterranean charm for a sunny balcony.",
                purposes: [.decorative, .edible],
                spaces: [.balcony, .terrace, .outdoor],
                indoorOutdoor: "Outdoor Plant"
            ),
            CatalogSeed(
                uuid: "88888888-8888-8888-8888-888888888888",
                name: "Hibiscus",
                scientificName: "Hibiscus rosa-sinensis",
                imageName: "Hibiscus",
                tags: ["Direct sun", "Terrace"],
                score: 79,
                summary: "Big tropical blooms, loves warmth.",
                purposes: [.flowering, .decorative],
                spaces: [.outdoor, .terrace, .balcony],
                indoorOutdoor: "Outdoor Plant"
            ),
            CatalogSeed(
                uuid: "99999999-9999-9999-9999-999999999999",
                name: "Cactus",
                scientificName: "Cactaceae / Opuntia",
                imageName: "Cactus",
                tags: ["Full sun", "Succulent", "Balcony"],
                score: 90,
                summary: "A drought-loving succulent. Water rarely, keep in bright sun, and let the soil dry fully.",
                purposes: [.decorative],
                spaces: [.indoor, .balcony, .terrace],
                indoorOutdoor: "Indoor Plant"
            )
        ]
    }

    private static func gardenSeeds() -> [GardenSeed] {
        [
            GardenSeed(
                name: "Money Plant",
                scientificName: "Pothos / Epipremnum aureum",
                imageName: "MoneyPlant",
                room: "Living room",
                status: .attention,
                wishlisted: true
            ),
            GardenSeed(
                name: "Snake Plant",
                scientificName: "Sansevieria trifasciata",
                imageName: "SnakePlant",
                room: "Bedroom",
                status: .attention,
                wishlisted: false
            ),
            GardenSeed(
                name: "Baby Olive",
                scientificName: "Olea europaea",
                imageName: "BabyOlive",
                room: "Balcony",
                status: .healthy,
                wishlisted: false
            ),
            GardenSeed(
                name: "Peace Lily",
                scientificName: "Spathiphyllum wallisii",
                imageName: "PeaceLily",
                room: "Balcony",
                status: .healthy,
                wishlisted: false
            ),
            GardenSeed(
                name: "Monstera",
                scientificName: "Swiss Cheese Plant",
                imageName: "Monstera",
                room: "Living room",
                status: .healthy,
                wishlisted: true
            ),
            GardenSeed(
                name: "Aloe Vera",
                scientificName: "Aloe barbadensis",
                imageName: "AloeVera",
                room: "Window",
                status: .healthy,
                wishlisted: false
            )
        ]
    }

    private static func makeCareGardenPlant(_ seed: GardenSeed) -> CareGardenPlant {
        var tags = [seed.room]
        if seed.name == "Snake Plant" {
            tags.append("Low Light")
        }
        return CareGardenPlant(
            id: UUID(),
            name: seed.name,
            scientificName: seed.scientificName,
            imageName: seed.imageName,
            room: seed.room,
            status: seed.status,
            tags: tags,
            suitability: 90,
            care: defaultCare,
            isSelected: true,
            isWishlisted: seed.wishlisted,
            lastWatered: Date().addingTimeInterval(-60 * 60 * 36),
            needsMist: seed.name == "Peace Lily" || seed.name == "Monstera",
            photoData: nil
        )
    }

    private static func makeCatalog(_ seed: CatalogSeed) -> CareCatalogPlant {
        CareCatalogPlant(
            id: UUID(uuidString: seed.uuid) ?? UUID(),
            name: seed.name,
            scientificName: seed.scientificName,
            imageName: seed.imageName,
            tags: seed.tags,
            suitability: seed.score,
            summary: seed.summary,
            purposes: seed.purposes,
            spaces: seed.spaces,
            indoorOutdoor: seed.indoorOutdoor
        )
    }
}
