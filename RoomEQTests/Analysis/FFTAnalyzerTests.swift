import Foundation
import Testing
@testable import RoomEQ

@Suite("FFTAnalyzer")
struct FFTAnalyzerTests {

    @Test("Analyze sine wave produces peak at correct frequency")
    func sineWavePeak() throws {
        let sampleRate: Double = 44100
        let frequency: Double = 1000
        let duration: Double = 1.0
        let sampleCount = Int(sampleRate * duration)

        var samples = [Float](repeating: 0, count: sampleCount)
        for i in 0..<sampleCount {
            samples[i] = sin(2.0 * Float.pi * Float(frequency) * Float(i) / Float(sampleRate))
        }

        let analyzer = FFTAnalyzer(sampleRate: sampleRate)
        let result = analyzer.analyze(samples: samples)

        let peakIndex = result.magnitudes.enumerated().max(by: { $0.element < $1.element })!.offset
        let peakFrequency = result.frequencies[peakIndex]

        #expect(abs(peakFrequency - 1000) < 50)
        #expect(result.frequencies.count == result.magnitudes.count)
        #expect(result.frequencies.count > 0)
    }

    @Test("FFT result contains expected frequency range")
    func frequencyRange() throws {
        let analyzer = FFTAnalyzer(sampleRate: 44100)
        let samples = [Float](repeating: 0, count: 44100)
        let result = analyzer.analyze(samples: samples)

        #expect(result.frequencies.last! >= 20000)
        #expect(result.frequencies.first! >= 0)
    }
}
