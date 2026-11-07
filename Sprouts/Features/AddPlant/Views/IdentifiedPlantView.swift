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
                    .font(GardenType.roundedBold(12))
                    .foregroundColor(Palette.terracotta)
            }
            photoCard
            VStack(spacing: SproutTheme.Space.compact) {
                Text("IDENTIFIED PLANT")
                    .font(GardenType.roundedCaption(11))
                    .foregroundColor(Palette.ink.opacity(0.45))
                    .tracking(1.2)
                Text(model.identifiedTitle)
                    .font(GardenType.serifTitle(28))
                    .foregroundColor(Palette.ink)
                    .multilineTextAlignment(.center)
                identifiedPill
                GardenTextLink(title: "Not this plant?", action: onNotThis)
                    .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            Spacer()
            GardenTerracottaButton(title: "Add this plant", action: onAdd)
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, 28)
        }
    }

    private var photoCard: some View {
        GardenPanel(cornerRadius: 28) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if let photo = model.identifiedPhoto {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                    } else if let plant = model.identifiedPlant {
                        ZStack {
                            Palette.peach.opacity(0.35)
                            PlantIllustrationView(
                                kind: PlantKind.inferred(from: plant.name),
                                status: .healthy,
                                height: 160,
                                growth: 1,
                                base: .pot,
                                phase: 0.4
                            )
                        }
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
        }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var matchBadge: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Palette.terracotta)
                    .frame(width: 16, height: 16)
                CheckMarkShape()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                    .frame(width: 8, height: 6)
            }
            Text("\(model.matchPercent)% MATCH")
                .font(GardenType.roundedBold(12))
                .foregroundColor(Palette.ink)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Palette.cream)
        .clipShape(Capsule())
        .overlay {
            Capsule().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
        }
        .shadow(color: Palette.soilDark.opacity(0.18), radius: 6, y: 2)
    }

    private var identifiedPill: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Palette.terracotta)
                    .frame(width: 16, height: 16)
                CheckMarkShape()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                    .frame(width: 8, height: 6)
            }
            Text("Plant identified")
                .font(GardenType.roundedBold(12))
                .foregroundColor(Palette.ink)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Palette.cream)
        .clipShape(Capsule())
        .overlay {
            Capsule().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
        }
    }

}

private struct CheckMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

#Preview {
    let model = OnboardingViewModel()
    IdentifiedPlantView(model: model, onNotThis: {}, onAdd: {})
        .onAppear { model.identifiedPlant = MockPlantData.catalog()[0] }
        .sproutScreen()
}
