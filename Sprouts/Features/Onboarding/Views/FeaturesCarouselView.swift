import SwiftUI

struct FeaturesCarouselView: View {
    @Bindable var model: OnboardingViewModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(
                step: .features,
                featurePage: model.featurePage,
                featureCount: model.features.count,
                showsBack: true,
                trailingTitle: model.featurePage < model.features.count - 1 ? "Skip" : nil,
                onBack: {
                    if model.featurePage > 0 {
                        model.featurePage -= 1
                    } else {
                        model.step = .name
                    }
                },
                onTrailing: {
                    model.featurePage = model.features.count - 1
                }
            )

            Spacer(minLength: 0)

            // Callouts float over the garden like the mockups.
            if let callout = model.features[safe: model.featurePage]?.callout {
                OnboardingCallout(text: callout)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 8)
            }

            bottomPanel
        }
    }

    private var bottomPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let slide = model.features[safe: model.featurePage] {
                Text(slide.eyebrow)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                    .tracking(1.1)
                Text(slide.title)
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                if slide.body.isEmpty == false {
                    Text(slide.body)
                        .font(PlantPotChrome.body(15))
                        .foregroundColor(PlantPotChrome.muted)
                }
            }

            HStack(spacing: 10) {
                if model.featurePage < model.features.count - 1 {
                    PlantPotSecondaryButton(title: "Skip") {
                        model.step = .location
                    }
                    PlantPotPrimaryButton(title: "Next") {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            model.featurePage += 1
                        }
                    }
                } else {
                    PlantPotPrimaryButton(title: "Get started") {
                        model.step = .location
                    }
                }
            }
            .padding(.top, 4)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    PlantPotChrome.cream.opacity(0.05),
                    PlantPotChrome.cream.opacity(0.92),
                    PlantPotChrome.cream
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    FeaturesCarouselView(model: OnboardingViewModel())
}
