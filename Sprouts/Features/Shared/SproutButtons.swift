import SwiftUI

struct SproutPrimaryButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        PlantPotPrimaryButton(title: title, enabled: enabled, action: action)
    }
}

struct SproutSecondaryButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        PlantPotSecondaryButton(title: title, action: action)
    }
}

struct SproutSaveButton: View {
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
            .padding(.vertical, 14)
            .background(Capsule().fill(PlantPotChrome.card))
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
        })
        .buttonStyle(.plain)
    }
}

struct SproutCircleIconButton: View {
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
                .frame(width: 40, height: 40)
                .background(Circle().fill(PlantPotChrome.forest))
                .shadow(color: PlantPotChrome.ink.opacity(0.16), radius: 4, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityName)
    }
}

struct SproutBackButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(PlantPotChrome.ink)
                .frame(width: 40, height: 40)
                .background(Circle().fill(PlantPotChrome.card.opacity(0.96)))
                .overlay(Circle().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
                .shadow(color: PlantPotChrome.ink.opacity(0.08), radius: 6, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }
}

struct SproutScreenHeader: View {
    var title: String
    var onBack: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            if let onBack {
                SproutBackButton(action: onBack)
            }
            Text(title)
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.compact)
    }
}

// MARK: - Previews
#Preview("Sprout buttons") {
    VStack(spacing: 16) {
        SproutPrimaryButton(title: "Continue", action: {})
        SproutSecondaryButton(title: "Skip", action: {})
        SproutSaveButton(action: {})
        SproutCircleIconButton(systemName: "plus", accessibilityName: "Add", action: {})
        SproutScreenHeader(title: "Doctor", onBack: {})
    }
    .padding()
    .background(PlantPotChrome.cream)
}
