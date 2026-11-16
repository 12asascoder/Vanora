import Foundation

/// Local, explainable watering suggestion for the daily care cadence.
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
        // Product rule: water every day. Weather only adjusts amount / copy, not the cadence.
        _ = waterEveryDays
        var why: [String] = ["Water every day to keep Home tasks and reminders in sync."]
        var confidence = 0.7
        var amount = plantSize == "small" ? 120 : plantSize == "large" ? 450 : 250

        if let temperatureC {
            if temperatureC >= 30 {
                amount = Int((Double(amount) * 1.15).rounded())
                why.append("Warm day — give a little more water.")
                confidence += 0.05
            } else if temperatureC <= 16 {
                amount = Int((Double(amount) * 0.9).rounded())
                why.append("Cooler day — a lighter drink is fine.")
                confidence += 0.05
            }
        }

        if isOutdoors, rainTomorrow {
            why.append("Rain expected outdoors — still check pots; skip only if soil is wet.")
        }

        why.append("Confirm with a finger test before you pour.")
        let next = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
        return WateringInsight(
            amountMl: amount,
            intervalDays: 1,
            nextDate: next,
            confidence: min(0.85, max(0.3, confidence)),
            why: why,
            sources: ["plantpot-daily", "open-meteo"],
            fingerTest: true
        )
    }
}
