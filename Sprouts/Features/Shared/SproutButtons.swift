import SwiftUI

struct SproutPrimaryButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: {
            guard enabled else { return }
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(SproutTheme.Typeface.button())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(enabled ? SproutTheme.primary : SproutTheme.primary.opacity(0.4))
                .clipShape(Capsule())
        })
        .disabled(enabled == false)
        .buttonStyle(.plain)
    }
}

struct SproutSecondaryButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Text(title)
                .font(SproutTheme.Typeface.button())
                .foregroundStyle(SproutTheme.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(SproutTheme.locationRing)
                .clipShape(Capsule())
        })
        .buttonStyle(.plain)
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
                    .font(SproutTheme.Typeface.button())
            }
            .foregroundStyle(SproutTheme.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(SproutTheme.card)
            .clipShape(Capsule())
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
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(SproutTheme.primary)
                .clipShape(Circle())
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
                .foregroundStyle(SproutTheme.textPrimary)
                .frame(width: SproutTheme.Size.backButton, height: SproutTheme.Size.backButton)
                .background(SproutTheme.card)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.06), radius: 8, y: 2)
        })
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }
}

struct SproutScreenHeader: View {
    var title: String
    var onBack: (() -> Void)?

    var body: some View {
        HStack(spacing: SproutTheme.Space.compact) {
            if let onBack {
                SproutBackButton(action: onBack)
            }
            Text(title)
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.compact)
    }
}
