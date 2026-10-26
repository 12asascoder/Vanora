// xcode: set sdk=iOS

import SwiftUI

struct HomeView: View {
<<<<<<< Updated upstream
    var displayName: String = GardenMockData.profile.name
    var onAdd: () -> Void = {}
=======
    var displayName: String
    var onAdd: () -> Void = {}

    private var greeting: HomeGreeting {
        GardenMockData.greeting
    }
>>>>>>> Stashed changes

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                HomeHeaderView(
<<<<<<< Updated upstream
                    greeting: GardenMockData.greeting,
                    displayName: displayName,
                    onAdd: onAdd
                )
                HomeStreakCard(streakDays: GardenMockData.greeting.streakDays)
                HomeDailyCareCard(
                    tasksLeft: GardenMockData.greeting.tasksLeft,
                    careNote: GardenMockData.greeting.careNote
=======
                    greeting: greeting,
                    displayName: displayName,
                    onAdd: onAdd
                )
                HomeStreakCard(streakDays: greeting.streakDays)
                HomeDailyCareCard(
                    tasksLeft: greeting.tasksLeft,
                    careNote: greeting.careNote
>>>>>>> Stashed changes
                )
                HomePlantsSection(plants: GardenMockData.homePlants)
            }
        }
    }
}

#if DEBUG
#Preview("Home") {
<<<<<<< Updated upstream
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
=======
    NavigationStack {
        HomeView(displayName: "Rajni", onAdd: {})
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
            }
    }
>>>>>>> Stashed changes
}
#endif
