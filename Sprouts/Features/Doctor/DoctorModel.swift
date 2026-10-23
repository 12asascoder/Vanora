import Foundation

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
        recent = RecentDiagnosesStore.load()
    }

    func loadRecent() async {
        isLoadingRecent = true
        recentError = nil
        // Prefer local history so listings show after a scan on-device.
        recent = RecentDiagnosesStore.load()
        do {
            let remote = try await service.recentDiagnoses()
            if remote.isEmpty == false {
                recent = RecentDiagnosesStore.merge(remote, onto: recent)
                RecentDiagnosesStore.save(recent)
            }
            gardenPlants = try await service.gardenPlants()
            isLoadingRecent = false
        } catch {
            gardenPlants = []
            isLoadingRecent = false
            if recent.isEmpty {
                recentError = "Your diagnoses could not be loaded."
            }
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
            if let diagnosis, diagnosis.isUnsure == false {
                rememberDiagnosis(diagnosis)
            }
            phase = .result
            path = [.detected, .diagnosis]
            Haptics.success()
        } catch {
            phase = .failed
            failureMessage = diagnoseFailureMessage(error)
        }
    }

    func startPlan() async {
        guard let diagnosis, diagnosis.isUnsure == false else {
            failureMessage = "Not sure yet. Take a clearer photo before starting a plan."
            phase = .failed
            return
        }
        do {
            let remote = try await service.startPlan(for: diagnosis)
            let plan = LocalRecoveryBuilder.prepared(remote)
            track = plan
            recent = RecentDiagnosesStore.withTrack(plan, onto: recent)
            RecentDiagnosesStore.save(recent)
            phase = .tracking
            path = [.diagnosis, .planStarted]
            Haptics.success()
        } catch {
            let local = LocalRecoveryBuilder.track(from: diagnosis)
            track = local
            recent = RecentDiagnosesStore.withTrack(local, onto: recent)
            RecentDiagnosesStore.save(recent)
            phase = .tracking
            path = [.diagnosis, .planStarted]
            Haptics.success()
        }
    }

    func openTrack() {
        guard track != nil else {
            return
        }
        path = [.planStarted, .recovery]
        Haptics.tap()
    }

    @MainActor
    func openRecent(_ summary: DiagnosisSummary) async {
        Haptics.tap()
        failureMessage = ""
        recentError = nil

        if let saved = summary.track {
            presentTrack(saved, for: summary)
            return
        }

        if let savedDiagnosis = summary.diagnosis, savedDiagnosis.isUnsure == false {
            diagnosis = savedDiagnosis
            do {
                let remote = try await service.startPlan(for: savedDiagnosis)
                presentTrack(remote, for: summary)
                return
            } catch {
                // Fall through to a local plan so the card still opens offline.
            }
            presentTrack(LocalRecoveryBuilder.track(from: savedDiagnosis), for: summary)
            return
        }

        presentTrack(LocalRecoveryBuilder.track(from: summary), for: summary)
    }

    @MainActor
    private func presentTrack(_ plan: RecoveryTrack, for summary: DiagnosisSummary) {
        let ready = LocalRecoveryBuilder.prepared(plan)
        track = ready
        if let index = recent.firstIndex(where: { $0.id == summary.id }) {
            recent[index].track = ready
            recent[index].status = ready.statusLabel
            recent[index].plantName = ready.plantName.isEmpty
                ? recent[index].plantName
                : ready.plantName
        } else {
            recent = RecentDiagnosesStore.withTrack(ready, onto: recent)
        }
        RecentDiagnosesStore.save(recent)
        phase = .tracking
        path = [.recovery]
        Haptics.success()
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

    func returnToDoctorHub() {
        path = []
        phase = .idle
        Haptics.tap()
    }

    private func checked(_ result: Diagnosis) -> Diagnosis {
        let tooLow = result.confidence < Theme.confidenceThreshold
        guard tooLow || result.isUnsure else {
            return result
        }
        let explanation = result.explanation.isEmpty
            ? "Not sure yet. Take a clearer photo of the affected leaf."
            : result.explanation
        return Diagnosis(
            plantName: "",
            confidence: result.confidence,
            diseaseName: "",
            explanation: explanation,
            steps: [],
            isUnsure: true
        )
    }

    private func diagnoseFailureMessage(_ error: Error) -> String {
        if let service = error as? DoctorServiceError {
            return service.localizedDescription
        }
        let detail = (error as NSError).localizedDescription
        return "Could not reach the diagnosis server (\(detail)). "
            + "Allow Local Network for Sprouts in Settings."
    }

    private func rememberDiagnosis(_ diagnosis: Diagnosis) {
        var summary = RecentDiagnosesStore.summary(from: diagnosis)
        summary.diagnosis = diagnosis
        recent = RecentDiagnosesStore.merge([summary], onto: recent)
        RecentDiagnosesStore.save(recent)
    }
}
