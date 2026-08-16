import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject var viewModel: ChigaViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                
                // MARK: - Chiga Logo
                
                Image(systemName: "eyeglasses")
                    .font(.system(size: 60))
                    .symbolRenderingMode(.hierarchical)
                
                Text("Chiga AI")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your smart-glasses AI assistant")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                
                // MARK: - Connection Status
                
                VStack(spacing: 8) {
                    
                    HStack(spacing: 10) {
                        
                        Circle()
                            .fill(
                                viewModel.isGlassConnected
                                ? Color.green
                                : Color.red
                            )
                            .frame(width: 12, height: 12)
                        
                        Text(
                            viewModel.isGlassConnected
                            ? "Glasses Connected"
                            : "Glasses Disconnected"
                        )
                        .fontWeight(.medium)
                    }
                    
                    Text(viewModel.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                
                // MARK: - Battery
                
                if let battery = viewModel.battery {
                    
                    HStack {
                        Image(systemName: batteryIcon(for: battery))
                        
                        Text("Battery \(battery)%")
                    }
                    .font(.subheadline)
                }
                
                
                // MARK: - Scan Button
                
                Button {
                    Task {
                        await viewModel.scanForGlasses()
                    }
                } label: {
                    
                    Label(
                        "Scan for Glasses",
                        systemImage: "antenna.radiowaves.left.and.right"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                
                // MARK: - Chiga Conversation
                
                Button {
                    viewModel.toggleConversation()
                } label: {
                    
                    Label(
                        viewModel.isListening
                        ? "Stop Chiga"
                        : "Talk to Chiga",
                        
                        systemImage:
                            viewModel.isListening
                            ? "stop.circle.fill"
                            : "mic.circle.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                
                Spacer()
            }
            .padding(24)
            .navigationTitle("Chiga AI")
        }
    }
    
    
    // MARK: - Battery Icon
    
    private func batteryIcon(for level: Int) -> String {
        
        switch level {
            
        case 0...10:
            return "battery.0percent"
            
        case 11...25:
            return "battery.25percent"
            
        case 26...50:
            return "battery.50percent"
            
        case 51...75:
            return "battery.75percent"
            
        default:
            return "battery.100percent"
        }
    }
}


#Preview {
    ContentView()
        .environmentObject(ChigaViewModel())
}