import SwiftUI

struct FeaturesCarouselView: View {
    @Bindable var model: OnboardingViewModel

    var body: some View {
        VStack(spacing: 0) {
            Text("Features")
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
                .padding(.top, 28)
            TabView(selection: $model.featurePage) {
                ForEach(Array(model.features.enumerated()), id: \.offset) { index, slide in
                    FeaturePageView(slide: slide)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            pageDots
                .padding(.bottom, SproutTheme.Space.medium)
            bottomBar
        }
        .animation(.easeInOut(duration: 0.2), value: model.featurePage)
    }

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<model.features.count, id: \.self) { index in
                Capsule()
                    .fill(index == model.featurePage ? SproutTheme.primary : SproutTheme.primarySoft)
                    .frame(width: index == model.featurePage ? 22 : 8, height: 8)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: model.featurePage)
    }

    @ViewBuilder
    private var bottomBar: some View {
        if model.featurePage == model.features.count - 1 {
            SproutPrimaryButton(title: "Get Started") {
                model.step = .location
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 36)
            .transition(.opacity)
        } else {
            Color.clear
                .frame(height: 72)
                .padding(.bottom, 36)
        }
    }
}

struct FeaturePageView: View {
    var slide: OnboardingViewModel.FeatureSlide

    var body: some View {
        VStack(spacing: SproutTheme.Space.large) {
            Spacer()
            featureCard
            Text(slide.title)
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(slide.body)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
        }
    }

    private var featureCard: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            iconBadge
            previewRow
        }
        .padding(22)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
        .shadow(color: Color.black.opacity(0.06), radius: 18, y: 8)
        .padding(.horizontal, 36)
    }

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.7), SproutTheme.featureIconFill],
                        center: .center,
                        startRadius: 8,
                        endRadius: 90
                    )
                )
                .frame(width: 156, height: 156)
            Image(systemName: slide.symbol)
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(SproutTheme.primary)
        }
    }

    private var previewRow: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(SproutTheme.primary)
                .frame(width: 42, height: 42)
                .overlay {
                    Image(systemName: slide.previewSymbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(slide.previewTitle)
                    .font(SproutTheme.Typeface.captionBold())
                    .foregroundStyle(SproutTheme.textPrimary)
                    .lineLimit(1)
                Text(slide.previewSubtitle)
                    .font(SproutTheme.Typeface.micro())
                    .foregroundStyle(SproutTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(SproutTheme.cardCream.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(SproutTheme.strokeMuted, lineWidth: 1)
        }
    }
}

#Preview {
    FeaturesCarouselView(model: OnboardingViewModel())
        .sproutScreen()
}
