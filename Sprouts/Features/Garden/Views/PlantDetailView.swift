import SwiftUI

struct PlantDetailView: View {
    var plant: GardenPlant
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var extraTasks: [CareTask] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                hero
                stats
                if extraTasks.isEmpty == false {
                    extraTaskList
                }
                Text("Care at a Glance")
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                glanceGrid
                wishlistButton
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 36)
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
        .task { await loadExtraTasks() }
    }

    private var extraTaskList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("More care")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            ForEach(extraTasks) { task in
                HStack {
                    Text(task.reasonText ?? task.type.capitalized)
                        .font(PlantPotChrome.body(15))
                        .foregroundColor(PlantPotChrome.ink)
                    Spacer()
                    Button("Done") {
                        Task { await completeExtra(task) }
                    }
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(PlantPotChrome.forest))
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(PlantPotChrome.card.opacity(0.96))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
                )
            }
        }
    }

    private func loadExtraTasks() async {
        let token = await store.supabase.currentToken()
        guard let today = try? await store.taskService.today(token: token) else {
            return
        }
        let match = today.plants.first {
            $0.plantId.caseInsensitiveCompare(plant.id.uuidString) == .orderedSame
                || $0.name == plant.name
                || $0.name == plant.displayTitle
        }
        extraTasks = match?.otherTasks ?? []
    }

    private func completeExtra(_ task: CareTask) async {
        let token = await store.supabase.currentToken()
        _ = try? await store.taskService.complete(taskId: task.id, token: token)
        await loadExtraTasks()
    }

    private var header: some View {
        HStack(alignment: .center) {
            SproutBackButton { dismiss() }
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.displayTitle)
                    .font(PlantPotChrome.title(24))
                    .foregroundColor(PlantPotChrome.ink)
                Text("Plant since May · \(plant.scientificName)")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer()
        }
        .padding(.top, SproutTheme.Space.compact)
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text(plant.room)
                .font(PlantPotChrome.caption(11))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.black.opacity(0.45)))
                .padding(12)
        }
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat(symbol: "drop.fill", title: "Next Drink", value: plant.care.nextDrink)
            stat(symbol: "thermometer", title: "Ideal Temp", value: plant.care.idealTemp)
        }
    }

    private func stat(symbol: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .foregroundColor(PlantPotChrome.forest)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                Text(value)
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(PlantPotChrome.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var glanceGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 10
        ) {
            CareGlanceCard(
                symbol: "drop.fill",
                title: "WATER",
                value: plant.care.watering,
                detail: plant.care.wateringDetail
            )
            CareGlanceCard(
                symbol: "sun.max.fill",
                title: "LIGHT",
                value: plant.care.light,
                detail: plant.care.lightDetail
            )
            CareGlanceCard(
                symbol: "humidity.fill",
                title: "HUMIDITY",
                value: plant.care.humidity,
                detail: plant.care.humidityDetail
            )
            CareGlanceCard(
                symbol: "sparkles",
                title: "CLEANING",
                value: plant.care.cleaning,
                detail: plant.care.cleaningDetail
            )
        }
    }

    private var wishlistButton: some View {
        Button {
            store.toggleWishlist(plant)
        } label: {
            HStack {
                Image(systemName: plant.isWishlisted ? "bookmark.fill" : "bookmark")
                Text(plant.isWishlisted ? "Saved to wishlist" : "Save to wishlist")
            }
            .font(PlantPotChrome.heading(15))
            .foregroundColor(PlantPotChrome.forest)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Capsule().fill(PlantPotChrome.card.opacity(0.96)))
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct CareGlanceCard: View {
    var symbol: String
    var title: String
    var value: String
    var detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: symbol)
                    .foregroundColor(PlantPotChrome.forest)
                Spacer()
                Text(title)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Text(value)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Text(detail)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    PlantDetailView(plant: MockPlantData.starterGarden()[0], store: .preview)
        .environmentObject(GardenStore())
}
