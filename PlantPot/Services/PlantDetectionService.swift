import CoreML
import Foundation
import UIKit
import Vision

struct DetectionResult: Hashable {
    var isPlant: Bool
    var label: String
    var confidence: Float
    var quickCheck: String?
    var diseaseLabel: String?
}

final class PlantDetectionService {
    static let onDeviceSource = "On-device PlantIdentifier"
    static let onDeviceDiseaseSource = "On-device PlantDiseaseClassifier"

    /// Trained by `Training/main.swift`; its labels are `HomePlant` common names.
    private let speciesModel: VNCoreMLModel?
    /// `DiseaseGuide` names such as `Mealybugs` (Create ML, `Training/main.swift`).
    private let diseaseModel: VNCoreMLModel?

    init() {
        speciesModel = Self.loadModel(named: "HomePlantClassifier")
        diseaseModel = Self.loadModel(named: "PlantDiseaseClassifier")
    }

    /// Top seeded plants for a photo, best first. Empty when the photo is not a plant.
    func identify(in image: UIImage, limit: Int = 3) -> [IdentifyHit] {
        guard let cgImage = image.cgImage, Self.isPlantScene(Self.sceneLabels(cgImage)) else {
            return []
        }
        return speciesGuesses(cgImage).prefix(limit).map {
            IdentifyHit(commonName: $0.identifier, confidence: Double($0.confidence), source: Self.onDeviceSource)
        }
    }

    func detect(in image: UIImage) -> DetectionResult {
        guard let cgImage = image.cgImage else {
            return Self.notPlant
        }
        let scene = Self.sceneLabels(cgImage)
        guard Self.isPlantScene(scene) else {
            return Self.notPlant
        }
        let species = speciesGuesses(cgImage).first { $0.confidence >= Self.autoNameConfidence }
            .map { (name: $0.identifier, confidence: $0.confidence) }
            ?? Self.visionSpecies(scene ?? [])
        let disease = classify(cgImage, using: diseaseModel)
        let host = Self.hostName(from: disease?.identifier)
        // Labels are DiseaseGuide names ("Mealybugs"). Older crop models also carry a host
        // ("Tomato___Early_blight"); then the plant model must not name a different plant.
        if let disease, disease.confidence >= Self.cropTrustThreshold,
           species == nil || host == nil || Self.sameHost(species?.name ?? "", host ?? "") {
            let raw = Self.prettyLabel(Self.diseaseName(from: disease.identifier))
            let name = DiseaseDetectionLibrary.displayName(from: raw) ?? raw
            return DetectionResult(
                isPlant: true,
                label: species?.name ?? host.map { HomePlant.named($0)?.name ?? $0 } ?? "",
                confidence: disease.confidence,
                quickCheck: Self.quickCheck(name, confidence: disease.confidence),
                diseaseLabel: name
            )
        }
        if let species {
            return DetectionResult(isPlant: true, label: species.name, confidence: species.confidence)
        }
        // A plant, but nothing can name it reliably: say so rather than guess.
        return DetectionResult(isPlant: true, label: "", confidence: 0)
    }

    /// Seeded common names ranked by the species model.
    private func speciesGuesses(_ cgImage: CGImage) -> [Scored] {
        guard let model = speciesModel else { return [] }
        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .centerCrop
        guard (try? VNImageRequestHandler(cgImage: cgImage).perform([request])) != nil else { return [] }
        return ((request.results as? [VNClassificationObservation]) ?? []).compactMap { obs in
            HomePlant.named(obs.identifier).map { Scored(identifier: $0.name, confidence: obs.confidence) }
        }
    }

    static let notPlant = DetectionResult(isPlant: false, label: "", confidence: 0)
    /// ponytail: 74.5% validation accuracy over 34 classes; raise if users report wrong diagnoses.
    private static let cropTrustThreshold: Float = 0.6
    /// The plant model is overconfident: on held-out photos it is right 78% of the time at 0.99
    /// and 59% at 0.8 (top-3: 61%). Below this the user picks from the top three instead.
    static let autoNameConfidence: Float = 0.99
    private static let sceneThreshold: Float = 0.3

