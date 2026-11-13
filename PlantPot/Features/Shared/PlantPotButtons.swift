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
            Image(systemName: "chevron.backward")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        })
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .accessibilityLabel("Back")
    }
}

/// Native Liquid Glass skip control for onboarding toolbars.
struct PlantPotSkipButton: View {
    var title: String = "Skip"
    var action: () -> Void

    var body: some View {
        Button(title, action: {
            Haptics.tap()
            action()
        })
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(GardenPalette.ink)
        .padding(.horizontal, 16)
        .frame(height: 44)
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Capsule())
        .accessibilityLabel(title)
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
