import AVFoundation
import UIKit
import Photos

class SilentCameraManager: NSObject, ObservableObject {
    @Published var isCameraReady = false
    @Published var lastCapturedImage: UIImage?
    @Published var showFlash = false
    @Published var photoCount = 0
    @Published var isUsingFrontCamera = false
    @Published var currentZoom: CGFloat = 1.0

    let session = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var currentDevice: AVCaptureDevice?
    private var latestBuffer: CMSampleBuffer?
    private let bufferQueue = DispatchQueue(label: "com.tokyonasu.nekosatsu.buffer")

    override init() {
        super.init()
    }

    func setupCamera() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.configureSession(useFront: false)
        }
    }

    private func configureSession(useFront: Bool) {
        session.beginConfiguration()
        session.sessionPreset = .photo

        // Remove existing inputs
        session.inputs.forEach { session.removeInput($0) }

        let position: AVCaptureDevice.Position = useFront ? .front : .back
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let input = try? AVCaptureDeviceInput(device: device) else {
            session.commitConfiguration()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        }

        currentDevice = device

        if !session.outputs.contains(videoOutput) {
            videoOutput.setSampleBufferDelegate(self, queue: bufferQueue)
            videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            if session.canAddOutput(videoOutput) {
                session.addOutput(videoOutput)
            }
        }

        session.commitConfiguration()
        session.startRunning()

        DispatchQueue.main.async { [weak self] in
            self?.isCameraReady = true
        }
    }

    // Silent capture: grab current video frame (no shutter sound)
    func capturePhoto() {
        guard let buffer = latestBuffer,
              let imageBuffer = CMSampleBufferGetImageBuffer(buffer) else { return }

        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }

        var image = UIImage(cgImage: cgImage)

        // Mirror front camera
        if isUsingFrontCamera {
            image = UIImage(cgImage: cgImage, scale: 1.0, orientation: .leftMirrored)
        }

        DispatchQueue.main.async { [weak self] in
            self?.lastCapturedImage = image
            self?.photoCount += 1
            self?.showFlash = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self?.showFlash = false
            }
        }

        saveToPhotoLibrary(image)
    }

    func switchCamera() {
        isUsingFrontCamera.toggle()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            self.session.stopRunning()
            self.configureSession(useFront: self.isUsingFrontCamera)
        }
    }

    func setZoom(_ factor: CGFloat) {
        guard let device = currentDevice else { return }
        let maxZoom = min(device.activeFormat.videoMaxZoomFactor, 10.0)
        let clamped = max(1.0, min(factor, maxZoom))
        do {
            try device.lockForConfiguration()
            device.videoZoomFactor = clamped
            device.unlockForConfiguration()
            DispatchQueue.main.async { self.currentZoom = clamped }
        } catch {}
    }

    private func saveToPhotoLibrary(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized else { return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.creationRequestForAsset(from: image)
            }
        }
    }
}

extension SilentCameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        latestBuffer = sampleBuffer
    }
}
