import SwiftUI

// MARK: - Species illustrations for My Garden

/// Picks a species-specific illustration for a plant in My Garden, from the plant's name.
///
/// The illustrations are the `species-…` image sets in `MyGardenArt.xcassets`, cut from the supplied
/// plant sheet and laid out on the same 180 × 140 canvas as the standard plant art, so they sit in the
/// beds, pots and thumbnails exactly where the standard art does. Plants without a matching species
/// keep their standard illustration.
enum GardenSpeciesArt {
    /// Whole-word phrases matched against the plant's name, longest phrase first, so that
    /// "rose miniature" wins over "rose" and "croton petra" over "croton".
    private static let rules: [(phrase: String, asset: String)] = [
        ("chinese evergreen", "species-aglaonema"),
        ("bunny ear cactus", "species-bunny-ear-cactus"),
        ("string of pearls", "species-string-of-pearls"),
        ("passion flower", "species-passion-flower"),
        ("rose miniature", "species-rose-bush"),
        ("chrysanthemum", "species-chrysanthemum"),
        ("aglaonema red", "species-aglaonema-red"),
        ("dieffenbachia", "species-dieffenbachia"),
        ("succulent mix", "species-succulent"),
        ("morning glory", "species-morning-glory"),
        ("bougainvillea", "species-bougainvillea"),
        ("rubber plant", "species-rubber-plant"),
        ("spider plant", "species-spider-plant"),
        ("chlorophytum", "species-spider-plant"),
        ("croton petra", "species-croton-petra"),
        ("zebra cactus", "species-haworthia"),
        ("bunny cactus", "species-bunny-ear-cactus"),
        ("philodendron", "species-heartleaf-philodendron"),
        ("tradescantia", "species-tradescantia"),
        ("snake plant", "species-snake-plant"),
        ("sansevieria", "species-snake-plant"),
        ("rubber tree", "species-rubber-plant"),
        ("money plant", "species-money-plant"),
        ("english ivy", "species-english-ivy"),
        ("ivy english", "species-english-ivy"),
        ("pomegranate", "species-pomegranate"),
        ("periwinkle", "species-periwinkle"),
        ("peace lily", "species-peace-lily"),
        ("peppermint", "species-mint"),
        ("lemon balm", "species-mint"),
        ("lemongrass", "species-lemongrass"),
        ("citronella", "species-lemongrass"),
        ("curry leaf", "species-curry-leaf"),
        ("jade plant", "species-jade-plant"),
        ("succulents", "species-succulent"),
        ("chamomile", "species-chamomile"),
        ("sunflower", "species-sunflower"),
        ("aglaonema", "species-aglaonema"),
        ("dumb cane", "species-dieffenbachia"),
        ("spearmint", "species-mint"),
        ("coriander", "species-coriander"),
        ("echeveria", "species-echeveria"),
        ("haworthia", "species-haworthia"),
        ("kalanchoe", "species-kalanchoe"),
        ("succulent", "species-succulent"),
        ("heartleaf", "species-heartleaf-philodendron"),
        ("hibiscus", "species-hibiscus"),
        ("marigold", "species-marigold"),
        ("primrose", "species-primrose"),
        ("monstera", "species-monstera"),
        ("zz plant", "species-zz-plant"),
        ("rosemary", "species-rosemary"),
        ("gardenia", "species-gardenia"),
        ("jasmine", "species-jasmine"),
        ("petunia", "species-petunia"),
        ("parsley", "species-coriander"),
        ("duranta", "species-duranta"),
        ("croton", "species-croton"),
        ("fennel", "species-dill"),
        ("cactus", "species-cactus"),
        ("pothos", "species-money-plant"),
        ("mogra", "species-jasmine"),
        ("vinca", "species-periwinkle"),
        ("basil", "species-basil"),
        ("thyme", "species-thyme"),
        ("tulsi", "species-tulsi"),
        ("sedum", "species-sedum"),
        ("ixora", "species-ixora"),
        ("lemon", "species-lemon-tree"),
        ("rose", "species-rose"),
        ("mint", "species-mint"),
        ("dill", "species-dill"),
        ("sage", "species-sage"),
        ("aloe", "species-aloe-vera")
    ]

    /// Names that contain one of the phrases above but are a different plant.
    private static let excluded: [String] = [
        "chinese money plant",
        "night jasmine",
        "christmas cactus",
        "hibiscus tea",
        "zz raven",
        "lemon verbena",
        "maranta lemon lime",
        "philodendron selloum",
        "philodendron pink princess"
    ]

    /// Catalogue entries whose names don't say the species.
    private static let byCatalogID: [String: String] = [
        "snake": "species-snake-plant",
        "tulsi": "species-tulsi",
        "aloe": "species-aloe-vera",
        "money": "species-money-plant",
        "lily": "species-peace-lily",
        "philodendron": "species-heartleaf-philodendron"
    ]

    /// The species illustration for this plant, or nil when none of the supplied images is this species.
    static func asset(forName name: String, catalogID: String = "") -> String? {
        let words = " " + normalized(name) + " "
        if excluded.contains(where: { words.contains(" \($0) ") }) {
            return nil
        }
        if let rule = rules.first(where: { words.contains(" \($0.phrase) ") }) {
            return rule.asset
        }
        return byCatalogID[catalogID]
    }

    /// Lower case, letters and digits only, without the "dwarf" variant marker.
    static func normalized(_ name: String) -> String {
        let letters = name.lowercased().map { $0.isLetter || $0.isNumber ? $0 : " " }
        return String(letters)
            .split(separator: " ")
            .filter { $0 != "dwarf" }
            .joined(separator: " ")
    }
}

extension GardenPlant {
    /// The neutral leafy plant shown for species that have no image of their own, so every plant is
    /// drawn in the same style. It is the heartleaf philodendron drawing from the same sheet.
    static let fallbackSpeciesArt = "species-heartleaf-philodendron"

    /// The one illustration used for this plant everywhere it appears: garden beds, pots, the clinic,
    /// Home cards and tasks, and the plant's detail sheet.
    ///
    /// It is the plant's species illustration when one of the supplied images is this species, and the
    /// neutral leafy plant otherwise. The older illustrations are no longer used for saved plants.
    var gardenArtName: String {
        GardenSpeciesArt.asset(forName: name, catalogID: catalogID) ?? Self.fallbackSpeciesArt
    }

    /// True when one of the supplied images is this plant's own species.
    var usesSpeciesArt: Bool {
        GardenSpeciesArt.asset(forName: name, catalogID: catalogID) != nil
    }

    /// The species illustrations have a single, healthy look, so a plant that needs care is shown a
    /// little faded and warmer, alongside the existing droop and amber glow.
    var showsFadedSpeciesArt: Bool {
        health == .needsCare
    }
}

extension View {
    /// Fades a species illustration for a plant that needs care. Does nothing otherwise.
    func gardenSpeciesFade(_ isFaded: Bool) -> some View {
        self
            .saturation(isFaded ? 0.6 : 1)
            .colorMultiply(isFaded ? Color(red: 0.97, green: 0.92, blue: 0.8) : .white)
    }
}
