import SwiftUI

struct FindPlantView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    var onClose: (() -> Void)?
    @State private var query = ""

    private let popularNames = [
        "Snake Plant", "Areca Palm", "Aloe Vera", "Cactus", "Hibiscus", "Monstera"
    ]

    private var filtered: [CatalogPlant] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return popularNames.compactMap { name in
                store.catalog.first { $0.name == name }
            }
        }
        return store.catalog.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
                || $0.scientificName.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Find your plant") {
                goBack()
            }
            searchField
            Text("POPULAR PLANTS")
                .font(GardenType.roundedCaption(11))
                .foregroundColor(Palette.ink.opacity(0.45))
                .padding(.horizontal, SproutTheme.Space.screen)
            list
            GardenTerracottaButton(
                title: "Add this plant",
                enabled: model.identifiedPlant != nil,
                action: addSelected
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private var searchField: some View {
        GardenPanel(cornerRadius: 24) {
            HStack {
                MagnifyingGlassMarkShape()
                    .stroke(
                        Palette.ink.opacity(0.4),
                        style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: 14, height: 14)
                TextField("Search plant name...", text: $query)
                    .font(GardenType.roundedBody(15))
                    .foregroundColor(Palette.ink)
            }
            .padding(.horizontal, SproutTheme.Space.medium)
            .padding(.vertical, 12)
        }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    @ViewBuilder
    private var list: some View {
        if filtered.isEmpty {
            VStack(spacing: SproutTheme.Space.medium) {
                ZStack {
                    Circle()
                        .fill(Palette.cream)
                        .overlay(Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8))
                        .frame(width: 96, height: 96)
                        .shadow(color: Palette.soilDark.opacity(0.18), radius: 6, y: 3)
                    PlantIllustrationView(
                        kind: .fern,
                        status: .healthy,
                        height: 64,
                        growth: 1,
                        base: .pot,
                        phase: 0.3
                    )
                    .accessibilityHidden(true)
                }
                Text("No plants match")
                    .font(GardenType.serifHeading(18))
                    .foregroundColor(Palette.ink)
                Text("Try another name or pick from popular plants.")
                    .font(GardenType.roundedBody(15))
                    .foregroundColor(Palette.ink.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, SproutTheme.Space.wide)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    ForEach(filtered) { plant in
                        popularRow(plant)
                    }
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
        }
    }

    private func popularRow(_ plant: CatalogPlant) -> some View {
        let selected = model.identifiedPlant?.id == plant.id
        return Button {
            Haptics.selection()
            model.identifiedPlant = plant
            model.identifiedPhoto = nil
        } label: {
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: SproutTheme.Space.compact) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Palette.peach.opacity(0.35))
                            .frame(width: 56, height: 56)
                        PlantIllustrationView(
                            kind: PlantKind.inferred(from: plant.name),
                            status: .healthy,
                            height: 46,
                            growth: 1,
                            base: .pot,
                            phase: 0.4
                        )
                        .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(plant.name)
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text(plant.scientificName)
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                    }
                    Spacer()
                    ChevronRightMarkShape()
                        .stroke(
                            Palette.ink.opacity(0.4),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                        )
                        .frame(width: 8, height: 14)
                }
                .padding(12)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }

    private func goBack() {
        if let onClose, model.identifiedPlant == nil {
            onClose()
        } else {
            model.step = .onboardChoice
        }
    }

    private func addSelected() {
        model.keepReturnStep = .find
        model.step = .keep
    }
}

private struct MagnifyingGlassMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let glass = CGRect(
            x: rect.minX,
            y: rect.minY,
            width: rect.width * 0.68,
            height: rect.height * 0.68
        )
        path.addEllipse(in: glass)
        path.move(to: CGPoint(x: glass.maxX - rect.width * 0.08, y: glass.maxY - rect.height * 0.08))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}

private struct ChevronRightMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.15, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

#Preview {
    FindPlantView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
