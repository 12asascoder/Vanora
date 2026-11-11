import PhotosUI
import SwiftUI

private enum HistoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case recovering = "Recovering"
    case recovered = "Recovered"
    case unsolved = "Unsolved"

    var id: String { rawValue }
}

struct DoctorHomeView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Bindable var model: DoctorViewModel
    @EnvironmentObject private var gardenStore: GardenStore

    @State private var pickedPhoto: PhotosPickerItem?
    @State private var historyFilter: HistoryFilter = .all
    @State private var showFullHistory = false

    var body: some View {
        ZStack {
            GardenStageBackground(
                store: gardenStore,
                moment: .recovery,
                allowsInteraction: false,
                isAnimated: true,
                washOpacity: 0.58
            )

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

    private var header: some View {
        Text("Plant doctor")
            .font(PlantPotChrome.title(28))
            .foregroundColor(PlantPotChrome.ink)
    }

    private var checkPlantCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Check a plant")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            Text("Snap a leaf, stem, or soil and we'll look for what needs care.")
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
            Button(action: diagnose) {
                Label("Scan a plant", systemImage: "camera.fill")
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
        VStack(alignment: .leading, spacing: 12) {
            Text("Active recoveries")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)

            let recovering = model.recent.filter { improving($0) || $0.track != nil }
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

            ForEach(filteredHistory.prefix(3)) { item in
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

    private var filteredHistory: [DiagnosisSummary] {
        switch historyFilter {
        case .all:
            return model.recent
        case .recovering:
            return model.recent.filter { improving($0) }
        case .recovered:
            return model.recent.filter {
                $0.status.lowercased().contains("recover")
                    && $0.status.lowercased().contains("improv") == false
            }
        case .unsolved:
            return model.recent.filter { improving($0) == false && $0.track == nil }
        }
    }

    private func recoveryRow(_ item: DiagnosisSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Text(item.issue)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            ProgressView(value: progress(for: item))
                .tint(PlantPotChrome.forest)
                .animation(.easeInOut(duration: 0.25), value: progress(for: item))
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private func progress(for item: DiagnosisSummary) -> Double {
        if let track = item.track, track.totalDays > 0 {
            return Double(track.day) / Double(track.totalDays)
        }
        return improving(item) ? 0.45 : 0.15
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

    private func improving(_ item: DiagnosisSummary) -> Bool {
        let status = item.status.lowercased()
        return status.contains("improv") || status.contains("recover") || status.contains("heal")
    }

    private func statusChip(_ item: DiagnosisSummary) -> some View {
        let good = improving(item)
        return Text(item.status.uppercased())
            .font(PlantPotChrome.caption(10))
            .foregroundColor(good ? PlantPotChrome.forest : PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(
                    good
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
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self) {
            model.usePhoto(data, store: store, router: router)
        }
    }
}

private struct DiagnosisHistorySheet: View {
    var items: [DiagnosisSummary]
    @Binding var filter: HistoryFilter
    var onOpen: (DiagnosisSummary) -> Void

    private var filtered: [DiagnosisSummary] {
        switch filter {
        case .all: items
        case .recovering:
            items.filter {
                $0.status.lowercased().contains("improv")
                    || $0.status.lowercased().contains("recover")
            }
        case .recovered:
            items.filter { $0.status.lowercased().contains("recovered") }
        case .unsolved:
            items.filter { $0.track == nil }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(HistoryFilter.allCases) { item in
                            let selected = filter == item
                            Button {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    filter = item
                                }
                            } label: {
                                Text(item.rawValue)
                                    .font(PlantPotChrome.caption(12))
                                    .foregroundColor(selected ? .white : PlantPotChrome.ink)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(
                                            selected ? PlantPotChrome.forest : PlantPotChrome.card
                                        )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                }

                List(filtered) { item in
                    Button {
                        onOpen(item)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.plantName)
                                .font(PlantPotChrome.heading(15))
                                .foregroundColor(PlantPotChrome.ink)
                            Text("\(item.issue) · \(item.status)")
                                .font(PlantPotChrome.caption(12))
                                .foregroundColor(PlantPotChrome.muted)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background(PlantPotChrome.cream.ignoresSafeArea())
            .navigationTitle("Diagnosis history")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    DoctorHomeView(store: .preview, router: AppRouter(), model: DoctorViewModel())
        .environmentObject(GardenStore())
}
