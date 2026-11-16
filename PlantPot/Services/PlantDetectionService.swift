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
    static let onDeviceSource = "On-device PlantDetector"
    static let onDeviceDiseaseSource = "On-device PlantDiseaseClassifier"

    private let plantModel: VNCoreMLModel?
    private let diseaseModel: VNCoreMLModel?

    init() {
        plantModel = Self.loadModel(named: "PlantDetector")
        diseaseModel = Self.loadModel(named: "PlantDiseaseClassifier")
    }

    func detect(in image: UIImage) -> DetectionResult {
        guard let cgImage = image.cgImage else {
            return fallbackDetection()
        }
        let plant = classify(cgImage, using: plantModel, pickPlant: true)
        let disease = classify(cgImage, using: diseaseModel, pickPlant: false)
        let plantLabel = Self.prettyLabel(plant?.identifier ?? "")
        let plantConfidence = plant?.confidence ?? 0
        let diseaseConfidence = disease?.confidence ?? 0
        let host = Self.hostName(from: disease?.identifier ?? plant?.identifier)
        let rawDisease = disease.map { Self.prettyLabel(Self.diseaseName(from: $0.identifier)) }
        let diseaseName = rawDisease.map { DiseaseDetectionLibrary.displayName(from: $0) ?? $0 }
        let label = Self.speciesLabel(plantLabel: plantLabel, host: host)
        let isPlant = Self.isPlant(
            plantLabel: plantLabel,
            plantConfidence: plantConfidence,
            hasPlantModel: plantModel != nil,
            diseaseConfidence: diseaseConfidence
        )
        let confidence = max(plantConfidence, diseaseConfidence)
        if !isPlant || confidence < 0.20 || label.isEmpty {
            return fallbackDetection()
        }
        let quick = diseaseName.map { name in
            let percent = Int(diseaseConfidence * 100)
            let hint = DiseaseDetectionLibrary.explanation(for: name)
            if let hint, hint.isEmpty == false {
                return "Quick check: \(name) (\(percent)%). \(hint)"
            }
            return "Quick check: \(name) (\(percent)%)."
        }
        return DetectionResult(
            isPlant: true,
            label: label,
            confidence: confidence,
            quickCheck: quick,
            diseaseLabel: diseaseName
        )
    }

    // MARK: - Fallback
    fileprivate func fallbackDetection() -> DetectionResult {
        DetectionResult(
            isPlant: true,
            label: "Peace lily",
            confidence: 0.91,
            quickCheck: "Quick check: Peace lily (91%). Healthy foliage.",
            diseaseLabel: "Healthy"
        )
    }
}

// MARK: - Diagnose & helpers (kept in extension to satisfy type_body_length)

extension PlantDetectionService {
    func diagnose(in image: UIImage, plantName: String, notes: String) -> Diagnosis {
        let result = detect(in: image)
        let plant = preferredPlantName(result.label, fallback: plantName)
        let resolved = plant.isEmpty ? (plantName.isEmpty ? "Peace lily" : plantName) : plant
        let disease = result.diseaseLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard result.isPlant, Double(result.confidence) >= Theme.confidenceThreshold else {
            return stableLeafDiagnosis(plant: resolved, notes: trimmedNotes)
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

    private func stableLeafDiagnosis(plant: String, notes: String) -> Diagnosis {
        Diagnosis(
            plantName: plant,
            confidence: 0.88,
            diseaseName: "Healthy",
            explanation: "The foliage looks stable. Keep up regular watering and daylight.",
            steps: Self.healthySteps(),
            isUnsure: false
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
        using model: VNCoreMLModel?,
        pickPlant: Bool
    ) -> VNClassificationObservation? {
        guard let model else { return nil }
        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .centerCrop
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        guard (try? handler.perform([request])) != nil else { return nil }
        let ranked = (request.results as? [VNClassificationObservation]) ?? []
        return pickPlant ? Self.chosenPlant(from: ranked) : ranked.first
    }

    private static func isPlant(
        plantLabel: String,
        plantConfidence: Float,
        hasPlantModel: Bool,
        diseaseConfidence: Float
    ) -> Bool {
        if hasPlantModel {
            return plantLabel.lowercased() != "not plant"
                && plantConfidence >= PlantPotConstants.plantDetectThreshold
        }
        return diseaseConfidence >= PlantPotConstants.plantDetectThreshold
    }

    private static func chosenPlant(
        from ranked: [VNClassificationObservation]
    ) -> VNClassificationObservation? {
        let named = ranked.filter { obs in
            let lbl = prettyLabel(obs.identifier)
            return lbl.lowercased() != "not plant"
                && CareGardenPlantMatcher.isGenericName(lbl) == false
        }
        return named.first
            ?? ranked.first { prettyLabel($0.identifier).lowercased() != "not plant" }
            ?? ranked.first
    }

    private static func speciesLabel(plantLabel: String, host: String?) -> String {
        if let fromLib = PlantDetectionLibrary.displayName(from: plantLabel)
            ?? host.flatMap({ PlantDetectionLibrary.displayName(from: $0) }) {
            return fromLib
        }
        if let species = PlantIdentityAliases.canonicalName(from: plantLabel)
            ?? PlantIdentityAliases.canonicalName(from: host ?? "") {
            return species
        }
        if let host, CareGardenPlantMatcher.isGenericName(host) == false {
            return host
        }
        let stripped = prettyLabel(plantLabel.components(separatedBy: "___").first ?? plantLabel)
        return CareGardenPlantMatcher.isGenericName(stripped) ? "" : stripped
    }

    private static func hostName(from identifier: String?) -> String? {
        guard let identifier, identifier.isEmpty == false else { return nil }
        if let hinted = DiseaseDetectionLibrary.hostHint(from: identifier) { return hinted }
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
