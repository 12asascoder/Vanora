import Foundation
import os

enum PlantPotLog {
    static let network = Logger(subsystem: "PlantPot", category: "network")
    static let location = Logger(subsystem: "PlantPot", category: "location")
    static let weather = Logger(subsystem: "PlantPot", category: "weather")
}
