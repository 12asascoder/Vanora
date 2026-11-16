import Foundation

#if DEBUG
extension Diagnosis {
    static var preview: Diagnosis {
        Diagnosis(
            plantName: "Cherry tomato",
            confidence: 0.86,
            diseaseName: "Early blight",
            explanation: "Dark patches on the lower leaves after wet weather.",
            steps: [
                CareStep(
                    id: UUID(),
                    order: 1,
                    title: "Remove affected leaves",
                    detail: "Snip yellow and spotted leaves at the stem.",
                    sourceName: "Local clinic",
                    sourceURL: ""
                )
            ],
            isUnsure: false,
            scannedDetail: "Lower leaves",
            issueNote: "Started after rain"
        )
    }
}

extension RecoveryTrack {
    static var preview: RecoveryTrack {
        let task = RecoveryTask(
            id: UUID(),
            title: "Check the leaves",
            detail: "Look under each leaf for spots.",
            isDone: false,
            sourceName: "Clinic",
            day: 1,
            when: "Today"
        )
        return RecoveryTrack(
            plantName: "Cherry tomato",
            day: 1,
            totalDays: 7,
            doneCount: 0,
            totalTasks: 3,
            tasks: [task],
            photos: [],
            issue: "Early blight",
            experiencePoints: 20,
            level: .moderate,
            unlockedDay: 1
        )
    }
}

extension DetectedDraft {
    static var preview: DetectedDraft {
        DetectedDraft(
            photo: nil,
            plantName: "Cherry tomato",
            confidence: 0.91,
            rooms: MockPlantData.starterGarden(),
            selectedRoomID: nil,
            notes: "Dark patches on the lower leaves since the rain.",
            isLoading: false,
            errorMessage: nil,
            gardenLink: .suggestAdd("Cherry tomato")
        )
    }
}

extension DiagnosisSummary {
    static var preview: DiagnosisSummary {
        DiagnosisSummary(
            id: UUID(),
            plantName: "Cherry tomato",
            issue: "Early blight",
            status: "Recovering",
            when: "Today",
            diagnosis: .preview,
            track: .preview
        )
    }
}

extension PlantDetectedActions {
    static var preview: PlantDetectedActions {
        PlantDetectedActions(
            onChange: { _ in },
            onAnalyse: {},
            onBack: {},
            onVoiceNote: { _ in },
            onAddToGarden: {},
            onSkipGardenAdd: {}
        )
    }
}
#endif
