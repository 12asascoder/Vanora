import Foundation

/// A plant people commonly grow at home, known only by its common name.
/// The seed list lives in `HomePlants+Seed.swift`. Foundation-only: `Training/main.swift` compiles it.
struct HomePlant: Hashable, Sendable {
    enum Light: String, Sendable { case fullSun = "Full sun", bright = "Bright light", medium = "Medium light",
                                         partShade = "Part shade", low = "Low light" }
    enum Water: String, Sendable { case weekly = "Water weekly", keepMoist = "Keep soil moist",
                                         sparse = "Water sparingly", twiceWeekly = "Water twice a week" }

    let name: String
    let aliases: [String]
    let light: Light
    let water: Water
    /// Reference photo in `Assets.xcassets/PlantPhotos`, also used to train `HomePlantClassifier.mlmodel`.
    var photo: String?

    init(_ name: String, _ aliases: [String], _ light: Light, _ water: Water, photo: String? = nil) {
        self.name = name
        self.aliases = aliases
        self.light = light
        self.water = water
        self.photo = photo
    }

    private static let byKey: [String: HomePlant] = {
        var map: [String: HomePlant] = [:]
        for plant in all {
            for key in [plant.name] + plant.aliases where map[normalized(key)] == nil {
                map[normalized(key)] = plant
            }
        }
        return map
    }()

    /// Seeded plant for a model label or typed name, matched on its common name or an alias.
    static func named(_ raw: String) -> HomePlant? {
        byKey[normalized(raw)]
    }

    static func search(_ query: String) -> [HomePlant] {
        let text = normalized(query)
        guard text.isEmpty == false else { return all }
        return all.filter { plant in
            ([plant.name] + plant.aliases).contains { normalized($0).contains(text) }
        }
    }

    static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}
