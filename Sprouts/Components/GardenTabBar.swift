// xcode: set sdk=iOS

import SwiftUI

private struct GardenTabItem: Identifiable {
    var tab: AppTab
    var symbol: String
    var title: String

    var id: AppTab { tab }
}

private struct CapsuleWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 1

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct GardenTabBar: View {
    var selected: AppTab
    var showsAdd: Bool
    var onSelect: (AppTab) -> Void
    var onAdd: () -> Void

    @Namespace private var tabMotion
    @Namespace private var glassMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @State private var capsuleWidth: CGFloat = 1
    @State private var isDragging = false

    private let items: [GardenTabItem] = [
        GardenTabItem(tab: .home, symbol: "house.fill", title: "Home"),
        GardenTabItem(tab: .garden, symbol: "leaf.fill", title: "Garden"),
        GardenTabItem(tab: .doctor, symbol: "stethoscope", title: "Doctor"),
        GardenTabItem(tab: .fertiliser, symbol: "drop.fill", title: "Fertiliser")
    ]

    var body: some View {
        Group {
            if reduceTransparency {
                barStack
            } else {
                GlassEffectContainer(spacing: 10) {
                    barStack
                }
            }
        }
        .animation(GardenGlassMotion.spring, value: selected)
        .animation(GardenGlassMotion.spring, value: showsAdd)
        .animation(GardenGlassMotion.spring, value: isDragging)
    }

    private var barStack: some View {
        HStack(spacing: 10) {
            capsule
            if showsAdd {
                addButton
            }
        }
    }

    private var capsule: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                tabButton(item)
            }
        }
        .padding(6)
        .background {
            GeometryReader { geo in
                Color.clear.preference(key: CapsuleWidthKey.self, value: geo.size.width)
            }
        }
        .onPreferenceChange(CapsuleWidthKey.self) { width in
            capsuleWidth = width
        }
        .simultaneousGesture(tabDrag)
        .gardenGlass(
            shape: .capsule,
            tint: Theme.gardenTabFill,
            fallback: Theme.gardenTabFill
        )
        .glassEffectID("tabCapsule", in: glassMotion)
    }

    private var tabDrag: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                isDragging = true
                moveSelection(to: value.location.x)
            }
            .onEnded { value in
                moveSelection(to: value.predictedEndLocation.x)
                isDragging = false
            }
    }

    private var addButton: some View {
        Button(action: onAdd) {
            Image(systemName: "plus")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.white)
                .frame(width: Theme.GardenSize.fab, height: Theme.GardenSize.fab)
                .background(Theme.gardenPrimary, in: Circle())
                .shadow(color: Theme.gardenPrimary.opacity(0.25), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .glassEffectID("tabAdd", in: glassMotion)
        .accessibilityLabel("Add plant")
    }

    private func tabButton(_ item: GardenTabItem) -> some View {
        let isSelected = selected == item.tab
        return Button(
            action: { onSelect(item.tab) },
            label: { tabLabel(item, isSelected: isSelected) }
        )
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func tabLabel(_ item: GardenTabItem, isSelected: Bool) -> some View {
        VStack(spacing: 3) {
            Image(systemName: item.symbol)
                .font(.body.weight(.semibold))
            Text(item.title)
                .font(.caption2.weight(.semibold))
        }
        .frame(maxWidth: .infinity, minHeight: Theme.GardenSize.tab)
        .foregroundStyle(isSelected ? Theme.gardenPrimary : Theme.gardenInk)
        .background { selectedPill(isSelected) }
    }

    @ViewBuilder
    private func selectedPill(_ isSelected: Bool) -> some View {
        if isSelected {
            Capsule()
                .fill(Theme.gardenChip)
                .matchedGeometryEffect(id: "selectedTab", in: tabMotion)
                .scaleEffect(isDragging ? 1.12 : 1)
        }
    }

    private func moveSelection(to locationX: CGFloat) {
        let slot = max(capsuleWidth, 1) / CGFloat(items.count)
        let raw = Int((locationX / slot).rounded(.down))
        let index = min(max(raw, 0), items.count - 1)
        let next = items[index].tab
        if next != selected {
            onSelect(next)
        }
    }
}
