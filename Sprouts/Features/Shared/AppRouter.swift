import SwiftUI

enum DoctorRoute: Hashable {
    case camera
    case detected
    case analysing
    case diagnosis
    case planStarted
    case recovery
}

@Observable
final class AppRouter {
    var doctorPath = NavigationPath()
    var isShowingAddPlant = false

    func popDoctorToRoot() {
        doctorPath = NavigationPath()
    }

    func setDoctor(_ routes: [DoctorRoute]) {
        var path = NavigationPath()
        for route in routes {
            path.append(route)
        }
        doctorPath = path
    }
}
