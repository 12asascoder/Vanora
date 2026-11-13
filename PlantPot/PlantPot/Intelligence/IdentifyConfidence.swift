import Foundation

enum IdentifyBand: String, Sendable {
    case high
    case medium
    case low
}

enum IdentifyConfidence {
    static let highThreshold = 0.75
    static let mediumThreshold = 0.45

    static func band(for confidence: Double) -> IdentifyBand {
        if confidence >= highThreshold {
            return .high
        }
        if confidence >= mediumThreshold {
            return .medium
        }
        return .low
    }

    static func shouldAbstain(_ confidence: Double) -> Bool {
        band(for: confidence) == .low
    }

    static func userMessage(band: IdentifyBand, lookalike: Bool) -> String {
        if lookalike {
            return "Possible look-alike. Confirm carefully before saving."
        }
        switch band {
        case .high:
            return "Is this right? You can pick a similar alternative below."
        case .medium:
            return "A few possible matches — compare with the photos and choose one."
        case .low:
            return "Not sure yet. Try a clearer photo or search by name."
        }
    }
}
