import PhotosUI
import SwiftUI

struct DoctorHomeView: View {
    let app: AppModel
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Bindable var model: DoctorViewModel

    @State private var pickedPhoto: PhotosPickerItem?
    @State private var historyFilter: DoctorHistoryFilter = .all
    @State private var showFullHistory = false
    @State private var photoError: String?

    var body: some View {
        ZStack(alignment: .top) {
            clinicBackdrop
            ScrollView {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: 248)
                        .allowsHitTesting(false)
                    sheetContent
                        .fertiliserSheet()
                }
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .plantPotHideNavBar()
        .onChange(of: pickedPhoto) { _, item in
            Task { await loadPicked(item) }
        }
        .alert(
            "Photo not used",
            isPresented: Binding(get: { photoError != nil }, set: { if !$0 { photoError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(photoError ?? "")
        }
        .sheet(isPresented: $showFullHistory) {
            DiagnosisHistorySheet(
                items: model.recent,
                filter: $historyFilter,
                onOpen: { item in
                    showFullHistory = false
                    Task { await model.openRecent(item, app: app, store: store, router: router) }
                }
            )
            .presentationDetents([.large])
        }
    }

    /// The plant clinic beside the cottage. The focus sits a little below the stall because the
    /// sheet covers the lower part of this band, which keeps the stall centred in what stays visible.
    private var clinicBackdrop: some View {
        SetupGardenHeader(
            focus: ScenePoint(
                xUnits: GardenStations.clinicCenter.xUnits,
                yUnits: GardenStations.clinicCenter.yUnits + 2.5
            ),
            unit: 11,
            plants: clinicPlants,
            showsGardener: false
        ) { _, _ in
            EmptyView()
        }
        .frame(maxWidth: .infinity)
        .frame(height: 360)
        .clipped()
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var clinicPlants: [GardenPlant] {
        let recovering = app.plants.filter(\.isInClinic)
        if recovering.isEmpty {
            return []
        }
        return recovering.prefix(1).map { plant in
            var shown = plant
            shown.base = GardenSlots.clinic
            shown.tagY = GardenSlots.clinic.yUnits - 12.5 * shown.scale - 0.5
            shown.spot = "Plant clinic"
            return shown
        }
    }

    private var sheetContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            DoctorHomeCheckCard(pickedPhoto: $pickedPhoto, onDiagnose: diagnose)
            activeRecoveries
            historySection
        }
        .padding(.horizontal, PlantPotTheme.Space.screen)
        .padding(.top, 26)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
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

    private var activeRecoveries: some View {
        let recovering = model.recent.filter(DoctorHomeStatus.isRecovering)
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
                emptyRecoveries
            } else {
                ForEach(recovering.prefix(3)) { item in
                    DoctorHomeRecoveryRow(item: item)
                        .onTapGesture {
                            Task { await model.openRecent(item, app: app, store: store, router: router) }
                        }
                }
            }
        }
    }

    private var emptyRecoveries: some View {
        VStack(spacing: 10) {
            Text("No recoveries yet")
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Text("A recovery plan appears here after you diagnose a plant.")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .doctorHomeCard()
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Diagnosis history")
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Button("See all") { showFullHistory = true }
                    .font(PlantPotChrome.heading(13))
                    .foregroundColor(PlantPotChrome.forest)
            }

            HStack(spacing: 10) {
                DoctorHomeStatTile(value: "\(model.recent.count)", label: "Checks")
                DoctorHomeStatTile(value: "\(recoveredCount)", label: "Recovered")
                DoctorHomeStatTile(value: "\(recoveringCount)", label: "In recovery")
            }

            ForEach(model.recent.prefix(3)) { item in
                DoctorHomeDiagnosisRow(item: item)
                    .onTapGesture {
                        Task { await model.openRecent(item, app: app, store: store, router: router) }
                    }
            }

            if model.recent.isEmpty {
                Text("Past scans will show up here.")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                    .padding(.top, 2)
            }
        }
    }

    private var recoveringCount: Int {
        model.recent.filter(DoctorHomeStatus.isRecovering).count
    }

    private var recoveredCount: Int {
        model.recent.filter(DoctorHomeStatus.isRecovered).count
    }

    private func diagnose() {
        Haptics.tap()
        model.openCamera(router: router)
    }

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        pickedPhoto = nil
        if let data = try? await item.loadTransferable(type: Data.self) {
            photoError = await model.usePhoto(data, store: store, router: router)
        } else {
            photoError = "That photo could not be opened."
        }
    }
}

#Preview {
    DoctorHomeView(
        app: AppModel(storageURL: nil),
        store: .preview,
        router: AppRouter(),
        model: DoctorViewModel()
    )
}
