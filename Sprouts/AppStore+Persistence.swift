import Foundation
import SwiftData

extension AppStore {
    func loadPersisted() {
        guard let context = modelContext else {
            ingredients = fertilizerService.ingredients()
            batches = fertilizerService.starterBatches()
            return
        }
        loadProfile(from: context)
        loadPlants(from: context)
        loadBatches(from: context)
        loadIngredients(from: context)
        catalog = plantsService.catalog()
        recipes = fertilizerService.recipes()
        if ingredients.isEmpty {
            ingredients = fertilizerService.ingredients()
        }
        if batches.isEmpty && session.hasCompletedOnboarding {
            batches = fertilizerService.starterBatches()
        }
    }

    func persistAll() {
        guard let context = modelContext else { return }
        isSaving = true
        persistProfile(in: context)
        persistPlants(in: context)
        persistBatches(in: context)
        persistIngredients(in: context)
        try? context.save()
        isSaving = false
    }

    private func loadProfile(from context: ModelContext) {
        let descriptor = FetchDescriptor<StoredProfile>()
        let rows = (try? context.fetch(descriptor)) ?? []
        guard let stored = rows.first else {
            let snap = profileService.snapshot()
            profile.latestWin = snap.latestWin
            profile.latestWinDetail = snap.latestWinDetail
            return
        }
        session.userName = stored.name
        session.email = stored.email
        session.hasCompletedOnboarding = stored.hasCompletedOnboarding
        session.isSignedIn = stored.isSignedIn
        session.hasLeftSplash = stored.hasCompletedOnboarding
        profile.name = stored.name
        profile.email = stored.email
        profile.dayStreak = stored.dayStreak
        profile.badgeCount = stored.badgeCount
        profile.locationName = stored.locationName
        if let latitude = stored.locationLatitude,
           let longitude = stored.locationLongitude,
           abs(latitude) > 0.01 || abs(longitude) > 0.01 {
            locationService.place = PlaceSnapshot(
                latitude: latitude,
                longitude: longitude,
                cityName: stored.locationName,
                region: "",
                country: "",
                countryCode: "",
                timeZoneIdentifier: stored.locationTimeZone ?? "",
                source: PlaceSource(rawValue: stored.locationSource ?? "") ?? .manual
            )
        }
        reminders.isEnabled = stored.reminderEnabled
        reminders.hour = stored.reminderHour
        reminders.minute = stored.reminderMinute
        reminders.wateringOn = stored.wateringOn
        reminders.fertilizingOn = stored.fertilizingOn
        reminders.generalCareOn = stored.generalCareOn
        fontScale = stored.fontScale == 0 ? 1.0 : stored.fontScale
        SproutTheme.fontScale = CGFloat(fontScale)
    }

    private func loadPlants(from context: ModelContext) {
        let descriptor = FetchDescriptor<StoredGardenPlant>()
        let rows = (try? context.fetch(descriptor)) ?? []
        var loaded = rows.compactMap { stored in
            decodePlant(stored)
        }
        var changed = false
        for index in loaded.indices {
            let title = loaded[index].displayTitle
            if loaded[index].name != title {
                loaded[index].name = title
                changed = true
            }
        }
        plants = loaded
        if changed {
            persistAll()
        }
    }

    private func loadBatches(from context: ModelContext) {
        let descriptor = FetchDescriptor<StoredBatch>()
        let rows = (try? context.fetch(descriptor)) ?? []
        batches = rows.map { stored in
            FertilizerBatch(
                id: stored.id,
                name: stored.name,
                recipeName: stored.recipeName,
                stage: BatchStage(rawValue: stored.stageRaw) ?? .collecting,
                progress: stored.progress,
                startedOn: stored.startedOn,
                notes: stored.notes,
                isComplete: stored.isComplete,
                currentStep: stored.currentStep
            )
        }
    }

    private func loadIngredients(from context: ModelContext) {
        let descriptor = FetchDescriptor<StoredIngredient>()
        let rows = (try? context.fetch(descriptor)) ?? []
        ingredients = rows.map { stored in
            KitchenIngredient(
                id: stored.id,
                name: stored.name,
                unit: stored.unit,
                quantity: stored.quantity,
                isSelected: stored.isSelected,
                isCustom: stored.isCustom
            )
        }
    }

