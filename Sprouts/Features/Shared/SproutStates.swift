import SwiftUI

struct EmptyStateView: View {
    var title: String
    var message: String
    var systemImage: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            ZStack {
                Circle()
                    .fill(SproutTheme.card)
                    .frame(width: 120, height: 120)
                Image(systemName: systemImage)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
            }
            Text(title)
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(message)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, SproutTheme.Space.wide)
            if let actionTitle, let action {
                SproutPrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, SproutTheme.Space.huge)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LoadingStateView: View {
    var message: String = "Growing something useful…"

    var body: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            ProgressView()
                .tint(SproutTheme.primary)
            Text(message)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorStateView: View {
    var message: String
    var retry: () -> Void

    var body: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 32))
                .foregroundStyle(SproutTheme.attention)
            Text("We hit a snag")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(message)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, SproutTheme.Space.wide)
            SproutPrimaryButton(title: "Try again", action: retry)
                .padding(.horizontal, SproutTheme.Space.huge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FilterChip: View {
    var title: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.selection()
            action()
        }, label: {
            Text(title)
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(selected ? .white : SproutTheme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(selected ? SproutTheme.chipSelected : SproutTheme.chipUnselected)
                .clipShape(Capsule())
        })
        .buttonStyle(.plain)
    }
}
