import SwiftUI

struct WishlistView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private var items: [GardenPlant] {
        store.plants.filter(\.isWishlisted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "My Wishlist") { dismiss() }
            if items.isEmpty {
                empty
            } else {
                Text("\(items.count) item\(items.count == 1 ? "" : "s") saved")
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
                    .padding(.horizontal, SproutTheme.Space.screen)
                ScrollView {
                    VStack(spacing: SproutTheme.Space.medium) {
                        ForEach(items) { plant in
                            WishlistCard(plant: plant, store: store)
                        }
                    }
                    .padding(.horizontal, SproutTheme.Space.screen)
                    .padding(.bottom, 28)
                }
            }
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private var empty: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            Spacer()
            ZStack {
                Circle()
                    .fill(SproutTheme.card)
                    .frame(width: 140, height: 140)
                Image("PlantLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
            }
            Text("Your Wishlist is empty")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text("Save plants you love and find them here whenever you’re ready to grow your garden.")
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            SproutPrimaryButton(title: "Explore Plants") {
                dismiss()
            }
            .padding(.horizontal, 48)
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(SproutTheme.primary)
                Text("Pro Tip: Tap the bookmark on any plant card during discovery to keep it handy here.")
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            .padding()
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .padding(.horizontal, SproutTheme.Space.screen)
            Spacer()
        }
    }
}

struct WishlistCard: View {
    var plant: GardenPlant
    @Bindable var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.compact) {
            ZStack(alignment: .topTrailing) {
                Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.photo, style: .continuous))
                Button {
                    store.toggleWishlist(plant)
                } label: {
                    Image(systemName: "bookmark.fill")
                        .foregroundStyle(SproutTheme.primary)
                        .padding(10)
                        .background(SproutTheme.card)
                        .clipShape(Circle())
                }
                .padding(10)
            }
            Text(plant.room.lowercased().contains("balcony") || plant.room.lowercased().contains("garden")
                 ? "Outdoor Plant" : "Indoor Plant")
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.primary)
            Text(plant.displayTitle)
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(plant.scientificName)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
            SproutPrimaryButton(title: "View Plant") {
                store.toggleWishlist(plant)
                store.toggleWishlist(plant)
            }
        }
        .sproutCard()
    }
}

#Preview {
    WishlistView(store: .preview)
}
