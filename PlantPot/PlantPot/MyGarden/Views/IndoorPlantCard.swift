import SwiftUI

/// Card for a tapped indoor plant: health, water and light at a glance, plus care actions.
struct IndoorPlantCard: View {
    let plant: GardenPlant
    let spotLabel: String
    let onClose: () -> Void
    let onLogCare: () -> Void
    let onView: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                GardenPlantThumbnail(artName: plant.artName, side: 58, tint: 0xF5F0E4)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.name)
                        .font(GardenFont.rounded(20))
                        .foregroundStyle(GardenPalette.ink)
                    Text("Living room · \(spotLabel)")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkTertiary)
                }
                Spacer(minLength: 8)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color(gardenHex: 0xF3EFE7)))
                }
                .buttonStyle(GardenPressStyle())
                .accessibilityLabel("Close")
            }
            HStack(spacing: 8) {
                stat("HEALTH", value: plant.health.title, dot: plant.health.tint)
                stat("WATER", value: plant.indoorWaterText)
                stat("LIGHT", value: plant.kind.indoorLight)
            }
            Text(plant.indoorNote)
                .font(.system(size: 14))
                .foregroundStyle(GardenPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button("Log care", action: onLogCare)
                    .buttonStyle(IndoorCardButtonStyle(isProminent: true))
                Button("View plant", action: onView)
                    .buttonStyle(IndoorCardButtonStyle(isProminent: false))
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.white))
        .shadow(color: GardenPalette.shadow.opacity(0.16), radius: 18, y: 6)
    }

    private func stat(_ title: String, value: String, dot: Color? = nil) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.6)
                .foregroundStyle(GardenPalette.inkTertiary)
            HStack(spacing: 5) {
                if let dot {
                    Circle().fill(dot).frame(width: 8, height: 8)
                }
                Text(value)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: 0xF6F3EC)))
        .accessibilityElement(children: .combine)
    }
}

/// Filled green or outlined button, as on the indoor card.
private struct IndoorCardButtonStyle: ButtonStyle {
    let isProminent: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(isProminent ? Color.white : GardenPalette.forest)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isProminent ? GardenPalette.forest : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(GardenPalette.forest, lineWidth: isProminent ? 0 : 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(GardenAnim.press, value: configuration.isPressed)
    }
}

/// "Add a plant" pill for an empty living room.
struct IndoorAddPlantButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                Text("Add a plant")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .frame(height: 44)
            .background(Capsule().fill(GardenPalette.forest))
            .shadow(color: GardenPalette.forest.opacity(0.3), radius: 8, y: 3)
        }
        .buttonStyle(GardenPressStyle())
    }
}

// MARK: - Indoor copy

extension GardenPlantKind {
    /// Short light need shown on the indoor card.
    var indoorLight: String {
        switch self {
        case .snakePlant: return "Low ok"
        case .moneyPlant: return "Medium"
        case .peaceLily, .fern: return "Indirect"
        case .tulsi, .aloeVera: return "Bright"
        case .tomato: return "Full sun"
        }
    }

    fileprivate var indoorTip: String {
        switch self {
        case .snakePlant: return "Let the soil dry out fully between waterings."
        case .moneyPlant: return "Let the vines trail and turn the planter now and then."
        case .peaceLily: return "Keep the soil lightly moist."
        case .fern: return "Mist the fronds and keep the soil evenly damp."
        case .tulsi: return "Pinch the tips so it stays bushy."
        case .aloeVera: return "Water deeply, then let it dry out."
        case .tomato: return "Give it the sunniest spot you have."
        }
    }
}

extension GardenPlant {
    var indoorWaterText: String {
        let days = daysUntilWatering()
        switch days {
        case ...0: return "Today"
        case 1: return "1 day"
        default: return "\(days) days"
        }
    }

    var indoorNote: String {
        let lead: String
        switch health {
        case .thriving: lead = "Thriving here."
        case .recovering: lead = "Recovering well."
        case .needsCare: lead = "Needs a little attention."
        }
        return "\(lead) \(kind.indoorTip)"
    }
}
