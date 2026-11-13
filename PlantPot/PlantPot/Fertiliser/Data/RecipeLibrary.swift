import Foundation

// MARK: - Recipe library

/// The researched recipe dataset, kept apart from the UI. Each part file adds one slice.
enum RecipeLibrary {
    /// Every recipe, in Explore order.
    static let records: [RecipeRecord] = [
        fertiliserPart1,
        fertiliserPart2,
        fertiliserPart3,
        fertiliserPart4,
        fertiliserPart5,
        fertiliserPart6,
        compostPart1,
        compostPart2,
        compostPart3,
        compostPart4,
        compostPart5,
        compostPart6,
        compostPart7,
        vermicompostPart1,
        vermicompostPart2,
        vermicompostPart3,
        vermicompostPart4
    ].flatMap { $0 }

    /// The record with this id, if the library has one.
    static func record(_ id: RecipeRecord.ID) -> RecipeRecord? {
        records.first { $0.id == id }
    }

    /// The cited publication with this id, if there is one.
    static func source(_ id: RecipeSource.ID) -> RecipeSource? {
        sources.first { $0.id == id }
    }
}
