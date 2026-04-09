import Accelerate
import Foundation

final class RT60Calculator {
    let sampleRate: Double
    private let octaveBandCenters: [Double] = [125, 250, 500, 1000, 2000, 4000]

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func calculateRT60(samples: [Float]) -> Double {
        let envelope = calculateEnvelope(samples: samples)
        return estimateRT60FromEnvelope(envelope: envelope)
    }

    func calculateRT60PerBand(samples: [Float]) -> [Double: Double] {
        var results: [Double: Double] = [:]
        for center in octaveBandCenters {
            let filtered = bandpassFilter(samples: samples, centerFreq: center)
            let envelope = calculateEnvelope(samples: filtered)
            let rt60 = estimateRT60FromEnvelope(envelope: envelope)
            results[center] = rt60
        }
        return results
    }

    private func calculateEnvelope(samples: [Float]) -> [Float] {
        let blockSize = Int(sampleRate * 0.01)
        guard blockSize > 0 else { return [] }

        var envelope: [Float] = []
        var offset = 0
        while offset + blockSize <= samples.count {
            let block = Array(samples[offset..<(offset + blockSize)])
            var sumOfSquares: Float = 0
            vDSP_dotpr(block, 1, block, 1, &sumOfSquares, vDSP_Length(blockSize))
            let rms = sqrt(sumOfSquares / Float(blockSize))
            envelope.append(rms)
            offset += blockSize
        }
        return envelope
    }

    private func estimateRT60FromEnvelope(envelope: [Float]) -> Double {
        guard envelope.count > 10 else { return 0 }

        let maxVal = envelope.max() ?? 1.0
        guard maxVal > 0 else { return 0 }

        let dbEnvelope = envelope.map { val -> Double in
            val > 0 ? 20.0 * log10(Double(val) / Double(maxVal)) : -120.0
        }

        let startThreshold = -5.0
        guard let startIndex = dbEnvelope.firstIndex(where: { $0 <= startThreshold }) else { return 0 }

        let endThreshold = -25.0
        guard let endIndex = dbEnvelope[startIndex...].firstIndex(where: { $0 <= endThreshold }) else {
            let lastDB = dbEnvelope.last ?? 0
            let decayDB = startThreshold - lastDB
            guard decayDB > 5 else { return 0 }
            let decayTime = Double(dbEnvelope.count - startIndex) * 0.01
            return decayTime * 60.0 / decayDB
        }

        let decayTime = Double(endIndex - startIndex) * 0.01
        return decayTime * 3.0
    }

    private func bandpassFilter(samples: [Float], centerFreq: Double) -> [Float] {
        let lowFreq = centerFreq / sqrt(2.0)
        let highFreq = centerFreq * sqrt(2.0)

        let w0 = 2.0 * Double.pi * centerFreq / sampleRate
        let Q = centerFreq / (highFreq - lowFreq)
        let alpha = sin(w0) / (2.0 * Q)

        let b0 = Float(alpha)
        let b2 = Float(-alpha)
        let a0 = Float(1.0 + alpha)
        let a1 = Float(-2.0 * cos(w0))
        let a2 = Float(1.0 - alpha)

        let nb0 = b0 / a0
        let nb2 = b2 / a0
        let na1 = a1 / a0
        let na2 = a2 / a0

        var output = [Float](repeating: 0, count: samples.count)
        var x1: Float = 0, x2: Float = 0
        var y1: Float = 0, y2: Float = 0

        for i in 0..<samples.count {
            let x0 = samples[i]
            let y0 = nb0 * x0 + nb2 * x2 - na1 * y1 - na2 * y2
            output[i] = y0
            x2 = x1; x1 = x0
            y2 = y1; y1 = y0
        }

        return output
    }
}
