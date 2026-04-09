import Testing
@testable import RoomEQ

@Suite("RoomRecorder")
struct RoomRecorderTests {

    @MainActor
    @Test("Initial state is idle")
    func initialState() {
        let recorder = RoomRecorder()
        #expect(recorder.state == .idle)
        #expect(recorder.recordedSamples.isEmpty)
    }

    @MainActor
    @Test("Filename generation")
    func filename() {
        let recorder = RoomRecorder()
        let name = recorder.generateFilename(mode: "sweep")
        #expect(name.hasPrefix("sweep_"))
        #expect(name.hasSuffix(".m4a"))
    }
}
