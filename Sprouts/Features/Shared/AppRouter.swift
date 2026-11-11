import SwiftUI

enum DoctorRoute: Hashable {
    case camera
    case detected
    case analysing
    case diagnosis
    case planStarted
    case recovery
}

/// Value-based Doctor navigation path (native `NavigationStack` binding).
@Observable
final class AppRouter {
    var doctorPath: [DoctorRoute] = []
    /// When set, Doctor opens the matching recovery plan (from My Garden check-in).
    var pendingClinicPlantID: String?
    var isShowingAddPlant = false

    func popDoctorToRoot() {
        doctorPath.removeAll()
    }

    func setDoctor(_ routes: [DoctorRoute]) {
        doctorPath = routes
    }

    func pushDoctor(_ route: DoctorRoute) {
        doctorPath.append(route)
    }

    func popDoctor() {
        guard doctorPath.isEmpty == false else {
            return
        }
        doctorPath.removeLast()
    }
}
