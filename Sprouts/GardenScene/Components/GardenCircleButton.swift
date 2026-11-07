import SwiftUI

enum GardenCircleGlyph {
    case plus
    case person
}

struct GardenCircleButton: View {
    var kind: GardenCircleGlyph
    var accessibilityName: String
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Circle()
                .fill(PlantPotChrome.forest)
                .frame(width: 40, height: 40)
                .overlay {
                    Group {
                        switch kind {
                        case .plus:
                            PlusGlyph()
                                .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                .frame(width: 14, height: 14)
                        case .person:
                            PersonGlyph()
                                .stroke(Color.white, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                                .frame(width: 14, height: 14)
                        }
                    }
                }
                .shadow(color: Palette.soilDark.opacity(0.2), radius: 4, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityName)
    }
}

private struct PlusGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private struct PersonGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(
            in: CGRect(
                x: rect.midX - rect.width * 0.22,
                y: rect.minY,
                width: rect.width * 0.44,
                height: rect.height * 0.44
            )
        )
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.midY)
        )
        return path
    }
}
