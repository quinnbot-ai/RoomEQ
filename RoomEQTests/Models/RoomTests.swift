import Foundation
import Testing
import SwiftData
@testable import RoomEQ

@Suite("Room Model")
struct RoomTests {

    @Test("Create room with required fields")
    func createRoom() throws {
        let room = Room(name: "My Studio", roomType: "studio")
        #expect(room.name == "My Studio")
        #expect(room.roomType == "studio")
        #expect(room.widthFeet == nil)
        #expect(room.measurements.isEmpty)
    }

    @Test("Create room with dimensions")
    func createRoomWithDimensions() throws {
        let room = Room(name: "Podcast Booth", roomType: "podcast")
        room.widthFeet = 10.0
        room.lengthFeet = 12.0
        room.heightFeet = 8.0
        #expect(room.widthFeet == 10.0)
        #expect(room.lengthFeet == 12.0)
    }
}
