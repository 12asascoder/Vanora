import SwiftUI

/// Home: the greeting, local weather, the care streak, today's tasks and the user's plants.
struct HomeView: View {
    let app: AppModel
    let onAddPlant: () -> Void
    let onOpenProfile: () -> Void
    let onOpenGarden: () -> Void
    /// Opens My Garden and the detail sheet for this plant.
    var onOpenPlant: (GardenPlant) -> Void = { _ in }

    @State private var showsStorm = false
    @State private var completions = 0
    @State private var lastToggledTaskID: String?
    @State private var lastToggleDate = Date.distantPast
    @State private var recentlyCompletedTaskIDs: Set<String> = []

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                // Only the user's own plants: no illustrated pots by the cottage.
                SetupGardenHeader(
                    focus: ScenePoint(xUnits: 40, yUnits: 44),
                    unit: 5.6,
                    plants: app.plants,
                    decorPots: false
                )
                    .frame(height: 262)
                    .accessibilityHidden(true)
                LinearGradient(
                    gradient: Gradient(stops: [
                        Gradient.Stop(color: GardenPalette.skyTop.opacity(0.95), location: 0.55),
                        Gradient.Stop(color: GardenPalette.skyTop.opacity(0), location: 1)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 210)
                .allowsHitTesting(false)
                header
                    .padding(.top, proxy.safeAreaInsets.top + 8)
                sheet
                    .padding(.top, 222)
            }
            .frame(width: proxy.size.width, height: proxy.size.height + proxy.safeAreaInsets.top, alignment: .top)
            .ignoresSafeArea(edges: .top)
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .sheet(isPresented: $showsStorm) {
            StormSheet(app: app)
                .presentationDetents([.large])
        }
        .sensoryFeedback(.success, trigger: completions) { _, _ in app.preferences.haptics }
        .task {
            await app.refreshWeather()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(app.dateLine)
                    .gardenEyebrow()
                Text("\(app.greeting),\n\(app.profile.displayName)")
                    .font(GardenFont.rounded(28))
                    .foregroundStyle(GardenPalette.ink)
                    .accessibilityAddTraits(.isHeader)
                weatherChip
                    .padding(.top, 4)
            }
            Spacer()
            HStack(spacing: 8) {
                GardenCircleButton(systemImage: "plus", isFilled: true, label: "Add a plant", action: onAddPlant)
                GardenCircleButton(systemImage: "person", isFilled: false, label: "Profile", action: onOpenProfile)
            }
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder private var weatherChip: some View {
        if let city = app.profile.city {
            let weather = app.weather
            let symbol = weather?.stormTonight == true ? "cloud.bolt.rain" : "sun.max"
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .foregroundStyle(weather?.stormTonight == true ? GardenPalette.water : Color(gardenHex: 0xB58A1E))
                Text(weather.map { "\(city) · \(app.temperatureText($0.temperature))" } ?? city)
                    .foregroundStyle(GardenPalette.ink)
            }
            .font(.system(size: 13, weight: .medium))
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(Capsule().fill(GardenPalette.surface.opacity(0.95)))
            .shadow(color: GardenPalette.shadow.opacity(0.12), radius: 5, y: 3)
        }
    }

    // MARK: - Sheet

    private var sheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                StreakCard(streak: app.streak, days: app.weekMarks, subtitle: streakSubtitle)
                HStack(alignment: .firstTextBaseline) {
                    Text("Today")
                        .font(GardenFont.rounded(22))
                        .foregroundStyle(GardenPalette.ink)
                    Spacer()
                    if !app.todaysTasks.isEmpty {
                        MarkAllDoneButton(pendingCount: app.pendingTodayTasks.count, action: completeAll)
                    }
                }
                .padding(.top, 4)
                todayContent
                if !app.plants.isEmpty {
                    myPlants
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .fertiliserSheet()
    }

    private var streakSubtitle: String {
        let tasks = app.todaysTasks
        if !tasks.isEmpty && tasks.allSatisfy(app.isDone) {
            return "Today’s care is done. See you tomorrow!"
        }
        return tasks.isEmpty ? "Your streak starts with your first task" : "Finish today’s tasks to keep it growing"
    }

