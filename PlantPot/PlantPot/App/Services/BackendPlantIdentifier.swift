import UIKit

/// Names a plant from a photo with the backend (Plant.id + Pl@ntNet), falling back to the
/// on-device check when the backend can't be reached.
struct BackendPlantIdentifier: PlantIdentifying {
    func identify(_ image: UIImage?) async -> [PlantMatch] {
        guard let image, let jpeg = Self.jpeg(image) else {
            return []
        }
        do {
            let response = try await DoctorService().identifySpecies(image: jpeg, token: nil)
            if response.isPlant == false {
                return []
            }
            return Self.matches(from: response.hits)
        } catch {
            return Self.onDevice(image)
        }
    }

    // MARK: - Mapping

    static func matches(from hits: [IdentifyHit]) -> [PlantMatch] {
        var seen = Set<String>()
        return hits.prefix(3).compactMap { hit in
            let plant = catalogPlant(common: hit.commonName, scientific: hit.scientificName)
            guard seen.insert(plant.id).inserted else {
                return nil
            }
            let percent = Int((min(max(hit.confidence, 0), 1) * 100).rounded())
            return PlantMatch(plant: plant, confidence: percent, lookalikeRisk: hit.lookalikeRisk ?? false)
        }
    }

    /// Genus → catalogue plant, so well-known species keep their care info.
    private static let catalogByGenus: [(prefix: String, id: String)] = [
        ("sansevieria", "snake"), ("dracaena trifasciata", "snake"),
        ("ocimum tenuiflorum", "tulsi"), ("ocimum sanctum", "tulsi"),
        ("solanum lycopersicum", "tomato"), ("aloe vera", "aloe"), ("aloe barbadensis", "aloe"),
        ("epipremnum", "money"), ("spathiphyllum", "lily"), ("nephrolepis", "fern"),
        ("philodendron hederaceum", "philodendron"), ("syngonium", "arrowhead")
    ]

    /// Closest illustration for plants outside the catalogue.
    private static let artByKeyword: [(keyword: String, kind: GardenPlantKind)] = [
        ("sansevieria", .snakePlant), ("dracaena", .snakePlant), ("snake", .snakePlant),
        ("epipremnum", .moneyPlant), ("scindapsus", .moneyPlant), ("philodendron", .moneyPlant),
        ("pothos", .moneyPlant), ("ocimum", .tulsi), ("basil", .tulsi), ("mint", .tulsi),
        ("solanum", .tomato), ("capsicum", .tomato), ("aloe", .aloeVera), ("agave", .aloeVera),
        ("haworthia", .aloeVera), ("echeveria", .aloeVera), ("crassula", .aloeVera),
        ("cact", .aloeVera), ("succulent", .aloeVera), ("fern", .fern), ("nephrolepis", .fern),
        ("adiantum", .fern), ("asplenium", .fern), ("syngonium", .fern)
    ]

    static func catalogPlant(common: String, scientific: String) -> CatalogPlant {
        let sci = scientific.lowercased()
        let commonName = common.trimmingCharacters(in: .whitespaces)
        if let hit = catalogByGenus.first(where: { sci.hasPrefix($0.prefix) }),
           let plant = PlantCatalog.plant(hit.id) {
            return plant
        }
        if let plant = PlantCatalog.search(commonName).first(where: {
            $0.name.caseInsensitiveCompare(commonName) == .orderedSame
        }) {
            return plant
        }
        let text = "\(sci) \(commonName.lowercased())"
        let kind = artByKeyword.first { text.contains($0.keyword) }?.kind ?? .peaceLily
        let name = commonName.isEmpty ? scientific : commonName.prefix(1).uppercased() + commonName.dropFirst()
        return CatalogPlant(
            id: "id-" + (sci.isEmpty ? name.lowercased() : sci).replacingOccurrences(of: " ", with: "-"),
            kind: kind,
            name: name,
            reason: scientific,
            careTags: [scientific.isEmpty ? "Identified from your photo" : scientific],
            difficulty: "Identified",
            baseFit: 70,
            goals: [],
            spaces: [.indoor, .balcony],
            isSuggested: false
        )
    }

    // MARK: - Offline

    private static func onDevice(_ image: UIImage) -> [PlantMatch] {
        let result = PlantDetectionService().detect(in: image)
        guard result.isPlant, result.label.isEmpty == false else {
            return []
        }
        let plant = catalogPlant(common: result.label, scientific: "")
        return [PlantMatch(plant: plant, confidence: Int(min(result.confidence, 1) * 100))]
    }

    private static func jpeg(_ image: UIImage) -> Data? {
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, 1024 / max(longest, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let resized = UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.75)
    }
}
