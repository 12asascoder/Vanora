import ImageIO
import PhotosUI
import SwiftUI

struct CameraSetup {
    var hint: String?
    var errorMessage: String?
}

struct DoctorCameraView: View {
    var setup: CameraSetup
    var onClose: () -> Void
    /// Returns an error message to show here, or nil once the photo moved on.
    var onPhoto: (Data) async -> String?

    @State private var camera = CameraSession()
    @State private var pickerItem: PhotosPickerItem?
    @State private var isCapturing = false
    @State private var isChecking = false
    @State private var checkingText = "Checking plant…"
    @State private var checkingPhoto: UIImage?
    @State private var localError: String?

    var body: some View {
        ZStack {
            Theme.camera.ignoresSafeArea(edges: [.top, .horizontal])
            DoctorCameraPreview(session: camera.session)
                .ignoresSafeArea(edges: [.top, .horizontal])
            VStack {
                topBar
                Spacer()
                if let message {
                    hintLabel(message)
                }
                shutterBar
            }
            .padding(Theme.pad)
            if isChecking {
                checkingOverlay
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isChecking)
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

    /// Full-screen "working on it" state, so a slow photo never looks like nothing happened.
    private var checkingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 18) {
                if let checkingPhoto {
                    Image(uiImage: checkingPhoto)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 220, height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.6), lineWidth: 2)
                        )
                }
                ProgressView()
                    .controlSize(.large)
                    .tint(.white)
                Text(checkingText)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("This can take a few seconds.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(24)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(checkingText)
    }

    private var message: String? {
        localError ?? camera.errorMessage ?? setup.errorMessage ?? setup.hint
    }

    private func hintLabel(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.45), in: Capsule())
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
            .disabled(isBusy)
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
            .disabled(isBusy)
            Spacer()
            Color.clear.frame(width: 52, height: 52)
        }
        .padding(.bottom, 12)
    }

    private var isBusy: Bool { isCapturing || isChecking }

    private func prepare() async {
        await camera.prepareSession()
    }

    private func close() {
        camera.stop()
        Haptics.tap()
        onClose()
    }

    private func flash() {
        Haptics.tap()
        camera.toggleTorch()
    }

    private func shutter() {
        Haptics.tap()
        guard camera.isReady else {
            localError = camera.errorMessage ?? "The camera is not ready yet."
            return
        }
        isCapturing = true
        Task {
            let data = await camera.captureJPEG()
            isCapturing = false
            if let data {
                await check(data)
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
        pickerItem = nil
        // Show progress straight away: big or iCloud photos can take a while to load.
        localError = nil
        checkingPhoto = nil
        checkingText = "Opening photo…"
        isChecking = true
        if let data = try? await item.loadTransferable(type: Data.self) {
            await check(data)
        } else {
            isChecking = false
            localError = "That photo could not be opened."
        }
    }

    /// Only plant photos move on to detection; anything else stays here with an error.
    private func check(_ data: Data) async {
        localError = nil
        checkingText = "Checking plant…"
        isChecking = true
        // Full-resolution photos make every step slow (decode, plant check, upload): shrink once, off the main thread.
        let small = await Task.detached(priority: .userInitiated) { Self.shrunk(data) }.value
        checkingPhoto = UIImage(data: small)
        let error = await onPhoto(small)
        isChecking = false
        checkingPhoto = nil
        if let error {
            Haptics.warning()
            localError = error
        }
    }
}

extension DoctorCameraView {
    /// JPEG no larger than 1600 px on its longest side, decoded straight to that size by ImageIO.
    nonisolated static func shrunk(_ data: Data, maxPixel: Int = 1600) -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return data
        }
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel
        ] as CFDictionary
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options),
              let jpeg = UIImage(cgImage: image).jpegData(compressionQuality: 0.85) else {
            return data
        }
        return jpeg
    }
}

#Preview("Camera") {
    DoctorCameraView(
        setup: CameraSetup(hint: nil, errorMessage: nil),
        onClose: {},
        onPhoto: { _ in nil }
    )
}
