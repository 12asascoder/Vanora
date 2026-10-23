// xcode: set sdk=iOS

import SwiftUI

struct HomeView: View {
    var displayName: String = GardenMockData.profile.name
    var onAdd: () -> Void = {}

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                HomeHeaderView(
                    greeting: GardenMockData.greeting,
                    displayName: displayName,
                    onAdd: onAdd
                )
                HomeStreakCard(streakDays: GardenMockData.greeting.streakDays)
                HomeDailyCareCard(
                    tasksLeft: GardenMockData.greeting.tasksLeft,
                    careNote: GardenMockData.greeting.careNote
                )
                HomePlantsSection(plants: GardenMockData.homePlants)
            }
        }
    }
}

#if DEBUG
#Preview("Home") {
    TabView {
        Tab("Home", systemImage: "house.fill") {
            NavigationStack {
                HomeView()
                    .navigationDestination(for: GardenRoute.self) { route in
                        GardenRouteView(route: route)
                    }
            }
        }
    }
    .tint(Theme.gardenPrimary)
}
#endif
