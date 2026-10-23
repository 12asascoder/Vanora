import Foundation

enum PlantStatus: String, CaseIterable, Hashable {
    case healthy
    case attention

    var title: String {
        switch self {
        case .healthy:
            return "Healthy"
        case .attention:
            return "Attention"
        }
    }
}

enum GardenFilter: String, CaseIterable, Identifiable, Hashable {
    case all
    case healthy
    case attention

    var id: String { rawValue }

    func chipTitle(all: Int, healthy: Int, attention: Int) -> String {
        switch self {
        case .all:
            return "All (\(all))"
        case .healthy:
            return "Healthy (\(healthy))"
        case .attention:
            return "Attention (\(attention))"
        }
    }
}

enum CareGlanceTint: String, Hashable {
    case water
    case light
    case humidity
    case cleaning
}
