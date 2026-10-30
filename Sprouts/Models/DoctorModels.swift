import Foundation

struct DetectResponse: Codable, Hashable {
    var species: String
    var commonName: String
    var confidence: Double
    var boundingBox: BoundingBox?
    var message: String?
}

struct BoundingBox: Codable, Hashable {
    var originX: Double
    var originY: Double
    var width: Double
    var height: Double

    enum CodingKeys: String, CodingKey {
        case originX = "x"
        case originY = "y"
        case width
        case height
    }
}

struct DiagnoseRequestNote: Codable {
    var notes: String
    var plantId: String?
}

struct DiagnoseResponse: Codable, Hashable, Identifiable {
    var id: String
    var plantName: String
    var scientificName: String
    var issue: String
    var severity: String
    var confidence: Double
    var summary: String
    var causes: [String]
    var steps: [DiagnoseStep]
    var location: String
    var scannedAt: Date
    var status: String
    var imagePath: String?
    var needsClearerPhoto: Bool
}

struct DiagnoseStep: Codable, Hashable, Identifiable {
    var id: String
    var title: String
    var detail: String
    var order: Int
    var source: String?
    var sourceUrl: String?
}

struct RecoveryPlan: Codable, Hashable, Identifiable {
    var id: String
    var diagnosisId: String
    var plantName: String
    var issue: String
    var currentDay: Int
    var totalDays: Int
    var status: String
    var xpAwarded: Int
    var tasks: [RemoteRecoveryTask]
    var checkins: [RecoveryCheckin]
}

struct RemoteRecoveryTask: Codable, Hashable, Identifiable {
    var id: String
    var title: String
    var detail: String
    var dayIndex: Int
    var dueDate: Date
    var isComplete: Bool
    var isDueToday: Bool
}

struct RecoveryCheckin: Codable, Hashable, Identifiable {
    var id: String
    var dayIndex: Int
    var status: String
    var notes: String?
    var createdAt: Date
    var imagePath: String?
}

struct HistoryItem: Codable, Hashable, Identifiable {
    var id: String
    var plantName: String
    var issue: String
    var status: String
    var scannedAt: Date
    var imagePath: String?
}

struct APIErrorMessage: Codable {
    var detail: String
}
