import Foundation

enum DoctorRoute: Hashable {
    case camera
    case detected
    case analysing
    case diagnosis
    case planStarted
    case recovery
}

enum DoctorPhase: Equatable {
    case idle
    case capturing
    case detected
    case analysing
    case result
    case tracking
    case failed
}

struct DiagnosisSummary: Identifiable, Hashable, Codable {
    var id: UUID
    var plantName: String
    var issue: String
    var status: String
    var when: String = ""
    var diagnosis: Diagnosis?
    var track: RecoveryTrack?
}

struct CareStep: Identifiable, Hashable, Codable {
    var id: UUID
    var order: Int
    var title: String
    var detail: String
    var sourceName: String
    var sourceURL: String
}

struct Diagnosis: Hashable, Codable {
    var plantName: String
    var confidence: Double
    var diseaseName: String
    var explanation: String
    var steps: [CareStep]
    var isUnsure: Bool
    var scannedDetail: String = ""
    var issueNote: String = ""
}

struct GardenPlant: Identifiable, Hashable {
    var id: UUID
    var name: String
    var room: String
}

enum RecoveryLevel: String, Codable, CaseIterable {
    case slow, moderate, strong

    var title: String {
        switch self {
        case .slow: return "Slow Recovery"
        case .moderate: return "Moderate Recovery"
        case .strong: return "Strong Recovery"
        }
    }

    var shortTitle: String {
        switch self {
        case .slow: return "Slow"
        case .moderate: return "Moderate"
        case .strong: return "Strong"
        }
    }
}

enum RecoveryCondition: String, Codable {
    case better, same, worse
}

struct RecoverySubstep: Identifiable, Hashable {
    var id: UUID
    var title: String
}

struct RecoveryTask: Identifiable, Hashable, Codable {
    var id: UUID
    var title: String
    var detail: String = ""
    var isDone: Bool
    var sourceName: String
    var day: Int = 1
    var when: String = ""
}

struct ProgressPhoto: Identifiable, Hashable, Codable {
    var id: UUID
    var dayLabel: String
    var imageData: Data?
}

struct RecoveryTrack: Hashable, Codable {
    var plantName: String
    var day: Int
    var totalDays: Int
    var doneCount: Int
    var totalTasks: Int
    var tasks: [RecoveryTask]
    var photos: [ProgressPhoto]
    var issue: String = ""
    var lastLogDate: Date?
    var experiencePoints: Int = 20
    var level: RecoveryLevel = .moderate
    var unlockedDay: Int = 1
    var lastCondition: RecoveryCondition?

    var hasLoggedToday: Bool {
        guard let lastLogDate else {
            return false
        }
        return Calendar.current.isDateInToday(lastLogDate)
    }

    var todaysTasks: [RecoveryTask] {
        tasks.filter { $0.day == day }
    }

    var todayDoneCount: Int {
        todaysTasks.filter(\.isDone).count
    }

    var todayComplete: Bool {
        todaysTasks.isEmpty == false && todaysTasks.allSatisfy(\.isDone)
    }

    var planPercent: Int {
        guard totalTasks > 0 else {
            return 0
        }
        return Int((Double(doneCount) / Double(totalTasks) * 100).rounded())
    }

    var statusLabel: String {
        if lastCondition == .worse {
            return "Needs re-diagnosis"
        }
        if day >= totalDays, todayComplete {
            return "Protocol complete"
        }
        return level.title
    }

    var firstIncompleteToday: RecoveryTask? {
        todaysTasks.first { $0.isDone == false }
    }
}

struct ConditionOutcome {
    var previous: RecoveryLevel
    var current: RecoveryLevel
    var gainedPoints: Int
}

enum ProgressUpdateResult: Equatable {
    case logged
    case alreadyLoggedToday
    case complete
}

struct HomeTask: Identifiable, Hashable {
    var id: UUID
    var title: String
    var detail: String
}

struct HomePlant: Identifiable, Hashable {
    var id: UUID
    var name: String
    var detail: String
    var action: String
    var alert: String = ""
}

struct HomeContent {
    var name: String
    var place: String
    var temperature: String
    var condition: String
    var humidity: String = ""
    var streakDays: Int
    var tasksLeft: Int
    var tasks: [HomeTask]
    var plants: [HomePlant]
    var careNote: String = ""

    static let empty = HomeContent(
        name: "",
        place: "",
        temperature: "",
        condition: "",
        humidity: "",
        streakDays: 0,
        tasksLeft: 0,
        tasks: [],
        plants: [],
        careNote: ""
    )
}

struct DetectedDraft {
    var photo: Data?
    var plantName: String
    var confidence: Double
    var rooms: [GardenPlant]
    var selectedRoomID: UUID?
    var notes: String
    var isLoading: Bool
    var errorMessage: String?
}
