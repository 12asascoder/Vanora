import SwiftUI

private struct SproutScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// Health-style pinned header and footer that compact and go translucent on scroll.
struct SproutPinnedChrome<Header: View, Content: View, Footer: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var header: () -> Header
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer

    @State private var scrollY: CGFloat = 0

    private var collapse: CGFloat {
        min(1, max(0, scrollY / 56))
    }

    /// 0 at rest, up to 50% canvas fill when scrolled.
    private var chromeFill: Double {
        Double(collapse) * 0.5
    }

    private var chromeScale: CGFloat {
        1 - collapse * 0.1
    }

    var body: some View {
        SproutScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.pad)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .background {
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: SproutScrollOffsetKey.self,
                            value: -geo.frame(in: .named("sproutPinnedScroll")).minY
                        )
                    }
                }
            }
            .coordinateSpace(name: "sproutPinnedScroll")
            .scrollIndicators(.hidden)
            .onPreferenceChange(SproutScrollOffsetKey.self) { value in
                withAnimation(.easeOut(duration: 0.12)) {
                    scrollY = max(0, value)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                // Translucency covers status bar down through the title baseline.
                header()
                    .scaleEffect(chromeScale, anchor: .top)
                    .padding(.horizontal, Theme.pad)
                    .padding(.top, 6 - 2 * collapse)
                    .padding(.bottom, 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        Theme.canvas(scheme)
                            .opacity(chromeFill)
                            .ignoresSafeArea(edges: .top)
                    }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // Translucency covers home indicator up through the footer label top.
                footer()
                    .scaleEffect(chromeScale, anchor: .bottom)
                    .padding(.horizontal, Theme.pad)
                    .padding(.top, 2)
                    .padding(.bottom, 10 - 2 * collapse)
                    .frame(maxWidth: .infinity)
                    .background {
                        Theme.canvas(scheme)
                            .opacity(chromeFill)
                            .ignoresSafeArea(edges: .bottom)
                    }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .enablesInteractivePop()
    }
}
