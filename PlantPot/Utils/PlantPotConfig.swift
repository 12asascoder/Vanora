import Foundation
import os

enum PlantPotConfig {
    static let requestTimeoutSeconds: TimeInterval = 15
    static let resourceTimeoutSeconds: TimeInterval = 30
    static let retryCount = 2
    static let weatherTimeoutSeconds: TimeInterval = 8
    static let weatherCacheSeconds: TimeInterval = 30 * 60
    static let weatherMoveMeters: Double = 1_000
    static let networkDebounceSeconds: TimeInterval = 1
    static let healthTimeoutSeconds: TimeInterval = 30
    static let weatherCacheKey = "plantpot.weather.cache"
    static let todayCacheKey = "plantpot.today.cache"

    static var apiBaseURL: URL {
        #if targetEnvironment(simulator)
        return URL(string: "http://127.0.0.1:8000") ?? URL(filePath: "/")
        #else
        let raw = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if let url = URL(string: trimmed), trimmed.isEmpty == false {
            if url.scheme == "https" {
                return url
            }
            if Self.allowsInsecure(url) {
                PlantPotLog.network.warning("API_BASE_URL is http. Use https for Render.")
                return url
            }
            PlantPotLog.network.error("API_BASE_URL must be https. Falling back to local backend.")
        }
        return URL(string: "http://127.0.0.1:8000") ?? URL(filePath: "/")
        #endif
    }

    static var supabaseURL: URL {
        if let raw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
           let url = URL(string: raw) {
            return url
        }
        return URL(string: "https://YOUR_PROJECT.supabase.co") ?? URL(filePath: "/")
    }

    static var supabaseAnonKey: String {
        if let raw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String {
            return raw
        }
        return "YOUR_ANON_KEY"
    }

    private static func allowsInsecure(_ url: URL) -> Bool {
        #if DEBUG
        let host = url.host ?? ""
        // `.local` is the Mac's Bonjour name: stays the same when the Wi-Fi address changes.
        if host == "127.0.0.1" || host == "localhost" || host.hasSuffix(".local") {
            return true
        }
        return host.hasPrefix("10.") || host.hasPrefix("192.168.") || host.hasPrefix("172.")
        #else
        return false
        #endif
    }
}
