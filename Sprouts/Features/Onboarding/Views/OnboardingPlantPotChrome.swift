import SwiftUI

/// Shared onboarding chrome aligned to the Plant Pot mockups.
enum OnboardingProgress {
    static let earlySteps: [OnboardingStep] = [.welcome, .name, .features, .location, .proceed]

    static func index(for step: OnboardingStep, featurePage: Int, featureCount: Int) -> Int {
        switch step {
        case .welcome:
            return 0
        case .name:
            return 1
        case .features:
            let capped = min(featurePage, max(featureCount - 1, 0))
            return 2 + capped
        case .location:
            return 2 + featureCount
        case .proceed:
            return 3 + featureCount
        default:
            return 3 + featureCount
        }
    }

    static func total(featureCount: Int) -> Int {
        // welcome, name, N features, location, proceed
        4 + featureCount
    }
}

struct OnboardingProgressBar: View {
    var step: OnboardingStep
    var featurePage: Int
    var featureCount: Int

    private var total: Int {
        OnboardingProgress.total(featureCount: featureCount)
    }

    private var current: Int {
        OnboardingProgress.index(
            for: step,
            featurePage: featurePage,
            featureCount: featureCount
        )
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? PlantPotChrome.forest : PlantPotChrome.card.opacity(0.7))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(current + 1) of \(total)")
    }
}

struct OnboardingTopBar: View {
    var step: OnboardingStep
    var featurePage: Int
    var featureCount: Int
    var showsBack: Bool = true
    var trailingTitle: String? = nil
    var onBack: (() -> Void)? = nil
    var onTrailing: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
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

            OnboardingProgressBar(step: step, featurePage: featurePage, featureCount: featureCount)
        }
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
