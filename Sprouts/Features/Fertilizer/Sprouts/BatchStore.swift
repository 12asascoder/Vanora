import SwiftUI
import Combine

enum PreparationType: String, Codable {
    case custom
    case recipe
}

struct ActiveBatch: Identifiable, Codable {
    let id: String
    var title: String
    var stage: String
    var progress: Int
    var started: String
    var completedSteps: [Int]
    var totalSteps: Int
    var notes: String
    var ingredientNames: [String]
    var preparationType: PreparationType

    init(
        id: String,
        title: String,
        stage: String = "Stage 1: Preparation",
        progress: Int = 0,
        started: String = "Started Today",
        completedSteps: [Int] = [],
        totalSteps: Int = 1,
        notes: String = "",
        ingredientNames: [String] = [],
        preparationType: PreparationType = .recipe
    ) {
        self.id = id
        self.title = title
        self.stage = stage
        self.progress = progress
        self.started = started
        self.completedSteps = completedSteps
        self.totalSteps = max(totalSteps, 1)
        self.notes = notes
        self.ingredientNames = ingredientNames
        self.preparationType = preparationType
    }
}

// MARK: - Batch Save Details

struct BatchSaveDetails {
    let id: String
    let title: String
    let ingredientNames: [String]
    let completedSteps: Set<Int>
    let totalSteps: Int
    let notes: String
    let preparationType: PreparationType
}

// MARK: - Batch Store

@MainActor
final class BatchStore: ObservableObject {
    @Published var shouldReturnHome = false
    @Published private(set) var batches: [ActiveBatch] = []

    private let storageKey = "sprouts.activeBatches"

    init() {
        // Start every new app session without previous preparations.
        UserDefaults.standard.removeObject(forKey: storageKey)
        batches = []
    }

    // MARK: - Find Batch

    func batch(withID id: String) -> ActiveBatch? {
        batches.first { $0.id == id }
    }

    // MARK: - Save or Update Batch

    func saveBatch(_ details: BatchSaveDetails) {
        let safeTotal = max(details.totalSteps, 1)
        let safeSteps = details.completedSteps
            .filter { (0..<safeTotal).contains($0) }
            .sorted()

        let percentage = Int(
            (
                Double(safeSteps.count)
                    / Double(safeTotal) * 100
            ).rounded()
        )

        // Completed preparations should not remain in Active Batches.
        if percentage >= 100 {
            batches.removeAll { $0.id == details.id }
            persistBatches()
            return
        }

        let stage = "Stage 1: Preparation"

        if let index = batches.firstIndex(
            where: { $0.id == details.id }
        ) {
            batches[index].title = details.title
            batches[index].stage = stage
            batches[index].progress = percentage
            batches[index].completedSteps = safeSteps
            batches[index].totalSteps = safeTotal
            batches[index].notes = details.notes
            batches[index].ingredientNames = details.ingredientNames
            batches[index].preparationType = details.preparationType
        } else {
            batches.append(
                ActiveBatch(
                    id: details.id,
                    title: details.title,
                    stage: stage,
                    progress: percentage,
                    completedSteps: safeSteps,
                    totalSteps: safeTotal,
                    notes: details.notes,
                    ingredientNames: details.ingredientNames,
                    preparationType: details.preparationType
                )
            )
        }

        persistBatches()
    }

    // MARK: - Remove Batch

    func removeBatch(withID id: String) {
        batches.removeAll { $0.id == id }
        persistBatches()
    }

    // MARK: - Persistence

    private func persistBatches() {
        guard let data = try? JSONEncoder().encode(batches) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
