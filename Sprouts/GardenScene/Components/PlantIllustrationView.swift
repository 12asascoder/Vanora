import SwiftUI

enum PlantBase { case soil, pot }

/// A complete layered plant: contact shadow, soil mound or terracotta pot, and animated leaves.
/// The view is square (`height` × `height`) and its bottom-centre is the soil contact point.
struct PlantIllustrationView: View {
    let kind: PlantKind
    var status: PlantStatus
    var height: CGFloat
    var growth: Double = 1
    var base: PlantBase = .soil
    var phase: Double = 0

    var body: some View {
        let leafH = base == .pot ? height * 0.74 : height * 0.92
        let lift = base == .pot ? height * 0.23 : height * 0.045
        let specs = PlantBlueprint.leaves(for: kind, status: status, phase: phase)

        ZStack(alignment: .bottom) {
            // Soft contact shadow without blur filters (blur was a major GPU cost × plant count).
            Ellipse()
                .fill(Color(hex: 0x3B2A1A, opacity: base == .pot ? 0.16 : 0.12))
                .frame(width: height * (base == .pot ? 0.62 : 0.8), height: height * 0.15)
                .offset(y: height * 0.03)

            if kind == .tomato {
                stake(leafH: leafH).padding(.bottom, lift)
            }

            if base == .pot {
                PotView(width: height * 0.54, height: height * 0.27)
            } else {
                SoilMound(width: height * 0.6, height: height * 0.13)
            }

            AnimatedLeavesView(specs: specs, height: leafH, status: status, growth: growth)
                .padding(.bottom, lift)
        }
        .frame(width: height, height: height, alignment: .bottom)
    }

    private func stake(leafH: CGFloat) -> some View {
        ZStack(alignment: .top) {
            Capsule()
                .fill(LinearGradient(colors: [Palette.woodLight, Palette.woodDark],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(width: max(1.2, height * 0.035), height: leafH * 1.0)
            Capsule().fill(Palette.cream.opacity(0.85))
                .frame(width: height * 0.09, height: max(1, height * 0.014))
                .offset(y: leafH * 0.38)
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .offset(x: height * 0.2)
    }
}

// MARK: - Bases

struct SoilMound: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            Ellipse()
                .fill(LinearGradient(colors: [Palette.soil.lighter(0.1), Palette.soilDark],
                                     startPoint: .top, endPoint: .bottom))
            Ellipse()
                .fill(Palette.soil.lighter(0.18).opacity(0.5))
                .frame(width: width * 0.45, height: height * 0.35)
                .offset(x: -width * 0.12, y: -height * 0.15)
        }
        .frame(width: width, height: height)
    }
}

struct PotView: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: height * 0.14)
                .fill(LinearGradient(colors: [Palette.terracotta.lighter(0.25), Palette.terracotta],
                                     startPoint: .top, endPoint: .bottom))
                .overlay(
                    Ellipse().fill(Palette.soilDark)
                        .frame(width: width * 0.86, height: height * 0.14)
                        .offset(y: -height * 0.1)
                )
                .frame(width: width, height: height * 0.3)
            TrapezoidShape(taper: 0.78)
                .fill(LinearGradient(colors: [Palette.terracotta, Palette.terracotta.darker(0.22)],
                                     startPoint: .leading, endPoint: .trailing))
                .overlay(
                    Capsule().fill(Color.white.opacity(0.18))
                        .frame(width: width * 0.07, height: height * 0.45)
                        .offset(x: -width * 0.22)
                )
                .frame(width: width * 0.88, height: height * 0.7)
        }
        .frame(width: width, height: height)
    }
}
