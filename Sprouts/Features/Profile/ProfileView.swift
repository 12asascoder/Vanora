// xcode: set sdk=iOS

import SwiftUI

struct ProfileView: View {
    var body: some View {
        GardenScroll {
            VStack(spacing: Theme.GardenSpace.stack) {
                GardenNavHeader(title: "Profile", isCentered: true)
                ProfileHeaderBlock(profile: GardenMockData.profile)
                ProfileStatsRow(profile: GardenMockData.profile)
                ProfileWinCard(profile: GardenMockData.profile)
                ProfileMenuList(items: GardenMockData.menuItems)
            }
        }
    }
}

#if DEBUG
#Preview("Profile") {
    NavigationStack {
        ProfileView()
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
            }
    }
}
#endif
