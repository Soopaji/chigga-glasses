import Foundation

enum AppConnectionState {
    case disconnected
    case scanning
    case connecting
    case connected
    case error(String)
}

enum ChigaConversationState {
    case idle
    case listening
    case thinking
    case speaking
}