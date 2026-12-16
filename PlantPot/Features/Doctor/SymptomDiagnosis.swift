import Foundation

/// Every symptom chip maps to a disease in `DiseaseGuide`, with its own next steps,
/// so a diagnosis is always available even when the photo model can't read the leaf.
enum SymptomDiagnosis {
    static let chips = [
        "Brown spots", "Yellow leaves", "Wilting", "Holes", "White powder", "Curling",
        "Sticky leaves", "White cotton", "Webbing", "Small flies", "Mushy stem"
    ]

    /// Most specific first: when several chips are picked, the first match wins.
    private struct Row {
        let chip: String
        let keywords: [String]
        let issue: String
    }

    private static let table: [Row] = [
        Row(chip: "Mushy stem", keywords: [], issue: "Root rot"),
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

    /// "Brown spots, Holes. typed note" — what the user told us, for display and context.
    static func description(symptoms: Set<String>, notes: String) -> String {
        let picked = chips.filter(symptoms.contains).joined(separator: ", ")
        let typed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return [picked, typed].filter { $0.isEmpty == false }.joined(separator: ". ")
    }
}
