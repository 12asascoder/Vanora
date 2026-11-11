import SwiftUI

/// Pre-zip floating glass tab bar, driven by Plant Pot’s `SproutsMainTab` shell.
///
/// Each tab is its own interactive glass surface inside a `GlassEffectContainer` so
/// long-press / touch morph, shimmer and bounce work on the icon the way Liquid Glass
/// expects (container-level glass alone does not receive the press).
struct SproutTabBar: View {
    @Binding var selection: SproutsMainTab

    @Namespace private var glassMotion
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let motion = Animation.spring(duration: 0.36, bounce: 0.18)

    var body: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(SproutsMainTab.allCases) { tab in
                    tabButton(tab)
                }
            }
            .padding(5)
        }
        .padding(.horizontal, SproutTheme.Space.large)
        .padding(.bottom, SproutTheme.Space.dock)
        .ignoresSafeArea(edges: .bottom)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : motion, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tabButton(_ tab: SproutsMainTab) -> some View {
        let isSelected = selection == tab
        return Button {
            guard selection != tab else {
                return
            }
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : motion) {
                selection = tab
            }
            Haptics.tap()
        } label: {
            VStack(spacing: 2) {
                Image(systemName: isSelected ? tab.selectedSystemImage : tab.systemImage)
                    .font(.system(size: SproutTheme.Size.tabIcon, weight: .semibold))
                    .symbolEffect(.bounce, value: isSelected && reduceMotion == false)
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
                    .scaleEffect(isSelected ? 1.08 : 1)
                Text(tab.title)
                    .font(SproutTheme.Typeface.micro())
                    .fontWeight(isSelected ? .semibold : .medium)
            }
            .foregroundStyle(isSelected ? SproutTheme.primary : SproutTheme.tabIdle)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
        }
        .buttonStyle(.plain)
        .glassEffect(
            isSelected
                ? .regular.tint(SproutTheme.tabSelectedFill.opacity(0.55)).interactive()
                : .regular.interactive(),
            in: Capsule()
        )
        .glassEffectID(tab.rawValue, in: glassMotion)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    struct PreviewHost: View {
        @State private var selection = SproutsMainTab.home

        var body: some View {
            ZStack(alignment: .bottom) {
                SproutTheme.background.ignoresSafeArea()
                SproutTabBar(selection: $selection)
            }
        }
    }
    return PreviewHost()
}
