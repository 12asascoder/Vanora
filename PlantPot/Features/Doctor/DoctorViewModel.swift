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
    var symptoms: Set<String> = []
    var diagnosis: Diagnosis?
    var track: RecoveryTrack?
    var failureMessage = ""
    var liveHint: String?
    var candidates: [IdentifyHit] = []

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
            notes = ""
            symptoms = []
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

    /// Names the plant (online first, on-device fallback) and opens the detected screen.
    /// Returns an error message instead when the photo is not a plant.
    @MainActor
    func usePhoto(_ data: Data, store: AppStore, router: AppRouter) async -> String? {
        // Instant on-device gate first, so selfies and mugs never hit the network.
        guard let image = UIImage(data: data), store.detector.detect(in: image).isPlant else {
            return Self.notPlantMessage
        }
        photoData = data
        gardenPlants = store.plants
        candidates = []
        applyLocalDetection(store: store)
        if let online = await identifyOnline(data, store: store) {
            if online.isPlant == false {
                photoData = nil
                return Self.notPlantMessage
            }
            applyOnline(online)
        }
        resolveGardenLink(store: store)
        phase = .detected
        router.setDoctor([.detected])
        Haptics.tap()
        return nil
    }

    static let notPlantMessage = "That doesn't look like a plant. Point the camera at a plant or leaf and try again."

    /// nil when the backend or both providers are unavailable, so the on-device result stands.
    private func identifyOnline(_ data: Data, store: AppStore) async -> IdentifyResponse? {
        let token = await store.supabase.currentToken()
        guard let response = try? await store.doctorService.identifySpecies(image: data, token: token),
              response.isPlant != nil || response.hits.isEmpty == false else {
            return nil
        }
        return response
    }

    private func applyOnline(_ response: IdentifyResponse) {
        let hits = response.hits.filter { $0.commonName.isEmpty == false }
        guard let top = hits.first else {
            return
        }
        if response.band == "high", response.abstain != true {
            pickCandidate(top)
        } else {
            // Not sure enough to auto-name: the user picks from the top three.
            detectedName = ""
            detectedConfidence = 0
            candidates = Array(hits.prefix(3))
        }
    }

    /// nil = "None of these".
    func pickCandidate(_ hit: IdentifyHit?) {
        candidates = []
        detectedName = hit.map { $0.commonName.prefix(1).uppercased() + $0.commonName.dropFirst() } ?? ""
        detectedConfidence = min(max(hit?.confidence ?? 0, 0), 1)
    }

    private func applyLocalDetection(store: AppStore) {
        detectedName = ""
        detectedConfidence = 0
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
        detectedConfidence = min(max(confidence, 0), 1)
        return true
    }

    func updateDraft(_ draft: DetectedDraft) {
        notes = draft.notes
        symptoms = draft.symptoms
        if draft.selectedRoomID != selectedPlantID {
            selectCareGardenPlant(draft.selectedRoomID)
        }
    }

    func analyse(app: AppModel, store: AppStore, router: AppRouter) async {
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
            store.detector.diagnose(in: image, plantName: detectedName, notes: notes, symptoms: symptoms)
        )
        await pause.value
        diagnosis = result
        if result.isUnsure == false {
            rememberDiagnosis(result)
            refreshLinkedName(from: result, app: app, store: store)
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

    func startPlan(app: AppModel, store: AppStore, router: AppRouter) async {
        guard let diagnosis, diagnosis.isUnsure == false else {
            failureMessage = "Not sure yet. Take a clearer photo before starting a plan."
            phase = .failed
            return
        }
        presentStarted(LocalRecoveryBuilder.track(from: diagnosis), app: app, router: router)
    }

    func openTrack(router: AppRouter) {
        guard track != nil else {
            return
        }
        router.setDoctor([.recovery])
        Haptics.tap()
    }

    func scanAnother(router: AppRouter) {
        openCamera(router: router, isRetake: true)
    }

    func cancelAnalysis(router: AppRouter) {
        phase = .detected
        router.setDoctor([.detected])
    }

    func goBack(router: AppRouter) {
        router.popDoctor()
    }

    func returnToDoctorHub(router: AppRouter) {
        router.setDoctor([])
        phase = .idle
        Haptics.tap()
    }
}

// MARK: - Reopening saved diagnoses

extension DoctorViewModel {
    @MainActor
    func openRecent(_ summary: DiagnosisSummary, app: AppModel, store: AppStore, router: AppRouter) async {
        Haptics.tap()
        failureMessage = ""
        recentError = nil

        if let saved = summary.track {
            presentTrack(saved, for: summary, app: app, router: router)
            return
        }

        if let savedDiagnosis = summary.diagnosis, savedDiagnosis.isUnsure == false {
            diagnosis = savedDiagnosis
            presentTrack(
                LocalRecoveryBuilder.track(from: savedDiagnosis),
                for: summary,
                app: app,
                router: router
            )
            return
        }

        presentTrack(LocalRecoveryBuilder.track(from: summary), for: summary, app: app, router: router)
    }

    @MainActor
    func openClinicPlant(id: String, app: AppModel, store: AppStore, router: AppRouter) async {
        let plant = app.plants.first { $0.id == id }
        let name = plant?.name ?? ""
        if let match = recent.first(where: { item in
            guard DoctorHomeStatus.isRecovering(item) else {
                return false
            }
            if item.track?.linkedPlantID == id {
                return true
            }
            guard name.isEmpty == false, item.plantName.isEmpty == false else {
                return false
            }
            return item.plantName.localizedCaseInsensitiveContains(name)
                || name.localizedCaseInsensitiveContains(item.plantName)
        }) {
            await openRecent(match, app: app, store: store, router: router)
            return
        }
        guard let plant else {
            return
        }
        var draft = LocalRecoveryBuilder.track(
            from: DiagnosisSummary(
                id: UUID(),
                plantName: plant.name,
                issue: "Recovery check-in",
                status: "In recovery"
            )
        )
        draft.linkedPlantID = plant.id
        draft.day = plant.clinicDay ?? 1
        draft.unlockedDay = max(draft.day, 1)
        presentTrack(
            draft,
            for: DiagnosisSummary(
                id: UUID(),
                plantName: plant.name,
                issue: "Recovery check-in",
                status: "In recovery",
                track: draft
            ),
            app: app,
            router: router
        )
    }
}
