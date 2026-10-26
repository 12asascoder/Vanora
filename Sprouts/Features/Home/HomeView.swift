// xcode: set sdk=iOS

import SwiftUI

struct HomeView: View {
    var displayName: String
    var onAdd: () -> Void = {}

    private var greeting: HomeGreeting {
        GardenMockData.greeting
    }

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                HomeHeaderView(
                    greeting: greeting,
                    displayName: displayName,
                    onAdd: onAdd
                )
                HomeStreakCard(streakDays: greeting.streakDays)
                HomeDailyCareCard(
                    tasksLeft: greeting.tasksLeft,
                    careNote: greeting.careNote
                )
                HomePlantsSection(plants: GardenMockData.homePlants)
            }
        }
    }
}

#if DEBUG
#Preview("Home") {
    NavigationStack {
        HomeView(displayName: "Rajni", onAdd: {})
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
            }
    }
}
#endif
