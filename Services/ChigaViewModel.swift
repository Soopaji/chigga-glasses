import Foundation
import Combine

@MainActor
final class ChigaViewModel: ObservableObject {

    @Published var statusText = "Ready"

    @Published var isGlassConnected = false
    @Published var isListening = false
    @Published var battery: Int?

    let glassManager = GlassSDKManager()
    let cameraAudioManager = CameraAudioManager()
    let realtimeService = OpenAIRealtimeService()

    private var cancellables = Set<AnyCancellable>()

    init() {

        glassManager.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in

                self?.isGlassConnected = connected

                self?.statusText =
                    connected
                    ? "Glasses connected"
                    : "Glasses disconnected"
            }
            .store(in: &cancellables)

        glassManager.$battery
            .receive(on: DispatchQueue.main)
            .sink { [weak self] battery in
                self?.battery = battery
            }
            .store(in: &cancellables)

        realtimeService.$lastError
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in

                if let error {
                    self?.statusText = error
                }
            }
            .store(in: &cancellables)
    }

    func scanForGlasses() async {

        statusText = "Scanning for glasses..."

        glassManager.scan()
    }

    func toggleConversation() {

        if isListening {
            stopConversation()
        } else {
            startConversation()
        }
    }

    private func startConversation() {

        isListening = true
        statusText = "Chiga listening..."

        Task {

            await cameraAudioManager.requestPermissions()

            do {
                try cameraAudioManager.startAudio()
            } catch {
                statusText = error.localizedDescription
                isListening = false
            }
        }
    }

    private func stopConversation() {

        isListening = false
        statusText = "Ready"

        cameraAudioManager.stopAudio()
    }

    func askChiga(_ text: String) {

        realtimeService.sendText(text)
    }

    func capturePhotoForAI() {

        glassManager.takePhoto()
    }
}