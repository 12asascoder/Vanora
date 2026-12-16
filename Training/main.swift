// Trains the app's Core ML models with Create ML, on this Mac.
//
//   xcrun swiftc -O Training/main.swift PlantPot/Features/Plants/HomePlant.swift \
//       "PlantPot/Features/Plants/HomePlants+Seed.swift" -o .build/train-models && .build/train-models
//
// Plants: one class per seeded `HomePlant`, labelled with its common name. Images come from the
//   plant's reference photo in Assets.xcassets/PlantPhotos plus anything in Training/Data/Plants/<common name>/.
// Diseases: one class per folder in Training/Data/Diseases/<disease name>/ (name it as in DiseaseGuide).
//   Skipped while that folder has fewer than two classes; the bundled 38-class model stays.
import CreateML
import Foundation

let fileManager = FileManager.default
let root = URL(fileURLWithPath: fileManager.currentDirectoryPath)
let photosDir = root.appending(path: "PlantPot/Assets.xcassets/PlantPhotos")
let extraPlants = root.appending(path: "Training/Data/Plants")
let diseasesDir = root.appending(path: "Training/Data/Diseases")
let modelsDir = root.appending(path: "PlantPot/Resources/Models")
let imageTypes: Set<String> = ["jpg", "jpeg", "png", "heic"]

guard fileManager.fileExists(atPath: photosDir.path) else {
    fatalError("Run from the repository root (no PlantPot/Assets.xcassets/PlantPhotos here).")
}

func images(in folder: URL) -> [URL] {
    let items = (try? fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    return items.filter { imageTypes.contains($0.pathExtension.lowercased()) }
}

/// Labelled images → `[label: [file]]`, the shape Create ML takes.
var plantImages: [String: [URL]] = [:]
let photoUse = Dictionary(grouping: HomePlant.all.compactMap(\.photo), by: { $0 }).mapValues(\.count)
for plant in HomePlant.all {
    var files = images(in: extraPlants.appending(path: plant.name))
    // A photo shared by several plants (genus-level) would teach the model nothing, so skip it.
    if let photo = plant.photo, photoUse[photo] == 1 {
        files += images(in: photosDir.appending(path: "\(photo).imageset"))
    }
    if files.isEmpty == false {
        plantImages[plant.name] = files
    }
}
let missing = HomePlant.all.filter { plantImages[$0.name] == nil }.map(\.name)
if missing.isEmpty == false {
    print("No photos yet for \(missing.count) plants: \(missing.joined(separator: ", "))")
}

func train(_ data: [String: [URL]], name: String, summary: String) throws {
    let perClass = data.values.map(\.count)
    print("Training \(name): \(data.count) classes, \(perClass.reduce(0, +)) images")
    // Few photos per class: lean on augmentation and skip the validation split.
    let parameters = MLImageClassifier.ModelParameters(
        validation: perClass.min() ?? 0 >= 5 ? .split(strategy: .automatic) : .none,
        maxIterations: 100,
        augmentation: [.crop, .rotation, .blur, .exposure, .flip, .noise]
    )
    let classifier = try MLImageClassifier(trainingData: .filesByLabel(data), parameters: parameters)
    let accuracy = (1 - classifier.trainingMetrics.classificationError) * 100
    print("  training accuracy \(String(format: "%.1f", accuracy))%")
    if classifier.validationMetrics.isValid {
        print("  validation accuracy \(String(format: "%.1f", (1 - classifier.validationMetrics.classificationError) * 100))%")
    }
    let output = modelsDir.appending(path: "\(name).mlmodel")
    try classifier.write(to: output, metadata: MLModelMetadata(author: "Plant Pot", shortDescription: summary, version: "1.0"))
    print("  wrote \(output.path)")
}

/// `train-models plants` or `train-models diseases` builds one model; no argument builds both.
let only = CommandLine.arguments.dropFirst().first
if only != "diseases" {
    try train(plantImages, name: "HomePlantClassifier", summary: "Names a home plant by its common name.")
}

let diseaseFolders = ((try? fileManager.contentsOfDirectory(at: diseasesDir, includingPropertiesForKeys: nil)) ?? [])
    .filter(\.hasDirectoryPath)
let minimumDiseasePhotos = 15
var diseaseImages: [String: [URL]] = [:]
for folder in diseaseFolders {
    let files = images(in: folder)
    // Too few photos trains a class that fires at random; the app still reaches it through chips and notes.
    if files.count >= minimumDiseasePhotos {
        diseaseImages[folder.lastPathComponent] = files
    } else {
        print("Skipping \(folder.lastPathComponent): \(files.count) photos, needs \(minimumDiseasePhotos)")
    }
}
if only == "plants" {
    // Plants only.
} else if diseaseImages.count >= 2 {
    try train(diseaseImages, name: "PlantDiseaseClassifier", summary: "Names a leaf disease from a photo.")
} else {
    print("Skipping diseases: add photos to Training/Data/Diseases/<disease name>/ (two or more diseases).")
}
