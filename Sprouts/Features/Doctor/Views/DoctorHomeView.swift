import PhotosUI
import SwiftUI

struct DoctorHomeView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Bindable var model: DoctorViewModel
    @EnvironmentObject private var gardenStore: GardenStore

    @State private var pickedPhoto: PhotosPickerItem?

    var body: some View {
        ZStack {
            // Doctor keeps ambient garden motion (splash / garden / doctor / fertiliser only).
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
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, SproutTheme.Space.bottomBar)
                .padding(.top, SproutTheme.Space.medium)
            }
        }
        .gardenScreen()
        .sproutHideNavBar()
        .onChange(of: pickedPhoto) { _, item in
            Task {
                await loadPicked(item)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Text("Plant doctor")
                .font(PlantPotChrome.title(28))
                .foregroundColor(PlantPotChrome.ink)
            Spacer(minLength: 0)
        }
    }

    private var checkPlantCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Check a plant")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            Text("Snap a leaf, stem, or soil and we'll look for what needs care.")
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
            PlantPotPrimaryButton(title: "Open camera", action: diagnose)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text("Upload from gallery")
                    .font(PlantPotChrome.heading(14))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var activeRecoveries: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active recoveries")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)

            if model.recentStatus.isLoading {
                ProgressView("Loading diagnoses")
                    .tint(PlantPotChrome.forest)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else if let message = model.recentStatus.errorMessage {
                statusPanel {
                    Text("Could not load diagnoses")
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(message)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                        .multilineTextAlignment(.center)
                    PlantPotPrimaryButton(title: "Try again") {
                        Task { await model.loadRecent(store: store) }
                    }
                }
            } else if model.recent.isEmpty {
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
                VStack(spacing: 10) {
                    ForEach(model.recent) { item in
                        diagnosisRow(item)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Task { await model.openRecent(item, store: store, router: router) }
                            }
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHint("Opens the recovery track")
                    }
                }
            }
        }
    }

    private func statusPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 10) {
            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
    }

    private func diagnosisRow(_ item: DiagnosisSummary) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(PlantPotChrome.sage.opacity(0.45))
                    .frame(width: 40, height: 40)
                MiniLeafGlyph()
                    .fill(PlantPotChrome.forest)
                    .frame(width: 16, height: 18)
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                    .lineLimit(1)
                Text(item.status)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            statusChip(item)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.plantName), \(item.status)")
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

private struct MiniLeafGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    DoctorHomeView(store: .preview, router: AppRouter(), model: DoctorViewModel())
        .environmentObject(GardenStore())
}
