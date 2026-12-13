import Foundation

// MARK: - Completing all of today's tasks at once

extension AppModel {
    /// Today's tasks that still need doing, including any below the visible part of the list.
    var pendingTodayTasks: [CareTask] {
        todaysTasks.filter { !isDone($0) }
    }

    /// Ticks off every task still pending today in one go.
    ///
    /// Tasks that are already done are skipped, so nothing is counted twice. Each pending task is
    /// completed through `toggle(_:)`, exactly as if its own checkbox were tapped, so watering dates,
    /// fertiliser steps, undo by un-ticking, the streak and saving all behave as they do today.
    /// Returns the tasks that were completed.
    @discardableResult
    func completeAllPendingTasks() -> [CareTask] {
        let pending = pendingTodayTasks
        var completed: [CareTask] = []
        for task in pending where !isDone(task) {
            toggle(task)
            completed.append(task)
        }
        return completed
    }
}
