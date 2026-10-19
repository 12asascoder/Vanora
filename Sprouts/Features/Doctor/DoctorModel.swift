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

struct DiagnosisSummary: Identifiable, Hashable {
    var id: UUID
    var plantName: String
    var issue: String
    var status: String
    var when: String = ""
}

struct CareStep: Identifiable, Hashable {
    var id: UUID
    var order: Int
    var title: String
    var detail: String
    var sourceName: String
    var sourceURL: String
}

struct Diagnosis: Hashable {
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

struct RecoveryTask: Identifiable, Hashable {
    var id: UUID
    var title: String
    var isDone: Bool
    var sourceName: String
    var when: String = ""
}

struct ProgressPhoto: Identifiable, Hashable {
    var id: UUID
    var dayLabel: String
    var imageData: Data?
}

struct RecoveryTrack: Hashable {
    var plantName: String
    var day: Int
    var totalDays: Int
    var doneCount: Int
    var totalTasks: Int
    var tasks: [RecoveryTask]
    var photos: [ProgressPhoto]
    var issue: String = ""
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

@Observable
final class DoctorModel {
    var path: [DoctorRoute] = []
    var phase: DoctorPhase = .idle
    var recent: [DiagnosisSummary] = []
    var isLoadingRecent = false
    var recentError: String?
    var photoData: Data?
    var detectedName = ""
    var detectedConfidence = 0.0
    var gardenPlants: [GardenPlant] = []
    var selectedPlantID: UUID?
    var notes = ""
    var diagnosis: Diagnosis?
    var track: RecoveryTrack?
    var failureMessage = ""
    var liveHint: String?

    private let service: any DoctorService

    init(service: any DoctorService = LiveDoctorService()) {
        self.service = service
    }

    func loadRecent() async {
        isLoadingRecent = true
        recentError = nil
        do {
            recent = try await service.recentDiagnoses()
            gardenPlants = try await service.gardenPlants()
            isLoadingRecent = false
        } catch {
            recent = []
            gardenPlants = []
            isLoadingRecent = false
            recentError = "Your diagnoses could not be loaded."
        }
    }

    func openCamera() {
        photoData = nil
        diagnosis = nil
        failureMessage = ""
        liveHint = nil
        phase = .capturing
        path = [.camera]
        Haptics.tap()
    }

    func closeCamera() {
        path = []
        phase = .idle
    }

    func usePhoto(_ data: Data) {
        photoData = data
        detectedName = ""
        detectedConfidence = 0
        phase = .detected
        path = [.detected]
        Haptics.tap()
    }

    func leaveToHome(goHome: () -> Void) {
        path = []
        phase = .idle
        goHome()
    }

    func updateDraft(_ draft: DetectedDraft) {
        notes = draft.notes
        selectedPlantID = draft.selectedRoomID
    }

    func analyse() async {
        failureMessage = ""
        phase = .analysing
        path = [.detected, .analysing]
        Haptics.tap()
        do {
            let result = try await service.diagnose(imageData: photoData ?? Data(), notes: notes)
            diagnosis = checked(result)
            phase = .result
            path = [.detected, .diagnosis]
            Haptics.success()
        } catch {
            phase = .failed
            failureMessage = "Not sure yet. Take a clearer photo and try again."
        }
    }

    func startPlan() async {
        guard let diagnosis, diagnosis.isUnsure == false else {
            failureMessage = "Not sure yet. Take a clearer photo before starting a plan."
            phase = .failed
            return
        }
        do {
            track = try await service.startPlan(for: diagnosis)
            phase = .tracking
            path = [.diagnosis, .planStarted]
            Haptics.success()
        } catch {
            failureMessage = "The recovery plan could not be saved."
            phase = .failed
        }
    }

    func openTrack() {
        guard track != nil else {
            return
        }
        path = [.planStarted, .recovery]
        Haptics.tap()
    }

    func scanAnother() {
        openCamera()
    }

    func cancelAnalysis() {
        phase = .detected
        path = [.detected]
    }

    func goBack() {
        guard path.isEmpty == false else {
            return
        }
        path.removeLast()
    }

    private func checked(_ result: Diagnosis) -> Diagnosis {
        let tooLow = result.confidence < Theme.confidenceThreshold
        guard tooLow || result.isUnsure else {
            return result
        }
        return Diagnosis(
            plantName: "",
            confidence: result.confidence,
            diseaseName: "",
            explanation: "Not sure yet. Take a clearer photo of the affected leaf.",
            steps: [],
            isUnsure: true
        )
    }
}
