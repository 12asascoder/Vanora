@preconcurrency import AVFoundation
import SwiftUI
import UIKit

/// Runs the back camera for plant photos. On the simulator, or without permission, `isAvailable`
/// stays false and the camera screen shows an illustrated viewfinder instead.
@MainActor
@Observable
final class CameraController: NSObject {
    private(set) var isAvailable = false
    private(set) var isRunning = false
    nonisolated(unsafe) let session = AVCaptureSession()

    private let output = AVCapturePhotoOutput()
    private var photoContinuation: CheckedContinuation<UIImage?, Never>?
    private var isConfigured = false

    func start() async {
        guard await Self.hasPermission() else {
            isAvailable = false
            return
        }
        if !isConfigured {
            isConfigured = configure()
        }
        isAvailable = isConfigured
        guard isConfigured, !session.isRunning else {
            return
        }
        let captureSession = session
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.startRunning()
                continuation.resume()
            }
        }
        isRunning = captureSession.isRunning
    }

    func stop() {
        guard session.isRunning else {
            return
        }
        let captureSession = session
        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.stopRunning()
        }
        isRunning = false
    }

    /// Takes a photo, or returns nil when the camera isn't running.
    func capture(flash: Bool = false) async -> UIImage? {
        guard isRunning else {
            return nil
        }
        let settings = AVCapturePhotoSettings()
        if flash && output.supportedFlashModes.contains(.on) {
            settings.flashMode = .on
        }
        return await withCheckedContinuation { continuation in
            photoContinuation = continuation
            output.capturePhoto(with: settings, delegate: self)
        }
    }

    private func configure() -> Bool {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            return false
        }
        session.beginConfiguration()
        session.sessionPreset = .photo
        defer { session.commitConfiguration() }
        guard session.canAddInput(input), session.canAddOutput(output) else {
            return false
        }
        session.addInput(input)
        session.addOutput(output)
        return true
    }

    private static func hasPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }

    fileprivate func deliver(_ image: UIImage?) {
        photoContinuation?.resume(returning: image)
        photoContinuation = nil
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let image = photo.fileDataRepresentation().flatMap { UIImage(data: $0) }
        Task { @MainActor in
            self.deliver(image)
        }
    }
}

/// Live camera preview.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewView {
        let view = CameraPreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {}
}

/// UIView backed by a camera preview layer.
final class CameraPreviewView: UIView {
    override static var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayer: AVCaptureVideoPreviewLayer {
        guard let layer = layer as? AVCaptureVideoPreviewLayer else {
            fatalError("CameraPreviewView must be backed by AVCaptureVideoPreviewLayer")
        }
        return layer
    }
}
