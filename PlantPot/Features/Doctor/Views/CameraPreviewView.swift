@preconcurrency import AVFoundation
import SwiftUI
import UIKit

struct DoctorCameraPreview: UIViewRepresentable {
    var session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.previewLayer.session = session
    }

    final class PreviewView: UIView {
        override static var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer {
            if let layer = layer as? AVCaptureVideoPreviewLayer {
                return layer
            }
            return AVCaptureVideoPreviewLayer()
        }
    }
}

@Observable
final class CameraSession {
    var isPlantDetected = false
    var lastImage: UIImage?
    var errorMessage: String?
    var isRunning = false
    var isReady = false

    nonisolated(unsafe) let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var delegate: PhotoDelegate?

    func prepareSession() async {
        start()
        for _ in 0..<20 {
            if isRunning || errorMessage != nil {
                break
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    func start() {
        errorMessage = nil
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configure()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    if granted {
                        self?.configure()
                    } else {
                        self?.isReady = false
                        self?.errorMessage = "Camera access is needed to photograph your plant."
                    }
                }
            }
        default:
            isReady = false
            errorMessage = "Camera access is needed to photograph your plant."
        }
    }

    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
        isRunning = false
        isReady = false
        torch(enabled: false)
    }

    func capture() {
        let settings = AVCapturePhotoSettings()
        let photoDelegate = PhotoDelegate { [weak self] image in
            self?.lastImage = image
        }
        delegate = photoDelegate
        output.capturePhoto(with: settings, delegate: photoDelegate)
    }

    func captureJPEG() async -> Data? {
        guard isReady else {
            return nil
        }
        return await withCheckedContinuation { continuation in
            let photoDelegate = PhotoDelegate { image in
                continuation.resume(returning: image?.jpegData(compressionQuality: 0.85))
            }
            delegate = photoDelegate
            output.capturePhoto(with: AVCapturePhotoSettings(), delegate: photoDelegate)
        }
    }

    func toggleTorch() {
        guard let device = cameraDevice, device.hasTorch else {
            errorMessage = "Flash needs a camera."
            return
        }
        torch(enabled: device.torchMode != .on)
    }

    private var cameraDevice: AVCaptureDevice? {
        (session.inputs.compactMap { $0 as? AVCaptureDeviceInput }.first)?.device
    }

    private func torch(enabled: Bool) {
        guard let device = cameraDevice, device.hasTorch else {
            return
        }
        do {
            try device.lockForConfiguration()
            device.torchMode = enabled ? .on : .off
            device.unlockForConfiguration()
        } catch {
            errorMessage = "Flash could not be changed."
        }
    }

    private func configure() {
        session.beginConfiguration()
        session.sessionPreset = .photo
        for input in session.inputs {
            session.removeInput(input)
        }
        for item in session.outputs {
            session.removeOutput(item)
        }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            errorMessage = "This device cannot open the camera."
            isReady = false
            session.commitConfiguration()
            return
        }
        if session.canAddInput(input) {
            session.addInput(input)
        }
        if session.canAddOutput(output) {
            session.addOutput(output)
        }
        session.commitConfiguration()
        isReady = true
        let runner = SessionBox(session)
        Task {
            await Self.startRunning(runner)
            isRunning = true
        }
    }

    nonisolated private static func startRunning(_ runner: SessionBox) async {
        await withCheckedContinuation { continuation in
            runner.start {
                continuation.resume()
            }
        }
    }
}

nonisolated private final class SessionBox: @unchecked Sendable {
    let session: AVCaptureSession

    init(_ session: AVCaptureSession) {
        self.session = session
    }

    func start(done: @escaping @Sendable () -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            self.session.startRunning()
            done()
        }
    }
}

private final class PhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    var onImage: (UIImage?) -> Void

    init(onImage: @escaping (UIImage?) -> Void) {
        self.onImage = onImage
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        var image: UIImage?
        if error == nil, let data = photo.fileDataRepresentation() {
            image = UIImage(data: data)
        }
        DispatchQueue.main.async {
            self.onImage(image)
        }
    }
}
