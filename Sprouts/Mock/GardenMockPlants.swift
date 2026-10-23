import Foundation

enum GardenMockPlants {
    static let money = Plant(
        id: GardenMockIDs.money,
        name: "Money Plant",
        location: "Living room",
        status: .attention,
        imageName: "plant_money",
        symbolName: "leaf.fill",
        fallbackHue: 0.28,
        home: PlantHomeInfo(
            alert: "Needs water today",
            alertSymbol: "drop.fill",
            isUrgent: true,
            action: "Water",
            actionSymbol: "drop.fill"
        ),
        detail: PlantDetailInfo(
            scientificName: "Swiss Cheese Plant",
            plantedSince: "May",
            summary: GardenMockCopy.tropical,
            lightInfo: "Bright, indirect sunlight",
            category: "Indoor Plant",
            nextDrink: "In 2 days",
            idealTemp: "18–26°C",
            careTips: GardenMockCare.money
        )
    )

    static let snake = Plant(
        id: GardenMockIDs.snake,
        name: "Snake Plant",
        location: "Bedroom",
        status: .attention,
        imageName: "plant_snake",
        symbolName: "leaf.fill",
        fallbackHue: 0.32,
        home: PlantHomeInfo(
            alert: "Low light alert",
            alertSymbol: "sun.max.fill",
            isUrgent: false,
            action: "Move",
            actionSymbol: "paperplane.fill"
        ),
        detail: GardenMockCare.detail(
            plantID: GardenMockIDs.snake,
            seed: GardenMockCare.Seed(
                scientific: "Sansevieria trifasciata",
                since: "March",
                category: "Indoor Plant",
                drink: "In 5 days",
                temp: "16–24°C"
            )
        )
    )

    static let olive = Plant(
        id: GardenMockIDs.olive,
        name: "Baby Olive",
        location: "Balcony",
        status: .healthy,
        imageName: "plant_baby_olive",
        symbolName: "tree.fill",
        fallbackHue: 0.22,
        home: nil,
        detail: GardenMockCare.detail(
            plantID: GardenMockIDs.olive,
            seed: GardenMockCare.Seed(
                scientific: "Olea europaea",
                since: "April",
                category: "Outdoor Plant",
                drink: "In 3 days",
                temp: "18–28°C"
            )
        )
    )

    static let peace = Plant(
        id: GardenMockIDs.peace,
        name: "Peace Lily",
        location: "Balcony",
        status: .healthy,
        imageName: "plant_peace_lily",
        symbolName: "leaf.fill",
        fallbackHue: 0.36,
        home: nil,
        detail: GardenMockCare.detail(
            plantID: GardenMockIDs.peace,
            seed: GardenMockCare.Seed(
                scientific: "Spathiphyllum",
                since: "February",
                category: "Indoor Plant",
                drink: "In 1 day",
                temp: "18–26°C"
            )
        )
    )

    static let monstera = Plant(
        id: GardenMockIDs.monstera,
        name: "Monstera",
        location: "Living room",
        status: .healthy,
        imageName: "plant_monstera",
        symbolName: "leaf.fill",
        fallbackHue: 0.30,
        home: nil,
        detail: GardenMockCare.detail(
            plantID: GardenMockIDs.monstera,
            seed: GardenMockCare.Seed(
                scientific: "Monstera deliciosa",
                since: "January",
                category: "Indoor Plant",
                drink: "In 4 days",
                temp: "18–27°C"
            )
        )
    )

    static let aloe = Plant(
        id: GardenMockIDs.aloe,
        name: "Aloe Vera",
        location: "Window",
        status: .healthy,
        imageName: "plant_aloe",
        symbolName: "leaf.fill",
        fallbackHue: 0.26,
        home: nil,
        detail: GardenMockCare.detail(
            plantID: GardenMockIDs.aloe,
            seed: GardenMockCare.Seed(
                scientific: "Aloe barbadensis",
                since: "June",
                category: "Outdoor Plant",
                drink: "In 7 days",
                temp: "16–26°C"
            )
        )
    )

    static let all: [Plant] = [
        money,
        snake,
        olive,
        peace,
        monstera,
        aloe
    ]

    static let healthyOrdered: [Plant] = [
        olive,
        monstera,
        peace,
        aloe
    ]

    static let attentionOrdered: [Plant] = [
        money,
        snake
    ]

    static func plant(id plantID: UUID) -> Plant? {
        all.first { item in
            item.id == plantID
        }
    }

    static func list(for filter: GardenFilter) -> [Plant] {
        switch filter {
        case .all:
            return all
        case .healthy:
            return healthyOrdered
        case .attention:
            return attentionOrdered
        }
    }
}

enum GardenMockCopy {
    static let tropical =
        "A tropical plant with beautiful split leaves that thrives in bright, indirect light."
}

private enum GardenMockCare {
    static let money: [CareGlanceItem] = [
        CareGlanceItem(
            id: GardenMockIDs.tip(GardenMockIDs.money, index: 1),
            label: "WATER",
            value: "2× weekly",
            caption: "Keep soil evenly moist in autumn",
            symbolName: "drop.fill",
            tint: .water
        ),
        CareGlanceItem(
            id: GardenMockIDs.tip(GardenMockIDs.money, index: 2),
            label: "LIGHT",
            value: "Indirect",
            caption: "Bright filtered east-facing rays",
            symbolName: "sun.max.fill",
            tint: .light
        ),
        CareGlanceItem(
            id: GardenMockIDs.tip(GardenMockIDs.money, index: 3),
            label: "HUMIDITY",
            value: "Moderate",
            caption: "50% – 60% ambient mist",
            symbolName: "humidity.fill",
            tint: .humidity
        ),
        CareGlanceItem(
            id: GardenMockIDs.tip(GardenMockIDs.money, index: 4),
            label: "CLEANING",
            value: "As needed",
            caption: "Wipe dusty foliage with damp cloth",
            symbolName: "sparkles",
            tint: .cleaning
        )
    ]

    struct Seed {
        var scientific: String
        var since: String
        var category: String
        var drink: String
        var temp: String
    }

    static func detail(plantID: UUID, seed: Seed) -> PlantDetailInfo {
        PlantDetailInfo(
            scientificName: seed.scientific,
            plantedSince: seed.since,
            summary: GardenMockCopy.tropical,
            lightInfo: "Bright, indirect sunlight",
            category: seed.category,
            nextDrink: seed.drink,
            idealTemp: seed.temp,
            careTips: money.enumerated().map { index, tip in
                var copy = tip
                copy.id = GardenMockIDs.tip(plantID, index: index + 1)
                return copy
            }
        )
    }
}
