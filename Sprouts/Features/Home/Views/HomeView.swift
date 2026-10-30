import SwiftUI

struct HomeView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    var zoom: Namespace.ID
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: HomeViewModel

    init(store: AppStore, router: AppRouter, zoom: Namespace.ID, model: HomeViewModel? = nil) {
        self.store = store
        self.router = router
        self.zoom = zoom
        _model = State(initialValue: model ?? HomeViewModel(store: store))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
                header
                CareStreakCard(streak: model.streak, week: model.week)
                DailyCareCard(
                    tasksLeft: model.tasksLeft,
                    summary: model.summaryText,
                    isLoading: model.state == .loading,
                    errorText: errorText,
                    retry: { Task { await model.refresh(userInitiated: true) } }
                )
                Text("My Plants")
                    .font(SproutTheme.Typeface.titleSmall())
                    .foregroundStyle(SproutTheme.textTertiary)
                    .padding(.top, SproutTheme.Space.tiny)
                plantList
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, SproutTheme.Space.bottomBar)
        }
        .sproutScreen()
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
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingPhrase)
                    .font(SproutTheme.Typeface.display())
                    .foregroundStyle(SproutTheme.textPrimary)
                Text(store.greetingName)
                    .font(SproutTheme.Typeface.display())
                    .foregroundStyle(SproutTheme.textPrimary)
                weatherSubtitle
            }
            Spacer()
            HStack(spacing: SproutTheme.Space.small) {
                SproutCircleIconButton(systemName: "plus", accessibilityName: "Add plant") {
                    router.isShowingAddPlant = true
                }
                SproutCircleIconButton(systemName: "person.fill", accessibilityName: "Profile") {
                    router.homePath.append(HomeRoute.profile)
                }
            }
        }
        .padding(.top, SproutTheme.Space.medium)
    }

    private var greetingPhrase: String {
        PlaceInsights.greeting(timeZone: store.locationService.localTimeZone)
    }

    @ViewBuilder
    private var weatherSubtitle: some View {
        if store.locationService.canRetryWeather {
            Button {
                Task { await store.locationService.retryWeather() }
            } label: {
                Text(store.locationService.weatherLine)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        } else {
            Text(store.locationService.weatherLine)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
                .padding(.top, 2)
        }
    }

    @ViewBuilder
    private var plantList: some View {
        if store.plants.isEmpty {
            EmptyStateView(
                title: "Your garden is empty",
                message: "Tap + to onboard a plant you already love.",
                systemImage: "leaf",
                actionTitle: "Add a plant",
                action: { router.isShowingAddPlant = true }
            )
            .frame(height: 240)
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

    private func plantName(for plantId: String) -> String {
        store.plants.first { $0.id.uuidString.caseInsensitiveCompare(plantId) == .orderedSame }?.displayTitle
            ?? "this plant"
    }
}
