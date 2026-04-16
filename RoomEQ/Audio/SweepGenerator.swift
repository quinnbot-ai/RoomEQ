import Foundation
import AVFoundation

final class SweepGenerator {
    let sampleRate: Double

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func generateLogSweep(startFreq: Double, endFreq: Double, duration: Double) -> [Float] {
        let sampleCount = Int(sampleRate * duration)
        var samples = [Float](repeating: 0, count: sampleCount)
        let k = duration / log(endFreq / startFreq)

        for i in 0..<sampleCount {
            let t = Double(i) / sampleRate
            let phase = 2.0 * Double.pi * startFreq * k * (exp(t / k) - 1.0)
            samples[i] = Float(sin(phase)) * 0.8
        }
        return samples
    }

    func createBuffer(samples: [Float]) -> AVAudioPCMBuffer? {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            return nil
        }
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)) else {
            return nil
        }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        for i in 0..<samples.count {
            channelData[i] = samples[i]
        }
        return buffer
    }
}
