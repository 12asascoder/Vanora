import SwiftUI

// MARK: - Tabs

/// The four main tabs of Sprouts.
enum SproutsMainTab: String, CaseIterable, Identifiable {
    case home
    case myGarden
    case doctor
    case fertiliser

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .myGarden:
            return "My Garden"
        case .doctor:
            return "Doctor"
        case .fertiliser:
            return "Fertiliser"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "house"
        case .myGarden:
            return "leaf"
        case .doctor:
            return "stethoscope"
        case .fertiliser:
            return "drop"
        }
    }

    /// Filled glyph used by the shared Sprout glass tab bar when selected.
    var selectedSystemImage: String {
        switch self {
        case .home:
            return "house.fill"
        case .myGarden:
            return "leaf.fill"
        case .doctor:
            return "stethoscope"
        case .fertiliser:
            return "drop.fill"
        }
    }
}

// MARK: - Tab bar

/// Plant Pot tab shell uses the pre-zip Sprout glass tab bar (same theme properties).
struct GardenTabBar: View {
    @Binding var selection: SproutsMainTab

    var body: some View {
        SproutTabBar(selection: $selection)
    }
}

// MARK: - Placeholder

/// Stand-in for tabs that live elsewhere in the app.
struct GardenTabPlaceholder: View {
    let tab: SproutsMainTab

    var body: some View {
        ZStack {
            GardenPalette.canvas.ignoresSafeArea()
            Text(tab.title)
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
        }
    }
}

// MARK: - Previews
#Preview("Garden tab bar") {
    struct Host: View {
        @State private var selection = SproutsMainTab.myGarden
        var body: some View {
            ZStack(alignment: .bottom) {
                GardenTabPlaceholder(tab: selection)
                GardenTabBar(selection: $selection)
            }
        }
    }
    return Host()
}
