import Foundation
import Combine

@MainActor
final class OpenAIRealtimeService: NSObject, ObservableObject {

    @Published private(set) var isConnected = false
    @Published private(set) var lastTranscript = ""
    @Published private(set) var lastError: String?

    private var webSocket: URLSessionWebSocketTask?
    private var urlSession: URLSession!

    override init() {
        super.init()

        urlSession = URLSession(
            configuration: .default,
            delegate: self,
            delegateQueue: OperationQueue()
        )
    }

    func connect(ephemeralKey: String) {

        guard
            let url = URL(
                string: "wss://api.openai.com/v1/realtime?model=gpt-realtime"
            )
        else {
            return
        }

        var request = URLRequest(url: url)

        request.setValue(
            "Bearer \(ephemeralKey)",
            forHTTPHeaderField: "Authorization"
        )

        request.setValue(
            "realtime=v1",
            forHTTPHeaderField: "OpenAI-Beta"
        )

        webSocket = urlSession.webSocketTask(with: request)

        webSocket?.resume()

        isConnected = true

        receiveLoop()
    }

    func disconnect() {

        webSocket?.cancel(
            with: .normalClosure,
            reason: nil
        )

        webSocket = nil
        isConnected = false
    }

    func configureSession() {

        let event: [String: Any] = [
            "type": "session.update",
            "session": [
                "type": "realtime",
                "model": "gpt-realtime",
                "instructions": """
                You are Chiga, a helpful voice AI assistant.

                Speak naturally and concisely.

                You are being used through smart glasses.

                Keep spoken responses short unless the user asks
                for a detailed explanation.

                The user may ask questions about objects seen
                through the glasses camera.
                """,
                "audio": [
                    "input": [
                        "format": [
                            "type": "audio/pcm",
                            "rate": 24000
                        ]
                    ],
                    "output": [
                        "format": [
                            "type": "audio/pcm",
                            "rate": 24000
                        ],
                        "voice": "marin"
                    ]
                ]
            ]
        ]

        sendJSON(event)
    }

    func sendAudio(_ data: Data) {

        let base64 = data.base64EncodedString()

        let event: [String: Any] = [
            "type": "input_audio_buffer.append",
            "audio": base64
        ]

        sendJSON(event)
    }

    func commitAudio() {

        sendJSON([
            "type": "input_audio_buffer.commit"
        ])
    }

    func requestResponse() {

        sendJSON([
            "type": "response.create"
        ])
    }

    func sendText(_ text: String) {

        let event: [String: Any] = [
            "type": "conversation.item.create",
            "item": [
                "type": "message",
                "role": "user",
                "content": [
                    [
                        "type": "input_text",
                        "text": text
                    ]
                ]
            ]
        ]

        sendJSON(event)

        requestResponse()
    }

    func sendImage(jpegData: Data) {

        let base64 = jpegData.base64EncodedString()

        let event: [String: Any] = [
            "type": "conversation.item.create",
            "item": [
                "type": "message",
                "role": "user",
                "content": [
                    [
                        "type": "input_image",
                        "image_url": "data:image/jpeg;base64,\(base64)",
                        "detail": "auto"
                    ]
                ]
            ]
        ]

        sendJSON(event)

        requestResponse()
    }

    private func sendJSON(_ object: [String: Any]) {

        guard
            let data = try? JSONSerialization.data(
                withJSONObject: object
            ),
            let string = String(data: data, encoding: .utf8)
        else {
            return
        }

        webSocket?.send(.string(string)) { [weak self] error in

            if let error {
                Task { @MainActor in
                    self?.lastError = error.localizedDescription
                }
            }
        }
    }

    private func receiveLoop() {

        webSocket?.receive { [weak self] result in

            Task { @MainActor in

                guard let self else {
                    return
                }

                switch result {

                case .success(let message):

                    switch message {

                    case .string(let string):
                        self.handleServerEvent(string)

                    case .data(let data):

                        if let string = String(
                            data: data,
                            encoding: .utf8
                        ) {
                            self.handleServerEvent(string)
                        }

                    @unknown default:
                        break
                    }

                    self.receiveLoop()

                case .failure(let error):

                    self.isConnected = false
                    self.lastError = error.localizedDescription
                }
            }
        }
    }

    private func handleServerEvent(_ string: String) {

        guard
            let data = string.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(
                with: data
            ) as? [String: Any]
        else {
            return
        }

        guard let type = json["type"] as? String else {
            return
        }

        print("Realtime event:", type)

        switch type {

        case "session.created":
            configureSession()

        case "response.audio_transcript.delta":

            if let delta = json["delta"] as? String {
                lastTranscript += delta
            }

        case "error":

            if let error = json["error"] as? [String: Any],
               let message = error["message"] as? String {

                lastError = message
            }

        default:
            break
        }
    }
}

extension OpenAIRealtimeService: URLSessionWebSocketDelegate {

    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {

        Task { @MainActor in
            self.isConnected = true
        }
    }

    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {

        Task { @MainActor in
            self.isConnected = false
        }
    }
}