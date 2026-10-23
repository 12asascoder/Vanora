// xcode: set sdk=iOS

import SwiftUI

struct WishlistView: View {
    @State private var showsFilled: Bool

    init(showsFilled: Bool = GardenMockData.showsFilledWishlist) {
        _showsFilled = State(initialValue: showsFilled)
    }

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                GardenNavHeader(
                    title: "My Wishlist",
                    subtitle: showsFilled ? "2 item saved" : nil
                )
                if showsFilled {
                    WishlistFilledState(items: GardenMockData.wishlistItems)
                } else {
                    WishlistEmptyState(onExplore: { showsFilled = true })
                }
            }
        }
    }
}

#if DEBUG
#Preview("Wishlist Empty") {
    NavigationStack {
        WishlistView(showsFilled: false)
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
            }
    }
}

#Preview("Wishlist Filled") {
    NavigationStack {
        WishlistView(showsFilled: true)
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
            }
    }
}
#endif
