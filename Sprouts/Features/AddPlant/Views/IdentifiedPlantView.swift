import SwiftUI

struct IdentifiedPlantView: View {
    @Bindable var model: OnboardingViewModel
    var onNotThis: () -> Void
    var onAdd: () -> Void

    var body: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Onboard Plant") {
                model.step = .onboardChoice
            }
            if let pending = model.pendingLabel {
                Text(pending)
                    .font(SproutTheme.Typeface.captionBold())
                    .foregroundStyle(SproutTheme.primary)
            }
            photoCard
            VStack(spacing: SproutTheme.Space.compact) {
                Text("IDENTIFIED PLANT")
                    .font(SproutTheme.Typeface.chip())
                    .foregroundStyle(SproutTheme.textTertiary)
                    .tracking(1.2)
                Text(model.identifiedTitle)
                    .font(SproutTheme.Typeface.title())
                    .foregroundStyle(SproutTheme.textPrimary)
                    .multilineTextAlignment(.center)
                identifiedPill
                Button("Not this plant?", action: onNotThis)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
                    .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            Spacer()
            SproutPrimaryButton(title: "Add this plant", action: onAdd)
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, 28)
        }
    }

    private var photoCard: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let photo = model.identifiedPhoto {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else if let plant = model.identifiedPlant {
                    Image.sproutPlant(plant.imageName)
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            matchBadge
                .offset(x: 12, y: 14)
        }
        .padding(8)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var matchBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(SproutTheme.primary)
            Text("\(model.matchPercent)% MATCH")
                .font(SproutTheme.Typeface.captionBold())
                .foregroundStyle(SproutTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(SproutTheme.card)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
    }

    private var identifiedPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(SproutTheme.primary)
            Text("Plant identified")
                .font(SproutTheme.Typeface.captionBold())
                .foregroundStyle(SproutTheme.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(SproutTheme.card)
        .clipShape(Capsule())
    }
}

#Preview {
    let model = OnboardingViewModel()
    IdentifiedPlantView(model: model, onNotThis: {}, onAdd: {})
        .onAppear { model.identifiedPlant = MockPlantData.catalog()[0] }
        .sproutScreen()
}
