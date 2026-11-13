import Foundation

/// Local, explainable watering suggestion (mirrors backend WateringService coefficients).
struct WateringInsight: Equatable, Sendable {
    var amountMl: Int
    var intervalDays: Double
    var nextDate: Date
    var confidence: Double
    var why: [String]
    var sources: [String]
    var fingerTest: Bool
}

enum WateringInsightEngine {
    static func recommend(
        waterEveryDays: Int,
        isOutdoors: Bool,
        plantSize: String = "medium",
        temperatureC: Double? = nil,
        rainTomorrow: Bool = false
    ) -> WateringInsight {
        var interval = Double(max(1, waterEveryDays))
        var why: [String] = ["Species baseline about every \(waterEveryDays) days."]
        var confidence = 0.5
        let amount = plantSize == "small" ? 120 : plantSize == "large" ? 450 : 250

        if let temperatureC {
            if temperatureC >= 30 {
                interval *= 0.85
                why.append("Warm conditions — water a little sooner.")
                confidence += 0.05
            } else if temperatureC <= 16 {
                interval *= 1.15
                why.append("Cooler conditions — stretch the interval.")
                confidence += 0.05
            }
        } else {
            why.append("No local temperature — using baseline only.")
            confidence -= 0.05
        }

        if isOutdoors, rainTomorrow {
            interval += 1
            why.append("Rain expected — delay watering.")
        }

        why.append("Suggested amount \(amount) ml; confirm with a finger test.")
        let next = Calendar.current.date(byAdding: .day, value: max(1, Int(interval.rounded())), to: .now) ?? .now
        return WateringInsight(
            amountMl: amount,
            intervalDays: (interval * 100).rounded() / 100,
            nextDate: next,
            confidence: min(0.85, max(0.3, confidence)),
            why: why,
            sources: ["plantpot-seed", "open-meteo"],
            fingerTest: true
        )
    }
}
