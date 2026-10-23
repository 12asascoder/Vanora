import Foundation

enum DiseaseCopy {
    /// At most two short bullets for the diagnosis card.
    static func points(for diseaseName: String, explanation: String = "") -> [String] {
        let key = normalized(diseaseName)
        if let known = shortPoints[key] {
            return Array(known.prefix(2))
        }
        for (needle, points) in shortPoints where key.contains(needle) || needle.contains(key) {
            return Array(points.prefix(2))
        }
        let trimmed = explanation.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty == false, trimmed.hasPrefix("The care steps below") == false {
            return Array(sentences(from: trimmed).prefix(2))
        }
        return fallbackPoints(for: diseaseName)
    }

    static func fallback(for diseaseName: String) -> String {
        points(for: diseaseName).joined(separator: " ")
    }

    private static func fallbackPoints(for diseaseName: String) -> [String] {
        let name = diseaseName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            return ["No short description is available yet."]
        }
        return [
            "\(name) can spot or weaken leaves.",
            "Wet or humid weather often makes it worse."
        ]
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "(", with: " ")
            .replacingOccurrences(of: ")", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    private static func sentences(from text: String) -> [String] {
        text
            .components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
            .map { sentence in
                sentence.count <= 90 ? sentence + "." : String(sentence.prefix(87)) + "…"
            }
    }

    private static let shortPoints: [String: [String]] = [
        "leaf blight isariopsis leaf spot": [
            "Fungal leaf spots that can merge and yellow the leaf.",
            "Spreads fast in warm, wet weather."
        ],
        "early blight": [
            "Target-like brown spots on older leaves.",
            "Spreads upward in warm, wet weather."
        ],
        "late blight": [
            "Greasy gray-green patches that can collapse leaves fast.",
            "Thrives in cool, wet weather."
        ],
        "black rot": [
            "Brown leaf spots; fruit can mummify.",
            "Wet spring weather drives infection."
        ],
        "esca black measles": [
            "Tiger-stripe leaf scorch from trunk fungi.",
            "Chronic wood disease, not a simple leaf spot."
        ],
        "powdery mildew": [
            "White powdery coating on leaves and shoots.",
            "Likes mild, humid air even without rain."
        ],
        "apple scab": [
            "Olive-green to brown spots on leaves and fruit.",
            "Common in cool, wet springs."
        ],
        "cedar apple rust": [
            "Bright yellow-orange spots on apple leaves.",
            "Needs nearby juniper or cedar to spread."
        ],
        "bacterial spot": [
            "Small dark leaf and fruit spots with yellow halos.",
            "Splash and warm wet weather spread it."
        ],
        "leaf mold": [
            "Yellow patches on top; mold under the leaf.",
            "Worse in humid, tight plantings."
        ],
        "septoria leaf spot": [
            "Many small round spots on tomato leaves.",
            "Usually starts on lower leaves and moves up."
        ],
        "spider mites two spotted spider mite": [
            "Fine speckles and bronzing from tiny mites.",
            "Worse in hot, dry conditions."
        ],
        "target spot": [
            "Brown lesions with ringed centers.",
            "Can defoliate plants in warm wet weather."
        ],
        "tomato yellow leaf curl virus": [
            "New leaves curl up, yellow, and stay small.",
            "Spread by whiteflies; no spray cure."
        ],
        "tomato mosaic virus": [
            "Mottled, distorted leaves.",
            "Spreads on hands, tools, and transplants."
        ],
        "cercospora leaf spot gray leaf spot": [
            "Gray or tan lesions often limited by veins.",
            "Warm humidity and leaf wetness favor it."
        ],
        "common rust": [
            "Orange powdery pustules on leaves.",
            "Spores travel on wind in cool, dewy weather."
        ],
        "northern leaf blight": [
            "Long cigar-shaped gray-tan leaf lesions.",
            "Cool wet weather and residue drive outbreaks."
        ],
        "leaf scorch": [
            "Browning along leaf edges and tips.",
            "Can be disease, drought, or root stress."
        ],
        "haunglongbing citrus greening": [
            "Uneven yellow leaves and declining shoots.",
            "Spread by psyllids; trees slowly decline."
        ]
    ]
}
