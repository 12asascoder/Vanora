import Foundation

extension DoctorModel {
    func markStepDone(_ id: UUID) {
        guard var track else {
            return
        }
        guard let index = track.tasks.firstIndex(where: { $0.id == id }) else {
            return
        }
        if track.tasks[index].isDone {
            persist(track)
            return
        }
        track.tasks[index].isDone = true
        track.tasks[index].when = "Done"
        track.doneCount = track.tasks.filter(\.isDone).count
        track.experiencePoints += 5
        persist(track)
        Haptics.success()
    }

    func finishCurrentDay() {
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
        persist(track)
        Haptics.success()
    }

    @discardableResult
    func updateCondition(_ condition: RecoveryCondition, note: String) -> ConditionOutcome {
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
        persist(track)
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

    private func persist(_ track: RecoveryTrack) {
        self.track = track
        recent = RecentDiagnosesStore.withTrack(track, onto: recent)
        RecentDiagnosesStore.save(recent)
    }
}
