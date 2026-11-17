import SwiftUI

struct DoctorStack: View {
    let app: AppModel
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @State private var model = DoctorViewModel()

    var body: some View {
        NavigationStack(path: $router.doctorPath) {
            DoctorHomeView(app: app, store: store, router: router, model: model)
                .navigationDestination(for: DoctorRoute.self) { route in
                    destination(route)
                        .toolbar(.hidden, for: .navigationBar)
                        .toolbarBackground(.hidden, for: .navigationBar)
                        .toolbarVisibility(.hidden, for: .tabBar)
                        .enablesInteractivePop()
                }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .enablesInteractivePop()
        .task {
            await model.loadRecent(store: store)
        }
        .onChange(of: store.plants) { _, plants in
            model.gardenPlants = plants
        }
        .onChange(of: router.pendingClinicPlantID) { _, plantID in
            guard let plantID else {
                return
            }
            router.pendingClinicPlantID = nil
            Task {
                await model.openClinicPlant(id: plantID, app: app, store: store, router: router)
            }
        }
        .onAppear {
            if let plantID = router.pendingClinicPlantID {
                router.pendingClinicPlantID = nil
                Task {
                    await model.openClinicPlant(id: plantID, app: app, store: store, router: router)
                }
            }
        }
    }

    @ViewBuilder
    private func destination(_ route: DoctorRoute) -> some View {
        switch route {
        case .camera:
            cameraScreen
        case .detected:
            detectedScreen
        case .analysing:
            analysingScreen
        case .diagnosis:
            diagnosisScreen
        case .planStarted:
            planStartedScreen
        case .recovery:
            recoveryScreen
        }
    }

    private var cameraScreen: some View {
        DoctorCameraView(
            setup: CameraSetup(hint: model.liveHint, errorMessage: nil),
            onClose: { model.closeCamera(router: router) },
            onPhoto: { await model.usePhoto($0, store: store, router: router) }
        )
    }

    private var detectedScreen: some View {
        PlantDetectedView(
            draft: model.currentDraft,
            actions: PlantDetectedActions(
                onChange: { model.updateDraft($0) },
                onAnalyse: { Task { await model.analyse(app: app, store: store, router: router) } },
                onBack: { model.returnToDoctorHub(router: router) },
                onVoiceNote: recordVoiceNote,
                onAddToGarden: { model.addDetectedToGarden(app: app, store: store) },
                onSkipGardenAdd: { model.skipGardenAdd() },
                onGardenPromptShown: { model.markGardenPromptHandled() },
                onPickCandidate: { model.pickCandidate($0) }
            ),
            isRecording: store.speech.isRecording,
            voiceHint: store.speech.errorMessage
        )
    }

    private var analysingScreen: some View {
        AnalysingView(
            plantName: model.detectedName,
            userNotes: SymptomDiagnosis.description(symptoms: model.symptoms, notes: model.notes),
            status: ScreenStatus(
                isLoading: model.phase == .analysing,
                errorMessage: model.phase == .failed ? model.failureMessage : nil
            ),
            onCancel: { model.cancelAnalysis(router: router) },
            onRetry: { Task { await model.analyse(app: app, store: store, router: router) } },
            onSeeDiagnosis: { model.openDiagnosis(router: router) }
        )
    }

    private var diagnosisScreen: some View {
        DiagnosisView(
            diagnosis: model.diagnosis,
            status: ScreenStatus(
                isLoading: false,
                errorMessage: model.phase == .failed ? model.failureMessage : nil
            ),
            onStartPlan: { Task { await model.startPlan(app: app, store: store, router: router) } },
            onScanAnother: { model.scanAnother(router: router) },
            onBack: { model.goBack(router: router) }
        )
    }

    private var planStartedScreen: some View {
        PlanStartedView(
            plantName: model.track?.plantName ?? "",
            dayCount: model.track?.totalDays ?? 0,
            taskCount: model.track?.totalTasks ?? 0,
            onOpenTrack: { model.openTrack(router: router) },
            onBack: { model.goBack(router: router) }
        )
    }

    private var recoveryScreen: some View {
        RecoveryTrackView(
            track: model.track,
            status: ScreenStatus(
                errorMessage: model.failureMessage.isEmpty ? nil : model.failureMessage
            ),
            onMarkStep: { model.markStepDone($0, app: app, store: store) },
            onFinishDay: { model.finishCurrentDay(app: app, store: store) },
            onCondition: { model.updateCondition($0, note: $1, app: app, store: store) },
            onReDiagnose: { model.scanAnother(router: router) },
            onRetry: { Task { await model.startPlan(app: app, store: store, router: router) } },
            onBack: { model.returnToDoctorHub(router: router) }
        )
        .onAppear { model.advanceIfNewDay(app: app, store: store) }
    }

    private func recordVoiceNote(_ deliver: @escaping (String) -> Void) {
        Task {
            await store.speech.toggle(update: deliver)
        }
    }
}

// MARK: - Previews
#Preview("Doctor stack") {
    DoctorStack(app: .previewWithPlants(), store: .preview, router: AppRouter())
}
