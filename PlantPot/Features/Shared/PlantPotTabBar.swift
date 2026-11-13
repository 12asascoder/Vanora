import SwiftUI

/// Native-style Liquid Glass floating tab bar.
///
/// Full: one glass capsule with a morphing selected pill (like Health / News).
/// Compact (`collapse` → 1): shrinks to a corner circle showing the active tab;
/// tap expands it again.
struct PlantPotTabBar: View {
    @Binding var selection: PlantPotMainTab
    /// 0 = full bar, 1 = bottom-leading circular pill.
    var collapse: CGFloat = 0
    var onExpandRequest: (() -> Void)?

    @Namespace private var highlight
    @Namespace private var glassMotion
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let motion = Animation.spring(duration: 0.42, bounce: 0.22)

    private var compact: CGFloat {
        min(1, max(0, collapse))
    }

    private var isCompact: Bool {
        compact > 0.72
    }

    var body: some View {
        Group {
            if isCompact {
                compactPill
                    .transition(.scale(scale: 0.82).combined(with: .opacity))
            } else {
                fullBar
                    .opacity(1 - Double(compact) * 0.35)
                    .scaleEffect(1 - compact * 0.08, anchor: .bottomLeading)
                    .transition(.scale(scale: 0.92, anchor: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, alignment: isCompact ? .leading : .center)
        .padding(.horizontal, isCompact ? PlantPotTheme.Space.large : PlantPotTheme.Space.large)
        .padding(.bottom, PlantPotTheme.Space.dock)
        .ignoresSafeArea(edges: .bottom)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : motion, value: selection)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : motion, value: isCompact)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var fullBar: some View {
        GlassEffectContainer(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(PlantPotMainTab.allCases) { tab in
                    tabButton(tab)
                }
            }
            .padding(5)
            .glassEffect(.regular.interactive(), in: Capsule())
            .glassEffectID("tabBarCapsule", in: glassMotion)
            .overlay {
                Capsule()
                    .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.8)
            }
            .shadow(color: Color.black.opacity(0.12), radius: 18, y: 8)
        }
    }

    private var compactPill: some View {
        Button {
            Haptics.tap()
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : motion) {
                onExpandRequest?()
            }
        } label: {
            Image(systemName: selection.selectedSystemImage)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(PlantPotTheme.primary)
                .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .glassEffectID("tabBarCompact", in: glassMotion)
        .overlay {
            Circle()
                .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.8)
        }
        .shadow(color: Color.black.opacity(0.14), radius: 16, y: 8)
        .accessibilityLabel(selection.title)
        .accessibilityHint("Expands the tab bar")
    }

    private func tabButton(_ tab: PlantPotMainTab) -> some View {
        let isSelected = selection == tab
        return Button {
            if selection != tab {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : motion) {
                    selection = tab
                }
                Haptics.tap()
            }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: isSelected ? tab.selectedSystemImage : tab.systemImage)
                    .font(.system(size: PlantPotTheme.Size.tabIcon, weight: .semibold))
                    .symbolEffect(.bounce, value: isSelected && reduceMotion == false)
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
                    .scaleEffect(isSelected ? 1.06 : 1)
                Text(tab.title)
                    .font(PlantPotTheme.Typeface.micro())
                    .fontWeight(isSelected ? .semibold : .medium)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? PlantPotTheme.primary : PlantPotTheme.tabIdle)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 2)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Color.white.opacity(0.55))
                        .matchedGeometryEffect(id: "tabHighlight", in: highlight)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    struct PreviewHost: View {
        @State private var selection = PlantPotMainTab.doctor
        @State private var collapse: CGFloat = 0

        var body: some View {
            ZStack(alignment: .bottom) {
                PlantPotTheme.background.ignoresSafeArea()
                VStack {
                    Slider(value: $collapse, in: 0...1)
                        .padding()
                    Spacer()
                }
                PlantPotTabBar(selection: $selection, collapse: collapse) {
                    collapse = 0
                }
            }
        }
    }
    return PreviewHost()
}
