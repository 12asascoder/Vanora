import Foundation

struct TaskGenerateBody: Encodable {
    var userId: String
    var plants: [TaskPlantBody]
    var spaces: [TaskSpaceBody]
    var latitude: Double?
    var longitude: Double?
    var timezone: String?
    var openedApp: Bool
}

struct TaskPlantBody: Encodable {
    var id: String
    var name: String
    var scientificName: String
    var spaceName: String
    var potSize: String
    var potMaterial: String
    var plantSize: String
    var lastWateredAt: Date?
    var lastWateredKnown: Bool
}

struct TaskSpaceBody: Encodable {
    var id: String?
    var name: String
    var lightLevel: String?
    var hasDirectSun: Bool
    var isOutdoor: Bool
    var latitude: Double?
    var longitude: Double?
}

struct TaskSnoozeBody: Encodable {
    var days: Int
}

struct TaskMoveBody: Encodable {
    var spaceId: String
}

struct TaskLightBody: Encodable {
    var lightLevel: String
    var hasDirectSun: Bool
}

struct CareTask: Identifiable, Hashable, Codable {
    var id: String
    var plantId: String
    var type: String
    var status: String
    var dueDate: String
    var reasonCode: String?
    var reasonText: String?
    var suggestedSpaceId: String?
    var needsSoilCheck: Bool
    var snoozedUntil: String?
}

struct CareSpace: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var lightLevel: String?
    var hasDirectSun: Bool
    var isOutdoor: Bool
    var isSuggested: Bool
}

struct CarePlantDay: Identifiable, Hashable, Codable {
    var plantId: String
    var name: String
    var spaceId: String?
    var spaceName: String
    var topTask: CareTask?
    var otherTasks: [CareTask]
    var statusLine: String
    var buttonTitle: String?
    var buttonSymbol: String?
    var needsSoilCheck: Bool
    var needsLightInfo: Bool
    var nextWaterInDays: Int?

    var id: String { plantId }
}

struct TodayTasks: Codable, Hashable {
    var tasksLeft: Int
    var summaryText: String
    var currentStreak: Int
    var longestStreak: Int
    var week: [Bool]
    var plants: [CarePlantDay]
    var spaces: [CareSpace]
}

struct GenerateTasksResponse: Decodable {
    var created: Int
    var updated: Int
    var today: TodayTasks
}

enum HomeLoadState: Equatable {
    case idle
    case loading
    case ready
    case empty
    case offline
    case failed(String)
}
