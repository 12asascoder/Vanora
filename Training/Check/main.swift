// Self-check for the on-device lookups. Run from the repository root:
//   xcrun swiftc Training/Check/main.swift PlantPot/Features/Doctor/DiseaseGuide.swift "PlantPot/Features/Doctor/DiseaseGuide+PestsAndCare.swift" \
//       PlantPot/Features/Plants/HomePlant.swift "PlantPot/Features/Plants/HomePlants+Seed.swift" \
//       -o .build/check && .build/check PlantPot/Resources/Models/PlantDiseaseClassifier.mlmodel
import CoreML
import Foundation

var failures = 0
func expect(_ condition: Bool, _ message: String) {
    if condition == false {
        failures += 1
        print("FAIL: \(message)")
    }
}

// Every disease-model label names a guide; healthy labels name "Healthy" and nothing else does.
let modelURL = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first
    ?? "PlantPot/Resources/Models/PlantDiseaseClassifier.mlmodel")
let model = try MLModel(contentsOf: MLModel.compileModel(at: modelURL))
let labels = model.modelDescription.classLabels as? [String] ?? []
expect(labels.isEmpty == false, "no labels in \(modelURL.lastPathComponent)")
for label in labels {
    let guide = DiseaseGuide.match(label)
    expect(guide != nil, "no guide for \(label)")
    expect((guide?.isHealthy ?? false) == label.lowercased().hasSuffix("healthy"), "\(label) → \(guide?.name ?? "nil")")
}

// Each guide has its own steps, and the longest phrase wins.
let stepSets = DiseaseGuide.all.map { $0.steps.map(\.title) }
expect(Set(stepSets.map { $0.joined(separator: "|") }).count == stepSets.count, "two guides share the same steps")
expect(DiseaseGuide.match("Tomato___Septoria_leaf_spot")?.name == "Septoria leaf spot", "septoria beats leaf spot")
expect(DiseaseGuide.match("Mealybugs")?.name == "Mealybugs", "mealybugs")

// Plants: common names only, unique, and found by any alias.
let names = HomePlant.all.map { HomePlant.normalized($0.name) }
expect(Set(names).count == names.count, "duplicate plant names")
expect(HomePlant.named("snake plant") != nil, "snake plant seeded")
for plant in HomePlant.all {
    for alias in plant.aliases where HomePlant.named(alias) == nil {
        expect(false, "alias \(alias) of \(plant.name) not found")
    }
}

print(failures == 0 ? "OK: \(labels.count) labels, \(DiseaseGuide.all.count) guides, \(HomePlant.all.count) plants" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
