import SwiftUI

struct HomeView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    var zoom: Namespace.ID
    @EnvironmentObject private var gardenStore: GardenStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: HomeViewModel

    init(store: AppStore, router: AppRouter, zoom: Namespace.ID, model: HomeViewModel? = nil) {
        self.store = store
        self.router = router
        self.zoom = zoom
        _model = State(initialValue: model ?? HomeViewModel(store: store))
    }

    var body: some View {
        ZStack {
            // Home: still garden + still plant thumbs (no sprout grow / leaf sway).
            GardenStageBackground(
                store: gardenStore,
                moment: .overview,
                allowsInteraction: false,
                isAnimated: false,
                washOpacity: 0.55
            )

            ScrollView {
                VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
                    header
                    CareStreakCard(streak: model.streak, week: model.week)
                    todaySection
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, SproutTheme.Space.bottomBar)
            }
        }
        .environment(\.gardenAnimates, false)
        .environment(\.gardenAmbientPaused, true)
        .gardenScreen()
        .sproutHideNavBar()
        .task { await model.refresh() }
        .onChange(of: store.networkMonitor.isOnline) { wasOnline, isOnline in
            if wasOnline == false && isOnline {
                Task { await model.refresh() }
            }
        }
        .onChange(of: store.locationService.place) { _, _ in
            Task { await model.refresh() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await model.refresh() }
            }
        }
        .sheet(item: $model.soilTask) { task in
            SoilCheckSheet(
                plantName: plantName(for: task.plantId),
                onYes: { Task { await model.confirmWater() } },
                onNotYet: { Task { await model.declineWater() } }
            )
        }
        .sheet(item: $model.movePlant) { plant in
            MovePlantSheet(
                plantName: plant.name,
                spaces: model.today?.spaces ?? [],
                suggestedId: plant.topTask?.suggestedSpaceId,
                onChoose: { space in Task { await model.chooseSpace(space) } }
            )
        }
        .sheet(item: lightSpaceBinding) { space in
            SpaceLightSheet(spaceName: space.name) { level, sun in
                Task { await model.saveLight(level: level, sun: sun) }
            }
        }
    }

    private var errorText: String? {
        switch model.state {
        case .failed(let message): message
        case .offline: "You are offline. Retry when you are back on Wi-Fi."
        default: nil
        }
    }

    private var lightSpaceBinding: Binding<CareSpace?> {
        Binding(
            get: { model.lightPromptSpace },
            set: { value in
                if value == nil { model.lightSpaceId = nil }
            }
        )
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(dateLine)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                    .tracking(0.6)
                Text("\(greetingPhrase), \(store.greetingName)")
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                weatherPill
            }
            Spacer()
            HStack(spacing: 10) {
                GardenCircleButton(kind: .plus, accessibilityName: "Add plant") {
                    router.isShowingAddPlant = true
                }
                GardenCircleButton(kind: .person, accessibilityName: "Profile") {
                    router.homePath.append(HomeRoute.profile)
                }
            }
        }
        .padding(.top, SproutTheme.Space.medium)
    }

    private var dateLine: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: Date()).uppercased()
    }

    private var greetingPhrase: String {
        PlaceInsights.greeting(timeZone: store.locationService.localTimeZone)
    }

    private var weatherPill: some View {
        Group {
            if store.locationService.canRetryWeather {
                Button {
                    Task { await store.locationService.retryWeather() }
                } label: {
                    weatherPillLabel
                }
                .buttonStyle(.plain)
            } else {
                weatherPillLabel
            }
        }
        .padding(.top, 2)
    }

    private var weatherPillLabel: some View {
        Text(store.locationService.weatherLine)
            .font(PlantPotChrome.caption(12))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(PlantPotChrome.card.opacity(0.92)))
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
    }

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today")
                    .font(PlantPotChrome.heading(20))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Text(todayCountLabel)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }

            DailyCareCard(
                tasksLeft: model.tasksLeft,
                summary: model.summaryText,
                isLoading: model.state == .loading,
                errorText: errorText,
                retry: { Task { await model.refresh(userInitiated: true) } }
            )

            if store.plants.isEmpty {
                emptyTasks
            } else {
                VStack(spacing: SproutTheme.Space.compact) {
                    ForEach(store.plants) { plant in
                        HomePlantRow(
                            plant: plant,
                            card: model.card(for: plant),
                            isActing: model.actingTaskId == model.card(for: plant)?.topTask?.id,
                            onOpen: { router.homePath.append(HomeRoute.plantDetail(plant.id)) },
                            onAction: { model.tapAction(plant: plant) }
                        )
                        .matchedTransitionSource(id: plant.id, in: zoom)
                    }
                }
            }
        }
    }

    private var todayCountLabel: String {
        let total = max(store.plants.count, model.tasksLeft)
        if store.plants.isEmpty {
            return "0 of 0 done"
        }
        let done = max(0, total - model.tasksLeft)
        return "\(done) of \(total) done"
    }

    private var emptyTasks: some View {
        VStack(spacing: 14) {
            Text("No tasks yet. Add your first plant and we'll plan its watering, feeding and check-ins here.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
            PlantPotPrimaryButton(title: "Add a plant") {
                router.isShowingAddPlant = true
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
    }

    private func plantName(for plantId: String) -> String {
        store.plants.first { $0.id.uuidString.caseInsensitiveCompare(plantId) == .orderedSame }?.displayTitle
            ?? "this plant"
    }
}
