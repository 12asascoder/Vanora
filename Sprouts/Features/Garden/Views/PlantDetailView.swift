import SwiftUI

struct PlantDetailView: View {
    var plant: GardenPlant
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var extraTasks: [CareTask] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
                header
                hero
                stats
                if extraTasks.isEmpty == false {
                    extraTaskList
                }
                Text("Care at a Glance")
                    .font(SproutTheme.Typeface.titleSmall())
                    .foregroundStyle(SproutTheme.textPrimary)
                glanceGrid
                wishlistButton
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 36)
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
        .task { await loadExtraTasks() }
    }

    private var extraTaskList: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.small) {
            Text("More care")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            ForEach(extraTasks) { task in
                HStack {
                    Text(task.reasonText ?? task.type.capitalized)
                        .font(SproutTheme.Typeface.body())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Spacer()
                    Button("Done") {
                        Task { await completeExtra(task) }
                    }
                    .font(SproutTheme.Typeface.captionBold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(SproutTheme.primary)
                    .clipShape(Capsule())
                }
                .padding(SproutTheme.Space.compact)
                .background(SproutTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
                    .font(SproutTheme.Typeface.title())
                    .foregroundStyle(SproutTheme.textPrimary)
                Text("Plant since May · \(plant.scientificName)")
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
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
                .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            Text(plant.room)
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.45))
                .clipShape(Capsule())
                .padding(12)
        }
    }

    private var stats: some View {
        HStack(spacing: SproutTheme.Space.compact) {
            stat(symbol: "drop.fill", title: "Next Drink", value: plant.care.nextDrink)
            stat(symbol: "thermometer", title: "Ideal Temp", value: plant.care.idealTemp)
        }
    }

    private func stat(symbol: String, title: String, value: String) -> some View {
        HStack(spacing: SproutTheme.Space.compact) {
            Image(systemName: symbol)
                .foregroundStyle(SproutTheme.primary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(SproutTheme.Typeface.micro())
                    .foregroundStyle(SproutTheme.textSecondary)
                Text(value)
                    .font(SproutTheme.Typeface.heading())
                    .foregroundStyle(SproutTheme.textPrimary)
            }
            Spacer()
        }
        .padding(SproutTheme.Space.medium)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
    }

    private var glanceGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: SproutTheme.Space.compact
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
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.primary)
            .frame(maxWidth: .infinity)
            .padding()
            .background(SproutTheme.card)
            .clipShape(Capsule())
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
                    .foregroundStyle(SproutTheme.primary)
                Spacer()
                Text(title)
                    .font(SproutTheme.Typeface.micro())
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            Text(value)
                .font(SproutTheme.Typeface.heading())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(detail)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
        }
        .padding(SproutTheme.Space.medium)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
    }
}

#Preview {
    PlantDetailView(plant: MockPlantData.starterGarden()[0], store: .preview)
}
