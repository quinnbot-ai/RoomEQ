import SwiftUI

struct AddRoomView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var roomType = "studio"
    @State private var widthFeet = ""
    @State private var lengthFeet = ""
    @State private var heightFeet = ""

    private let roomTypes = ["studio", "podcast", "theater", "rehearsal", "other"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Room Info") {
                    TextField("Room Name", text: $name)
                    Picker("Type", selection: $roomType) {
                        ForEach(roomTypes, id: \.self) { type in
                            Text(type.capitalized).tag(type)
                        }
                    }
                }

                Section("Dimensions (optional)") {
                    TextField("Width (feet)", text: $widthFeet)
                        .keyboardType(.decimalPad)
                    TextField("Length (feet)", text: $lengthFeet)
                        .keyboardType(.decimalPad)
                    TextField("Height (feet)", text: $heightFeet)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Add Room")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { saveRoom() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveRoom() {
        let room = Room(name: name, roomType: roomType)
        room.widthFeet = Double(widthFeet)
        room.lengthFeet = Double(lengthFeet)
        room.heightFeet = Double(heightFeet)
        modelContext.insert(room)
        dismiss()
    }
}
