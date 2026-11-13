import SwiftUI

enum Theme {
    static let primary = PlantPotChrome.forest
    static let cactus = PlantPotChrome.thriving
    static let warning = PlantPotChrome.needsCare.opacity(0.22)
    static let warningInk = Color(hex: 0xA86A1C)
    static let chip = PlantPotChrome.sage.opacity(0.35)
    static let camera = Color(hex: 0x17301C)
    static let issue = Color(hex: 0xD9784A)
    static let pad: CGFloat = 20
    static let radius: CGFloat = 24
    static let confidenceThreshold = 0.60

    static func canvas(_ scheme: ColorScheme) -> Color {
        PlantPotChrome.cream
    }

    static func card(_ scheme: ColorScheme) -> Color {
        PlantPotChrome.card.opacity(0.96)
    }

    static func ink(_ scheme: ColorScheme) -> Color {
        PlantPotChrome.ink
    }

    static func muted(_ scheme: ColorScheme) -> Color {
        PlantPotChrome.muted
    }
}

struct ScreenStatus {
    var isLoading = false
    var errorMessage: String?
}

struct PlantPotScreen<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Theme.canvas(scheme).ignoresSafeArea())
    }
}

struct PlantPotScrollScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        PlantPotScreen {
            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.pad)
                    .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Color.clear)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .enablesInteractivePop()
    }
}

struct PlantPotCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(Theme.pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .fill(Theme.card(scheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
    }
}

struct PlantPotButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 58)
            .background(Theme.primary, in: Capsule())
            .shadow(color: Theme.primary.opacity(0.18), radius: 8, y: 4)
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct PlantPotSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .foregroundStyle(Theme.primary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 58)
            .background(PlantPotTheme.card, in: Capsule())
            .overlay {
                Capsule().stroke(Theme.primary, lineWidth: 1.6)
            }
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct PlantPotTopBar: View {
    @Environment(\.colorScheme) private var scheme
    var title: String
    var backTitle: String
    var onBack: () -> Void
    var showsDone: Bool = false
    var onDone: (() -> Void)?

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink(scheme))
                    .frame(width: 42, height: 42)
                    .background(Theme.card(scheme), in: Circle())
                    .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
            }
            .accessibilityLabel(backTitle)
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            Spacer()
            if showsDone {
                Button("Done") {
                    Haptics.tap()
                    onDone?()
                    PlantPotKeyboard.dismiss()
                }
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.primary)
                .frame(minHeight: 42)
                .accessibilityLabel("Dismiss keyboard")
            }
        }
        .background(Color.clear)
    }
}

struct PlantPotStateMessage: View {
    @Environment(\.colorScheme) private var scheme
    var title: String
    var message: String
    var retryTitle: String?
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.ink(scheme))
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(Theme.muted(scheme))
                .multilineTextAlignment(.center)
            if let retryTitle, let onRetry {
                Button(retryTitle, action: onRetry)
                    .buttonStyle(PlantPotButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(Theme.pad)
    }
}

private struct PlantPotScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct PlantPotPinnedChrome<Header: View, Content: View, Footer: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var header: () -> Header
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer

    @State private var scrollY: CGFloat = 0

    private var collapse: CGFloat {
        min(1, max(0, scrollY / 56))
    }

    private var chromeFill: Double {
        Double(collapse) * 0.5
    }

    private var chromeScale: CGFloat {
        1 - collapse * 0.1
    }

    var body: some View {
        PlantPotScreen {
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
                            key: PlantPotScrollOffsetKey.self,
                            value: -geo.frame(in: .named("plantPotPinnedScroll")).minY
                        )
                    }
                }
            }
            .coordinateSpace(name: "plantPotPinnedScroll")
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onPreferenceChange(PlantPotScrollOffsetKey.self) { value in
                withAnimation(.easeOut(duration: 0.12)) {
                    scrollY = max(0, value)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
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

// MARK: - Previews
#Preview("Plant Pot chrome") {
    PlantPotScrollScreen {
        PlantPotTopBar(title: "Garden", backTitle: "Back", onBack: {})
        PlantPotCard {
            Text("Card content")
                .padding()
        }
        PlantPotStateMessage(
            title: "Nothing here",
            message: "Try again in a moment.",
            retryTitle: "Retry",
            onRetry: {}
        )
    }
}
