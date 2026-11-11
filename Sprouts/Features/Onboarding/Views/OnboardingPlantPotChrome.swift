import SwiftUI

/// Shared onboarding chrome aligned to the Plant Pot mockups.
struct OnboardingTopBar: View {
    var showsBack: Bool = true
    var trailingTitle: String?
    var onBack: (() -> Void)?
    var onTrailing: (() -> Void)?

    var body: some View {
        HStack {
            if showsBack, let onBack {
                Button(action: {
                    Haptics.tap()
                    onBack()
                }, label: {
                    Circle()
                        .fill(PlantPotChrome.card.opacity(0.94))
                        .frame(width: 40, height: 40)
                        .overlay(
                            ChevronBackShape()
                                .stroke(
                                    PlantPotChrome.ink,
                                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                                )
                                .frame(width: 10, height: 16)
                        )
                })
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            } else {
                Color.clear.frame(width: 40, height: 40)
            }

            Spacer()

            if let trailingTitle, let onTrailing {
                Button(trailingTitle) {
                    Haptics.tap()
                    onTrailing()
                }
                .font(PlantPotChrome.heading(14))
                .foregroundColor(PlantPotChrome.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(PlantPotChrome.card.opacity(0.94)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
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

struct OnboardingCallout: View {
    var text: String

    var body: some View {
        Text(text)
            .font(PlantPotChrome.caption(12))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.95))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: PlantPotChrome.ink.opacity(0.08), radius: 6, y: 2)
    }
}
