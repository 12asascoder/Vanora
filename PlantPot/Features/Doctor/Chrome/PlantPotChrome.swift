import SwiftUI

/// UI chrome aligned to the Plant Pot mockups (cream surfaces + forest green actions).
/// Garden scenery (Palette / GardenAnimationView) is separate and used only as background art.
///
/// Marked `nonisolated` so PhotosPicker / other `@Sendable` labels can read tokens under
/// `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`.
nonisolated enum PlantPotChrome {
    static let cream = Color(hex: 0xFDF8E1)
    static let card = Color.white
    static let forest = Color(hex: 0x2D5A27)
    static let forestSoft = Color(hex: 0x4A7856)
    static let sage = Color(hex: 0x9DC183)
    static let ink = Color(hex: 0x3B2F24)
    static let muted = Color(hex: 0x6B5E50)
    static let needsCare = Color(hex: 0xD9A93A)
    static let recovering = Color(hex: 0x6FA8C9)
    static let thriving = Color(hex: 0x6BA84F)

    static func title(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func heading(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
}

struct PlantPotPrimaryButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: {
            guard enabled else { return }
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Capsule().fill(enabled ? PlantPotChrome.forest : PlantPotChrome.forest.opacity(0.4)))
        })
        .disabled(enabled == false)
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

struct PlantPotSecondaryButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(PlantPotChrome.heading(15))
                .foregroundColor(PlantPotChrome.forest)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Capsule().fill(PlantPotChrome.card))
                .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
        })
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

// MARK: - Previews
#Preview("Plant Pot chrome") {
    VStack(spacing: 16) {
        PlantPotPrimaryButton(title: "Continue", action: {})
        PlantPotSecondaryButton(title: "Not now", action: {})
    }
    .padding()
    .background(PlantPotChrome.cream)
}
