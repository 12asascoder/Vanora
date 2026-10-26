import PhotosUI
import SwiftUI

struct DoctorView: View {
    @Environment(\.colorScheme) private var scheme
    var recent: [DiagnosisSummary]
    var status: ScreenStatus
    var onDiagnose: () -> Void
    var onPhoto: (Data) -> Void
    var onRetry: () -> Void
    var onOpenRecent: (DiagnosisSummary) -> Void

    @State private var pickedPhoto: PhotosPickerItem?

    var body: some View {
        SproutScrollScreen {
            VStack(alignment: .leading, spacing: 18) {
                Text("Plant Diagnosis")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                uploadCard
                Button(action: diagnose) {
                    Text("Diagnose a Plant")
                }
                .buttonStyle(SproutButtonStyle())
                .accessibilityHint("Opens the camera")
                recentSection
            }
        }
        .onChange(of: pickedPhoto) { _, item in
            Task {
                await loadPicked(item)
            }
        }
    }

    private var uploadCard: some View {
        SproutCard {
            VStack(spacing: 16) {
                Image(systemName: "camera")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 64, height: 64)
                    .background(Theme.chip, in: Circle())
                    .accessibilityHidden(true)
                Text("Upload or Take Photo")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text("Snap leaves, stems, or soil for AI diagnosis")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.muted(scheme))
                HStack(spacing: 12) {
                    outlineButton("Camera", "camera.viewfinder", diagnose)
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        outlineLabel("Gallery", "photo")
                    }
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .padding(14)
            .background(Theme.canvas(scheme).opacity(0.35), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Theme.primary.opacity(0.35), style: StrokeStyle(lineWidth: 1.4, dash: [7, 5]))
            }
        }
    }

    private func outlineButton(_ title: String, _ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            outlineLabel(title, symbol)
        }
    }

    private func outlineLabel(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
            Text(title)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(Theme.primary)
        .padding(.horizontal, 16)
        .frame(minHeight: 40)
        .background(Theme.card(scheme), in: Capsule())
        .overlay {
            Capsule().stroke(Theme.primary.opacity(0.25), lineWidth: 1)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("Recent Diagnoses")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .frame(maxWidth: .infinity, alignment: .leading)
            if status.isLoading {
                ProgressView("Loading diagnoses")
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else if let message = status.errorMessage {
                SproutStateMessage(
                    title: "Could not load diagnoses",
                    message: message,
                    retryTitle: "Try again",
                    onRetry: onRetry
                )
                .frame(maxWidth: .infinity, minHeight: 160)
            } else if recent.isEmpty {
                SproutStateMessage(
                    title: "No diagnoses yet",
                    message: "A diagnosis appears here after you photograph a plant.",
                    retryTitle: nil,
                    onRetry: nil
                )
                .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                VStack(alignment: .center, spacing: 12) {
                    ForEach(recent) { item in
                        diagnosisRow(item)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                onOpenRecent(item)
                            }
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHint("Opens the recovery track")
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func diagnosisRow(_ item: DiagnosisSummary) -> some View {
        SproutCard {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Theme.chip)
                    .frame(width: 40, height: 40)
                    .background(Theme.primary, in: Circle())
                    .accessibilityHidden(true)
                Text(item.plantName)
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                    .lineLimit(1)
                Spacer(minLength: 8)
                statusChip(item)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.plantName), \(item.status)")
    }

    private func improving(_ item: DiagnosisSummary) -> Bool {
        item.status.lowercased().contains("improv")
    }

    private func statusChip(_ item: DiagnosisSummary) -> some View {
        let good = improving(item)
        return HStack(spacing: 4) {
            Image(systemName: good ? "arrow.up.right" : "clock")
                .font(.caption2.weight(.bold))
            Text(item.status)
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(good ? Theme.primary : Theme.issue)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(good ? Theme.chip : Theme.warning, in: Capsule())
    }

    private func diagnose() {
        Haptics.tap()
        onDiagnose()
    }

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        if let data = try? await item.loadTransferable(type: Data.self) {
            onPhoto(data)
        }
    }
}

struct DoctorFlowView: View {
    @Bindable var model: DoctorModel
    var onGoHome: () -> Void

    var body: some View {
        NavigationStack(path: $model.path) {
            DoctorView(
                recent: model.recent,
                status: ScreenStatus(isLoading: model.isLoadingRecent, errorMessage: model.recentError),
                onDiagnose: { model.openCamera() },
                onPhoto: { model.usePhoto($0) },
                onRetry: { Task { await model.loadRecent() } },
                onOpenRecent: { item in
                    Task { await model.openRecent(item) }
                }
            )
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
            await model.loadRecent()
        }
    }

    @ViewBuilder
    private func destination(_ route: DoctorRoute) -> some View {
        switch route {
        case .camera:
            DoctorCameraView(
                setup: CameraSetup(hint: model.liveHint, showsPlaceholder: false, errorMessage: nil),
                onClose: { model.closeCamera() },
                onPhoto: { model.usePhoto($0) }
            )
        case .detected:
            PlantDetectedView(
                draft: currentDraft,
                onChange: { model.updateDraft($0) },
                onAnalyse: { Task { await model.analyse() } },
                onBack: { model.leaveToHome(goHome: onGoHome) }
            )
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

    private var analysingScreen: some View {
        AnalysingView(
            plantName: model.detectedName,
            status: ScreenStatus(
                isLoading: model.phase == .analysing,
                errorMessage: model.phase == .failed ? model.failureMessage : nil
            ),
            onCancel: { model.cancelAnalysis() },
            onRetry: { Task { await model.analyse() } }
        )
    }

    private var diagnosisScreen: some View {
        DiagnosisView(
            diagnosis: model.diagnosis,
            status: ScreenStatus(
                isLoading: false,
                errorMessage: model.phase == .failed ? model.failureMessage : nil
            ),
            onStartPlan: { Task { await model.startPlan() } },
            onScanAnother: { model.scanAnother() },
            onBack: { model.goBack() }
        )
    }

    private var planStartedScreen: some View {
        PlanStartedView(
            plantName: model.track?.plantName ?? "",
            dayCount: model.track?.totalDays ?? 0,
            taskCount: model.track?.totalTasks ?? 0,
            onOpenTrack: { model.openTrack() },
            onBack: { model.goBack() }
        )
    }

    private var recoveryScreen: some View {
        RecoveryTrackView(
            track: model.track,
            status: ScreenStatus(errorMessage: model.failureMessage.isEmpty ? nil : model.failureMessage),
            onMarkStep: { model.markStepDone($0) },
            onFinishDay: { model.finishCurrentDay() },
            onCondition: { model.updateCondition($0, note: $1) },
            onReDiagnose: { model.scanAnother() },
            onRetry: { Task { await model.startPlan() } },
            onBack: { model.returnToDoctorHub() }
        )
    }

    private var currentDraft: DetectedDraft {
        DetectedDraft(
            photo: model.photoData,
            plantName: model.detectedName,
            confidence: model.detectedConfidence,
            rooms: model.gardenPlants,
            selectedRoomID: model.selectedPlantID,
            notes: model.notes,
            isLoading: false,
            errorMessage: nil
        )
    }
}

#if DEBUG
#Preview("Doctor empty") {
    DoctorView(
        recent: [],
        status: ScreenStatus(),
        onDiagnose: {},
        onPhoto: { _ in },
        onRetry: {},
        onOpenRecent: { _ in }
    )
}

#Preview("Doctor loading") {
    DoctorView(
        recent: [],
        status: ScreenStatus(isLoading: true),
        onDiagnose: {},
        onPhoto: { _ in },
        onRetry: {},
        onOpenRecent: { _ in }
    )
}

#Preview("Doctor error") {
    DoctorView(
        recent: [],
        status: ScreenStatus(errorMessage: "The diagnosis list could not be loaded."),
        onDiagnose: {},
        onPhoto: { _ in },
        onRetry: {},
        onOpenRecent: { _ in }
    )
}
#endif
