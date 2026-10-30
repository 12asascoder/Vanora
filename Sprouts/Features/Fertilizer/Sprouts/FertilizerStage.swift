import Foundation

struct FertilizerStage: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let timing: String
}

enum BananaFertilizerStages {
    static let all: [FertilizerStage] = [
        FertilizerStage(
            id: 1,
            title: "Chop Banana Peels",
            detail: "Cut the peels into small pieces.",
            timing: "Stage 1 • Preparation"
        ),
        FertilizerStage(
            id: 2,
            title: "Soak in Water",
            detail: "Keep the peels submerged in a covered container.",
            timing: "Soaking period • Follow your recipe"
        ),
        FertilizerStage(
            id: 3,
            title: "Strain the Liquid",
            detail: "Separate the liquid from the peel pieces.",
            timing: "After soaking"
        ),
        FertilizerStage(
            id: 4,
            title: "Dilute & Feed Plant",
            detail: "Dilute appropriately before applying to soil.",
            timing: "Final stage • Before use"
        )
    ]
}
