import SwiftUI
import UIKit

struct CameraCaptureView: View {
    var detector: PlantDetectionService
    var onCapture: (UIImage) -> Void
    var onClose: () -> Void

    @State private var camera = CameraSession()
    @State private var detected = false
    @State private var captured: UIImage?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if camera.isRunning {
                DoctorCameraPreview(session: camera.session)
                    .ignoresSafeArea()
            } else {
                VStack(spacing: PlantPotTheme.Space.medium) {
                    if let message = camera.errorMessage {
                        ErrorStateView(message: message, retry: camera.start)
                    } else {
                        LoadingStateView(message: "Opening camera…")
                    }
                }
                .plantPotScreen()
            }
            frameGuide
            VStack {
                HStack {
                    PlantPotBackButton(action: onClose)
                    Spacer()
                    if detected {
                        Text("Plant detected")
                            .font(PlantPotChrome.heading(14))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(PlantPotChrome.forest)
                            .clipShape(Capsule())
                    }
                }
                .padding()
                Spacer()
                Text("Fill the frame with the plant that needs help.")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 16)
                    .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                captureButton
                    .padding(.bottom, 36)
            }
        }
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
        .onChange(of: camera.lastImage) { _, image in
            guard let image else { return }
            let result = detector.detect(in: image)
            detected = result.isPlant
            captured = image
            if result.isPlant {
                Haptics.success()
            } else {
                Haptics.warning()
            }
            onCapture(image)
        }
    }

    private var frameGuide: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .stroke(detected ? PlantPotChrome.forest : Color.white.opacity(0.85), lineWidth: 3)
            .padding(36)
            .padding(.vertical, 80)
    }

    private var captureButton: some View {
        Button {
            camera.capture()
        } label: {
            ZStack {
                Circle()
                    .stroke(.white, lineWidth: 4)
                    .frame(width: 74, height: 74)
                Circle()
                    .fill(.white)
                    .frame(width: 62, height: 62)
            }
        }
        .accessibilityLabel("Capture photo")
    }
}

#Preview {
    CameraCaptureView(detector: PlantDetectionService(), onCapture: { _ in }, onClose: {})
}
