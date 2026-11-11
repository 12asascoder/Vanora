import Foundation
import UIKit

struct DetectedPlant {
    var image: UIImage
    var label: String
    var scientificName: String
    var confidence: Float
    var isPlant: Bool
    var source: String
    var diseaseLabel: String = ""
}

struct IdentifyHit: Hashable, Decodable {
    var commonName: String
    var scientificName: String
    var confidence: Double
    var source: String
}

struct IdentifyResponse: Decodable {
    var hits: [IdentifyHit]
    var source: String
}

enum PlantIdentityAliases {
    static let cropHosts: Set<String> = [
        "grape", "apple", "corn", "maize", "tomato", "potato", "peach",
        "pepper bell", "bell pepper", "strawberry", "blueberry", "cherry",
        "orange", "raspberry", "soybean", "squash", "cherry including sour"
    ]

    static func isCropHost(_ raw: String) -> Bool {
        cropHosts.contains(normalized(raw))
    }

    static func canonicalName(from raw: String) -> String? {
        let text = normalized(raw)
        let groups: [(tokens: [String], name: String)] = [
            (
                [
                    "cactus", "cacti", "cactaceae", "opuntia", "mammillaria",
                    "echinocactus", "cereus", "succulent", "prickly pear", "barrel cactus"
                ],
                "Cactus"
            ),
            (["pothos", "epipremnum", "money plant", "devil's ivy"], "Money Plant"),
            (["snake plant", "sansevieria", "dracaena trifasciata"], "Snake Plant"),
            (["peace lily", "spathiphyllum"], "Peace Lily"),
            (["aloe"], "Aloe Vera"),
            (["monstera"], "Monstera"),
            (["areca"], "Areca Palm"),
            (["hibiscus"], "Hibiscus"),
            (["olive"], "Baby Olive"),
            (["canna", "indian shot"], "Canna Lily")
        ]
        for group in groups where group.tokens.contains(where: { text.contains($0) }) {
            return group.name
        }
        return nil
    }

    static func displayLabel(from raw: String) -> String {
        canonicalName(from: raw) ?? raw
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}

enum PlantIdentityMatcher {
    static func catalogPlant(from detection: DetectedPlant, catalog: [CareCatalogPlant]) -> CareCatalogPlant {
        let label = PlantIdentityAliases.displayLabel(from: detection.label)
        let scientific = PlantIdentityAliases.displayLabel(from: detection.scientificName)
        if let match = CareGardenPlantMatcher.catalogMatch(name: label, in: catalog)
            ?? CareGardenPlantMatcher.catalogMatch(name: scientific, in: catalog)
            ?? CareGardenPlantMatcher.catalogMatch(name: detection.label, in: catalog)
            ?? CareGardenPlantMatcher.catalogMatch(name: detection.scientificName, in: catalog) {
            return match
        }
        let name = CareGardenPlantMatcher.visibleGardenName(
            common: label,
            scientific: scientific
        )
        return CareCatalogPlant(
            id: UUID(),
            name: name,
            scientificName: detection.scientificName.isEmpty ? scientific : detection.scientificName,
            imageName: "",
            tags: ["Identified"],
            suitability: Int((detection.confidence * 100).rounded()),
            summary: "Identified from your photo using \(detection.source).",
            purposes: [.decorative],
            spaces: [.indoor, .balcony],
            indoorOutdoor: "Both"
        )
    }
}
