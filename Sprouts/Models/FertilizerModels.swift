import Foundation
import SwiftData

struct KitchenIngredient: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var unit: String
    var quantity: Int
    var isSelected: Bool
    var isCustom: Bool

    var unitLabel: String {
        unit.capitalized
    }

    var symbol: String {
        let lowered = name.lowercased()
        if lowered.contains("banana") { return "carrot.fill" }
        if lowered.contains("tea") { return "cup.and.saucer.fill" }
        if lowered.contains("egg") { return "oval" }
        if lowered.contains("leaf") { return "leaf.fill" }
        if lowered.contains("vegetable") { return "leaf.fill" }
        if lowered.contains("compost") { return "leaf.circle.fill" }
        return "leaf.fill"
    }
}

struct CatalogFertilizerRecipe: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var summary: String
    var imageName: String
    var highlights: [String]
    var idealFor: [String]
    var duration: String
    var category: String
    var ingredients: [RecipeIngredient]
    var steps: [RecipeStep]

    var tagline: String {
        highlights.first ?? "Homemade feed"
    }
}

struct RecipeIngredient: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var amount: String
}

struct RecipeStep: Identifiable, Hashable, Codable {
    var id: UUID
    var number: Int
    var title: String
    var detail: String
    var symbol: String
    var needs: [String]
    var tip: String?
}

enum BatchStage: String, Codable, Hashable, CaseIterable, Identifiable {
    case collecting
    case fermentation
    case curing
    case ready

    var id: String { rawValue }

    var title: String {
        switch self {
        case .collecting: "Collecting"
        case .fermentation: "Fermentation"
        case .curing: "Curing"
        case .ready: "Ready"
        }
    }
}

struct FertilizerBatch: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var recipeName: String
    var stage: BatchStage
    var progress: Double
    var startedOn: Date
    var notes: String
    var isComplete: Bool
    var currentStep: Int
}

@Model
final class StoredBatch {
    var id: UUID
    var name: String
    var recipeName: String
    var stageRaw: String
    var progress: Double
    var startedOn: Date
    var notes: String
    var isComplete: Bool
    var currentStep: Int = 0

    init(
        id: UUID,
        name: String,
        recipeName: String,
        stageRaw: String,
        progress: Double,
        startedOn: Date,
        notes: String,
        isComplete: Bool,
        currentStep: Int = 0
    ) {
        self.id = id
        self.name = name
        self.recipeName = recipeName
        self.stageRaw = stageRaw
        self.progress = progress
        self.startedOn = startedOn
        self.notes = notes
        self.isComplete = isComplete
        self.currentStep = currentStep
    }
}

@Model
final class StoredIngredient {
    var id: UUID
    var name: String
    var unit: String
    var quantity: Int
    var isSelected: Bool
    var isCustom: Bool

    init(
        id: UUID,
        name: String,
        unit: String,
        quantity: Int,
        isSelected: Bool,
        isCustom: Bool
    ) {
        self.id = id
        self.name = name
        self.unit = unit
        self.quantity = quantity
        self.isSelected = isSelected
        self.isCustom = isCustom
    }
}
