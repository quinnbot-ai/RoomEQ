import SwiftUI
import SwiftData

struct RoomsListView: View {
    @Query(sort: \Room.createdAt, order: .reverse) private var rooms: [Room]
    @State private var showAddRoom = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if rooms.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "waveform.badge.plus")
                            .font(.system(size: 48))
                            .foregroundStyle(.gray)
                        Text("Add your first room to start measuring")
                            .foregroundStyle(.gray)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(rooms) { room in
                                NavigationLink(value: room) {
                                    RoomCard(room: room)
                                }
                            }
                        }
                        .padding()
                    }
                    .navigationDestination(for: Room.self) { room in
                        RoomDetailView(room: room)
                    }
                }
            }
            .navigationTitle("RoomEQ")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddRoom = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddRoom) {
                AddRoomView()
            }
        }
    }
}
