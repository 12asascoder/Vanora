import Foundation

extension DoctorViewModel {
    func markStepDone(_ id: UUID, app: AppModel, store: AppStore) {
        guard var track else {
            return
        }
        guard let index = track.tasks.firstIndex(where: { $0.id == id }) else {
            return
        }
        if track.tasks[index].isDone {
            persist(track, app: app, store: store)
            return
        }
        track.tasks[index].isDone = true
        track.tasks[index].when = "Done"
        track.doneCount = track.tasks.filter(\.isDone).count
        track.experiencePoints += 5
        if track.todayComplete {
            track.dayFinishedOn = .now
        }
        persist(track, app: app, store: store)
        Haptics.success()
    }

    func finishCurrentDay(app: AppModel, store: AppStore) {
        guard var track else {
            return
        }
        track.experiencePoints += 20
        if track.day < track.totalDays {
            track.day += 1
            track.unlockedDay = max(track.unlockedDay, track.day)
        }
        for index in track.tasks.indices where track.tasks[index].day == track.day {
            track.tasks[index].when = "Today"
        }
        track.dayFinishedOn = nil
        persist(track, app: app, store: store)
        Haptics.success()
    }

    /// A finished day stays finished until a later date, then the plan moves on by itself.
    func advanceIfNewDay(app: AppModel, store: AppStore) {
        guard let track, track.todayComplete, track.day < track.totalDays,
              let finished = track.dayFinishedOn, Calendar.current.isDateInToday(finished) == false else {
            return
        }
        finishCurrentDay(app: app, store: store)
    }

    @discardableResult
    func updateCondition(
        _ condition: RecoveryCondition,
        note: String,
        app: AppModel,
        store: AppStore
    ) -> ConditionOutcome {
        guard var track else {
            return ConditionOutcome(previous: .moderate, current: .moderate, gainedPoints: 0)
        }
        let previous = track.level
        var gainedPoints = 0
        switch condition {
        case .better:
            track.level = shiftedLevel(previous, isUpgrade: true)
            gainedPoints = 10
            track.experiencePoints += gainedPoints
            if track.level == .strong {
                store.markRecovered(plantName: track.plantName)
            }
        case .same:
            break
        case .worse:
            track.level = shiftedLevel(previous, isUpgrade: false)
        }
        track.lastCondition = condition
        track.lastLogDate = Date()
        if note.isEmpty == false {
            track.photos.insert(
                ProgressPhoto(id: UUID(), dayLabel: "Day \(track.day) · \(note)", imageData: nil),
                at: 0
            )
        }
        persist(track, app: app, store: store)
        Haptics.success()
        return ConditionOutcome(previous: previous, current: track.level, gainedPoints: gainedPoints)
    }

    private func shiftedLevel(_ level: RecoveryLevel, isUpgrade: Bool) -> RecoveryLevel {
        let order = RecoveryLevel.allCases
        guard let index = order.firstIndex(of: level) else {
            return level
        }
        if isUpgrade {
            return order[min(index + 1, order.count - 1)]
        }
        return order[max(index - 1, 0)]
    }

    private func persist(_ track: RecoveryTrack, app: AppModel, store: AppStore) {
        self.track = track
        recent = RecentDiagnosesStore.withTrack(track, onto: recent)
        RecentDiagnosesStore.save(recent)
        GardenClinicSync.syncTrack(track, to: app)
        if track.statusLabel == "Protocol complete" || track.level == .strong {
            store.markRecovered(plantName: track.plantName)
        }
    }
}
