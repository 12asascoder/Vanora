import Foundation

/// Names and explanations for disease labels from Core ML, symptom chips and notes.
enum DiseaseDetectionLibrary {
    static func displayName(from rawLabel: String) -> String? {
        DiseaseGuide.match(rawLabel)?.name
    }

    static func explanation(for rawLabel: String) -> String? {
        guard let guide = DiseaseGuide.match(rawLabel) else { return nil }
        if guide.isHealthy {
            return "No disease stood out on this photo."
        }
        return "\(guide.sign) Cause: \(guide.cause)."
    }

    static func isHealthy(_ rawLabel: String) -> Bool {
        DiseaseGuide.normalized(rawLabel).hasSuffix("healthy") || DiseaseGuide.match(rawLabel)?.isHealthy == true
    }
}
