import PhotosUI
import SwiftUI

struct CameraSetup {
    var hint: String?
    var showsPlaceholder: Bool
    var errorMessage: String?
}

struct DoctorCameraView: View {
    var setup: CameraSetup
    var onClose: () -> Void
    var onPhoto: (Data) -> Void

    @State private var camera = CameraService()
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
                CameraPreview(session: camera.session)
                    .ignoresSafeArea(edges: [.top, .horizontal])
            }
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
        await camera.start()
        usePlaceholder = camera.isReady == false
        if camera.isReady == false {
            localError = "No camera is available here."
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
        guard usePlaceholder == false else {
            localError = "The camera opens on a phone."
            return
        }
        isCapturing = true
        Task {
            let data = await camera.capture()
            isCapturing = false
            if let data, data.isEmpty == false {
                onPhoto(data)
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
        if let data = try? await item.loadTransferable(type: Data.self) {
            onPhoto(data)
        } else {
            localError = "That photo could not be opened."
        }
    }
}

#if DEBUG
#Preview("Camera placeholder") {
    DoctorCameraView(
        setup: CameraSetup(hint: nil, showsPlaceholder: true, errorMessage: nil),
        onClose: {},
        onPhoto: { _ in }
    )
}

#Preview("Camera unavailable") {
    DoctorCameraView(
        setup: CameraSetup(
            hint: nil,
            showsPlaceholder: true,
            errorMessage: "No camera is available here."
        ),
        onClose: {},
        onPhoto: { _ in }
    )
}
#endif
