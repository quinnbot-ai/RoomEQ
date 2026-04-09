import Foundation
import Testing
@testable import RoomEQ

@Suite("RT60Calculator")
struct RT60CalculatorTests {

    @Test("Calculate RT60 from exponential decay")
    func exponentialDecay() throws {
        let sampleRate: Double = 44100
        let rt60Target: Double = 0.5
        let decayRate = -60.0 / rt60Target
        let duration: Double = 2.0
        let sampleCount = Int(sampleRate * duration)

        var samples = [Float](repeating: 0, count: sampleCount)
        for i in 0..<sampleCount {
            let t = Double(i) / sampleRate
            let amplitude = pow(10.0, (decayRate * t) / 20.0)
            samples[i] = Float(amplitude) * sin(2.0 * Float.pi * 1000 * Float(i) / Float(sampleRate))
        }

        let calculator = RT60Calculator(sampleRate: sampleRate)
        let rt60 = calculator.calculateRT60(samples: samples)

        #expect(abs(rt60 - 0.5) < 0.2)
    }

    @Test("RT60 per octave band returns 6 bands")
    func octaveBands() throws {
        let calculator = RT60Calculator(sampleRate: 44100)
        let samples = [Float](repeating: 0, count: 44100)
        let bands = calculator.calculateRT60PerBand(samples: samples)

        #expect(bands.count == 6)
        #expect(bands.keys.contains(125))
        #expect(bands.keys.contains(4000))
    }
}
