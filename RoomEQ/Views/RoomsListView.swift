import SwiftUI
import SwiftData

struct RoomsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Room.createdAt, order: .reverse) private var rooms: [Room]
    @State private var showAddRoom = false
    @State private var showDeleteRoom = false
    @State private var roomToDelete: Room?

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
                    List {
                        ForEach(rooms) { room in
                            NavigationLink(value: room) {
                                RoomCard(room: room)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                        .onDelete { offsets in
                            roomToDelete = offsets.first.map { rooms[$0] }
                            showDeleteRoom = true
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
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
            .alert("Delete Room?", isPresented: $showDeleteRoom) {
                Button("Delete", role: .destructive) {
                    if let room = roomToDelete {
                        modelContext.delete(room)
                    }
                    roomToDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    roomToDelete = nil
                }
            } message: {
                Text("This room and all its measurements will be permanently deleted.")
            }
        }
    }
}
