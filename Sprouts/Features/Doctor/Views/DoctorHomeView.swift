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
            GardenStageBackground(
                store: gardenStore,
                moment: .recovery,
                allowsInteraction: false,
                washOpacity: 0.5
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Plant Diagnosis")
                        .font(GardenType.serifTitle(30))
                        .foregroundColor(Palette.ink)
                    uploadCard
                    GardenTerracottaButton(title: "Diagnose a Plant", action: diagnose)
                        .accessibilityHint("Opens the camera")
                    recentSection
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

    private var uploadCard: some View {
        GardenPanel(cornerRadius: 18) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Palette.sage.opacity(0.35))
                        .frame(width: 64, height: 64)
                    CameraGlyph()
                        .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .frame(width: 26, height: 22)
                }
                .accessibilityHidden(true)
                Text("Upload or Take Photo")
                    .font(GardenType.serifHeading(18))
                    .foregroundColor(Palette.ink)
                Text("Snap leaves, stems, or soil for AI diagnosis")
                    .font(GardenType.roundedBody(14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Palette.ink.opacity(0.65))
                HStack(spacing: 12) {
                    Button(action: diagnose) {
                        DoctorOutlineLabel(title: "Camera")
                    }
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        DoctorOutlineLabel(title: "Gallery")
                    }
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .padding(14)
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        Palette.terracotta.opacity(0.35),
                        style: StrokeStyle(lineWidth: 1.4, dash: [7, 5])
                    )
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("Recent Diagnoses")
                .font(GardenType.serifHeading(20))
                .foregroundColor(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if model.recentStatus.isLoading {
                ProgressView("Loading diagnoses")
                    .tint(Palette.terracotta)
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else if let message = model.recentStatus.errorMessage {
                GardenPanel(cornerRadius: 16) {
                    VStack(spacing: 10) {
                        Text("Could not load diagnoses")
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text(message)
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                            .multilineTextAlignment(.center)
                        GardenTerracottaButton(title: "Try again") {
                            Task { await model.loadRecent(store: store) }
                        }
                        .padding(.horizontal, 40)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, minHeight: 160)
            } else if model.recent.isEmpty {
                GardenPanel(cornerRadius: 16) {
                    VStack(spacing: 10) {
                        Text("No diagnoses yet")
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text("A diagnosis appears here after you photograph a plant.")
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                            .multilineTextAlignment(.center)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                VStack(alignment: .center, spacing: 12) {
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
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func diagnosisRow(_ item: DiagnosisSummary) -> some View {
        GardenPanel(cornerRadius: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Palette.terracotta)
                        .frame(width: 40, height: 40)
                    MiniLeafGlyph()
                        .fill(Color.white)
                        .frame(width: 16, height: 18)
                }
                .accessibilityHidden(true)
                Text(item.plantName)
                    .font(GardenType.serifHeading(16))
                    .foregroundColor(Palette.ink)
                    .lineLimit(1)
                Spacer(minLength: 8)
                statusChip(item)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.plantName), \(item.status)")
    }

    private func improving(_ item: DiagnosisSummary) -> Bool {
        item.status.lowercased().contains("improv")
    }

    private func statusChip(_ item: DiagnosisSummary) -> some View {
        let good = improving(item)
        return Text(item.status)
            .font(GardenType.roundedCaption(11))
            .foregroundColor(good ? Palette.ink : Palette.terracotta)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(good ? Palette.sage.opacity(0.45) : Palette.peach.opacity(0.55))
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

private struct DoctorOutlineLabel: View {
    var title: String

    var body: some View {
        Text(title)
            .font(GardenType.roundedBold(14))
            .foregroundColor(Palette.terracotta)
            .padding(.horizontal, 16)
            .frame(minHeight: 40)
            .background(Palette.cream, in: Capsule())
            .overlay {
                Capsule().stroke(Palette.terracotta.opacity(0.35), lineWidth: 1)
            }
    }
}

private struct CameraGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let body = CGRect(
            x: rect.minX,
            y: rect.minY + rect.height * 0.18,
            width: rect.width,
            height: rect.height * 0.72
        )
        path.addRoundedRect(in: body, cornerSize: CGSize(width: 4, height: 4))
        path.addEllipse(
            in: CGRect(
                x: rect.midX - rect.width * 0.18,
                y: rect.midY - rect.height * 0.12,
                width: rect.width * 0.36,
                height: rect.height * 0.36
            )
        )
        path.addRoundedRect(
            in: CGRect(
                x: rect.midX - rect.width * 0.14,
                y: rect.minY,
                width: rect.width * 0.28,
                height: rect.height * 0.2
            ),
            cornerSize: CGSize(width: 2, height: 2)
        )
        return path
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
