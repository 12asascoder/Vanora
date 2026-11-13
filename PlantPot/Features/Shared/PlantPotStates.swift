import SwiftUI

struct EmptyStateView: View {
    var title: String
    var message: String
    var systemImage: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(PlantPotChrome.card.opacity(0.96))
                    .frame(width: 120, height: 120)
                    .overlay(Circle().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
                Image(systemName: systemImage)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(PlantPotChrome.forest)
            }
            Text(title)
                .font(PlantPotChrome.heading(20))
                .foregroundColor(PlantPotChrome.ink)
            Text(message)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PlantPotTheme.Space.wide)
            if let actionTitle, let action {
                PlantPotPrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, PlantPotTheme.Space.huge)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LoadingStateView: View {
    var message: String = "Growing something useful…"

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(PlantPotChrome.forest)
            Text(message)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorStateView: View {
    var message: String
    var retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 32))
                .foregroundColor(PlantPotChrome.needsCare)
            Text("We hit a snag")
                .font(PlantPotChrome.heading(20))
                .foregroundColor(PlantPotChrome.ink)
            Text(message)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PlantPotTheme.Space.wide)
            PlantPotPrimaryButton(title: "Try again", action: retry)
                .padding(.horizontal, PlantPotTheme.Space.huge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FilterChip: View {
    var title: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(selected ? .white : PlantPotChrome.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(selected ? PlantPotChrome.forest : PlantPotChrome.card.opacity(0.96))
                )
                .overlay(
                    Capsule().stroke(PlantPotChrome.forest.opacity(selected ? 0 : 0.12), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews
#Preview("Plant Pot states") {
    VStack(spacing: 24) {
        EmptyStateView(
            title: "No plants yet",
            message: "Add your first plant to start care.",
            systemImage: "leaf",
            actionTitle: "Add plant",
            action: {}
        )
        .frame(height: 220)
        LoadingStateView()
            .frame(height: 120)
        ErrorStateView(message: "Couldn’t load garden.", retry: {})
            .frame(height: 180)
        FilterChip(title: "Thriving", selected: true, action: {})
    }
    .padding()
    .background(PlantPotChrome.cream)
}
