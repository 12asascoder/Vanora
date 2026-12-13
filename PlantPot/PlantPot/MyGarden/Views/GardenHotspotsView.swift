import SwiftUI

// MARK: - Garden hotspots

/// Tappable cottage (full silhouette), clinic stall and fertiliser station.
/// Both stations stand beside the cottage, so their targets stay put when beds are added below.
struct GardenHotspotsView: View {
    let viewport: GardenViewport
    let onEnterHouse: () -> Void
    let onOpenDoctor: () -> Void
    let onOpenFertiliser: () -> Void

    /// The stations are drawn smaller beside the cottage; this keeps each target easy to tap
    /// without reaching over the neighbouring station.
    private static let stationTarget: CGFloat = 56

    var body: some View {
        ZStack(alignment: .topLeading) {
            houseHotspot

            Button(action: onOpenDoctor) {
                Color.clear
                    .frame(width: Self.stationTarget, height: Self.stationTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(GardenStations.clinicHotspot))
            .accessibilityLabel("Open plant doctor")

            Button(action: onOpenFertiliser) {
                Color.clear
                    .frame(width: Self.stationTarget, height: Self.stationTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(GardenStations.compostHotspot))
            .accessibilityLabel("Open fertiliser")
        }
        .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
    }

    /// Whole cottage — one tap anywhere on roof, walls, door or porch steps inside.
    private var houseHotspot: some View {
        Button(action: onEnterHouse) {
            Color.clear
            .frame(
                width: viewport.length(GardenHouseHotspot.width),
                height: viewport.length(GardenHouseHotspot.height)
            )
            .contentShape(RoundedRectangle(cornerRadius: viewport.length(4), style: .continuous))
        }
        .buttonStyle(.plain)
        .position(viewport.screenPoint(GardenHouseHotspot.center))
        .accessibilityLabel("Step inside the house")
        .accessibilityHint("Shows your indoor plants")
    }
}

// MARK: - Indoor header

/// Back to garden, room title and plant count — matches the indoor garden reference.
struct IndoorGardenHeader: View {
    let plantCount: Int
    /// Helper line under the title; hidden while a plant card is open.
    var hint: String?
    var isNight = false
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Garden")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 14)
                    .frame(height: 40)
                    .background(Capsule().fill(Color.white.opacity(0.92)))
                    .overlay(Capsule().stroke(GardenPalette.border, lineWidth: 1))
                }
                .buttonStyle(GardenPressStyle())
                .accessibilityLabel("Back to the garden")

                VStack(alignment: .leading, spacing: 2) {
                    Text("INDOOR GARDEN · \(plantCount) \(plantCount == 1 ? "PLANT" : "PLANTS")")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.6)
                        .foregroundStyle(isNight ? GardenPalette.surface.opacity(0.7) : GardenPalette.inkSecondary)
                    Text("Living room")
                        .font(GardenFont.rounded(28))
                        .foregroundStyle(isNight ? GardenPalette.surface : GardenPalette.ink)
                }
                Spacer(minLength: 0)
            }

            if let hint {
                HStack(spacing: 8) {
                    Image(systemName: "hand.point.up.left")
                        .font(.system(size: 12, weight: .semibold))
                    Text(hint)
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundStyle(GardenPalette.ink)
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Capsule().fill(Color.white.opacity(0.92)))
                .overlay(Capsule().stroke(GardenPalette.border, lineWidth: 1))
                .frame(maxWidth: .infinity)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .background(alignment: .top) {
            LinearGradient(
                colors: [
                    (isNight ? GardenTimeOfDay.nightSky : Color(gardenHex: 0xFBF6EC)).opacity(0.97),
                    (isNight ? GardenTimeOfDay.nightSky : Color(gardenHex: 0xFBF6EC)).opacity(0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
        }
    }
}
