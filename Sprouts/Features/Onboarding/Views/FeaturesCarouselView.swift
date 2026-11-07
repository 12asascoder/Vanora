import SwiftUI

struct FeaturesCarouselView: View {
    @Bindable var model: OnboardingViewModel

    var body: some View {
        VStack(spacing: 0) {
            Text("Features")
                .font(GardenType.serifTitle(28))
                .foregroundColor(Palette.ink)
                .padding(.top, 28)
            TabView(selection: $model.featurePage) {
                ForEach(Array(model.features.enumerated()), id: \.offset) { index, slide in
                    FeaturePageView(slide: slide, page: index)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            pageDots
                .padding(.bottom, SproutTheme.Space.medium)
            bottomBar
        }
        .animation(.easeInOut(duration: 0.25), value: model.featurePage)
    }

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<model.features.count, id: \.self) { index in
                Capsule()
                    .fill(index == model.featurePage ? Palette.terracotta : Palette.woodLight.opacity(0.55))
                    .frame(width: index == model.featurePage ? 22 : 8, height: 8)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: model.featurePage)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(model.featurePage + 1) of \(model.features.count)")
    }

    @ViewBuilder
    private var bottomBar: some View {
        if model.featurePage == model.features.count - 1 {
            GardenTerracottaButton(title: "Get Started") {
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
    var page: Int

    var body: some View {
        VStack(spacing: SproutTheme.Space.large) {
            Spacer()
            featureCard
            Text(slide.title)
                .font(GardenType.serifTitle(26))
                .foregroundColor(Palette.ink)
            Text(slide.body)
                .font(GardenType.roundedBody(15))
                .foregroundColor(Palette.ink.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
        }
    }

    private var featureCard: some View {
        GardenPanel(cornerRadius: 20) {
            VStack(spacing: SproutTheme.Space.medium) {
                FeatureGardenBadge(page: page)
                previewRow
            }
            .padding(22)
        }
        .padding(.horizontal, 36)
    }

    private var previewRow: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.terracotta)
                .frame(width: 42, height: 42)
                .overlay {
                    MiniLeafMark()
                        .fill(Color.white.opacity(0.92))
                        .frame(width: 18, height: 22)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(slide.previewTitle)
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.ink)
                    .lineLimit(1)
                Text(slide.previewSubtitle)
                    .font(GardenType.roundedCaption(11))
                    .foregroundColor(Palette.ink.opacity(0.55))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Palette.cream.darker(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
        }
    }
}

private struct FeatureGardenBadge: View {
    var page: Int

    var body: some View {
        let kind: PlantKind = {
            switch page {
            case 0: return .moneyPlant
            case 1: return .peaceLily
            default: return .tomato
            }
        }()
        let status: PlantStatus = page == 1 ? .affected : .healthy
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
                .frame(width: 156, height: 156)
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                )
            PlantIllustrationView(
                kind: kind,
                status: status,
                height: 96,
                growth: 1,
                base: .pot,
                phase: Double(page) * 0.4
            )
            .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }
}

private struct MiniLeafMark: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.midY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.midY)
        )
        return path
    }
}

#Preview {
    FeaturesCarouselView(model: OnboardingViewModel())
}
