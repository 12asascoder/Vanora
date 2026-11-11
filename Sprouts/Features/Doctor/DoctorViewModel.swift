import Foundation
import SwiftUI
import UIKit

@Observable
final class DoctorViewModel {
    var phase: DoctorPhase = .idle
    var recent: [DiagnosisSummary] = []
    var isLoadingRecent = false
    var recentError: String?
    var photoData: Data?
    var detectedName = ""
    var detectedConfidence = 0.0
    var gardenPlants: [CareGardenPlant] = []
    var selectedPlantID: UUID?
    var gardenLink: GardenLinkState = .skipped
    var declinedGardenAdd = false
    var gardenPromptHandled = false
    var notes = ""
    var diagnosis: Diagnosis?
    var track: RecoveryTrack?
    var failureMessage = ""
    var liveHint: String?

    init() {
        recent = RecentDiagnosesStore.load()
    }

    func loadRecent(store: AppStore) async {
        isLoadingRecent = true
        recentError = nil
        gardenPlants = store.plants
        recent = RecentDiagnosesStore.load()
        do {
            let token = await store.supabase.currentToken()
            let remote = try await store.doctorService.history(token: token)
            if remote.isEmpty == false {
                recent = RecentDiagnosesStore.merge(remote.map { $0.asSummary() }, onto: recent)
                RecentDiagnosesStore.save(recent)
            }
            isLoadingRecent = false
        } catch {
            isLoadingRecent = false
            if recent.isEmpty {
                recentError = "Your diagnoses could not be loaded."
            }
        }
    }

    func openCamera(router: AppRouter, isRetake: Bool = false) {
        photoData = nil
        diagnosis = nil
        failureMessage = ""
        liveHint = nil
        if isRetake == false {
            declinedGardenAdd = false
            gardenPromptHandled = false
            gardenLink = .skipped
            selectedPlantID = nil
        }
        phase = .capturing
        router.setDoctor([.camera])
        Haptics.tap()
    }

    func closeCamera(router: AppRouter) {
        router.setDoctor([])
        phase = .idle
    }

    func usePhoto(_ data: Data, store: AppStore, router: AppRouter) {
        photoData = data
        gardenPlants = store.plants
        applyLocalDetection(store: store)
        resolveGardenLink(store: store)
        phase = .detected
        router.setDoctor([.detected])
        Haptics.tap()
    }

    private func applyLocalDetection(store: AppStore) {
        guard let photoData, let image = UIImage(data: photoData) else {
            detectedName = ""
            detectedConfidence = 0
            return
        }
        let result = store.detector.detect(in: image)
        liveHint = result.quickCheck
        applyDetectedName(result.label, confidence: Double(result.confidence), isPlant: result.isPlant)
    }

    @discardableResult
    private func applyDetectedName(_ raw: String, confidence: Double, isPlant: Bool) -> Bool {
        let preferred = PlantIdentityAliases.displayLabel(from: raw)
        let name = CareGardenPlantMatcher.displayName(from: preferred)
        guard isPlant, name != "this plant" else {
            return false
        }
        detectedName = name
        detectedConfidence = max(detectedConfidence, confidence)
        return true
    }

    func updateDraft(_ draft: DetectedDraft) {
        notes = draft.notes
        if draft.selectedRoomID != selectedPlantID {
            selectCareGardenPlant(draft.selectedRoomID)
        }
    }

    func analyse(store: AppStore, router: AppRouter) async {
        failureMessage = ""
        phase = .analysing
        router.setDoctor([.detected, .analysing])
        Haptics.tap()
        guard let photoData, photoData.isEmpty == false else {
            phase = .failed
            failureMessage = "Please add a photo before we can diagnose."
            return
        }
        guard let image = UIImage(data: photoData) else {
            phase = .failed
            failureMessage = "Please add a photo before we can diagnose."
            return
        }
        // Keep the analysing checklist visible long enough to finish before continue.
        let pause = Task {
            try? await Task.sleep(for: .milliseconds(2_800))
        }
        let result = checked(
            store.detector.diagnose(in: image, plantName: detectedName, notes: notes)
        )
        await pause.value
        diagnosis = result
        if result.isUnsure == false {
            rememberDiagnosis(result)
            refreshLinkedName(from: result, store: store)
        }
        phase = .result
        Haptics.success()
    }

    func openDiagnosis(router: AppRouter) {
        guard diagnosis != nil else {
            return
        }
        router.setDoctor([.detected, .diagnosis])
        Haptics.tap()
    }

    func startPlan(store: AppStore, router: AppRouter) async {
        guard let diagnosis, diagnosis.isUnsure == false else {
            failureMessage = "Not sure yet. Take a clearer photo before starting a plan."
            phase = .failed
            return
        }
        presentStarted(LocalRecoveryBuilder.track(from: diagnosis), router: router)
    }

    func openTrack(router: AppRouter) {
        guard track != nil else {
            return
        }
        router.setDoctor([.recovery])
        Haptics.tap()
    }

    @MainActor
    func openRecent(_ summary: DiagnosisSummary, store: AppStore, router: AppRouter) async {
        Haptics.tap()
        failureMessage = ""
        recentError = nil

        if let saved = summary.track {
            presentTrack(saved, for: summary, router: router)
            return
        }

        if let savedDiagnosis = summary.diagnosis, savedDiagnosis.isUnsure == false {
            diagnosis = savedDiagnosis
            presentTrack(LocalRecoveryBuilder.track(from: savedDiagnosis), for: summary, router: router)
            return
        }

        presentTrack(LocalRecoveryBuilder.track(from: summary), for: summary, router: router)
    }

    func scanAnother(router: AppRouter) {
        openCamera(router: router, isRetake: true)
    }

    func cancelAnalysis(router: AppRouter) {
        phase = .detected
        router.setDoctor([.detected])
    }

    func goBack(router: AppRouter) {
        if router.doctorPath.isEmpty == false {
            router.doctorPath.removeLast()
        }
    }

    func returnToDoctorHub(router: AppRouter) {
        router.setDoctor([])
        phase = .idle
        Haptics.tap()
    }
}
