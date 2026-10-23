import AVFoundation
import SwiftUI

final class CameraService: NSObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private var deliverPhoto: ((Data) -> Void)?
    private(set) var isReady = false

    func start() async {
        let allowed = await AVCaptureDevice.requestAccess(for: .video)
        guard allowed else {
            isReady = false
            return
        }
        guard configure() else {
            isReady = false
            return
        }
        isReady = true
        let captureSession = session
        Task.detached {
            captureSession.startRunning()
        }
    }

    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
        isReady = false
    }

    func capture() async -> Data? {
        await withCheckedContinuation { continuation in
            deliverPhoto = { data in
                continuation.resume(returning: data)
            }
            photoOutput.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
        }
    }

    func toggleTorch() {
        guard
            let device = AVCaptureDevice.default(for: .video),
            device.hasTorch
        else {
            return
        }
        try? device.lockForConfiguration()
        device.torchMode = device.torchMode == .on ? .off : .on
        device.unlockForConfiguration()
    }

    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let data = photo.fileDataRepresentation()
        Task { @MainActor in
            self.deliverPhoto?(data ?? Data())
            self.deliverPhoto = nil
        }
    }

    private func configure() -> Bool {
        session.beginConfiguration()
        session.sessionPreset = .photo
        defer { session.commitConfiguration() }
        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input),
            session.canAddOutput(photoOutput)
        else {
            return false
        }
        session.addInput(input)
        session.addOutput(photoOutput)
        return true
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewView {
        let view = CameraPreviewView()
        view.videoLayer.session = session
        view.videoLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {
        uiView.videoLayer.session = session
    }
}

final class CameraPreviewView: UIView {
    let videoLayer = AVCaptureVideoPreviewLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        videoLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(videoLayer)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        videoLayer.frame = bounds
    }
}
