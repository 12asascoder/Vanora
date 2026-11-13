import SwiftUI

enum PlantPotTheme {
    // Aligned to Plant Pot cream + forest (no legacy lime screens).
    static let background = Color(hex: 0xFDF8E1)
    static let backgroundDeep = Color(hex: 0xF5EFD0)
    static let primary = Color(hex: 0x2D5A27)
    static let primaryDark = Color(hex: 0x1F4A1C)
    static let primarySoft = Color(hex: 0xE8F0DC)
    static let card = Color.white
    static let cardCream = Color(hex: 0xF7F4E4)
    static let textPrimary = Color(hex: 0x3B2F24)
    static let textSecondary = Color(hex: 0x6B5E50)
    static let textTertiary = Color(hex: 0x8A7E70)
    static let stroke = Color(hex: 0x2D5A27)
    static let strokeMuted = Color(hex: 0xE5DFD0)
    static let chipSelected = Color(hex: 0x2D5A27)
    static let chipUnselected = Color.white
    static let healthy = Color(hex: 0x2D5A27)
    static let healthySoft = Color(hex: 0xE8F0DC)
    static let attention = Color(hex: 0x2D5A27)
    static let attentionSoft = Color(hex: 0x2D5A27)
    static let danger = Color(hex: 0xC45C4A)
    static let severityAlert = Color(hex: 0xD9784A)
    static let link = Color(hex: 0x2F6FED)
    static let tabBarFill = Color(hex: 0xF7F4E4)
    static let tabSelectedFill = Color(hex: 0xE8F0DC)
    static let plusButton = Color(hex: 0x2D5A27)
    static let tabIdle = Color(hex: 0x3B2F24)
    static let leafBadge = Color(hex: 0x9DC183)
    static let dailyCare = Color(hex: 0xEFE9D2)
    static let uploadWash = Color(hex: 0xF5EFD0)
    static let overlay = Color.black.opacity(0.35)
    static let fieldFill = Color.white
    static let success = Color(hex: 0x2D5A27)
    static let ringTrack = Color(hex: 0xE8F0DC)
    static let tipFill = Color(hex: 0xF5EFD0)
    static let mascotRing = Color(hex: 0xF7F4E4)
    static let spaceCard = Color(hex: 0xF5EFD0)
    static let tagFill = Color(hex: 0xEFE9D2)
    static let featureIconFill = Color(hex: 0xE8F0DC)
    static let locationRing = Color(hex: 0xE8F0DC)

    enum Radius {
        static let card: CGFloat = 24
        static let button: CGFloat = 28
        static let chip: CGFloat = 18
        static let search: CGFloat = 22
        static let row: CGFloat = 28
        static let small: CGFloat = 14
        static let sheet: CGFloat = 32
        static let circle: CGFloat = 100
        static let tabBar: CGFloat = 34
        static let photo: CGFloat = 20
    }

    enum Space {
        static let tiny: CGFloat = 4
        static let small: CGFloat = 8
        static let compact: CGFloat = 12
        static let medium: CGFloat = 16
        static let large: CGFloat = 20
        static let wide: CGFloat = 24
        static let huge: CGFloat = 32
        static let screen: CGFloat = 20
        static let bottomBar: CGFloat = 24
        static let dock: CGFloat = 22
    }

    enum Size {
        static let backButton: CGFloat = 40
        static let thumb: CGFloat = 48
        static let plantThumb: CGFloat = 56
        static let plusButton: CGFloat = 56
        static let tabIcon: CGFloat = 22
        static let mascot: CGFloat = 120
        static let featureIcon: CGFloat = 88
    }

    static var fontScale: CGFloat = 1.0
    static let fontScaleMin: CGFloat = 0.85
    static let fontScaleMax: CGFloat = 1.3
    static let fontScaleStep: CGFloat = 0.15

    static func scaled(_ size: CGFloat) -> CGFloat {
        (size * fontScale).rounded()
    }

    enum Typeface {
        static func display() -> Font {
            .system(size: PlantPotTheme.scaled(28), weight: .bold, design: .rounded)
        }

        static func title() -> Font {
            .system(size: PlantPotTheme.scaled(24), weight: .bold, design: .rounded)
        }

        static func titleSmall() -> Font {
            .system(size: PlantPotTheme.scaled(20), weight: .bold, design: .rounded)
        }

        static func heading() -> Font {
            .system(size: PlantPotTheme.scaled(17), weight: .semibold, design: .rounded)
        }

        static func body() -> Font {
            .system(size: PlantPotTheme.scaled(15), weight: .regular, design: .rounded)
        }

        static func bodyBold() -> Font {
            .system(size: PlantPotTheme.scaled(15), weight: .semibold, design: .rounded)
        }

        static func caption() -> Font {
            .system(size: PlantPotTheme.scaled(13), weight: .regular, design: .rounded)
        }

        static func captionBold() -> Font {
            .system(size: PlantPotTheme.scaled(12), weight: .semibold, design: .rounded)
        }

        static func chip() -> Font {
            .system(size: PlantPotTheme.scaled(12), weight: .semibold, design: .rounded)
        }

        static func button() -> Font {
            .system(size: PlantPotTheme.scaled(16), weight: .semibold, design: .rounded)
        }

        static func micro() -> Font {
            .system(size: PlantPotTheme.scaled(11), weight: .medium, design: .rounded)
        }
    }
}
