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

    @State private var activeTaskID: UUID?
    @State private var showDayComplete = false
    @State private var showConditionPicker = false

    var body: some View {
        Group {
            if let track, let task = activeTask(in: track) {
                RecoveryStepDemoView(
                    track: track,
                    task: task,
                    stepIndex: stepIndex(of: task, in: track),
                    onClose: closeTask,
                    onMarkDone: { mark(task.id) }
                )
                .id(task.id)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else {
                planScreen
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: activeTaskID)
        .sheet(isPresented: $showDayComplete) {
            if let track {
                RecoveryDaySheet(
                    track: track,
                    onStartNext: startNextDay,
                    onRemind: remindTomorrow,
                    onUpdateCondition: openConditionFromComplete
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(32)
            }
        }
        .sheet(isPresented: $showConditionPicker) {
            RecoveryConditionPicker(onPick: saveCondition, onClose: { showConditionPicker = false })
                .presentationDetents([.medium, .large])
        }
    }

    private var planScreen: some View {
        VStack(spacing: 0) {
            HStack {
                PlantPotBackButton(action: onBack)
                Text("Recovery plan")
                    .font(PlantPotChrome.title(24))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    mainContent
                }
                .padding(20)
                .padding(.bottom, 120)
            }

            if let track {
                PlantPotPrimaryButton(title: planFooterTitle(track), action: startCare)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
            }
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
    }

    @ViewBuilder
    private var mainContent: some View {
        if status.isLoading {
            ProgressView("Loading the plan")
                .tint(PlantPotChrome.forest)
                .frame(maxWidth: .infinity, minHeight: 180)
        } else if let message = status.errorMessage, track == nil {
            VStack(alignment: .leading, spacing: 12) {
                Text("Plan not available")
                    .font(PlantPotChrome.title(24))
                    .foregroundColor(PlantPotChrome.ink)
                Text(message)
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
                PlantPotPrimaryButton(title: "Try again", action: onRetry)
            }
        } else if let track {
            RecoveryTrackHero(track: track)
            RecoveryDayRail(track: track)
            RecoveryProtocolList(
                track: track,
                onSelect: openTask,
                onUpdateCondition: beginCondition
            )
            if track.lastCondition == .worse {
                Button("Re-diagnose this plant", action: onReDiagnose)
                    .font(PlantPotChrome.heading(14))
                    .foregroundColor(PlantPotChrome.forest)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("No recovery plan yet")
                    .font(PlantPotChrome.title(24))
                    .foregroundColor(PlantPotChrome.ink)
                Text("Daily tasks show up here after a diagnosis is saved.")
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
            }
        }
    }

    private func activeTask(in track: RecoveryTrack) -> RecoveryTask? {
        guard let activeTaskID else {
            return nil
        }
        return track.tasks.first { $0.id == activeTaskID }
    }

    private func stepIndex(of task: RecoveryTask, in track: RecoveryTrack) -> Int {
        track.todaysTasks.firstIndex(where: { $0.id == task.id }) ?? 0
    }

    private func planFooterTitle(_ track: RecoveryTrack) -> String {
        if track.todayComplete {
            return "Continue"
        }
        if track.todayDoneCount > 0 {
            return "Continue Day \(track.day) care"
        }
        return "Start Day \(track.day) care"
    }

    private func openTask(_ task: RecoveryTask) {
        Haptics.tap()
        activeTaskID = task.id
    }

    private func closeTask() {
        Haptics.tap()
        activeTaskID = nil
    }

    private func startCare() {
        Haptics.tap()
        guard let track else {
            return
        }
        if track.todayComplete {
            showDayComplete = true
            return
        }
        activeTaskID = track.firstIncompleteToday?.id ?? track.todaysTasks.first?.id
    }

    private func mark(_ id: UUID) {
        let remaining = track?.todaysTasks.filter { $0.id != id && $0.isDone == false } ?? []
        onMarkStep(id)
        if remaining.isEmpty {
            activeTaskID = nil
            showDayComplete = true
        } else {
            activeTaskID = remaining.first?.id
        }
    }

    private func startNextDay() {
        Haptics.success()
        guard let track else {
            return
        }
        let nextID = track.tasks.first { task in
            task.day == track.nextDayNumber && task.isDone == false
        }?.id
        onFinishDay()
        showDayComplete = false
        activeTaskID = nextID
    }

    /// Keeps today marked done; the plan moves to the next day tomorrow.
    private func remindTomorrow() {
        Haptics.tap()
        showDayComplete = false
        activeTaskID = nil
        onBack()
    }

    private func beginCondition() {
        Haptics.tap()
        showConditionPicker = true
    }

    private func openConditionFromComplete() {
        showDayComplete = false
        showConditionPicker = true
    }

    private func saveCondition(_ condition: RecoveryCondition, _ note: String) {
        _ = onCondition(condition, note)
        showConditionPicker = false
    }
}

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
