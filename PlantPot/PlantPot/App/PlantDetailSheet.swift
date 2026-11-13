import SwiftUI

/// A plant's care at a glance, with watering and removal.
struct PlantDetailSheet: View {
    let app: AppModel
    let plantID: String

    @Environment(\.dismiss) private var dismiss
    @State private var confirmsRemoval = false
    @State private var wateredJustNow = false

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
            .background(GardenPalette.canvas)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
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
            .padding(20)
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
        ProfileCard {
            detailRow("Spot", value: plant.spot, symbol: "mappin")
            ProfileDivider()
            detailRow("Watering", value: "Every \(plant.waterEveryDays) days", symbol: "drop")
            ProfileDivider()
            detailRow("Next", value: plant.nextCare, symbol: "calendar")
        }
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
        } else if wateredJustNow {
            SetupNotice(
                symbol: "checkmark.circle.fill",
                text: Text("Watered today. Next care is updated in your garden."),
                tone: .success
            )
        } else {
            Button {
                app.water(plant.id)
                wateredJustNow = true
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
