import SwiftUI

/// Pre-zip floating glass tab bar, driven by Plant Pot’s `SproutsMainTab` shell.
struct SproutTabBar: View {
    @Binding var selection: SproutsMainTab

    @Namespace private var highlight
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let motion = Animation.spring(duration: 0.36, bounce: 0.18)

    var body: some View {
        GlassEffectContainer(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(SproutsMainTab.allCases) { tab in
                    tabButton(tab)
                }
            }
            .padding(5)
            .glassEffect(.regular.interactive(), in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(Color.white.opacity(0.42), lineWidth: 0.8)
            }
            .shadow(color: Color.black.opacity(0.14), radius: 22, y: 10)
            .shadow(color: Color.white.opacity(0.35), radius: 1, y: -0.5)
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
            .background {
                if isSelected {
                    Capsule()
                        .fill(SproutTheme.tabSelectedFill.opacity(0.78))
                        .matchedGeometryEffect(id: "tabHighlight", in: highlight)
                }
            }
        }
        .buttonStyle(SproutTabPressStyle())
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct SproutTabPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .opacity(configuration.isPressed ? 0.72 : 1)
            .animation(.spring(duration: 0.22, bounce: 0.32), value: configuration.isPressed)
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
