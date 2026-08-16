import Foundation
import AVFoundation
import Combine

@MainActor
final class CameraAudioManager: NSObject, ObservableObject {

    @Published private(set) var microphonePermission = false
    @Published private(set) var cameraPermission = false

    let audioSession = AVAudioSession()

    private let captureSession = AVCaptureSession()

    func requestPermissions() async {

        let microphone =
            await AVAudioApplication.requestRecordPermission()

        let camera =
            await AVCaptureDevice.requestAccess(for: .video)

        microphonePermission = microphone
        cameraPermission = camera
    }

    func configureAudioSession() throws {

        try audioSession.setCategory(
            .playAndRecord,
            mode: .voiceChat,
            options: [
                .allowBluetooth,
                .allowBluetoothA2DP,
                .defaultToSpeaker
            ]
        )

        try audioSession.setActive(true)
    }

    func startAudio() throws {

        try configureAudioSession()

        print("Phone audio session started")
    }

    func stopAudio() {

        do {
            try audioSession.setActive(false)
        } catch {
            print("Audio stop error:", error)
        }
    }

    func startCamera() {

        guard cameraPermission else {
            print("Camera permission missing")
            return
        }

        captureSession.beginConfiguration()

        defer {
            captureSession.commitConfiguration()
        }

        guard
            let camera = AVCaptureDevice.default(
                .builtInWideAngleCamera,
                for: .video,
                position: .back
            )
        else {
            print("Camera unavailable")
            return
        }

        do {

            let input = try AVCaptureDeviceInput(device: camera)

            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }

        } catch {

            print("Camera error:", error)
        }
    }
}