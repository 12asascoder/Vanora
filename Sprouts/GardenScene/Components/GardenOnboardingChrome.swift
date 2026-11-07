import SwiftUI

/// Cream card / serif title / terracotta capsule chrome taken from the SproutsGarden reference.
enum GardenType {
    static func serifTitle(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    static func serifHeading(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    static func roundedBody(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    static func roundedCaption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func roundedBold(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
}

struct GardenCreamCard<Content: View>: View {
    var cornerRadius: CGFloat = 12
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Palette.cream)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                    )
                    .shadow(color: Palette.soilDark.opacity(0.25), radius: 6, x: 0, y: 3)
            )
    }
}

struct GardenPanel<Content: View>: View {
    var cornerRadius: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Palette.cream)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                    )
                    .shadow(color: Palette.soilDark.opacity(0.25), radius: 6, x: 0, y: 3)
            )
    }
}

struct GardenTerracottaButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: {
            guard enabled else { return }
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(GardenType.roundedBold(16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(enabled ? Palette.terracotta : Palette.terracotta.opacity(0.4))
                )
        })
        .disabled(enabled == false)
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

struct GardenTextLink: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(GardenType.roundedBold(15))
                .foregroundColor(Palette.terracotta)
        })
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

struct GardenBackChip: View {
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Circle()
                .fill(Palette.cream)
                .frame(width: 40, height: 40)
                .overlay(
                    Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                )
                .overlay(
                    ChevronBackShape()
                        .stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .frame(width: 10, height: 16)
                )
                .shadow(color: Palette.soilDark.opacity(0.18), radius: 4, x: 0, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }
}

private struct ChevronBackShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}

struct GardenSelectionMark: View {
    var selected: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(selected ? Palette.terracotta : Palette.woodLight, lineWidth: 2)
                .frame(width: 26, height: 26)
            if selected {
                Circle()
                    .fill(Palette.terracotta)
                    .frame(width: 16, height: 16)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Tiny code-drawn sprout used instead of asset logos / SF Symbols on onboarding.
/// Always static — no leaf sway / growth loops on the welcome pot.
struct GardenMascotSprout: View {
    var size: CGFloat = 120

    var body: some View {
        ZStack {
            Circle()
                .fill(Palette.cream)
                .overlay(Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8))
                .shadow(color: Palette.soilDark.opacity(0.2), radius: 6, x: 0, y: 3)
            PlantIllustrationView(
                kind: .tulsi,
                status: .healthy,
                height: size * 0.72,
                growth: 1,
                base: .pot,
                phase: 0.2
            )
            .environment(\.gardenAnimates, false)
            .environment(\.gardenAmbientPaused, true)
            .frame(width: size * 0.7, height: size * 0.7, alignment: .bottom)
            .accessibilityHidden(true)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("\(SproutConstants.appName) sprout")
    }
}

struct GardenLeafBadge: View {
    var size: CGFloat = 156

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [Palette.cream, Palette.peach.opacity(0.55)],
                        center: .center,
                        startRadius: 8,
                        endRadius: 90
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                )
            PlantIllustrationView(
                kind: .fern,
                status: .healthy,
                height: size * 0.62,
                growth: 1,
                base: .soil,
                phase: 0.4
            )
            .environment(\.gardenAnimates, false)
            .environment(\.gardenAmbientPaused, true)
            .frame(width: size * 0.55, height: size * 0.55, alignment: .bottom)
            .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }
}
