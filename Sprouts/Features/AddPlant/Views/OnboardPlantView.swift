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
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, SproutTheme.Space.screen)
            if let errorMessage {
                Text(errorMessage)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.danger)
                    .padding(.horizontal, SproutTheme.Space.screen)
            }
            Spacer()
            SproutPrimaryButton(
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
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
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
                Image(systemName: "camera.macro")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
                    .frame(width: 64, height: 64)
                    .background(SproutTheme.locationRing)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            Text("Tap to take photo")
                .font(SproutTheme.Typeface.heading())
                .foregroundStyle(SproutTheme.textPrimary)
            Text("Center your plant leaves or flowers")
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
        }
    }

    private var manualCard: some View {
        Button(action: onManual) {
            HStack(spacing: SproutTheme.Space.compact) {
                Image(systemName: "pencil")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
                    .frame(width: 40, height: 40)
                    .background(SproutTheme.locationRing)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Enter Manually")
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text("Search by name or variety")
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            .padding(14)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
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
            Image(systemName: "photo")
            Text("Choose from Gallery")
        }
        .font(SproutTheme.Typeface.captionBold())
        .foregroundStyle(SproutTheme.primary)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(SproutTheme.card)
        .clipShape(Capsule())
        .overlay {
            Capsule().stroke(SproutTheme.strokeMuted, lineWidth: 1)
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
            SproutTheme.primary,
            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        )
        .frame(width: 26, height: 26)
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
