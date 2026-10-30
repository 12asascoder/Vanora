import Foundation
import os

enum SproutLog {
    static let network = Logger(subsystem: "Sprout", category: "network")
    static let location = Logger(subsystem: "Sprout", category: "location")
    static let weather = Logger(subsystem: "Sprout", category: "weather")
}
