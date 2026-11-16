import PhotosUI
import SwiftUI

struct CameraSetup {
    var hint: String?
    var showsPlaceholder: Bool
    var errorMessage: String?
}

struct DoctorCameraView: View {
    var detector: PlantDetectionService
    var setup: CameraSetup
    var onClose: () -> Void
    var onPhoto: (Data) -> Void

    @State private var camera = CameraSession()
    @State private var usePlaceholder = true
    @State private var pickerItem: PhotosPickerItem?
    @State private var isCapturing = false
    @State private var localError: String?

    var body: some View {
        ZStack {
            Theme.camera.ignoresSafeArea(edges: [.top, .horizontal])
            if usePlaceholder {
                placeholder
            } else {
                DoctorCameraPreview(session: camera.session)
                    .ignoresSafeArea(edges: [.top, .horizontal])
            }
            frameGuide
            VStack {
                topBar
                Spacer()
                hintLabel
                shutterBar
            }
            .padding(Theme.pad)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .enablesInteractivePop()
        .task {
            await prepare()
        }
        .onDisappear {
            camera.stop()
        }
        .onChange(of: pickerItem) { _, item in
            Task {
                await loadPicked(item)
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.16), in: Circle())
                    .foregroundStyle(.white)
            }
            .accessibilityLabel("Close camera")
            Spacer()
            Text("Plant doctor")
                .font(PlantPotChrome.caption(12))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.black.opacity(0.35), in: Capsule())
            Spacer()
            Button(action: flash) {
                Image(systemName: "bolt.fill")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.16), in: Circle())
                    .foregroundStyle(.white)
            }
            .accessibilityLabel("Toggle flash")
        }
    }

    private var frameGuide: some View {
        VStack {
            Spacer()
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(style: StrokeStyle(lineWidth: 2, dash: [10, 7]))
                .foregroundStyle(Color.white.opacity(0.78))
                .frame(width: 250, height: 290)
                .overlay(alignment: .bottom) {
                    Text("Fill the frame with the unwell leaf.")
                        .font(PlantPotChrome.caption(12))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.black.opacity(0.35), in: Capsule())
                        .offset(y: 28)
                }
            Spacer()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        VStack(spacing: 18) {
            RoundedRectangle(cornerRadius: 28)
                .stroke(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .foregroundStyle(Color.white.opacity(0.7))
                .frame(width: 240, height: 280)
                .overlay {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.white.opacity(0.85))
                }
            Text(placeholderTitle)
                .font(.headline)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }

    private var placeholderTitle: String {
        if let localError {
            return localError
        }
        if let message = setup.errorMessage {
            return message
        }
        return "Point at the affected leaf"
    }

    private var hintLabel: some View {
        Text(setup.hint ?? "Point at the affected leaf")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.28), in: Capsule())
    }

    private var shutterBar: some View {
        HStack {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Image(systemName: "photo")
                    .font(.title3)
                    .frame(width: 52, height: 52)
                    .background(.white.opacity(0.16), in: Circle())
                    .foregroundStyle(.white)
            }
            .accessibilityLabel("Choose a photo")
            .disabled(setup.showsPlaceholder)
            Spacer()
            Button(action: shutter) {
                Circle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: 74, height: 74)
                    .overlay {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 58, height: 58)
                    }
            }
            .accessibilityLabel("Take photo")
            .disabled(isCapturing)
            Spacer()
            Color.clear.frame(width: 52, height: 52)
        }
        .padding(.bottom, 12)
    }

    private func prepare() async {
        if setup.showsPlaceholder {
            usePlaceholder = true
            return
        }
        await camera.prepareSession()
        usePlaceholder = camera.isReady == false
        if camera.isReady == false {
            localError = camera.errorMessage ?? "No camera is available here."
        }
    }

    private func close() {
        camera.stop()
        Haptics.tap()
        onClose()
    }

    private func flash() {
        Haptics.tap()
        guard usePlaceholder == false else {
            localError = "Flash needs a camera."
            return
        }
        camera.toggleTorch()
    }

    private func shutter() {
        Haptics.tap()
        isCapturing = true
        Task {
            var data: Data?
            if usePlaceholder {
                if let sample = UIImage(named: "pot-peaceLily-healthy")
                    ?? UIImage(named: "plant-moneyPlant-pot"),
                   let jpeg = sample.jpegData(compressionQuality: 0.9) {
                    data = jpeg
                }
            } else {
                data = await camera.captureJPEG()
            }
            isCapturing = false
            if let data, let image = UIImage(data: data) {
                let result = detector.detect(in: image)
                if result.isPlant {
                    onPhoto(data)
                } else {
                    localError = "We could not find a plant in that photo. Try a closer leaf."
                }
            } else {
                localError = "That photo did not come through. Try again."
            }
        }
    }

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        Haptics.tap()
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            let result = detector.detect(in: image)
            if result.isPlant {
                onPhoto(data)
            } else {
                localError = "We could not find a plant in that photo. Try a closer leaf."
            }
        } else {
            localError = "That photo could not be opened."
        }
    }
}

#Preview("Camera placeholder") {
    DoctorCameraView(
        detector: PlantDetectionService(),
        setup: CameraSetup(hint: nil, showsPlaceholder: true, errorMessage: nil),
        onClose: {},
        onPhoto: { _ in }
    )
}
