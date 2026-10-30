import SwiftUI

struct LaunchSplashView: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            SproutTheme.background
                .ignoresSafeArea()
            Circle()
                .fill(Color.white.opacity(pulse ? 0.28 : 0.52))
                .frame(width: 168, height: 168)
                .scaleEffect(pulse ? 1.08 : 1)
            Image("PlantLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .scaleEffect(pulse ? 1.04 : 1)
                .accessibilityLabel("Sprout")
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.78).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

#Preview {
    LaunchSplashView()
}
