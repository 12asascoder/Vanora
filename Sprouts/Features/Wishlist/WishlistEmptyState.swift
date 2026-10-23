// xcode: set sdk=iOS

import SwiftUI

struct WishlistEmptyState: View {
    var onExplore: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            sproutMark
            Text("Your Wishlist is empty")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
                .multilineTextAlignment(.center)
            Text("Save plants you love and find them here whenever you're ready to grow your garden.")
                .font(.subheadline)
                .foregroundStyle(Theme.gardenSubtitle)
                .multilineTextAlignment(.center)
            PrimaryCapsuleButton(
                title: "Explore Plants",
                symbolName: "safari",
                action: onExplore
            )
            tipCard
        }
        .padding(.top, 28)
    }

    private var sproutMark: some View {
        ZStack(alignment: .bottomTrailing) {
            Circle()
                .fill(Theme.gardenCard.opacity(0.72))
                .frame(width: 168, height: 168)
            VStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(Theme.gardenPrimary)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Theme.gardenMutedGreen.opacity(0.85))
                    .frame(width: 42, height: 18)
            }
            Image(systemName: "bookmark.fill")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white)
                .frame(width: 34, height: 34)
                .background(Theme.gardenPrimary, in: Circle())
                .offset(x: 4, y: 4)
        }
        .accessibilityHidden(true)
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 36, height: 36)
                .background(Theme.gardenIconFill, in: Circle())
                .accessibilityHidden(true)
            tipText
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            Theme.gardenCardSoft,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.card, style: .continuous)
        )
    }

    private var tipText: some View {
        Text(tipAttributed)
            .font(.subheadline)
            .foregroundStyle(Theme.gardenSubtitle)
    }

    private var tipAttributed: AttributedString {
        var text = AttributedString(
            "Pro Tip: Tap the bookmark on any plant card during discovery to keep it handy here."
        )
        if let range = text.range(of: "Pro Tip:") {
            text[range].font = .subheadline.weight(.bold)
            text[range].foregroundColor = Theme.gardenInk
        }
        return text
    }
}
