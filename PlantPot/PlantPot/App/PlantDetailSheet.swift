import SwiftUI

/// A plant's care at a glance, with watering and removal.
struct PlantDetailSheet: View {
    let app: AppModel
    let plantID: String

    @Environment(\.dismiss) private var dismiss
    @State private var confirmsRemoval = false
    /// Tall enough for header + care rows + watering suggestion + actions without clipping.
    private static let fittedDetent = PresentationDetent.fraction(0.92)

    @State private var detent: PresentationDetent = Self.fittedDetent

    private var plant: GardenPlant? { app.plants.first { $0.id == plantID } }

    var body: some View {
        NavigationStack {
            Group {
                if let plant {
                    content(plant)
                } else {
                    Color.clear.onAppear { dismiss() }
                }
            }
            .scrollContentBackground(.hidden)
            .background(.clear)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, Self.fittedDetent, .large], selection: $detent)
        .presentationDragIndicator(.visible)
        .presentationContentInteraction(.scrolls)
        .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        .presentationCornerRadius(28)
    }

    private func content(_ plant: GardenPlant) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header(plant)
                careFacts(plant)
                careAction(plant)
                Button("Remove from my garden") {
                    confirmsRemoval = true
                }
                .buttonStyle(SetupButtonStyle(kind: .destructive, height: 48))
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .confirmationDialog("Remove \(plant.name)?", isPresented: $confirmsRemoval, titleVisibility: .visible) {
            Button("Remove", role: .destructive) {
                app.removePlant(plant.id)
                dismiss()
            }
        } message: {
            Text("Its care history and reminders will be removed too.")
        }
    }

    private func header(_ plant: GardenPlant) -> some View {
        HStack(spacing: 14) {
            GardenPlantThumbnail(artName: plant.artName, side: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(plant.name)
                    .font(GardenFont.rounded(24))
                    .foregroundStyle(GardenPalette.ink)
                if let care = PlantCatalog.plant(plant.catalogID)?.careLine {
                    Text(care)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkTertiary)
                }
                GardenStatusPill(health: plant.health)
            }
        }
    }

    private func careFacts(_ plant: GardenPlant) -> some View {
        let insight = WateringInsightEngine.recommend(
            waterEveryDays: plant.waterEveryDays,
            isOutdoors: plant.isOutdoors,
            temperatureC: app.weather?.temperature,
            rainTomorrow: app.weather?.rainTomorrow ?? false
        )
        return VStack(alignment: .leading, spacing: 12) {
            ProfileCard {
                detailRow("Spot", value: plant.spot, symbol: "mappin")
                ProfileDivider()
                detailRow("Watering", value: "Every \(plant.waterEveryDays) days", symbol: "drop")
                ProfileDivider()
                detailRow("Next", value: plant.nextCare, symbol: "calendar")
            }
            wateringCard(insight)
        }
    }

    private func wateringCard(_ insight: WateringInsight) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Watering suggestion")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Text("\(insight.amountMl) ml · about every \(Int(insight.intervalDays.rounded())) days")
                .font(.system(size: 14))
                .foregroundStyle(GardenPalette.inkSecondary)
            Text("Confidence \(Int((insight.confidence * 100).rounded()))%")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkTertiary)
            ForEach(insight.why.prefix(3), id: \.self) { line in
                Text("· \(line)")
                    .font(.system(size: 12))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
            Text("Sources: \(insight.sources.joined(separator: ", "))")
                .font(.system(size: 11))
                .foregroundStyle(GardenPalette.inkTertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func careAction(_ plant: GardenPlant) -> some View {
        if plant.isInClinic {
            ProfileCard {
                detailRow(
                    "Clinic",
                    value: "Day \(plant.clinicDay ?? 1) · recovering",
                    symbol: "cross.case"
                )
            }
        } else if plant.wasWateredToday() {
            // Driven by persisted `lastWatered`, so it stays until local midnight.
            SetupNotice(
                symbol: "checkmark.circle.fill",
                text: Text("Watered today. Next care is updated in your garden."),
                tone: .success
            )
        } else {
            Button {
                app.water(plant.id)
                Haptics.success()
            } label: {
                Label("I watered it today", systemImage: "drop.fill")
            }
            .buttonStyle(SetupButtonStyle())
        }
    }

    private func detailRow(_ title: String, value: String, symbol: String) -> some View {
        HStack(spacing: 14) {
            ProfileIcon(symbol: symbol)
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Spacer()
            Text(value)
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

// MARK: - Previews
#Preview("Plant detail") {
    let app = AppModel.previewWithPlants()
    return PlantDetailSheet(app: app, plantID: app.plants[0].id)
}
