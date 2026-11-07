import Foundation

extension PlantKind {
    /// Best-effort map from a catalog / display name onto a garden illustration species.
    static func inferred(from name: String) -> PlantKind {
        let lower = name.lowercased()
        if lower.contains("snake") { return .snakePlant }
        if lower.contains("aloe") { return .aloeVera }
        if lower.contains("fern") { return .fern }
        if lower.contains("lily") { return .peaceLily }
        if lower.contains("tomato") { return .tomato }
        if lower.contains("tulsi") || lower.contains("basil") { return .tulsi }
        if lower.contains("money") || lower.contains("pothos") { return .moneyPlant }
        return .moneyPlant
    }
}
