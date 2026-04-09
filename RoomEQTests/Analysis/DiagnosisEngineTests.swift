import Foundation
import Testing
@testable import RoomEQ

@Suite("DiagnosisEngine")
struct DiagnosisEngineTests {

    @Test("Detect bass buildup from high low-freq RT60")
    func bassBuildup() throws {
        let engine = DiagnosisEngine()
        let rt60: [Double: Double] = [125: 1.2, 250: 0.5, 500: 0.3, 1000: 0.3, 2000: 0.25, 4000: 0.2]
        let fftResult = FFTResult(frequencies: [], magnitudes: [])
        let diagnosis = engine.diagnose(rt60Bands: rt60, fftResult: fftResult, roomType: "studio")

        #expect(diagnosis.problems.contains("bass_buildup"))
        #expect(diagnosis.grade != "A")
    }

    @Test("Clean room gets A grade")
    func cleanRoom() throws {
        let engine = DiagnosisEngine()
        let rt60: [Double: Double] = [125: 0.3, 250: 0.3, 500: 0.3, 1000: 0.3, 2000: 0.25, 4000: 0.2]
        let fftResult = FFTResult(frequencies: [100, 500, 1000, 5000], magnitudes: [-10, -10, -10, -10])
        let diagnosis = engine.diagnose(rt60Bands: rt60, fftResult: fftResult, roomType: "studio")

        #expect(diagnosis.grade == "A")
        #expect(diagnosis.problems.isEmpty)
    }

    @Test("Summary text is not empty")
    func summaryText() throws {
        let engine = DiagnosisEngine()
        let rt60: [Double: Double] = [125: 0.8, 250: 0.6, 500: 0.4, 1000: 0.3, 2000: 0.25, 4000: 0.2]
        let fftResult = FFTResult(frequencies: [], magnitudes: [])
        let diagnosis = engine.diagnose(rt60Bands: rt60, fftResult: fftResult, roomType: "studio")

        #expect(!diagnosis.summaryText.isEmpty)
    }
}
