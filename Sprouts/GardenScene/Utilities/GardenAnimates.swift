import SwiftUI

/// Request ambient garden scenery motion (splash / Garden / Doctor / Fertiliser).
/// Default `true` for direct `GardenAnimationView` hosts; static screens pass `false`.
private struct GardenAnimatesKey: EnvironmentKey {
    static let defaultValue = true
}

/// When `true`, freeze ambient clocks even if `gardenAnimates` is on (off-tab / background).
private struct GardenAmbientPausedKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var gardenAnimates: Bool {
        get { self[GardenAnimatesKey.self] }
        set { self[GardenAnimatesKey.self] = newValue }
    }

    var gardenAmbientPaused: Bool {
        get { self[GardenAmbientPausedKey.self] }
        set { self[GardenAmbientPausedKey.self] = newValue }
    }
}

enum GardenMotion {
    static func allowed(animates: Bool, paused: Bool, reduceMotion: Bool) -> Bool {
        animates && paused == false && reduceMotion == false
    }
}
