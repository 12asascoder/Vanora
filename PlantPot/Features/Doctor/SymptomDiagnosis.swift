import Foundation

/// Every symptom chip maps to a disease in `DiseaseGuide`, with its own next steps,
/// so a diagnosis is always available even when the photo model can't read the leaf.
enum SymptomDiagnosis {
    static let chips = [
        "Brown spots", "Yellow leaves", "Wilting", "Holes", "White powder", "Curling",
        "Sticky leaves", "White cotton", "Webbing", "Small flies", "Mushy stem",
        "Brown tips", "Leaf drop", "Leggy growth", "Stunted growth", "Mottled leaves", "Slime or ooze"
    ]

    /// Words each chip looks for in a disease's name, aliases and signs when ranking suggestions.
    private static let terms: [String: [String]] = [
        "Brown spots": ["brown", "spot"], "Yellow leaves": ["yellow"], "Wilting": ["wilt", "limp", "droop"],
        "Holes": ["hole", "chew", "ragged"], "White powder": ["powder", "white"], "Curling": ["curl", "roll"],
        "Sticky leaves": ["sticky", "honeydew"], "White cotton": ["cotton", "white"],
        "Webbing": ["web", "stipple"], "Small flies": ["gnat", "flies"], "Mushy stem": ["mushy", "soft", "rot"],
        "Brown tips": ["tip", "crisp"], "Leaf drop": ["drop", "fall"], "Leggy growth": ["leggy", "stretch", "thin"],
        "Stunted growth": ["stunt", "slow"], "Mottled leaves": ["mottle", "mosaic", "ring"],
        "Slime or ooze": ["slime", "slimy", "ooze", "smell"]
    ]

    /// Most specific first: when several chips are picked, the first match wins.
    private struct Row {
        let chip: String
        let keywords: [String]
        let issue: String
    }

    private static let table: [Row] = [
        Row(chip: "Mushy stem", keywords: [], issue: "Root rot"),
        Row(chip: "Slime or ooze", keywords: ["slime", "ooze"], issue: "Bacterial soft rot"),
        Row(chip: "Mottled leaves", keywords: ["mottle", "mosaic"], issue: "Mosaic virus"),
        Row(chip: "Leaf drop", keywords: ["drop", "falling"], issue: "Sudden leaf drop"),
        Row(chip: "Leggy growth", keywords: ["leggy", "stretch"], issue: "Low light"),
        Row(chip: "Stunted growth", keywords: ["stunt", "not growing"], issue: "Root-bound plant"),
        Row(chip: "Brown tips", keywords: ["brown tip", "crispy tip"], issue: "Low humidity"),
        Row(chip: "Webbing", keywords: [], issue: "Spider mites"),
        Row(chip: "White cotton", keywords: [], issue: "Mealybugs"),
        Row(chip: "Small flies", keywords: [], issue: "Fungus gnats"),
        Row(chip: "Sticky leaves", keywords: [], issue: "Aphids"),
        Row(chip: "White powder", keywords: ["white powder", "powder", "mildew"], issue: "Powdery mildew"),
        Row(chip: "Holes", keywords: ["hole", "chewed", "bitten", "eaten"], issue: "Caterpillars"),
        Row(chip: "Brown spots", keywords: ["brown spot", "spot", "patch", "blotch"], issue: "Leaf spot"),
        Row(chip: "Curling", keywords: ["curl"], issue: "Aphids"),
        Row(chip: "Yellow leaves", keywords: ["yellow"], issue: "Overwatering stress"),
        Row(chip: "Wilting", keywords: ["wilt", "droop", "limp"], issue: "Underwatering stress")
    ]

    /// Seeded issue for the picked chips, or for words in the typed / spoken note.
    static func issue(symptoms: Set<String>, notes: String) -> String? {
        let text = notes.lowercased()
        return table.first { symptoms.contains($0.chip) }?.issue
            ?? DiseaseGuide.match(text).map(\.name)
            ?? table.first { row in row.keywords.contains { text.contains($0) } }?.issue
    }

    /// Likely causes for the picked chips, best first: the seeded issue, then every other
    /// disease in `DiseaseGuide.all` whose name, aliases or signs mention the chips' words.
    static func suggestions(symptoms: Set<String>, notes: String, limit: Int = 3) -> [DiseaseGuide] {
        guard symptoms.isEmpty == false else { return [] }
        var ranked: [DiseaseGuide] = []
        if let first = issue(symptoms: symptoms, notes: notes), let guide = DiseaseGuide.match(first) {
            ranked.append(guide)
        }
        let words = symptoms.flatMap { terms[$0] ?? [] }
        let scored = DiseaseGuide.all.filter { $0.isHealthy == false }.map { guide -> (DiseaseGuide, Int) in
            let text = ([guide.name, guide.sign] + guide.aliases).joined(separator: " ").lowercased()
            return (guide, words.filter { text.contains($0) }.count)
        }
        let best = scored.filter { $0.1 > 0 }.sorted { $0.1 > $1.1 }.map(\.0)
        for guide in best where ranked.contains(where: { $0.name == guide.name }) == false {
            ranked.append(guide)
        }
        return Array(ranked.prefix(limit))
    }

    /// "Brown spots, Holes. typed note" — what the user told us, for display and context.
    static func description(symptoms: Set<String>, notes: String) -> String {
        let picked = chips.filter(symptoms.contains).joined(separator: ", ")
        let typed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return [picked, typed].filter { $0.isEmpty == false }.joined(separator: ". ")
    }
}
