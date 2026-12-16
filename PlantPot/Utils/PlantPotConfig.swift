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
}
