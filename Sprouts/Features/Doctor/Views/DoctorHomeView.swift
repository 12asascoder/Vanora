import PhotosUI
import SwiftUI

struct DoctorHomeView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Bindable var model: DoctorViewModel

    @State private var pickedPhoto: PhotosPickerItem?
    @State private var historyFilter: DoctorHistoryFilter = .all
    @State private var showFullHistory = false

    var body: some View {
        ZStack {
            SetupGardenHeader(
                focus: ScenePoint(xUnits: 58, yUnits: 88),
                unit: 5.4,
                plants: clinicPlants
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            LinearGradient(
                colors: [
                    PlantPotChrome.cream.opacity(0.15),
                    PlantPotChrome.cream.opacity(0.82),
                    PlantPotChrome.cream
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    checkPlantCard
                    activeRecoveries
                    historySection
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, SproutTheme.Space.bottomBar)
                .padding(.top, SproutTheme.Space.medium)
            }
        }
        .gardenScreen()
        .sproutHideNavBar()
        .onChange(of: pickedPhoto) { _, item in
            Task { await loadPicked(item) }
        }
        .sheet(isPresented: $showFullHistory) {
            DiagnosisHistorySheet(
                items: model.recent,
                filter: $historyFilter,
                onOpen: { item in
                    showFullHistory = false
                    Task { await model.openRecent(item, store: store, router: router) }
                }
            )
            .presentationDetents([.large])
        }
    }

    private var clinicPlants: [GardenPlant] {
        store.plants.prefix(3).map { plant in
            GardenPlant(
                id: plant.id.uuidString,
                name: plant.name,
                kind: .tomato,
                health: .recovering,
                spot: plant.room,
                base: ScenePoint(xUnits: 55, yUnits: 78),
                tagY: 62,
                clinicDay: 1
            )
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Your plant clinic")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.forest)
                .textCase(.uppercase)
                .tracking(0.8)
            Text("Plant doctor")
                .font(PlantPotChrome.title(32))
                .foregroundColor(PlantPotChrome.ink)
        }
    }

    private var checkPlantCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(PlantPotChrome.sage.opacity(0.45)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Check a plant")
                        .font(PlantPotChrome.heading(18))
                        .foregroundColor(PlantPotChrome.ink)
                    Text("Snap a leaf, stem, or soil and we’ll look for what needs care.")
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.muted)
                }
            }
            Button(action: diagnose) {
                Label("Open camera", systemImage: "camera.fill")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            .buttonStyle(.plain)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text("Open camera roll")
                    .font(PlantPotChrome.heading(14))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private var activeRecoveries: some View {
        let recovering = model.recent.filter { isRecovering($0) }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active recoveries")
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Text("\(recovering.count) \(recovering.count == 1 ? "plant" : "plants")")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }

            if recovering.isEmpty {
                statusPanel {
                    Text("No recoveries yet")
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text("A recovery plan appears here after you diagnose a plant.")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                        .multilineTextAlignment(.center)
                }
            } else {
                ForEach(recovering.prefix(3)) { item in
                    recoveryRow(item)
                        .onTapGesture {
                            Task { await model.openRecent(item, store: store, router: router) }
                        }
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Diagnosis history")
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Button("See all") {
                    showFullHistory = true
                }
                .font(PlantPotChrome.heading(13))
                .foregroundColor(PlantPotChrome.forest)
            }

            historyStats

            ForEach(model.recent.prefix(3)) { item in
                diagnosisRow(item)
                    .onTapGesture {
                        Task { await model.openRecent(item, store: store, router: router) }
                    }
            }

            if model.recent.isEmpty {
                Text("Past scans will show up here.")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
        }
    }

    private var historyStats: some View {
        HStack(spacing: 10) {
            statTile(value: "\(model.recent.count)", label: "Checks")
            statTile(value: "\(recoveredCount)", label: "Recovered")
            statTile(value: "\(recoveringCount)", label: "In recovery")
        }
    }

    private var recoveringCount: Int {
        model.recent.filter { isRecovering($0) }.count
    }

    private var recoveredCount: Int {
        model.recent.filter { isRecovered($0) }.count
    }

    private func statTile(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(PlantPotChrome.title(22))
                .foregroundColor(PlantPotChrome.ink)
            Text(label)
                .font(PlantPotChrome.caption(11))
                .foregroundColor(PlantPotChrome.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private func recoveryRow(_ item: DiagnosisSummary) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "leaf.fill")
                        .foregroundColor(PlantPotChrome.forest)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Text(recoverySubtitle(item))
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                ProgressView(value: progress(for: item))
                    .tint(PlantPotChrome.forest)
            }
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private func recoverySubtitle(_ item: DiagnosisSummary) -> String {
        if let track = item.track {
            return "\(item.issue) · Day \(track.day) of \(track.totalDays)"
        }
        return item.issue
    }

    private func progress(for item: DiagnosisSummary) -> Double {
        if let track = item.track, track.totalDays > 0 {
            return Double(track.day) / Double(track.totalDays)
        }
        return isRecovering(item) ? 0.45 : 0.15
    }

    private func statusPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 10) {
            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(cardFill)
    }

    private func diagnosisRow(_ item: DiagnosisSummary) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "stethoscope")
                        .foregroundColor(PlantPotChrome.forest)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Text("\(item.issue) · \(item.when)")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer()
            statusChip(item)
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private func isRecovering(_ item: DiagnosisSummary) -> Bool {
        if item.track != nil, isRecovered(item) == false {
            return true
        }
        let status = item.status.lowercased()
        return status.contains("improv") || status.contains("recovering") || status.contains("heal")
    }

    private func isRecovered(_ item: DiagnosisSummary) -> Bool {
        let status = item.status.lowercased()
        if status.contains("recovered") || status.contains("complete") {
            return true
        }
        guard let track = item.track else {
            return false
        }
        return track.day >= track.totalDays && track.todayComplete
    }

    private func statusChip(_ item: DiagnosisSummary) -> some View {
        let recovered = isRecovered(item)
        let recovering = isRecovering(item)
        let label = recovered ? "Recovered" : (recovering ? "In recovery" : item.status)
        return Text(label)
            .font(PlantPotChrome.caption(10))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(
                    recovered
                        ? PlantPotChrome.thriving.opacity(0.28)
                        : recovering
                            ? PlantPotChrome.sage.opacity(0.45)
                            : PlantPotChrome.needsCare.opacity(0.35)
                )
            )
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }

    private func diagnose() {
        Haptics.tap()
        model.openCamera(router: router)
    }

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        if let data = try? await item.loadTransferable(type: Data.self) {
            model.usePhoto(data, store: store, router: router)
        }
    }
}

#Preview {
    DoctorHomeView(store: .preview, router: AppRouter(), model: DoctorViewModel())
}
