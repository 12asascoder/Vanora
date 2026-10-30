import SwiftUI

struct SproutTabBar: View {
    var selected: AppTab
    var namespace: Namespace.ID
    var onSelect: (AppTab) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let motion = Animation.spring(duration: 0.36, bounce: 0.18)

    var body: some View {
        GlassEffectContainer(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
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
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : motion, value: selected)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = selected == tab
        return Button {
            onSelect(tab)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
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
                        .matchedGeometryEffect(id: "tabHighlight", in: namespace)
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
        @State private var selected = AppTab.home
        @Namespace private var namespace

        var body: some View {
            ZStack(alignment: .bottom) {
                SproutTheme.background.ignoresSafeArea()
                SproutTabBar(selected: selected, namespace: namespace) { tab in
                    selected = tab
                }
            }
        }
    }
    return PreviewHost()
}
