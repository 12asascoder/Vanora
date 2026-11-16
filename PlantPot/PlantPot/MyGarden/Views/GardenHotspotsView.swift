import SwiftUI

// MARK: - Garden hotspots

/// Tappable cottage (full silhouette), clinic shed and fertiliser station.
struct GardenHotspotsView: View {
    let viewport: GardenViewport
    var showsHouseColorFill: Bool = false
    let onEnterHouse: () -> Void
    let onOpenDoctor: () -> Void
    let onOpenFertiliser: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            houseHotspot

            Button(action: onOpenDoctor) {
                Color.clear
                    .frame(width: 72, height: 72)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(ScenePoint(xUnits: 18, yUnits: 128)))
            .accessibilityLabel("Open plant doctor")

            Button(action: onOpenFertiliser) {
                Color.clear
                    .frame(width: 72, height: 72)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(ScenePoint(xUnits: 78, yUnits: 128)))
            .accessibilityLabel("Open fertiliser")
        }
        .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
    }

    /// Whole cottage — one tap anywhere on roof, walls, door or porch steps inside.
    private var houseHotspot: some View {
        Button(action: onEnterHouse) {
            ZStack {
                if showsHouseColorFill {
                    RoundedRectangle(cornerRadius: viewport.length(6), style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(gardenHex: 0xFFF3C4).opacity(0.85),
                                    Color(gardenHex: 0xFFA726).opacity(0.60),
                                    Color(gardenHex: 0xE65100).opacity(0.35)
                                ],
                                center: .center,
                                startRadius: viewport.length(2),
                                endRadius: viewport.length(22)
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: viewport.length(6), style: .continuous)
                                .stroke(Color(gardenHex: 0xFFE082).opacity(0.75), lineWidth: 2)
                        )
                        .shadow(color: Color(gardenHex: 0xFFA726).opacity(0.55), radius: 14)
                } else {
                    Color.clear
                }
            }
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
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Text("Living room")
                        .font(GardenFont.rounded(28))
                        .foregroundStyle(GardenPalette.ink)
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
                    Color(gardenHex: 0xFBF6EC).opacity(0.97),
                    Color(gardenHex: 0xFBF6EC).opacity(0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
        }
    }
}
