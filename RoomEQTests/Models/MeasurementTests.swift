import Foundation
import Testing
import SwiftData
@testable import RoomEQ

@Suite("Measurement Model")
struct MeasurementTests {

    @Test("Create measurement with required fields")
    func createMeasurement() throws {
        let measurement = Measurement(
            mode: "sweep",
            overallGrade: "C",
            frequencyResponse: [0.5, 0.8, 1.0, 0.9, 0.6],
            frequencyBins: [125, 250, 500, 1000, 2000],
            rt60Bands: [0.8, 0.6, 0.4, 0.3, 0.25, 0.2],
            rt60Frequencies: [125, 250, 500, 1000, 2000, 4000],
            problems: ["bass_buildup", "excessive_reverb"],
            summaryText: "Your room has excessive low-end reverb.",
            audioFilename: "sweep_2026-04-08_1400.m4a"
        )
        #expect(measurement.mode == "sweep")
        #expect(measurement.overallGrade == "C")
        #expect(measurement.problems.count == 2)
        #expect(measurement.rt60Bands.count == 6)
    }
}
