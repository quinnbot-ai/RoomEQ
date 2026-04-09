import Foundation
import Testing
@testable import RoomEQ

@Suite("SweepGenerator")
struct SweepGeneratorTests {

    @Test("Generate sweep has correct sample count")
    func sampleCount() throws {
        let generator = SweepGenerator(sampleRate: 44100)
        let samples = generator.generateLogSweep(startFreq: 20, endFreq: 20000, duration: 3.0)
        #expect(samples.count == 44100 * 3)
    }

    @Test("Sweep samples are within valid range")
    func sampleRange() throws {
        let generator = SweepGenerator(sampleRate: 44100)
        let samples = generator.generateLogSweep(startFreq: 20, endFreq: 20000, duration: 1.0)
        let maxAmplitude = samples.map { abs($0) }.max() ?? 0
        #expect(maxAmplitude <= 1.0)
        #expect(maxAmplitude > 0.5)
    }
}