    /// Vision labels that only say "a plant is here".
    private static let genericPlantLabels: Set<String> = [
        "plant", "foliage", "flower", "blossom", "decorative_plant", "flower_arrangement", "bouquet",
        "tree", "shrub", "vegetation", "branch", "garden", "greenhouse", "terrarium", "grass",
        "herb", "evergreen", "vineyard", "orchard", "forest", "jungle"
    ]

    /// Vision labels that name a specific plant.
    private static let plantSpecies: Set<String> = [
        "begonia", "bonsai", "cactus", "carnation", "chrysanthemum", "clover", "cornflower",
        "daffodil", "dahlia", "daisy", "dandelion", "eucalyptus_tree", "ferns", "holly", "ivy",
        "lily", "maple_tree", "marigold", "mistletoe", "moss", "oak_tree", "orchid", "palm_tree",
        "petunia", "poinsettia", "rose", "rosemary", "sequoia", "snapdragon", "sunflower",
        "tulip", "willow", "lemongrass", "mangrove"
    ]

    /// nil when Vision cannot run (e.g. the simulator: "Failed to create espresso context").
    private static func sceneLabels(_ cgImage: CGImage) -> [VNClassificationObservation]? {
        let request = VNClassifyImageRequest()
        guard (try? VNImageRequestHandler(cgImage: cgImage).perform([request])) != nil else {
            return nil
        }
        return (request.results ?? []).sorted { $0.confidence > $1.confidence }
    }

    /// Every photo is gated through Apple's built-in classifier: the bundled crop model has no
    /// "not a plant" class and would name a mug or a face as some crop.
    /// ponytail: fixed Vision label lists; swap in a trained plant/not-plant model if it misfires.
    /// Plant if a plant label is clear, or is Vision's best guess (tight leaf close-ups score low).
    /// A broken classifier (nil) must not reject every photo: let it through to the plant models.
    private static func isPlantScene(_ scene: [VNClassificationObservation]?) -> Bool {
        guard let scene else { return true }
        let isPlantLabel = { (obs: VNClassificationObservation) in
            genericPlantLabels.contains(obs.identifier) || plantSpecies.contains(obs.identifier)
        }
        if let top = scene.first, isPlantLabel(top), top.confidence >= 0.08 {
            return true
        }
        return scene.contains { isPlantLabel($0) && $0.confidence >= sceneThreshold }
    }

    private static func visionSpecies(_ scene: [VNClassificationObservation]) -> (name: String, confidence: Float)? {
        let named = scene.filter { plantSpecies.contains($0.identifier) && $0.confidence >= sceneThreshold }
        guard let top = named.max(by: { $0.confidence < $1.confidence }) else {
            return nil
        }
        let names = ["ferns": "Fern", "palm_tree": "Palm", "oak_tree": "Oak", "maple_tree": "Maple",
                     "eucalyptus_tree": "Eucalyptus"]
        return (names[top.identifier] ?? prettyLabel(top.identifier), min(top.confidence, 1))
    }

    private static func sameHost(_ lhs: String, _ rhs: String) -> Bool {
        let left = lhs.lowercased()
        let right = rhs.lowercased()
        return left.contains(right) || right.contains(left)
    }

    private static func quickCheck(_ name: String, confidence: Float) -> String {
        let percent = Int(min(confidence, 1) * 100)
        if let hint = DiseaseDetectionLibrary.explanation(for: name), hint.isEmpty == false {
            return "Quick check: \(name) (\(percent)%). \(hint)"
        }
        return "Quick check: \(name) (\(percent)%)."
    }
}

// MARK: - Diagnose & helpers (kept in extension to satisfy type_body_length)

