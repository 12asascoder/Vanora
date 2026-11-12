import Foundation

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
    var remoteID: String = ""
}

enum RecoveryLevel: String, Codable, CaseIterable {
    case slow, moderate, strong

    var title: String {
        switch self {
        case .slow: return "Slow recovery"
        case .moderate: return "Moderate recovery"
        case .strong: return "Strong recovery"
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
    /// My Garden plant id this plan is healing (`GardenPlant.id`).
    var linkedPlantID: String?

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

    var isFinalDay: Bool {
        day >= totalDays
    }

    var nextDayNumber: Int {
        min(day + 1, totalDays)
    }

    var nextDayTaskCount: Int {
        tasks.filter { $0.day == nextDayNumber }.count
    }
}

struct ConditionOutcome {
    var previous: RecoveryLevel
    var current: RecoveryLevel
    var gainedPoints: Int
}

enum GardenLinkState: Equatable {
    case linked(CareGardenPlant)
    case suggestAdd(String)
    case skipped
}

struct DetectedDraft {
    var photo: Data?
    var plantName: String
    var confidence: Double
    var rooms: [CareGardenPlant]
    var selectedRoomID: UUID?
    var notes: String
    var isLoading: Bool
    var errorMessage: String?
    var gardenLink: GardenLinkState = .skipped
}

struct PlantDetectedActions {
    var onChange: (DetectedDraft) -> Void
    var onAnalyse: () -> Void
    var onBack: () -> Void
    var onVoiceNote: (() -> Void)?
    var onAddToGarden: () -> Void
    var onSkipGardenAdd: () -> Void
    var onGardenPromptShown: () -> Void = {}
}

enum CareGardenPlantMatcher {
    static func match(name: String, in plants: [CareGardenPlant]) -> CareGardenPlant? {
        let names = [PlantIdentityAliases.canonicalName(from: name), name]
            .compactMap { $0 }
            .filter { isUseful(normalized($0)) }
        for raw in names {
            let needle = normalized(raw)
            if let hit = plants.first(where: { fields(of: $0).contains(where: { overlaps($0, needle) }) }) {
                return hit
            }
        }
        return nil
    }

    static func catalogMatch(name: String, in catalog: [CareCatalogPlant]) -> CareCatalogPlant? {
        let aliased = PlantIdentityAliases.canonicalName(from: name) ?? name
        let needle = normalized(aliased)
        guard isUseful(needle) else {
            return nil
        }
        return catalog.first { plant in
            let fields = [plant.name] + plant.tags
            return fields.contains { candidate in
                let hay = normalized(candidate)
                guard hay.isEmpty == false else {
                    return false
                }
                return hay == needle || hay.contains(needle) || needle.contains(hay)
            }
        }
    }

    static func isGenericName(_ raw: String) -> Bool {
        isUseful(normalized(raw)) == false
    }

    static func displayName(from raw: String) -> String {
        let cleaned = raw
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if isGenericName(cleaned) {
            return "this plant"
        }
        return cleaned.localizedCapitalized
    }

    static func gardenName(from raw: String) -> String {
        let display = displayName(from: raw)
        return display == "this plant" ? "New buddy" : display
    }

    static func visibleGardenName(common: String, scientific: String = "") -> String {
        if isGenericName(common) == false {
            return displayName(from: common)
        }
        return "New buddy"
    }

    private static func fields(of plant: CareGardenPlant) -> [String] {
        [plant.name] + plant.tags
    }

    private static func overlaps(_ candidate: String, _ needle: String) -> Bool {
        let hay = normalized(candidate)
        guard hay.isEmpty == false, needle.isEmpty == false else {
            return false
        }
        if hay == needle || hay.contains(needle) || needle.contains(hay) {
            return true
        }
        let stop: Set<String> = ["plant", "the", "a", "of", "and"]
        let left = Set(needle.split(separator: " ").map(String.init)).subtracting(stop)
        let right = Set(hay.split(separator: " ").map(String.init)).subtracting(stop)
        return left.isEmpty == false && left.isDisjoint(with: right) == false
    }

    private static func isUseful(_ needle: String) -> Bool {
        let banned: Set<String> = [
            "", "plant", "plants", "unknown", "not plant", "not_plant",
            "houseplant", "this plant", "new plant", "new buddy"
        ]
        return banned.contains(needle) == false
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "/", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}

extension DiagnoseResponse {
    func asDiagnosis() -> Diagnosis {
        Diagnosis(
            plantName: plantName,
            confidence: confidence,
            diseaseName: issue,
            explanation: summary,
            steps: steps.map { step in
                CareStep(
                    id: UUID(uuidString: step.id) ?? UUID(),
                    order: step.order,
                    title: step.title,
                    detail: step.detail,
                    sourceName: step.source ?? "",
                    sourceURL: step.sourceUrl ?? ""
                )
            },
            isUnsure: needsClearerPhoto,
            remoteID: id
        )
    }
}

extension HistoryItem {
    func asSummary() -> DiagnosisSummary {
        DiagnosisSummary(
            id: UUID(uuidString: id) ?? UUID(),
            plantName: plantName,
            issue: issue,
            status: status,
            when: scannedAt.formatted(date: .abbreviated, time: .omitted)
        )
    }
}

extension RecoveryPlan {
    func asTrack() -> RecoveryTrack {
        RecoveryTrack(
            plantName: plantName,
            day: max(currentDay, 1),
            totalDays: max(totalDays, 1),
            doneCount: tasks.filter(\.isComplete).count,
            totalTasks: tasks.count,
            tasks: tasks.map { task in
                RecoveryTask(
                    id: UUID(uuidString: task.id) ?? UUID(),
                    title: task.title,
                    detail: task.detail,
                    isDone: task.isComplete,
                    sourceName: "",
                    day: max(task.dayIndex, 1),
                    when: task.isDueToday ? "Today" : "Day \(task.dayIndex)"
                )
            },
            photos: checkins.map { checkin in
                ProgressPhoto(
                    id: UUID(uuidString: checkin.id) ?? UUID(),
                    dayLabel: "Day \(checkin.dayIndex)",
                    imageData: nil
                )
            },
            issue: issue,
            experiencePoints: max(xpAwarded, 20)
        )
    }
}

#if DEBUG
extension Diagnosis {
    static var preview: Diagnosis {
        Diagnosis(
            plantName: "Cherry tomato",
            confidence: 0.86,
            diseaseName: "Early blight",
            explanation: "Dark patches on the lower leaves after wet weather.",
            steps: [
                CareStep(
                    id: UUID(),
                    order: 1,
                    title: "Remove affected leaves",
                    detail: "Snip yellow and spotted leaves at the stem.",
                    sourceName: "Local clinic",
                    sourceURL: ""
                )
            ],
            isUnsure: false,
            scannedDetail: "Lower leaves",
            issueNote: "Started after rain"
        )
    }
}

extension RecoveryTrack {
    static var preview: RecoveryTrack {
        let task = RecoveryTask(
            id: UUID(),
            title: "Check the leaves",
            detail: "Look under each leaf for spots.",
            isDone: false,
            sourceName: "Clinic",
            day: 1,
            when: "Today"
        )
        return RecoveryTrack(
            plantName: "Cherry tomato",
            day: 1,
            totalDays: 7,
            doneCount: 0,
            totalTasks: 3,
            tasks: [task],
            photos: [],
            issue: "Early blight",
            experiencePoints: 20,
            level: .moderate,
            unlockedDay: 1
        )
    }
}

extension DetectedDraft {
    static var preview: DetectedDraft {
        DetectedDraft(
            photo: nil,
            plantName: "Cherry tomato",
            confidence: 0.91,
            rooms: MockPlantData.starterGarden(),
            selectedRoomID: nil,
            notes: "Dark patches on the lower leaves since the rain.",
            isLoading: false,
            errorMessage: nil,
            gardenLink: .suggestAdd("Cherry tomato")
        )
    }
}

extension DiagnosisSummary {
    static var preview: DiagnosisSummary {
        DiagnosisSummary(
            id: UUID(),
            plantName: "Cherry tomato",
            issue: "Early blight",
            status: "Recovering",
            when: "Today",
            diagnosis: .preview,
            track: .preview
        )
    }
}

extension PlantDetectedActions {
    static var preview: PlantDetectedActions {
        PlantDetectedActions(
            onChange: { _ in },
            onAnalyse: {},
            onBack: {},
            onVoiceNote: {},
            onAddToGarden: {},
            onSkipGardenAdd: {}
        )
    }
}
#endif
