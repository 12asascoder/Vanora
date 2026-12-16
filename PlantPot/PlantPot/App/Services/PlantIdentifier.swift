import UIKit

/// One possible identification for a photo.
struct PlantMatch: Identifiable, Hashable, Sendable {
    let plant: CatalogPlant
    let confidence: Int
    var lookalikeRisk = false
    var band: IdentifyBand {
        IdentifyConfidence.band(for: Double(confidence) / 100)
    }

    var id: String { plant.id }
}

/// Anything that can name a plant from a photo. Swap in a Core ML model or a web service here.
protocol PlantIdentifying: Sendable {
    func identify(_ image: UIImage?) async -> [PlantMatch]
}

/// Names a plant from a photo with the on-device Core ML `HomePlantClassifier` model.
struct OnDevicePlantIdentifier: PlantIdentifying {
    func identify(_ image: UIImage?) async -> [PlantMatch] {
        guard let image else { return [] }
        return PlantDetectionService().identify(in: image).map { hit in
            PlantMatch(plant: Self.catalogPlant(named: hit.commonName),
                       confidence: Int((min(max(hit.confidence, 0), 1) * 100).rounded()))
        }
    }

    /// Closest garden illustration for seeded plants outside the hand-made catalogue.
    private static let artByKeyword: [(keyword: String, kind: GardenPlantKind)] = [
        ("snake", .snakePlant), ("dracaena", .snakePlant), ("zz", .snakePlant), ("pothos", .moneyPlant),
        ("philodendron", .moneyPlant), ("monstera", .moneyPlant), ("ivy", .moneyPlant), ("hoya", .moneyPlant),
        ("basil", .tulsi), ("tulsi", .tulsi), ("mint", .tulsi), ("tomato", .tomato), ("pepper", .tomato),
        ("aloe", .aloeVera), ("cactus", .aloeVera), ("jade", .aloeVera), ("echeveria", .aloeVera),
        ("haworthia", .aloeVera), ("sedum", .aloeVera), ("fern", .fern), ("lily", .peaceLily)
    ]

    static func catalogPlant(named name: String) -> CatalogPlant {
        let known = PlantCatalog.search(name)
        if let plant = known.first(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) {
            return plant
        }
        let seed = HomePlant.named(name)
        let text = ([name] + (seed?.aliases ?? [])).joined(separator: " ").lowercased()
        return CatalogPlant(
            id: "home-" + HomePlant.normalized(name).replacingOccurrences(of: " ", with: "-"),
            kind: artByKeyword.first { text.contains($0.keyword) }?.kind ?? .peaceLily,
            name: seed?.name ?? name,
            reason: "Identified from your photo",
            careTags: seed.map { [$0.light.rawValue, $0.water.rawValue] } ?? ["Identified from your photo"],
            difficulty: "Identified",
            baseFit: 70,
            goals: [],
            spaces: [.indoor, .balcony],
            isSuggested: false
        )
    }
}
