// xcode: set sdk=iOS

import SwiftUI

struct HomeView: View {
    var displayName: String
    var onAdd: () -> Void = {}
    var onOpenCare: ((Plant) -> Void)?

    init(
        displayName: String,
        onAdd: @escaping () -> Void = {},
        onOpenCare: ((Plant) -> Void)? = nil
    ) {
        self.displayName = displayName
        self.onAdd = onAdd
        self.onOpenCare = onOpenCare
    }

    init(
        displayName: String,
        onAdd: @escaping (Plant) -> Void,
        onOpenCare: ((Plant) -> Void)? = nil
    ) {
        self.displayName = displayName
        self.onAdd = {}
        self.onOpenCare = onOpenCare ?? onAdd
    }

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
                HomePlantsSection(
                    plants: GardenMockData.homePlants,
                    onOpenCare: onOpenCare
                )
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
