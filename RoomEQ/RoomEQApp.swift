import SwiftUI
import SwiftData

@main
struct RoomEQApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Room.self, Measurement.self])
    }
}
