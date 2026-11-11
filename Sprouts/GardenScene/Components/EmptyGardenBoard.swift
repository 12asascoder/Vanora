import SwiftUI

/// Wooden sign that appears among the empty beds when the garden has no plants.
struct EmptyGardenBoard: View {
    var unit: CGFloat

    /// Between the four beds, slightly above the front row.
    private let scenePoint = CGPoint(x: 50, y: 96)

    var body: some View {
        ZStack {
            // Posts
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Palette.woodDark)
                .frame(width: 3.2 * unit, height: 18 * unit)
                .offset(x: -18 * unit, y: 6 * unit)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Palette.woodDark)
                .frame(width: 3.2 * unit, height: 18 * unit)
                .offset(x: 18 * unit, y: 6 * unit)

            // Board face
            RoundedRectangle(cornerRadius: 4 * unit, style: .continuous)
                .fill(Palette.woodMid)
                .frame(width: 44 * unit, height: 16 * unit)
                .overlay(
                    RoundedRectangle(cornerRadius: 4 * unit, style: .continuous)
                        .stroke(Palette.woodDark.opacity(0.55), lineWidth: 1.2)
                )
                .overlay(
                    VStack(spacing: 2 * unit) {
                        Text("NO PLANTS FOUND")
                            .font(.system(size: 5.2 * unit, weight: .bold, design: .rounded))
                            .foregroundColor(Palette.cream)
                            .tracking(0.6)
                        Text("Add a plant to fill these beds")
                            .font(.system(size: 3.4 * unit, weight: .medium, design: .rounded))
                            .foregroundColor(Palette.cream.opacity(0.85))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 3 * unit)
                )
                .shadow(color: Palette.soilDark.opacity(0.25), radius: 2 * unit, y: unit)
        }
        .position(x: scenePoint.x * unit, y: scenePoint.y * unit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("No plants found. Add a plant to fill these beds.")
    }
}
