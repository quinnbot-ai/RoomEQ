import Foundation
import Testing
@testable import RoomEQ

@Suite("PDFReportGenerator")
struct PDFReportGeneratorTests {

    @Test("Generate PDF returns non-empty data")
    func generatePDF() throws {
        let room = Room(name: "Test Studio", roomType: "studio")
        let measurement = Measurement(
            mode: "sweep",
            overallGrade: "C",
            frequencyResponse: [0.5, 0.8, 1.0],
            frequencyBins: [125, 500, 1000],
            rt60Bands: [0.8, 0.6, 0.4, 0.3, 0.25, 0.2],
            rt60Frequencies: [125, 250, 500, 1000, 2000, 4000],
            problems: ["bass_buildup"],
            summaryText: "Your room has bass buildup.",
            audioFilename: "test.m4a"
        )

        let generator = PDFReportGenerator()
        let data = generator.generateReport(measurement: measurement, room: room)
        #expect(data.count > 0)
    }
}
