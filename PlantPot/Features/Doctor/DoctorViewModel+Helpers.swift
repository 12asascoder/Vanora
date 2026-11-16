import Foundation

extension DoctorViewModel {
    var currentDraft: DetectedDraft {
        DetectedDraft(
            photo: photoData,
            plantName: detectedName,
            confidence: detectedConfidence,
            rooms: gardenPlants,
            selectedRoomID: selectedPlantID,
            notes: notes,
            symptoms: symptoms,
            isLoading: false,
            errorMessage: nil,
            gardenLink: gardenLink,
            candidates: candidates
        )
    }

    var recentStatus: ScreenStatus {
        ScreenStatus(isLoading: isLoadingRecent, errorMessage: recentError)
    }

    func presentStarted(_ plan: RecoveryTrack, app: AppModel, router: AppRouter) {
        var linked = plan
        linked.linkedPlantID = GardenClinicSync.beginRecovery(
            app: app,
            carePlantID: selectedPlantID,
            plantName: plan.plantName,
            day: plan.day
        ) ?? plan.linkedPlantID
        track = linked
        recent = RecentDiagnosesStore.withTrack(linked, onto: recent)
        RecentDiagnosesStore.save(recent)
        phase = .tracking
        router.setDoctor([.diagnosis, .recovery])
        Haptics.success()
    }

    @MainActor
    func presentTrack(_ plan: RecoveryTrack, for summary: DiagnosisSummary, app: AppModel, router: AppRouter) {
        var ready = LocalRecoveryBuilder.prepared(plan)
        if ready.linkedPlantID == nil {
            ready.linkedPlantID = GardenClinicSync.gardenID(
                for: selectedPlantID,
                plantName: ready.plantName.isEmpty ? summary.plantName : ready.plantName,
                in: app
            )
        }
        GardenClinicSync.syncTrack(ready, to: app)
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
        router.setDoctor([.recovery])
        Haptics.success()
    }

    func checked(_ result: Diagnosis) -> Diagnosis {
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
            isUnsure: true,
            remoteID: result.remoteID
        )
    }

    func diagnoseFailureMessage(_ error: Error) -> String {
        if AppErrorMapper.isCancellation(error) {
            return ""
        }
        let mapped = AppErrorMapper.map(error, isOnline: NetworkMonitor.shared.isOnline) ?? .unknown
        return mapped.userMessage
    }

    func rememberDiagnosis(_ diagnosis: Diagnosis) {
        var summary = RecentDiagnosesStore.summary(from: diagnosis)
        summary.diagnosis = diagnosis
        recent = RecentDiagnosesStore.merge([summary], onto: recent)
        RecentDiagnosesStore.save(recent)
    }

    func storeDiagnosisID(from diagnosis: Diagnosis) -> String {
        if diagnosis.remoteID.isEmpty == false {
            return diagnosis.remoteID
        }
        return recent.first(where: { $0.diagnosis == diagnosis })?.id.uuidString ?? UUID().uuidString
    }
}