extension PlantDetectionService {
    func diagnose(in image: UIImage, plantName: String, notes: String, symptoms: Set<String> = []) -> Diagnosis {
        let result = detect(in: image)
        let plant = preferredPlantName(result.label, fallback: plantName)
        let resolved = plant.isEmpty ? (plantName.isEmpty ? "this plant" : plantName) : plant
        let disease = result.diseaseLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let modelIsSure = result.isPlant && result.diseaseLabel != nil
            && Double(result.confidence) >= Theme.confidenceThreshold
            && (Self.isHealthy(disease) == false || symptoms.isEmpty)
        // Problems the photo model can't see (watering, cold, sun, root rot) come from symptoms and notes.
        if modelIsSure == false, let issue = SymptomDiagnosis.issue(symptoms: symptoms, notes: trimmedNotes) {
            return symptomDiagnosis(issue, plant: resolved, notes: trimmedNotes)
        }
        guard result.isPlant else {
            return Diagnosis(
                plantName: "",
                confidence: 0,
                diseaseName: "No plant found",
                explanation: "We could not find a plant in this photo. Retake it with a leaf filling the frame.",
                steps: [],
                isUnsure: true
            )
        }
        // No trusted disease reading: don't invent one.
        guard result.diseaseLabel != nil, Double(result.confidence) >= Theme.confidenceThreshold else {
            return Diagnosis(
                plantName: resolved,
                confidence: Double(result.confidence),
                diseaseName: "",
                explanation: "We can't check this plant's leaves reliably yet. Try a close photo of one affected leaf.",
                steps: [],
                isUnsure: true
            )
        }
        if Self.isHealthy(disease) || disease.isEmpty {
            return healthyDiagnosis(plant: resolved, notes: trimmedNotes, confidence: result.confidence)
        }
        let issue = disease.isEmpty ? "Leaf issue" : disease
        var explanation = DiseaseDetectionLibrary.explanation(for: issue)
            ?? DiseaseCopy.fallback(for: issue)
        if trimmedNotes.isEmpty == false {
            explanation += " Note from you: \(trimmedNotes)"
        }
        return Diagnosis(
            plantName: resolved,
            confidence: Double(max(result.confidence, 0.85)),
            diseaseName: issue,
            explanation: explanation,
            steps: Self.careSteps(for: issue, explanation: explanation),
            isUnsure: false
        )
    }

    private func symptomDiagnosis(_ issue: String, plant: String, notes: String) -> Diagnosis {
        var explanation = DiseaseDetectionLibrary.explanation(for: issue) ?? DiseaseCopy.fallback(for: issue)
        if notes.isEmpty == false {
            explanation += " Note from you: \(notes)"
        }
        return Diagnosis(
            plantName: plant,
            confidence: 0.75,
            diseaseName: issue,
            explanation: explanation,
            steps: Self.careSteps(for: issue, explanation: explanation),
            isUnsure: false,
            issueNote: "Based on the symptoms you described"
        )
    }

    private func healthyDiagnosis(
        plant: String,
        notes: String,
        confidence: Float
    ) -> Diagnosis {
        let detail = notes.isEmpty
            ? "Leaves look vibrant with no active signs of pests or disease."
            : "Leaves look in good shape. Note from you: \(notes)"
        return Diagnosis(
            plantName: plant,
            confidence: Double(max(confidence, 0.88)),
            diseaseName: "Healthy",
            explanation: detail,
            steps: Self.healthySteps(),
            isUnsure: false
        )
    }

    private func preferredPlantName(_ detected: String, fallback: String) -> String {
        let fromModel = CareGardenPlantMatcher.displayName(from: detected)
        if fromModel != "this plant" { return fromModel }
        let fromDraft = CareGardenPlantMatcher.displayName(from: fallback)
        return fromDraft == "this plant" ? "" : fromDraft
    }

