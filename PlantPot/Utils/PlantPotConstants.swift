import Foundation

enum PlantPotConstants {
    static let appName = "Plant Pot"
    static let appTagline = "Your little world of growing possibilities"
    static let defaultRecoveryDays = 14
    static let requestTimeoutSeconds: TimeInterval = PlantPotConfig.requestTimeoutSeconds
    static let identifyTimeoutSeconds: TimeInterval = 20
    static let diagnoseTimeoutSeconds: TimeInterval = 12
    static let retryCount = PlantPotConfig.retryCount
    static let plantDetectThreshold: Float = 0.45
    static let lowConfidenceThreshold: Double = 0.4

    static var termsURL: URL {
        url("https://www.apple.com/legal/internet-services/terms/site.html")
    }

    static var privacyURL: URL {
        url("https://www.apple.com/legal/privacy/")
    }

    static var helpURL: URL {
        url("https://support.apple.com/")
    }

    static var apiBaseURL: URL {
        PlantPotConfig.apiBaseURL
    }

    static var supabaseURL: URL {
        PlantPotConfig.supabaseURL
    }

    static var supabaseAnonKey: String {
        PlantPotConfig.supabaseAnonKey
    }

    private static func url(_ raw: String) -> URL {
        if let parsed = URL(string: raw) {
            return parsed
        }
        return URL(filePath: "/")
    }
}
