import SwiftUI

// MARK: - Tabs

/// The four main tabs of Plant Pot.
enum PlantPotMainTab: String, CaseIterable, Identifiable, Hashable {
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
}

// MARK: - Placeholder

/// Stand-in for tabs that live elsewhere in the app.
struct GardenTabPlaceholder: View {
    let tab: PlantPotMainTab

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
#Preview("Native tabs") {
    struct Host: View {
        @State private var selection = PlantPotMainTab.myGarden
        var body: some View {
            TabView(selection: $selection) {
                ForEach(PlantPotMainTab.allCases) { tab in
                    Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                        GardenTabPlaceholder(tab: tab)
                    }
                }
            }
            .tint(GardenPalette.forest)
        }
    }
    return Host()
}
