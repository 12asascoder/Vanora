import SwiftUI

/// Small paper-tag label that floats above the selected plant.
struct PlantLabelView: View {
    let plant: SceneGardenPlant
    let onCare: () -> Void

    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Circle().fill(plant.status.dotColor).frame(width: 7, height: 7)
                Text(plant.name)
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundColor(Palette.ink)
            }
            Text(plant.status.title)
                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                .foregroundColor(Palette.ink.opacity(0.6))

            if plant.status != .healthy {
                Button(action: onCare) {
                    Text(plant.status == .affected ? "Water & tend" : "Keep nurturing")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Palette.terracotta))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Give care to \(plant.name)")
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.cream)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                )
                .shadow(color: Palette.soilDark.opacity(0.25), radius: 6, x: 0, y: 3)
        )
        .overlay(alignment: .bottom) {
            LabelPointer()
                .fill(Palette.cream)
                .frame(width: 12, height: 7)
                .offset(y: 6.5)
        }
        .fixedSize()
    }
}

private struct LabelPointer: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
