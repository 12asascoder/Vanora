import Observation
import SwiftUI

/// Every timing and spring used by the recovery step screen. Tune the screen here.
enum Motion {
    // Entrance
    static let staggerStep = 0.06
    static let entranceOffset: CGFloat = 14
    static let entrance = Animation.spring(duration: 0.5, bounce: 0.15)
    static let reducedFade = Animation.easeOut(duration: 0.2)
    // Hero loop
    static let swayDegrees = 2.0
    static let swayPeriod = 4.0
    static let snipHold = 4.6
    static let snipOpen = 0.15
    static let snipClose = 0.15
    static let bladeRestDegrees = 18.0
    static let spotShrink = 0.45
    static let spotHold = 0.4
    static let spotRegrow = 0.8
    static let snipTail = spotShrink + spotHold + spotRegrow - snipClose
    static let allClean = Animation.spring(duration: 0.5, bounce: 0.25)
    // Checklist and progress
    static let tick = Animation.spring(duration: 0.35, bounce: 0.35)
    static let strike = Animation.easeInOut(duration: 0.25)
    static let progress = Animation.spring(duration: 0.45, bounce: 0.1)
    // Buttons
    static let press = Animation.spring(duration: 0.25, bounce: 0.3)
    static let pressScale = 0.97
    static let pulseScale = 1.04
    static let fade = Animation.easeInOut(duration: 0.2)
    static let advanceDelay = 0.55
    // Avoid rows
    static let shakeDistance = 2.0
    static let shakeStep = 0.05
    static let shakeDelay = 0.5
}

/// Palette for the recovery step screen. Each colour has a light and a dark value.
enum RecoveryPalette {
    static let background = Color(light: 0xF6F0E3, dark: 0x1C1A16)
    static let card = Color(light: 0xFFFFFF, dark: 0x2A2722)
    static let primary = Color(light: 0x3A5A2E, dark: 0x6F9A5A)
    static let primaryLight = Color(light: 0xE3ECD6, dark: 0x2F3A27)
    static let danger = Color(light: 0xB5483A, dark: 0xD9735F)
    static let text = Color(light: 0x2B2218, dark: 0xF2EBDD)
    static let secondary = Color(light: 0x6B5B4B, dark: 0xB5A998)
    static let divider = Color(light: 0xF0E6D2, dark: 0x3A362F)
    static let ring = Color(light: 0xC4B9A5, dark: 0x6B6254)
    static let leaf = Color(light: 0x4E7A3C, dark: 0x6A9A55)
    static let spot = Color(light: 0x9B4A33, dark: 0xB86A52)
    static let sparkle = Color(light: 0xD9A93A, dark: 0xE8BE5A)
}

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Checked rows, finishing state and entrance flags for one recovery step.
@Observable
final class StepViewModel {
    let dos: [String]
    let donts: [String]
    private(set) var checked: Set<Int>
    var isFinishing = false
    var hasAppeared = false
    var shakeReady = false

    init(dos: [String], donts: [String], isDone: Bool) {
        self.dos = dos
        self.donts = donts
        checked = isDone ? Set(dos.indices) : []
    }

    var allChecked: Bool {
        dos.isEmpty == false && checked.count == dos.count
    }

    /// 0...1 share of the current step's progress segment.
    var progress: Double {
        if isFinishing {
            return 1
        }
        return dos.isEmpty ? 0 : Double(checked.count) / Double(dos.count)
    }

    func isChecked(_ index: Int) -> Bool {
        checked.contains(index)
    }

    func toggle(_ index: Int) {
        if checked.contains(index) {
            checked.remove(index)
        } else {
            checked.insert(index)
        }
    }

    func finish() {
        isFinishing = true
    }
}
