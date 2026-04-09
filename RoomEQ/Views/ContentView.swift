import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RoomsListView()
                .tabItem {
                    Label("Rooms", systemImage: "waveform.badge.mic")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .preferredColorScheme(.dark)
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Price", value: "$7.99 one-time")
                }
                Section {
                    Text("RoomEQ is open source. No data leaves your device.")
                        .font(.footnote)
                        .foregroundStyle(.gray)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
