import SwiftUI

// MARK: - Motion tokens

/// Shared springs and the display-synced scene clock.
///
/// Scene motion uses `TimelineView` locked to the refresh rate (60 / 120 Hz) so plant sway,
/// rain and weather reads as continuous. UI chrome uses the system snappy / smooth curves.
enum GardenAnim {
    /// Display-linked clock. `nil` interval = every frame the panel can present.
    static func sceneClock(paused: Bool) -> AnimationTimelineSchedule {
        .animation(minimumInterval: nil, paused: paused)
    }

    /// Seconds-of-day clock value used by `GardenMotion` loops.
    static func sceneTime(from date: Date, paused: Bool) -> Double {
        guard !paused else {
            return 0
        }
        return date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
    }

    // MARK: UI

    /// Buttons, chips, selection — low latency.
    static let snappy = Animation.snappy(duration: 0.32, extraBounce: 0.04)

    /// Sheets, cards, mode switches.
    static let soft = Animation.smooth(duration: 0.42)

    /// Plant grow-in, stepping inside.
    static let lush = Animation.bouncy(duration: 0.55, extraBounce: 0.08)

    /// Weather mood crossfade across the outdoor scene.
    static let weather = Animation.smooth(duration: 0.9)

    /// House enter / exit camera move.
    static let door = Animation.smooth(duration: 0.48)

    /// Finger-down feedback on press styles.
    static let press = Animation.interactiveSpring(response: 0.2, dampingFraction: 0.72)
}

// MARK: - Scene phase pause

private struct GardenSceneActiveKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// When false, garden `TimelineView`s freeze (background / covered).
    var gardenSceneActive: Bool {
        get { self[GardenSceneActiveKey.self] }
        set { self[GardenSceneActiveKey.self] = newValue }
    }
}
