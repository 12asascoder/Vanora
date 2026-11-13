import SwiftUI
import UIKit

// MARK: - Palette

/// Colours used by My Garden. Mirrors the Plant Pot design tokens.
/// `nonisolated` so PhotosPicker / Sendable labels can read tokens under default MainActor isolation.
nonisolated enum GardenPalette {
    static let canvas = Color(gardenHex: 0xFBF3E0)
    static let surface = Color(gardenHex: 0xFFFBF2)
    static let ink = Color(gardenHex: 0x3B2F22)
    static let inkSecondary = Color(gardenHex: 0x6A5741)
    static let woodInk = Color(gardenHex: 0x6E4A2C)
    static let forest = Color(gardenHex: 0x3F6B35)
    static let sageSoft = Color(gardenHex: 0xE3ECD9)
    static let wood = Color(gardenHex: 0xB9814A)
    static let woodLight = Color(gardenHex: 0xD9A86C)
    static let border = Color(gardenHex: 0xB9814A, opacity: 0.28)
    static let borderStrong = Color(gardenHex: 0xB9814A, opacity: 0.55)
    static let shadow = Color(gardenHex: 0x4B3324)
    static let skyTop = Color(gardenHex: 0xFBF1DE)
    static let grass = Color(gardenHex: 0x98BA6C)
    static let sunlight = Color(gardenHex: 0xFFE8A8)
    static let bubble = Color(gardenHex: 0xD8C58A)
    static let thumbTop = Color(gardenHex: 0xF7EEDB)
    static let thumbBottom = Color(gardenHex: 0xEADBBD)
    static let inkTertiary = Color(gardenHex: 0x7A6750)
    static let sunken = Color(gardenHex: 0xF4EAD3)
    static let sunSoft = Color(gardenHex: 0xF7E9BF)
    static let okSoft = Color(gardenHex: 0xE3EFD5)
    static let okInk = Color(gardenHex: 0x2F5A24)
    static let critSoft = Color(gardenHex: 0xF8DDD6)
    static let critInk = Color(gardenHex: 0x8A2F22)
    static let crit = Color(gardenHex: 0xB4473A)
    static let careInk = Color(gardenHex: 0x6E4D0C)
    static let waterSoft = Color(gardenHex: 0xDCEAF2)
    static let water = Color(gardenHex: 0x2F5F7A)
    static let waterInk = Color(gardenHex: 0x1F4458)
}

extension Color {
    /// Creates a colour from a `0xRRGGBB` literal.
    nonisolated init(gardenHex value: UInt32, opacity: Double = 1) {
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

// MARK: - Health colours

extension PlantHealth {
    /// Dot colour.
    var tint: Color {
        switch self {
        case .thriving:
            return Color(gardenHex: 0x5E9A45)
        case .needsCare:
            return Color(gardenHex: 0xD9A93A)
        case .recovering:
            return Color(gardenHex: 0x9CCB6A)
        }
    }

    /// Pill background.
    var softFill: Color {
        switch self {
        case .thriving:
            return Color(gardenHex: 0xE3EFD5)
        case .needsCare:
            return Color(gardenHex: 0xF7E7BF)
        case .recovering:
            return Color(gardenHex: 0xEAF3D9)
        }
    }

    /// Pill text.
    var inkColor: Color {
        switch self {
        case .thriving:
            return Color(gardenHex: 0x2F5A24)
        case .needsCare:
            return Color(gardenHex: 0x6E4D0C)
        case .recovering:
            return Color(gardenHex: 0x44652A)
        }
    }
}

// MARK: - Type

/// Headings use Nunito when it is bundled, otherwise SF Pro Rounded.
enum GardenFont {
    static func rounded(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        let name = nunitoName(for: weight)
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size)
        }
        return .system(size: size, weight: weight, design: .rounded)
    }

    private static func nunitoName(for weight: Font.Weight) -> String {
        switch weight {
        case .black:
            return "Nunito-Black"
        case .heavy:
            return "Nunito-ExtraBold"
        case .bold:
            return "Nunito-Bold"
        default:
            return "Nunito-SemiBold"
        }
    }
}

extension View {
    /// Small uppercase label above a title.
    func gardenEyebrow() -> some View {
        font(.system(size: 12, weight: .semibold))
            .tracking(0.9)
            .textCase(.uppercase)
            .foregroundStyle(GardenPalette.woodInk)
    }

    /// Floating card used for the selection and empty-garden panels.
    func gardenCardSurface(cornerRadius: CGFloat = 24) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(GardenPalette.surface)
                .shadow(color: GardenPalette.shadow.opacity(0.22), radius: 15, y: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(GardenPalette.border, lineWidth: 1)
        )
    }

    /// Places the view so its bottom-centre sits on `point`, without affecting layout.
    func gardenPinned(bottomCenter point: CGPoint) -> some View {
        modifier(GardenPinModifier(point: point, edge: .bottom))
    }

    /// Places the view so its top-centre sits on `point`, without affecting layout.
    func gardenPinned(topCenter point: CGPoint) -> some View {
        modifier(GardenPinModifier(point: point, edge: .top))
    }
}

/// Pins a tag or badge to a point. Inside a zoomed garden scene it cancels the zoom, so the
/// tag keeps its normal size while staying attached to its plant.
struct GardenPinModifier: ViewModifier {
    let point: CGPoint
    let edge: VerticalEdge

    @Environment(\.gardenPinScale) private var pinScale

    func body(content: Content) -> some View {
        let alignment: Alignment = edge == .top ? .top : .bottom
        let anchor: UnitPoint = edge == .top ? .top : .bottom
        Color.clear
            .frame(width: 1, height: 1)
            .overlay(alignment: alignment) {
                content
                    .fixedSize()
                    .scaleEffect(pinScale, anchor: anchor)
            }
            .position(point)
    }
}

// MARK: - Buttons

/// Rounded buttons used inside the garden cards.
struct GardenCardButtonStyle: ButtonStyle {
    var isProminent: Bool
    var height: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(isProminent ? GardenPalette.surface : GardenPalette.forest)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isProminent ? GardenPalette.forest : GardenPalette.sageSoft)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Presses down slightly, for icon buttons and chips.
struct GardenPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
