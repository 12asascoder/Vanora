import SwiftUI

struct GardenLinkCard: View {
    @Environment(\.colorScheme) private var scheme
    var link: GardenLinkState
    var plants: [CareGardenPlant]
    var onAdd: () -> Void
    var onSkip: () -> Void
    var onSelect: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Link to My Garden")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.muted(scheme))
            switch link {
            case .linked(let plant):
                linkedRow(plant)
            case .suggestAdd(let name):
                missingRow(name)
            case .skipped:
                skippedRow
            }
        }
    }

    private func linkedRow(_ plant: CareGardenPlant) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(Theme.chip)
                .frame(width: 36, height: 36)
                .background(Theme.primary, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.displayTitle)
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Text("\(plant.room) · Auto-linked")
                    .font(.caption)
                    .foregroundStyle(Theme.muted(scheme))
            }
            Spacer(minLength: 8)
            changeMenu
        }
        .padding(10)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Linked to \(plant.displayTitle) in \(plant.room)")
    }

    private func missingRow(_ name: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf")
                .foregroundStyle(Theme.primary)
                .frame(width: 36, height: 36)
                .background(Theme.chip, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("Not in My Garden")
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Text("Add \(name)?")
                    .font(.caption)
                    .foregroundStyle(Theme.muted(scheme))
            }
            Spacer(minLength: 8)
            Button("Add", action: onAdd)
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.primary)
                .padding(.horizontal, 12)
                .frame(minHeight: 36)
                .background(Theme.chip, in: Capsule())
        }
        .padding(10)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var skippedRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf")
                .foregroundStyle(Theme.primary)
                .frame(width: 36, height: 36)
                .background(Theme.chip, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(plants.isEmpty ? "Not linked" : "Choose a garden plant")
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Text(
                    plants.isEmpty
                        ? "Recovery won’t attach to a garden plant"
                        : "Pick which garden plant this photo belongs to."
                )
                .font(.caption)
                .foregroundStyle(Theme.muted(scheme))
            }
            Spacer(minLength: 8)
            if plants.isEmpty {
                Button("Add", action: onAdd)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.primary)
            } else {
                changeMenu
            }
        }
        .padding(10)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var changeMenu: some View {
        Menu {
            Button("Not in garden", action: onSkip)
            ForEach(plants) { plant in
                Button("\(plant.displayTitle) · \(plant.room)") {
                    onSelect(plant.id)
                }
            }
        } label: {
            Text("Change")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.primary)
        }
        .accessibilityLabel("Change garden plant")
    }
}

// MARK: - Previews
#Preview("Garden link") {
    GardenLinkCard(
        link: .suggestAdd("Cherry tomato"),
        plants: MockPlantData.starterGarden(),
        onAdd: {},
        onSkip: {},
        onSelect: { _ in }
    )
    .padding()
    .background(PlantPotChrome.cream)
}