    private func persistProfile(in context: ModelContext) {
        let descriptor = FetchDescriptor<StoredProfile>()
        let rows = (try? context.fetch(descriptor)) ?? []
        let stored = rows.first ?? StoredProfile(
            name: session.userName,
            email: session.email,
            hasCompletedOnboarding: session.hasCompletedOnboarding,
            isSignedIn: session.isSignedIn,
            dayStreak: profile.dayStreak,
            badgeCount: profile.badgeCount,
            reminderEnabled: reminders.isEnabled,
            reminderHour: reminders.hour,
            reminderMinute: reminders.minute,
            wateringOn: reminders.wateringOn,
            fertilizingOn: reminders.fertilizingOn,
            generalCareOn: reminders.generalCareOn,
            locationName: profile.locationName,
            locationLatitude: locationService.place?.latitude,
            locationLongitude: locationService.place?.longitude,
            locationTimeZone: locationService.place?.timeZoneIdentifier,
            locationClimate: locationService.weather?.climateZone,
            locationSource: locationService.place?.source.rawValue
        )
        stored.name = session.userName
        stored.email = session.email
        stored.hasCompletedOnboarding = session.hasCompletedOnboarding
        stored.isSignedIn = session.isSignedIn
        stored.dayStreak = profile.dayStreak
        stored.badgeCount = profile.badgeCount
        stored.reminderEnabled = reminders.isEnabled
        stored.reminderHour = reminders.hour
        stored.reminderMinute = reminders.minute
        stored.wateringOn = reminders.wateringOn
        stored.fertilizingOn = reminders.fertilizingOn
        stored.generalCareOn = reminders.generalCareOn
        stored.locationName = profile.locationName
        stored.locationLatitude = locationService.place?.latitude
        stored.locationLongitude = locationService.place?.longitude
        stored.locationTimeZone = locationService.place?.timeZoneIdentifier
        stored.locationClimate = locationService.weather?.climateZone
        stored.locationSource = locationService.place?.source.rawValue
        stored.fontScale = fontScale
        if rows.isEmpty {
            context.insert(stored)
        }
    }

    private func persistPlants(in context: ModelContext) {
        let descriptor = FetchDescriptor<StoredGardenPlant>()
        let rows = (try? context.fetch(descriptor)) ?? []
        for row in rows {
            context.delete(row)
        }
        for plant in plants {
            context.insert(encodePlant(plant))
        }
    }

    private func persistBatches(in context: ModelContext) {
        let descriptor = FetchDescriptor<StoredBatch>()
        let rows = (try? context.fetch(descriptor)) ?? []
        for row in rows {
            context.delete(row)
        }
        for batch in batches {
            context.insert(
                StoredBatch(
                    id: batch.id,
                    name: batch.name,
                    recipeName: batch.recipeName,
                    stageRaw: batch.stage.rawValue,
                    progress: batch.progress,
                    startedOn: batch.startedOn,
                    notes: batch.notes,
                    isComplete: batch.isComplete,
                    currentStep: batch.currentStep
                )
            )
        }
    }

    private func persistIngredients(in context: ModelContext) {
        let descriptor = FetchDescriptor<StoredIngredient>()
        let rows = (try? context.fetch(descriptor)) ?? []
        for row in rows {
            context.delete(row)
        }
        for item in ingredients {
            context.insert(
                StoredIngredient(
                    id: item.id,
                    name: item.name,
                    unit: item.unit,
                    quantity: item.quantity,
                    isSelected: item.isSelected,
                    isCustom: item.isCustom
                )
            )
        }
    }

    private func decodePlant(_ stored: StoredGardenPlant) -> GardenPlant? {
        let tags = (try? JSONDecoder().decode([String].self, from: stored.tagsData)) ?? []
        let care = (try? JSONDecoder().decode(CareGuide.self, from: stored.careData))
            ?? MockPlantData.defaultCare
        return GardenPlant(
            id: stored.id,
            name: stored.name,
            scientificName: stored.scientificName,
            imageName: stored.imageName,
            room: stored.room,
            status: PlantHealthStatus(rawValue: stored.statusRaw) ?? .healthy,
            tags: tags,
            suitability: stored.suitability,
            care: care,
            isSelected: true,
            isWishlisted: stored.isWishlisted,
            lastWatered: stored.lastWatered,
            lastWateredKnown: stored.lastWateredKnown,
            needsMist: stored.needsMist,
            photoData: stored.photoData
        )
    }

    private func encodePlant(_ plant: GardenPlant) -> StoredGardenPlant {
        let tagsData = (try? JSONEncoder().encode(plant.tags)) ?? Data()
        let careData = (try? JSONEncoder().encode(plant.care)) ?? Data()
        return StoredGardenPlant(
            id: plant.id,
            name: plant.name,
            scientificName: plant.scientificName,
            imageName: plant.imageName,
            room: plant.room,
            statusRaw: plant.status.rawValue,
            tagsData: tagsData,
            suitability: plant.suitability,
            careData: careData,
            isWishlisted: plant.isWishlisted,
            lastWatered: plant.lastWatered,
            lastWateredKnown: plant.lastWateredKnown,
            needsMist: plant.needsMist,
            photoData: plant.photoData
        )
    }
}
