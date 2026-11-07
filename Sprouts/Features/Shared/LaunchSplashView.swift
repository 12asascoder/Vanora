import SwiftUI
import UIKit

/// In-app splash — identical to the system `PlantPotSplash` frame (cream + icon + title).
/// No lime launch color is used anywhere.
struct LaunchSplashView: View {
    var body: some View {
        ZStack {
            Color("PlantPotCream").ignoresSafeArea()

            // Prefer the exact system launch still so handoff is invisible.
            if UIImage(named: "PlantPotSplash") != nil {
                Image("PlantPotSplash")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
            } else {
                fallbackSplash
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(SproutConstants.appName). \(SproutConstants.appTagline)")
    }

    private var fallbackSplash: some View {
        ZStack {
            PlantPotChrome.cream.ignoresSafeArea()
            RadialGradient(
                colors: [
                    PlantPotChrome.sage.opacity(0.28),
                    PlantPotChrome.cream.opacity(0.05),
                    PlantPotChrome.cream
                ],
                center: UnitPoint(x: 0.5, y: 0.40),
                startRadius: 20,
                endRadius: 340
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                if UIImage(named: "LaunchLogo") != nil {
                    Image("LaunchLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 112, height: 112)
                } else {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(PlantPotChrome.forest)
                        .frame(width: 112, height: 112)
                }
                Text(SproutConstants.appName)
                    .font(PlantPotChrome.title(34))
                    .foregroundColor(PlantPotChrome.forest)
                Text(SproutConstants.appTagline)
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }
            .offset(y: -24)
        }
    }
}

#Preview {
    LaunchSplashView()
}
