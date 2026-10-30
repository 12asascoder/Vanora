import SwiftUI

struct OnboardingHeader: View {
    var title: String
    var onBack: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 52)
            HStack {
                SproutBackButton(action: onBack)
                Spacer()
            }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.compact)
    }
}

struct OnboardingMascot: View {
    var size: CGFloat = 128

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
            Image("PlantLogo")
                .resizable()
                .scaledToFit()
                .padding(size * 0.16)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    VStack {
        OnboardingHeader(title: "Where will you grow plants?", onBack: {})
        OnboardingMascot()
    }
    .sproutScreen()
}
