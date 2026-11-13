import SwiftUI

struct PlantPotSaveButton: View {
    var title: String = "Save & Leave"
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            HStack(spacing: 8) {
                Image(systemName: "bookmark")
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(PlantPotChrome.heading(16))
            }
            .foregroundColor(PlantPotChrome.forest)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
            .padding(.vertical, 14)
            .background(Capsule().fill(PlantPotChrome.card))
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
        })
        .buttonStyle(.plain)
    }
}

struct PlantPotCircleIconButton: View {
    var systemName: String
    var accessibilityName: String
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(Circle().fill(PlantPotChrome.forest))
                .shadow(color: PlantPotChrome.ink.opacity(0.16), radius: 4, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityName)
    }
}

struct PlantPotBackButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(PlantPotChrome.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(PlantPotChrome.card.opacity(0.96)))
                .overlay(Circle().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
                .shadow(color: PlantPotChrome.ink.opacity(0.08), radius: 6, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }
}

struct PlantPotScreenHeader: View {
    var title: String
    var onBack: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            if let onBack {
                PlantPotBackButton(action: onBack)
            }
            Text(title)
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
        }
        .padding(.horizontal, PlantPotTheme.Space.screen)
        .padding(.top, PlantPotTheme.Space.compact)
    }
}

#Preview("Plant Pot buttons") {
    VStack(spacing: 16) {
        PlantPotPrimaryButton(title: "Continue", action: {})
        PlantPotSecondaryButton(title: "Skip", action: {})
        PlantPotSaveButton(action: {})
        PlantPotCircleIconButton(systemName: "plus", accessibilityName: "Add", action: {})
        PlantPotScreenHeader(title: "Doctor", onBack: {})
    }
    .padding()
    .background(PlantPotChrome.cream)
}
