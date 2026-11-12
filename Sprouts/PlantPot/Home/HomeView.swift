import SwiftUI

/// Home: the greeting, local weather, the care streak, today's tasks and the user's plants.
struct HomeView: View {
    let app: AppModel
    let onAddPlant: () -> Void
    let onOpenProfile: () -> Void
    let onOpenGarden: () -> Void

    @State private var showsStorm = false
    @State private var completions = 0

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                SetupGardenHeader(focus: ScenePoint(xUnits: 40, yUnits: 44), unit: 5.6, plants: app.plants)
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
                        Text("\(app.doneCount) of \(app.todaysTasks.count) done")
                            .font(.system(size: 13))
                            .foregroundStyle(GardenPalette.inkSecondary)
                            .contentTransition(.numericText())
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
            .padding(.bottom, 130)
            .reportsTabBarCollapse(threshold: 64)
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
        } else {
            ForEach(app.todaysTasks) { task in
                TaskRow(
                    task: task,
                    isDone: app.isDone(task),
                    onToggle: { toggle(task) },
                    onDetails: detailsAction(for: task)
                )
            }
            if app.todaysTasks.allSatisfy(app.isDone) {
                SetupNotice(
                    symbol: "checkmark",
                    text: Text("\(Text("All caught up. ").bold())Your garden is happy."),
                    tone: .success
                )
                .transition(.opacity)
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
                HStack(spacing: 10) {
                    ForEach(app.plants) { plant in
                        Button(action: onOpenGarden) {
                            HomePlantCard(plant: plant)
                        }
                        .buttonStyle(GardenPressStyle())
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.top, 6)
    }

    private func toggle(_ task: CareTask) {
        let wasDone = app.isDone(task)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            app.toggle(task)
        }
        if !wasDone {
            completions += 1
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

/// A plant in the Home row.
struct HomePlantCard: View {
    let plant: GardenPlant

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GardenPlantThumbnail(artName: plant.artName, side: 94)
            Text(plant.name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
                .lineLimit(1)
            HStack(spacing: 5) {
                Circle().fill(plant.health.tint).frame(width: 8, height: 8)
                Text(plant.health.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
        }
        .frame(width: 94)
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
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