    private func classify(
        _ cgImage: CGImage,
        using model: VNCoreMLModel?
    ) -> Scored? {
        guard let model else { return nil }
        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .centerCrop
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        guard (try? handler.perform([request])) != nil else { return nil }
        return Self.softmax((request.results as? [VNClassificationObservation]) ?? []).first
    }

    struct Scored {
        var identifier: String
        var confidence: Float
    }

    /// The bundled PyTorch model outputs raw logits (e.g. 10.3); Create ML models already output
    /// probabilities. Normalise logits to 0...1 and leave probabilities alone.
    static func softmax(_ observations: [VNClassificationObservation]) -> [Scored] {
        guard let top = observations.map(\.confidence).max() else { return [] }
        let sum = observations.map(\.confidence).reduce(0, +)
        if top <= 1, abs(sum - 1) < 0.01 {
            return observations.map { Scored(identifier: $0.identifier, confidence: $0.confidence) }
                .sorted { $0.confidence > $1.confidence }
        }
        let weights = observations.map { exp($0.confidence - top) }
        let total = weights.reduce(0, +)
        return zip(observations, weights)
            .map { Scored(identifier: $0.identifier, confidence: $1 / total) }
            .sorted { $0.confidence > $1.confidence }
    }

    private static func hostName(from identifier: String?) -> String? {
        guard let identifier, identifier.contains("___") else { return nil }
        let host = identifier.components(separatedBy: "___").first ?? identifier
        let cleaned = prettyLabel(host)
        let banned: Set<String> = ["", "plant", "unknown", "not plant"]
        return banned.contains(cleaned.lowercased()) ? nil : cleaned
    }

    private static func diseaseName(from identifier: String) -> String {
        let parts = identifier.components(separatedBy: "___")
        return parts.count >= 2 ? parts.dropFirst().joined(separator: " ") : identifier
    }

    private static func isHealthy(_ disease: String) -> Bool {
        DiseaseDetectionLibrary.isHealthy(disease)
    }

    private static func prettyLabel(_ raw: String) -> String {
        raw.replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .localizedCapitalized
    }

    static func careSteps(for disease: String, explanation: String) -> [CareStep] {
        let fromLibrary = DiseaseRecoveryLibrary.careSteps(forDiseaseName: disease)
        if fromLibrary.isEmpty == false { return fromLibrary }
        let points = DiseaseCopy.points(for: disease, explanation: explanation)
        return points.enumerated().map { index, point in
            CareStep(
                id: UUID(),
                order: index + 1,
                title: index == 0 ? "Inspect the leaf" : "Adjust care",
                detail: point,
                sourceName: onDeviceDiseaseSource,
                sourceURL: ""
            )
        }
    }

    static func healthySteps() -> [CareStep] {
        let fromLibrary = DiseaseRecoveryLibrary.careSteps(forDiseaseName: "Healthy")
        if fromLibrary.isEmpty == false { return fromLibrary }
        return [
            CareStep(
                id: UUID(),
                order: 1,
                title: "Keep the usual care",
                detail: "Water when the top soil is dry and keep the plant in its usual light.",
                sourceName: onDeviceDiseaseSource,
                sourceURL: ""
            )
        ]
    }

    private static func loadModel(named name: String) -> VNCoreMLModel? {
        if let url = Bundle.main.url(forResource: name, withExtension: "mlmodelc"),
           let model = try? MLModel(contentsOf: url),
           let vnModel = try? VNCoreMLModel(for: model) {
            return vnModel
        }
        if let url = Bundle.main.url(forResource: name, withExtension: "mlpackage"),
           let model = try? MLModel(contentsOf: url),
           let vnModel = try? VNCoreMLModel(for: model) {
            return vnModel
        }
        if let rawURL = Bundle.main.url(forResource: name, withExtension: "mlmodel"),
           let compiledURL = try? MLModel.compileModel(at: rawURL),
           let model = try? MLModel(contentsOf: compiledURL),
           let vnModel = try? VNCoreMLModel(for: model) {
            return vnModel
        }
        return nil
    }
}
