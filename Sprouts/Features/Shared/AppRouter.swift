import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case garden
    case doctor
    case fertilizer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .garden: "Garden"
        case .doctor: "Doctor"
        case .fertilizer: "Fertiliser"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .garden: "leaf"
        case .doctor: "stethoscope"
        case .fertilizer: "drop"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home: "house.fill"
        case .garden: "leaf.fill"
        case .doctor: "stethoscope"
        case .fertilizer: "drop.fill"
        }
    }

    var order: Int {
        switch self {
        case .home: 0
        case .garden: 1
        case .doctor: 2
        case .fertilizer: 3
        }
    }
}

enum GardenRoute: Hashable {
    case plantDetail(UUID)
    case profile
}

enum HomeRoute: Hashable {
    case plantDetail(UUID)
    case profile
}

enum DoctorRoute: Hashable {
    case camera
    case detected
    case analysing
    case diagnosis
    case planStarted
    case recovery
}

enum FertilizerRoute: Hashable {
    case picker
    case recipes
    case recipe(UUID)
    case guided(UUID)
    case logProgress(UUID)
}

enum ProfileRoute: Hashable {
    case wishlist
    case reminders
    case settings
    case location
    case account
    case help
}

@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath = NavigationPath()
    var gardenPath = NavigationPath()
    var doctorPath = NavigationPath()
    var fertilizerPath = NavigationPath()
    var fertilizerRootTick = 0
    var fertilizerCovers: Set<UUID> = []
    var isShowingAddPlant = false

    var isTabBarVisible: Bool {
        switch selectedTab {
        case .home: homePath.isEmpty && isShowingAddPlant == false
        case .garden: gardenPath.isEmpty
        case .doctor: doctorPath.isEmpty
        case .fertilizer: fertilizerCovers.isEmpty
        }
    }

    func coverFertilizerScreen(_ token: UUID) {
        fertilizerCovers.insert(token)
    }

    func uncoverFertilizerScreen(_ token: UUID) {
        fertilizerCovers.remove(token)
    }

    func select(_ tab: AppTab) {
        if selectedTab == tab {
            popToRoot(tab)
            Haptics.tap()
            return
        }
        selectedTab = tab
    }

    func popToRoot(_ tab: AppTab) {
        switch tab {
        case .home: homePath = NavigationPath()
        case .garden: gardenPath = NavigationPath()
        case .doctor: doctorPath = NavigationPath()
        case .fertilizer:
            fertilizerPath = NavigationPath()
            fertilizerCovers = []
            fertilizerRootTick += 1
        }
    }

    func setDoctor(_ routes: [DoctorRoute]) {
        var path = NavigationPath()
        for route in routes {
            path.append(route)
        }
        doctorPath = path
    }
}
