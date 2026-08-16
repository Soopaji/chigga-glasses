import SwiftUI

struct ConnectionView: View {

    @EnvironmentObject var viewModel: ChigaViewModel

    var body: some View {

        VStack(spacing: 20) {

            Text("HeyCyan Glasses")
                .font(.title2)
                .fontWeight(.semibold)

            Text(
                viewModel.isGlassConnected
                ? "Connected"
                : "Not Connected"
            )

            Button("Scan") {

                Task {
                    await viewModel.scanForGlasses()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}