import SwiftUI
import AVFoundation

struct CameraPreviewView: UIViewRepresentable {
    let isActive: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> PreviewContainerView {
        let view = PreviewContainerView()
        view.backgroundColor = .clear
        context.coordinator.configure(in: view)
        return view
    }

    func updateUIView(_ uiView: PreviewContainerView, context: Context) {
        context.coordinator.setRunning(isActive)
    }

    static func dismantleUIView(_ uiView: PreviewContainerView, coordinator: Coordinator) {
        coordinator.setRunning(false)
    }

    final class PreviewContainerView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }

    final class Coordinator {
        private let session = AVCaptureSession()
        private let queue = DispatchQueue(label: "com.aether.camera")
        private var isConfigured = false

        func configure(in view: PreviewContainerView) {
            view.previewLayer.session = session
            view.previewLayer.videoGravity = .resizeAspectFill

            queue.async { [weak self] in
                guard let self, !self.isConfigured else { return }
                self.session.beginConfiguration()
                self.session.sessionPreset = .high
                if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                   let input = try? AVCaptureDeviceInput(device: device),
                   self.session.canAddInput(input) {
                    self.session.addInput(input)
                }
                self.session.commitConfiguration()
                self.isConfigured = true
            }
        }

        func setRunning(_ running: Bool) {
            queue.async { [weak self] in
                guard let self else { return }
                if running && !self.session.isRunning {
                    self.session.startRunning()
                } else if !running && self.session.isRunning {
                    self.session.stopRunning()
                }
            }
        }
    }
}
