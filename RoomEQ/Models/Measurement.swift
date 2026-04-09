import Foundation
import SwiftData

@Model
final class Measurement {
    var id: UUID
    var room: Room?
    var createdAt: Date
    var mode: String
    var overallGrade: String
    var frequencyResponse: [Double]
    var frequencyBins: [Double]
    var rt60Bands: [Double]
    var rt60Frequencies: [Double]
    var problems: [String]
    var summaryText: String
    var audioFilename: String

    init(
        mode: String,
        overallGrade: String,
        frequencyResponse: [Double],
        frequencyBins: [Double],
        rt60Bands: [Double],
        rt60Frequencies: [Double],
        problems: [String],
        summaryText: String,
        audioFilename: String
    ) {
        self.id = UUID()
        self.createdAt = Date()
        self.mode = mode
        self.overallGrade = overallGrade
        self.frequencyResponse = frequencyResponse
        self.frequencyBins = frequencyBins
        self.rt60Bands = rt60Bands
        self.rt60Frequencies = rt60Frequencies
        self.problems = problems
        self.summaryText = summaryText
        self.audioFilename = audioFilename
    }
}
