import Foundation
import SwiftData

@Model
final class Room {
    var id: UUID
    var name: String
    var roomType: String
    var widthFeet: Double?
    var lengthFeet: Double?
    var heightFeet: Double?
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Measurement.room)
    var measurements: [Measurement]

    init(name: String, roomType: String) {
        self.id = UUID()
        self.name = name
        self.roomType = roomType
        self.createdAt = Date()
        self.measurements = []
    }
}
