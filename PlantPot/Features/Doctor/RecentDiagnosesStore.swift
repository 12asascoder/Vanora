import Foundation

enum RecentDiagnosesStore {
    static let key = "plantpot.recentDiagnoses.v2"
    private static let legacyKey = "sprouts.recentDiagnoses.v2"

    static func load() -> [DiagnosisSummary] {
        let defaults = UserDefaults.standard
        let data = defaults.data(forKey: key) ?? defaults.data(forKey: legacyKey)
        guard let data,
              let items = try? JSONDecoder().decode([DiagnosisSummary].self, from: data)
        else {
            return []
        }
        if defaults.data(forKey: key) == nil, defaults.data(forKey: legacyKey) != nil {
            defaults.set(data, forKey: key)
            defaults.removeObject(forKey: legacyKey)
        }
        return items
    }

    static func save(_ items: [DiagnosisSummary]) {
        guard let data = try? JSONEncoder().encode(items) else {
            return
        }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func merge(
        _ incoming: [DiagnosisSummary],
        onto existing: [DiagnosisSummary]
    ) -> [DiagnosisSummary] {
        var merged = incoming
        for item in existing where merged.contains(where: { $0.id == item.id }) == false {
            merged.append(item)
        }
        return Array(merged.prefix(20))
    }

    static func summary(from diagnosis: Diagnosis) -> DiagnosisSummary {
        DiagnosisSummary(
            id: UUID(),
            plantName: CareGardenPlantMatcher.displayName(from: diagnosis.plantName),
            issue: diagnosis.diseaseName.isEmpty ? "Needs attention" : diagnosis.diseaseName,
            status: "Needs attention",
            when: "Just now",
            diagnosis: diagnosis,
            track: nil
        )
    }

    static func withTrack(
        _ track: RecoveryTrack,
        onto items: [DiagnosisSummary]
    ) -> [DiagnosisSummary] {
        var updated = items
        if let index = updated.firstIndex(where: {
            $0.plantName == track.plantName || $0.issue == track.issue
        }) {
            updated[index].track = track
            updated[index].status = track.statusLabel
            updated[index].when = "Updated"
            updated[index].plantName = track.plantName.isEmpty
                ? updated[index].plantName
                : track.plantName
        } else {
            updated.insert(
                DiagnosisSummary(
                    id: UUID(),
                    plantName: CareGardenPlantMatcher.displayName(from: track.plantName),
                    issue: track.issue.isEmpty ? "Recovery" : track.issue,
                    status: track.statusLabel,
                    when: "Just now",
                    diagnosis: nil,
                    track: track
                ),
                at: 0
            )
        }
        return Array(updated.prefix(20))
    }
}
