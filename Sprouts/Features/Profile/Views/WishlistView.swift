import SwiftUI

struct WishlistView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private var items: [GardenPlant] {
        store.plants.filter(\.isWishlisted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SproutScreenHeader(title: "My wishlist") { dismiss() }
            if items.isEmpty {
                empty
            } else {
                Text("\(items.count) saved")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                    .padding(.horizontal, SproutTheme.Space.screen)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(items) { plant in
                            WishlistCard(plant: plant, store: store)
                                .transition(.opacity.combined(with: .move(edge: .trailing)))
                        }
                    }
                    .padding(.horizontal, SproutTheme.Space.screen)
                    .padding(.bottom, 28)
                    .animation(.easeInOut(duration: 0.25), value: items.count)
                }
            }
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private var empty: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "bookmark")
                .font(.system(size: 36, weight: .semibold))
                .foregroundColor(PlantPotChrome.forest)
                .padding(22)
                .background(Circle().fill(PlantPotChrome.sage.opacity(0.35)))
            Text("Your wishlist is empty")
                .font(PlantPotChrome.heading(20))
                .foregroundColor(PlantPotChrome.ink)
            Text("Save plants you love and find them here whenever you’re ready to grow.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            SproutPrimaryButton(title: "Explore plants") {
                dismiss()
            }
            .padding(.horizontal, 48)
            Spacer()
        }
    }
}

struct WishlistCard: View {
    var plant: GardenPlant
    @Bindable var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(plant.displayTitle)
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(plant.scientificName)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        store.toggleWishlist(plant)
                    }
                } label: {
                    Text("Remove")
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.forest)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(PlantPotChrome.card))
                        .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        if plant.isWishlisted {
                            store.toggleWishlist(plant)
                        }
                    }
                } label: {
                    Text("Add to garden")
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(PlantPotChrome.forest))
                }
                .buttonStyle(.plain)
            }
        }
        .sproutCard()
    }
}

#Preview {
    WishlistView(store: .preview)
        .environmentObject(GardenStore())
}
