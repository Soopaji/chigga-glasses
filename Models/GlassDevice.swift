import Foundation

struct GlassDevice: Identifiable, Equatable {

    let id: UUID
    let name: String

    var battery: Int?
    var isConnected: Bool

    init(
        id: UUID,
        name: String,
        battery: Int? = nil,
        isConnected: Bool = false
    ) {
        self.id = id
        self.name = name
        self.battery = battery
        self.isConnected = isConnected
    }
}