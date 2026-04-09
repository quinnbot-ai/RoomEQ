import Accelerate
import Foundation

struct FFTResult {
    let frequencies: [Double]
    let magnitudes: [Double]
}

final class FFTAnalyzer {
    let sampleRate: Double
    private let fftSize: Int = 8192

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func analyze(samples: [Float]) -> FFTResult {
        let log2n = vDSP_Length(log2(Double(fftSize)))
        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return FFTResult(frequencies: [], magnitudes: [])
        }
        defer { vDSP_destroy_fftsetup(fftSetup) }

        var windowed = [Float](repeating: 0, count: fftSize)
        var window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))

        let copyCount = min(samples.count, fftSize)
        for i in 0..<copyCount {
            windowed[i] = samples[i] * window[i]
        }

        var realp = [Float](repeating: 0, count: fftSize / 2)
        var imagp = [Float](repeating: 0, count: fftSize / 2)

        realp.withUnsafeMutableBufferPointer { realBP in
            imagp.withUnsafeMutableBufferPointer { imagBP in
                var splitComplex = DSPSplitComplex(
                    realp: realBP.baseAddress!,
                    imagp: imagBP.baseAddress!
                )

                windowed.withUnsafeBytes { rawBP in
                    let floatBP = rawBP.bindMemory(to: Float.self)
                    floatBP.baseAddress!.withMemoryRebound(
                        to: DSPComplex.self,
                        capacity: fftSize / 2
                    ) { complexPtr in
                        vDSP_ctoz(complexPtr, 2, &splitComplex, 1, vDSP_Length(fftSize / 2))
                    }
                }

                vDSP_fft_zrip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))
            }
        }

        let binCount = fftSize / 2
        var magnitudes = [Float](repeating: 0, count: binCount)

        for i in 0..<binCount {
            let real = realp[i]
            let imag = imagp[i]
            let magnitude = sqrt(real * real + imag * imag)
            magnitudes[i] = magnitude > 0 ? 20.0 * log10(magnitude / Float(fftSize)) : -120.0
        }

        let frequencyResolution = sampleRate / Double(fftSize)
        let frequencies = (0..<binCount).map { Double($0) * frequencyResolution }

        return FFTResult(
            frequencies: frequencies,
            magnitudes: magnitudes.map { Double($0) }
        )
    }

    func analyzeAveraged(samples: [Float], windowCount: Int = 8) -> FFTResult {
        let hopSize = max(1, (samples.count - fftSize) / max(1, windowCount - 1))
        var accumulatedMagnitudes = [Double](repeating: 0, count: fftSize / 2)
        var count = 0

        var offset = 0
        while offset + fftSize <= samples.count && count < windowCount {
            let windowSamples = Array(samples[offset..<(offset + fftSize)])
            let result = analyze(samples: windowSamples)
            for i in 0..<result.magnitudes.count {
                accumulatedMagnitudes[i] += result.magnitudes[i]
            }
            count += 1
            offset += hopSize
        }

        if count > 0 {
            for i in 0..<accumulatedMagnitudes.count {
                accumulatedMagnitudes[i] /= Double(count)
            }
        }

        let frequencyResolution = sampleRate / Double(fftSize)
        let frequencies = (0..<(fftSize / 2)).map { Double($0) * frequencyResolution }

        return FFTResult(frequencies: frequencies, magnitudes: accumulatedMagnitudes)
    }
}
