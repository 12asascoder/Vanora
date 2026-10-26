// xcode: set sdk=iOS

import SwiftUI

enum Theme {
    static let primary = Color(red: 13 / 255, green: 99 / 255, blue: 28 / 255)
    static let cactus = Color(red: 0.290, green: 0.580, blue: 0.310)
    static let pot = Color(red: 0.450, green: 0.340, blue: 0.700)
    static let warning = Color(red: 0.99, green: 0.96, blue: 0.91)
    static let warningInk = Color(red: 0.84, green: 0.42, blue: 0.16)
    static let chip = Color(red: 0.86, green: 0.94, blue: 0.72)
    static let camera = Color(red: 0.090, green: 0.180, blue: 0.110)
    static let issue = Color(red: 0.86, green: 0.45, blue: 0.16)
    static let daily = Color(red: 221 / 255, green: 243 / 255, blue: 158 / 255)
    static let pad: CGFloat = 20
    static let radius: CGFloat = 28
    static let confidenceThreshold = 0.60

    static func canvas(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.110, green: 0.140, blue: 0.090)
            : Color(red: 235 / 255, green: 243 / 255, blue: 158 / 255)
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.160, green: 0.200, blue: 0.140)
            : Color.white
    }

    static func ink(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.930, green: 0.950, blue: 0.880)
            : Color(red: 0.10, green: 0.12, blue: 0.06)
    }

    static func muted(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.720, green: 0.780, blue: 0.680)
            : Color(red: 0.360, green: 0.420, blue: 0.320)
    }
}

struct ScreenStatus {
    var isLoading = false
    var errorMessage: String?
}

struct SproutScreen<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Theme.canvas(scheme).ignoresSafeArea())
    }
}

/// One continuous canvas: no separate header/footer chrome containers.
struct SproutScrollScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        SproutScreen {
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

struct SproutCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(Theme.pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
            .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.05), radius: 12, y: 5)
    }
}

struct SproutButtonStyle: ButtonStyle {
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

struct SproutTopBar: View {
    @Environment(\.colorScheme) private var scheme
    var title: String
    var backTitle: String
    var onBack: () -> Void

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
        }
        .background(Color.clear)
    }
}

struct StatusPill: View {
    var title: String
    var isAlert: Bool

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .foregroundStyle(isAlert ? Theme.warningInk : Theme.primary)
            .background(isAlert ? Theme.warning : Theme.chip, in: Capsule())
    }
}

struct SproutStateMessage: View {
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
                    .buttonStyle(SproutButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(Theme.pad)
    }
}
