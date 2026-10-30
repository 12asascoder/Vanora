import Foundation
import SwiftData

enum Persistence {
    static func container(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            StoredGardenPlant.self,
            StoredProfile.self,
            StoredBatch.self,
            StoredIngredient.self
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            if inMemory {
                throw error
            }
            removeStoreFiles()
            return try ModelContainer(for: schema, configurations: config)
        }
    }

    private static func removeStoreFiles() {
        let folder = URL.applicationSupportDirectory
        let names = [
            "default.store",
            "default.store-wal",
            "default.store-shm",
            "default.store-journal"
        ]
        for name in names {
            try? FileManager.default.removeItem(at: folder.appending(path: name))
        }
    }
}