    @ViewBuilder private var todayContent: some View {
        let visibleTasks = app.todaysTasks.filter {
            !app.isDone($0) || recentlyCompletedTaskIDs.contains($0.id)
        }
        if app.plants.isEmpty {
            HomeEmptyCard(onAddPlant: onAddPlant)
        } else if app.todaysTasks.isEmpty {
            SetupNotice(
                symbol: "checkmark",
                text: Text(
                    "\(Text("All caught up. ").bold())Nothing needs doing today. A leaf wipe would still be lovely."
                ),
                tone: .success
            )
        } else if visibleTasks.isEmpty {
            SetupNotice(
                symbol: "checkmark",
                text: Text("\(Text("All caught up. ").bold())Your garden is happy."),
                tone: .success
            )
            .transition(.opacity)
        } else {
            ForEach(visibleTasks) { task in
                TaskRow(
                    task: task,
                    isDone: app.isDone(task),
                    onToggle: { toggle(task) },
                    onDetails: detailsAction(for: task)
                )
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.96)),
                    removal: .opacity.combined(with: .scale(scale: 0.96))
                ))
            }
        }
    }

    private var myPlants: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("My plants")
                    .font(GardenFont.rounded(22))
                    .foregroundStyle(GardenPalette.ink)
                Spacer()
                Button("See garden", action: onOpenGarden)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.forest)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(app.plants) { plant in
                        Button {
                            onOpenPlant(plant)
                        } label: {
                            HomePlantCard(plant: plant)
                        }
                        .buttonStyle(GardenPressStyle())
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(.top, 6)
    }

    private func toggle(_ task: CareTask) {
        let now = Date.now
        if lastToggledTaskID == task.id && now.timeIntervalSince(lastToggleDate) < 0.45 {
            return
        }
        lastToggledTaskID = task.id
        lastToggleDate = now

        let wasDone = app.isDone(task)
        if !wasDone {
            recentlyCompletedTaskIDs.insert(task.id)
        }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            app.toggle(task)
        }
        if !wasDone {
            completions += 1
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(400))
                withAnimation(.easeInOut(duration: 0.3)) {
                    _ = recentlyCompletedTaskIDs.remove(task.id)
                }
            }
        } else {
            recentlyCompletedTaskIDs.remove(task.id)
        }
    }

    /// Completes every task still pending today, including any below the visible part of the list.
    /// Rows tick over briefly, then fade out together, as they do when ticked one by one.
    private func completeAll() {
        let pendingIDs = Set(app.pendingTodayTasks.map(\.id))
        guard !pendingIDs.isEmpty else {
            return
        }
        recentlyCompletedTaskIDs.formUnion(pendingIDs)
        _ = withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            app.completeAllPendingTasks()
        }
        completions += 1
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(400))
            withAnimation(.easeInOut(duration: 0.3)) {
                recentlyCompletedTaskIDs.subtract(pendingIDs)
            }
        }
    }

    private func detailsAction(for task: CareTask) -> (() -> Void)? {
        if case .storm = task.kind {
            return { showsStorm = true }
        }
        return nil
    }
}

// MARK: - Plant card

/// Media-style plant card: plant hero up top, care copy on a short bottom scrim.
struct HomePlantCard: View {
    let plant: GardenPlant

    private let cardWidth: CGFloat = 172
    /// ~14% shorter than the first pass so the row stays compact.
    private let cardHeight: CGFloat = 196
    private let corner: CGFloat = 24

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            atmosphere
            plantHero
            bottomScrim
            bottomCopy
            topAction
        }
        .frame(width: cardWidth, height: cardHeight)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(GardenPalette.border.opacity(0.55), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 8, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plant.name), \(plant.health.title), \(plant.careSummary)")
    }

    private var atmosphere: some View {
        LinearGradient(
            colors: [
                GardenPalette.sageSoft.opacity(0.95),
                GardenPalette.thumbTop,
                GardenPalette.thumbBottom
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var plantHero: some View {
        Image(plant.gardenArtName)
            .resizable()
            .scaledToFit()
            .frame(width: cardWidth * 0.92, height: cardHeight * 0.62)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 18)
            .allowsHitTesting(false)
    }

    private var bottomScrim: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            LinearGradient(
                colors: [
                    Color.black.opacity(0),
                    Color.black.opacity(0.55),
                    Color.black.opacity(0.78)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 98)
        }
        .allowsHitTesting(false)
    }

    private var bottomCopy: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(plant.name)
                .font(GardenFont.rounded(18, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(plant.careSummary)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.86))
                .lineLimit(1)
            HStack(spacing: 6) {
                Circle()
                    .fill(plant.health.tint)
                    .frame(width: 8, height: 8)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.7), lineWidth: 1))
                Text(plant.health.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var topAction: some View {
        VStack {
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.28))
                        .frame(width: 28, height: 28)
                    Circle()
                        .strokeBorder(Color.white.opacity(0.85), lineWidth: 1.2)
                        .frame(width: 28, height: 28)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(10)
            }
            Spacer()
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Previews
#Preview("Home") {
    HomeView(
        app: .previewWithPlants(),
        onAddPlant: {},
        onOpenProfile: {},
        onOpenGarden: {}
    )
}
