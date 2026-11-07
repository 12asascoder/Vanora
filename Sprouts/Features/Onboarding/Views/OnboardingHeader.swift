import SwiftUI

struct OnboardingHeader: View {
    var title: String
    var onBack: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .font(GardenType.serifTitle(24))
                .foregroundColor(Palette.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 52)
            HStack {
                GardenBackChip(action: onBack)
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
        GardenMascotSprout(size: size)
    }
}

#Preview {
    VStack {
        OnboardingHeader(title: "Where will you grow plants?", onBack: {})
        OnboardingMascot()
    }
}
