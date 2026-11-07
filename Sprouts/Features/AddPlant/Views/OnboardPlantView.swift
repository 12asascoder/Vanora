import PhotosUI
import SwiftUI
import UIKit

struct OnboardPlantView: View {
    @Bindable var model: OnboardingViewModel
    @Bindable var store: AppStore
    var onManual: () -> Void
    var onIdentified: (CatalogPlant, UIImage?, Int) -> Void
    var onClose: (() -> Void)?
    @State private var pickerItem: PhotosPickerItem?
    @State private var isShowingCamera = false
    @State private var pendingImage: UIImage?
    @State private var errorMessage: String?
    @State private var isIdentifying = false

    var body: some View {
        VStack(spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Onboard Plant") {
                if let onClose {
                    onClose()
                } else {
                    model.step = .proceed
                }
            }
            scanCard
            manualCard
            Text("You can always re-identify or edit buddies later.")
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, SproutTheme.Space.screen)
            if let errorMessage {
                Text(errorMessage)
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.terracotta)
                    .padding(.horizontal, SproutTheme.Space.screen)
            }
            Spacer()
            GardenTerracottaButton(
                title: isIdentifying ? "Identifying…" : "Scan Plant",
                enabled: pendingImage != nil && isIdentifying == false,
                action: scanPending
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .onChange(of: pickerItem) { _, item in
            Task { await handlePicked(item) }
        }
        .sheet(isPresented: $isShowingCamera) {
            CameraCaptureView(
                detector: store.detector,
                onCapture: { image in
                    isShowingCamera = false
                    pendingImage = image
                },
                onClose: { isShowingCamera = false }
            )
        }
    }

    private var scanCard: some View {
        GardenPanel(cornerRadius: 28) {
            VStack(spacing: SproutTheme.Space.compact) {
                Button(action: { isShowingCamera = true }, label: photoArea)
                    .buttonStyle(.plain)
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    GalleryPill()
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
        }
        .overlay { CornerBrackets() }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func photoArea() -> some View {
        VStack(spacing: SproutTheme.Space.small) {
            if let pendingImage {
                Image(uiImage: pendingImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Palette.peach.opacity(0.35))
                        .frame(width: 64, height: 64)
                    CameraMarkShape()
                        .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .frame(width: 28, height: 24)
                }
            }
            Text("Tap to take photo")
                .font(GardenType.serifHeading(17))
                .foregroundColor(Palette.ink)
            Text("Center your plant leaves or flowers")
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
        }
    }

    private var manualCard: some View {
        Button(action: onManual) {
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: SproutTheme.Space.compact) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Palette.peach.opacity(0.35))
                            .frame(width: 40, height: 40)
                        PencilMarkShape()
                            .stroke(
                                Palette.terracotta,
                                style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
                            )
                            .frame(width: 16, height: 16)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Enter Manually")
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text("Search by name or variety")
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                    }
                    Spacer()
                    ChevronRightMarkShape()
                        .stroke(
                            Palette.ink.opacity(0.4),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                        )
                        .frame(width: 8, height: 14)
                }
                .padding(14)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func handlePicked(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                pendingImage = image
            }
        } catch {
            errorMessage = "We could not open that photo. Try another one."
        }
    }

    private func scanPending() {
        guard let pendingImage else { return }
        isIdentifying = true
        errorMessage = nil
        Task {
            await identify(from: pendingImage)
            isIdentifying = false
        }
    }

    private func identify(from image: UIImage) async {
        let detections = store.detector.identifyPlants(in: image)
        if detections.isEmpty {
            errorMessage = "We could not find a plant in that photo. Try a closer shot or enter it manually."
            return
        }
        let pending = namedPending(from: detections)
        if pending.isEmpty {
            errorMessage = "We could not name that plant. Try a closer photo or enter it manually."
            return
        }
        if pending.count == 1, let only = pending.first {
            onIdentified(only.catalog, only.photo, only.percent)
            return
        }
        model.startPending(pending)
    }

    private func namedPending(from detections: [DetectedPlant]) -> [OnboardingViewModel.PendingPlant] {
        detections.compactMap { detection in
            var catalog = PlantIdentityMatcher.catalogPlant(from: detection, catalog: store.catalog)
            if GardenPlantMatcher.isGenericName(catalog.name) {
                catalog.name = GardenPlantMatcher.gardenName(from: detection.label)
            }
            guard GardenPlantMatcher.isGenericName(catalog.name) == false else {
                return nil
            }
            return OnboardingViewModel.PendingPlant(
                catalog: catalog,
                photo: detection.image,
                percent: max(Int(detection.confidence * 100), 1)
            )
        }
    }
}

private struct GalleryPill: View {
    var body: some View {
        HStack(spacing: 8) {
            PhotoMarkShape()
                .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                .frame(width: 14, height: 12)
            Text("Choose from Gallery")
        }
        .font(GardenType.roundedBold(12))
        .foregroundColor(Palette.terracotta)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Palette.cream)
        .clipShape(Capsule())
        .overlay {
            Capsule().stroke(Palette.woodLight.opacity(0.7), lineWidth: 1)
        }
    }
}

private struct CornerBrackets: View {
    var body: some View {
        ZStack {
            bracket.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            bracket.rotationEffect(.degrees(90))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            bracket.rotationEffect(.degrees(270))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            bracket.rotationEffect(.degrees(180))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .padding(14)
        .allowsHitTesting(false)
    }

    private var bracket: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 26))
            path.addLine(to: .zero)
            path.addLine(to: CGPoint(x: 26, y: 0))
        }
        .stroke(
            Palette.terracotta,
            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        )
        .frame(width: 26, height: 26)
    }
}

private struct CameraMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let body = CGRect(
            x: rect.minX,
            y: rect.minY + rect.height * 0.18,
            width: rect.width,
            height: rect.height * 0.72
        )
        path.addRoundedRect(in: body, cornerSize: CGSize(width: 4, height: 4))
        let lens = CGRect(
            x: rect.midX - rect.width * 0.22,
            y: rect.midY - rect.height * 0.12,
            width: rect.width * 0.44,
            height: rect.height * 0.44
        )
        path.addEllipse(in: lens)
        let bump = CGRect(
            x: rect.midX - rect.width * 0.16,
            y: rect.minY,
            width: rect.width * 0.32,
            height: rect.height * 0.2
        )
        path.addRoundedRect(in: bump, cornerSize: CGSize(width: 2, height: 2))
        return path
    }
}

private struct PencilMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.maxY - rect.height * 0.12))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY + rect.height * 0.18))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.28, y: rect.minY + rect.height * 0.02))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.02, y: rect.maxY - rect.height * 0.28))
        path.closeSubpath()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.maxY - rect.height * 0.22))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.22, y: rect.maxY - rect.height * 0.08))
        return path
    }
}

private struct ChevronRightMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.15, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

private struct PhotoMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRoundedRect(in: rect, cornerSize: CGSize(width: 2, height: 2))
        path.addEllipse(in: CGRect(
            x: rect.minX + rect.width * 0.18,
            y: rect.minY + rect.height * 0.18,
            width: rect.width * 0.28,
            height: rect.height * 0.28
        ))
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY - rect.height * 0.18))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.midY + rect.height * 0.05))
        path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.12, y: rect.maxY - rect.height * 0.28))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.maxY - rect.height * 0.12))
        return path
    }
}

#Preview {
    OnboardPlantView(
        model: OnboardingViewModel(),
        store: .preview,
        onManual: {},
        onIdentified: { _, _, _ in }
    )
    .sproutScreen()
}
