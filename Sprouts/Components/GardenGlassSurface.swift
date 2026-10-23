// xcode: set sdk=iOS

import SwiftUI

enum GardenGlassMotion {
    static let spring = Animation.spring(response: 0.42, dampingFraction: 0.78)
}

enum GardenGlassShape {
    case capsule
    case circle
}

struct GardenGlassSurface: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var shape: GardenGlassShape
    var tint: Color
    var fallback: Color

    func body(content: Content) -> some View {
        Group {
            if reduceTransparency {
                opaqueSurface(content)
            } else {
                liquidSurface(content)
            }
        }
    }

    private func opaqueSurface(_ content: Content) -> some View {
        content
            .background(fallback, in: fallbackShape)
            .shadow(color: Color.black.opacity(0.08), radius: 16, y: 6)
    }

    private func liquidSurface(_ content: Content) -> some View {
        content.glassEffect(
            .regular.tint(tint).interactive(),
            in: glassShape
        )
    }

    private var fallbackShape: AnyShape {
        switch shape {
        case .capsule:
            return AnyShape(Capsule())
        case .circle:
            return AnyShape(Circle())
        }
    }

    private var glassShape: AnyShape {
        fallbackShape
    }
}

extension View {
    func gardenGlass(shape: GardenGlassShape, tint: Color, fallback: Color) -> some View {
        modifier(GardenGlassSurface(shape: shape, tint: tint, fallback: fallback))
    }
}
