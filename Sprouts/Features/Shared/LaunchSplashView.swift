import SwiftUI

struct LaunchSplashView: View {
    @StateObject private var gardenStore = GardenStore()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appear = false

    private let brandGreen = Color(hex: 0x3D6B3D)

    var body: some View {
        ZStack {
            GardenAnimationView(
                store: gardenStore,
                moment: .overview,
                showsLegend: false,
                allowsInteraction: false,
                contentMode: .fill
            )
            .accessibilityHidden(true)

            // Soft cream wash so scenery stays full-bleed but branding stays readable.
            LinearGradient(
                colors: [
                    Color.white.opacity(0.72),
                    Palette.cream.opacity(0.78),
                    Color.white.opacity(0.74)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)

            VStack(spacing: 18) {
                appIcon
                    .scaleEffect(reduceMotion ? 1 : (appear ? 1 : 0.92))
                    .opacity(appear || reduceMotion ? 1 : 0)

                Text("Plant Pot")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(brandGreen)

                Text("Your little world of growing possibilities")
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(Palette.ink.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Plant Pot. Your little world of growing possibilities")
        }
        .onAppear {
            guard reduceMotion == false else {
                appear = true
                return
            }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }

    private var appIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(brandGreen)
                .frame(width: 112, height: 112)
                .shadow(color: Palette.soilDark.opacity(0.18), radius: 10, x: 0, y: 4)

            WhiteSproutMark()
                .fill(Color.white)
                .frame(width: 54, height: 54)
                .offset(y: 2)
        }
        .accessibilityHidden(true)
    }
}

/// Minimal two-leaf sprout for the Plant Pot app icon (code-drawn).
private struct WhiteSproutMark: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let stemTop = CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.18)
        let stemBottom = CGPoint(x: rect.midX, y: rect.maxY)

        path.move(to: stemBottom)
        path.addLine(to: stemTop)

        // Left leaf
        path.move(to: CGPoint(x: rect.midX, y: rect.midY + rect.height * 0.02))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.28),
            control: CGPoint(x: rect.minX + rect.width * 0.05, y: rect.midY + rect.height * 0.18)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.midY - rect.height * 0.08),
            control: CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.08)
        )

        // Right leaf
        path.move(to: CGPoint(x: rect.midX, y: rect.midY + rect.height * 0.02))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.minY + rect.height * 0.28),
            control: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.midY + rect.height * 0.18)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.midY - rect.height * 0.08),
            control: CGPoint(x: rect.maxX - rect.width * 0.22, y: rect.minY + rect.height * 0.08)
        )

        return path
    }
}

#Preview {
    LaunchSplashView()
}
