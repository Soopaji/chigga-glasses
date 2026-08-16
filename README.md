# chigga-glasses
# Chiga AI

AI-powered voice assistant for HeyCyan smart glasses.

Chiga AI connects smart glasses with an iPhone and an AI backend to provide a natural, low-latency voice conversation experience. The glasses can provide microphone and camera input, while AI responses are played through the glasses' speakers.

## Goals

* Natural voice conversation with Chiga AI
* Smart-glasses microphone input
* Smart-glasses camera input
* AI vision understanding
* Low-latency conversational responses
* Audio output through the glasses
* Bluetooth connection management
* Automatic reconnection
* Connection and device status
* Battery status when supported by the SDK
* SwiftUI-based iOS application

## Architecture

```text
HeyCyan Smart Glasses
        │
        ├── Camera
        ├── Microphone
        └── Speaker
                │
             Bluetooth
                │
                ▼
          iPhone App
                │
        ┌───────┴────────┐
        │                │
   Glass SDK       Chiga AI Core
                         │
                 OpenAI Realtime API
                         │
                         ▼
                    AI Response
                         │
                         ▼
                  Glass Speaker
```

## Technology

* Swift
* SwiftUI
* MVVM architecture
* HeyCyan Smart Glasses SDK
* Bluetooth / BLE
* OpenAI Realtime API
* iOS AVFoundation
* Async/Await
* URLSession / WebSocket networking

## Project Structure

```text
ChigaAI/
│
├── ChigaAIApp.swift
│
├── Models/
│   ├── AppState.swift
│   ├── GlassDevice.swift
│   ├── ConversationMessage.swift
│   └── AIResponse.swift
│
├── Views/
│   ├── ContentView.swift
│   ├── ConnectionView.swift
│   ├── ConversationView.swift
│   └── SettingsView.swift
│
├── ViewModels/
│   ├── AppViewModel.swift
│   ├── GlassViewModel.swift
│   └── ConversationViewModel.swift
│
├── Services/
│   ├── AudioService.swift
│   ├── VisionService.swift
│   └── ConversationService.swift
│
├── OpenAI/
│   ├── OpenAIRealtimeService.swift
│   ├── OpenAIModels.swift
│   └── OpenAIConfiguration.swift
│
├── GlassSDK/
│   ├── GlassSDKManager.swift
│   ├── GlassDeviceManager.swift
│   └── GlassAudioManager.swift
│
├── Networking/
│   └── WebSocketManager.swift
│
├── Utilities/
│   ├── Logger.swift
│   └── Constants.swift
│
└── Resources/
```

## Important SDK Rule

The official HeyCyan Smart Glasses SDK should be used as the hardware abstraction layer.

Do **not** reimplement the glasses' Bluetooth protocol if the SDK already provides the required functionality.

The `GlassSDK` module should wrap the official SDK so that the rest of the application does not depend directly on SDK-specific implementation details.

## Conversation Flow

1. User puts on the smart glasses.
2. iPhone connects to the glasses.
3. User activates Chiga.
4. Microphone audio is captured.
5. Audio is streamed to the AI service.
6. If visual information is required, the camera captures an image/frame.
7. AI processes the audio and visual context.
8. AI generates a response.
9. Response audio is played through the glasses' speakers.
10. Conversation continues naturally.

## Example Commands

The user should eventually be able to say:

> "Chiga, सामने क्या है?"

> "Chiga, इस चीज़ के बारे में बताओ।"

> "Chiga, इस सवाल को समझा।"

> "Chiga, कैमरे में क्या दिख रहा है?"

The assistant should respond naturally through the glasses.

## Security

API keys must **not** be hard-coded into the source code.

For development, credentials may be supplied through secure local configuration.

For production deployment, use a secure backend/token architecture rather than exposing a permanent API key inside the iOS application.

## Development Phases

### Phase 1 — iOS Foundation

* Create SwiftUI project
* MVVM architecture
* Application state
* Basic UI
* Logging

### Phase 2 — Glass Connection

* Integrate official HeyCyan SDK
* Discover glasses
* Connect/disconnect
* Connection state
* Battery state if available

### Phase 3 — Audio

* Microphone input
* Audio streaming
* Speaker output
* Audio session management

### Phase 4 — AI

* OpenAI Realtime integration
* Authentication
* Streaming conversation
* Response handling
* Error handling

### Phase 5 — Vision

* Camera capture
* Image transmission
* AI vision requests
* Context-aware responses

### Phase 6 — Smart Assistant

* Wake/activation command
* Continuous conversation
* Conversation context
* Automatic reconnect
* Background behavior where supported by iOS

### Phase 7 — Testing

Test:

* Bluetooth disconnect/reconnect
* Poor network conditions
* Microphone interruptions
* Phone calls
* Background/foreground transitions
* Low battery
* Long conversations
* Camera failures
* AI connection failures

## Development Principle

Build the application incrementally.

First make:

```text
iPhone → Glasses connection
```

Then:

```text
Glass microphone → iPhone
```

Then:

```text
iPhone → AI
```

Then:

```text
AI → Glass speaker
```

Finally:

```text
Glass camera → AI vision → Glass speaker
```

This makes debugging significantly easier than implementing everything simultaneously.

## Requirements

* Mac computer
* Xcode
* iPhone
* Compatible HeyCyan smart glasses
* Official HeyCyan Smart Glasses SDK
* Apple Developer account for device deployment
* OpenAI API access

## Status

🚧 Early development

The first milestone is a working iPhone application that connects to the smart glasses and supports a basic voice conversation.

## License

Private project.
