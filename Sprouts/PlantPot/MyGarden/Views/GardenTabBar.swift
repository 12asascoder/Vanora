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
}

// MARK: - Tab bar

/// Floating capsule tab bar from the designs. The selected tab gets a soft green pill.
struct GardenTabBar: View {
    @Binding var selection: SproutsMainTab

    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SproutsMainTab.allCases) { tab in
                tabButton(tab)
            }
        }
        .padding(5)
        .background(Capsule().fill(.ultraThinMaterial))
        .background(Capsule().fill(GardenPalette.surface.opacity(0.7)))
        .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 0.8))
        .shadow(color: GardenPalette.shadow.opacity(0.16), radius: 11, y: 10)
    }

    private func tabButton(_ tab: SproutsMainTab) -> some View {
        let isOn = tab == selection
        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                selection = tab
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 19, weight: isOn ? .semibold : .regular))
                    .symbolEffect(.bounce, value: isOn)
                Text(tab.title)
                    .font(.system(size: 10.5, weight: isOn ? .semibold : .medium))
            }
            .foregroundStyle(isOn ? GardenPalette.forest : GardenPalette.inkSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background {
                if isOn {
                    Capsule()
                        .fill(GardenPalette.sageSoft)
                        .matchedGeometryEffect(id: "pill", in: pill)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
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
