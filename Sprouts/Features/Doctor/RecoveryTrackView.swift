import SwiftUI

struct RecoveryTrackView: View {
    var track: RecoveryTrack?
    var status: ScreenStatus
    var onMarkStep: (UUID) -> Void
    var onFinishDay: () -> Void
    var onCondition: (RecoveryCondition, String) -> ConditionOutcome
    var onReDiagnose: () -> Void
    var onRetry: () -> Void
    var onBack: () -> Void

    @State private var showDayOverlay = true
    @State private var showDemo = false
    @State private var demoTaskID: UUID?
    @State private var showConditionPicker = false
    @State private var showConditionResult = false
    @State private var resultCondition: RecoveryCondition = .same
    @State private var resultPrevious: RecoveryLevel = .moderate
    @State private var resultCurrent: RecoveryLevel = .moderate
    @State private var resultXP = 0

    var body: some View {
        SproutPinnedChrome {
            SproutTopBar(title: "Recovery Track", backTitle: "Back", onBack: onBack)
        } content: {
            mainContent
        } footer: {
            if track != nil {
                Button(action: beginCondition) {
                    Label("Update Plant Condition", systemImage: "leaf.fill")
                }
                .buttonStyle(SproutButtonStyle())
            }
        }
        .sheet(isPresented: $showDayOverlay) {
            if let track {
                RecoveryDaySheet(track: track, onClose: { showDayOverlay = false }, onStart: startDay)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.hidden)
            }
        }
        .fullScreenCover(isPresented: $showDemo) {
            if let track, let task = demoTask(in: track) {
                RecoveryStepDemoView(
                    track: track,
                    task: task,
                    stepIndex: stepIndex(of: task, in: track),
                    onClose: { showDemo = false; showDayOverlay = true },
                    onMarkDone: { mark(task.id) },
                    onFinishDay: finishDay
                )
            }
        }
        .sheet(isPresented: $showConditionPicker) {
            RecoveryConditionPicker(onPick: saveCondition, onClose: { showConditionPicker = false })
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showConditionResult) {
            if let track {
                RecoveryConditionResult(
                    plantName: track.plantName,
                    previous: resultPrevious,
                    current: resultCurrent,
                    condition: resultCondition,
                    day: track.day,
                    gainedPoints: resultXP,
                    onContinue: {
                        showConditionResult = false
                        showDayOverlay = true
                    },
                    onReDiagnose: onReDiagnose
                )
            }
        }
        .onAppear {
            showDayOverlay = true
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        if status.isLoading {
            ProgressView("Loading the plan")
                .frame(maxWidth: .infinity, minHeight: 180)
        } else if let message = status.errorMessage, track == nil {
            SproutStateMessage(
                title: "Plan not available",
                message: message,
                retryTitle: "Try again",
                onRetry: onRetry
            )
        } else if let track {
            RecoveryTrackHero(track: track)
            RecoveryDayRail(track: track)
            RecoveryProtocolList(track: track)
        } else {
            SproutStateMessage(
                title: "No recovery plan yet",
                message: "Daily tasks show up here after a diagnosis is saved.",
                retryTitle: nil,
                onRetry: nil
            )
        }
    }

    private func demoTask(in track: RecoveryTrack) -> RecoveryTask? {
        if let demoTaskID, let match = track.tasks.first(where: { $0.id == demoTaskID }) {
            return match
        }
        return track.firstIncompleteToday ?? track.todaysTasks.last
    }

    private func stepIndex(of task: RecoveryTask, in track: RecoveryTrack) -> Int {
        track.todaysTasks.firstIndex(where: { $0.id == task.id }) ?? 0
    }

    private func startDay() {
        Haptics.tap()
        showDayOverlay = false
        demoTaskID = track?.firstIncompleteToday?.id ?? track?.todaysTasks.first?.id
        showDemo = true
    }

    private func mark(_ id: UUID) {
        let remaining = track?.todaysTasks.filter { $0.id != id && $0.isDone == false }
        onMarkStep(id)
        demoTaskID = remaining?.first?.id ?? id
    }

    private func finishDay() {
        onFinishDay()
        showDemo = false
        demoTaskID = nil
        showDayOverlay = true
    }

    private func beginCondition() {
        Haptics.tap()
        showConditionPicker = true
    }

    private func saveCondition(_ condition: RecoveryCondition, _ note: String) {
        let outcome = onCondition(condition, note)
        resultPrevious = outcome.previous
        resultCurrent = outcome.current
        resultXP = outcome.gainedPoints
        resultCondition = condition
        showConditionPicker = false
        showDemo = false
        showConditionResult = true
    }
}

#if DEBUG
#Preview("Recovery empty") {
    RecoveryTrackView(
        track: nil,
        status: ScreenStatus(),
        onMarkStep: { _ in },
        onFinishDay: {},
        onCondition: { _, _ in ConditionOutcome(previous: .moderate, current: .moderate, gainedPoints: 0) },
        onReDiagnose: {},
        onRetry: {},
        onBack: {}
    )
}
#endif
