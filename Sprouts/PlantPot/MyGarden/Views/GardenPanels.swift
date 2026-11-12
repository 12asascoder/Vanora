import SwiftUI

// MARK: - Plant list

/// The List view: every plant with where it lives, what's next and how it's doing.
struct GardenPlantListView: View {
    @Bindable var model: MyGardenViewModel
    let bottomClearance: CGFloat
    let onSelect: (GardenPlant) -> Void

    var body: some View {
        let plants = model.listedPlants
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(plants) { plant in
                    Button {
                        onSelect(plant)
                    } label: {
                        GardenPlantRow(plant: plant)
                    }
                    .buttonStyle(GardenPressStyle())
                    // Force row refresh when care/health changes (same id, new fields).
                    .id(listRowIdentity(for: plant))
                }
                if plants.isEmpty {
                    Text("No plants match this filter.")
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .padding(.vertical, 40)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, bottomClearance + 40)
            .reportsTabBarCollapse(threshold: 64)
        }
        .background(GardenPalette.canvas)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
        .shadow(color: GardenPalette.shadow.opacity(0.22), radius: 15, y: -8)
    }

    private func listRowIdentity(for plant: GardenPlant) -> String {
        let watered = plant.lastWatered.timeIntervalSince1970
        let clinic = plant.clinicDay ?? -1
        return "\(plant.id)-\(plant.health.rawValue)-\(watered)-\(clinic)-\(plant.spot)"
    }
}

/// One plant in the list.
struct GardenPlantRow: View {
    let plant: GardenPlant

    var body: some View {
        HStack(spacing: 12) {
            GardenPlantThumbnail(artName: plant.artName, side: 60)
            VStack(alignment: .leading, spacing: 3) {
                Text(plant.name)
                    .font(GardenFont.rounded(17))
                    .foregroundStyle(GardenPalette.ink)
                Text(plant.careSummary)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.inkSecondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 8)
            GardenStatusPill(health: plant.health)
        }
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

/// The plant's art cropped into a rounded square.
struct GardenPlantThumbnail: View {
    let artName: String
    let side: CGFloat
    /// Optional flat background instead of the default warm gradient.
    var tint: UInt32?

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let tint {
                Color(gardenHex: tint)
            } else {
                LinearGradient(
                    colors: [GardenPalette.thumbTop, GardenPalette.thumbBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            Image(artName)
                .resizable()
                .frame(width: side * 1.44, height: side * 1.44 * 140 / 180)
                .offset(x: -side * 0.22, y: -side * 0.12)
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: side * 0.27, style: .continuous))
        .accessibilityHidden(true)
    }
}

// MARK: - Selected plant card

/// Appears when a plant is tapped: its care summary and the next thing to do.
struct GardenSelectionCard: View {
    let plant: GardenPlant
    var careLogged = false
    let onClose: () -> Void
    let onPrimary: () -> Void
    let onView: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                GardenPlantThumbnail(artName: plant.artName, side: 58)
                VStack(alignment: .leading, spacing: 3) {
                    Text(plant.name)
                        .font(GardenFont.rounded(17))
                        .foregroundStyle(GardenPalette.ink)
                    Text(careLogged ? "Watered today · looking good" : plant.careSummary)
                        .font(.system(size: 13))
                        .foregroundStyle(careLogged ? GardenPalette.okInk : GardenPalette.inkSecondary)
                        .contentTransition(.opacity)
                }
                Spacer(minLength: 8)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(GardenPalette.ink)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(GardenPalette.surface))
                        .overlay(Circle().stroke(GardenPalette.border, lineWidth: 1))
                }
                .buttonStyle(GardenPressStyle())
                .accessibilityLabel("Close")
            }
            if careLogged {
                Label("Care logged", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.okInk)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(GardenPalette.okSoft)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                HStack(spacing: 8) {
                    Button(plant.primaryActionTitle, action: onPrimary)
                        .buttonStyle(GardenCardButtonStyle(isProminent: true))
                    Button("View plant", action: onView)
                        .buttonStyle(GardenCardButtonStyle(isProminent: false))
                }
            }
        }
        .padding(12)
        .gardenCardSurface()
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: careLogged)
    }
}

// MARK: - Empty garden

/// Shown before the first plant is added.
struct GardenEmptyStateCard: View {
    let onSuggest: () -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(GardenPalette.forest)
                .frame(width: 56, height: 56)
                .background(Circle().fill(GardenPalette.sageSoft))
                .symbolEffect(.pulse)
                .accessibilityHidden(true)
            Text("Your beds are ready")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Text("Add your first plant and it will grow right here in your garden.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 8) {
                Button("Suggest plants", action: onSuggest)
                    .buttonStyle(GardenCardButtonStyle(isProminent: false, height: 48))
                Button("Add my plant", action: onAdd)
                    .buttonStyle(GardenCardButtonStyle(isProminent: true, height: 48))
            }
            .padding(.top, 4)
        }
        .padding(20)
        .gardenCardSurface(cornerRadius: 26)
    }
}

// MARK: - Legend

/// Explains the three dot colours.
struct GardenLegendView: View {
    var body: some View {
        HStack(spacing: 12) {
            ForEach(PlantHealth.allCases) { health in
                HStack(spacing: 5) {
                    Circle()
                        .fill(health.tint)
                        .frame(width: 8, height: 8)
                    Text(health.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(GardenPalette.ink)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(Capsule().fill(GardenPalette.canvas.opacity(0.94)))
        .overlay(Capsule().stroke(GardenPalette.wood.opacity(0.5), lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Legend: green is thriving, amber needs care, light green is recovering")
    }
}

// MARK: - Previews

#Preview("Garden panels") {
    ScrollView {
        VStack(spacing: 16) {
            GardenLegendView()
            GardenEmptyStateCard(onSuggest: {}, onAdd: {})
            if let plant = GardenPlant.samples.first {
                GardenPlantRow(plant: plant)
                GardenSelectionCard(plant: plant, onClose: {}, onPrimary: {}, onView: {})
            }
        }
        .padding()
    }
    .background(GardenPalette.canvas)
}
