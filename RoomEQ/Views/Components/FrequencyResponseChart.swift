import SwiftUI
import Charts

struct ChartPoint: Identifiable {
    let id: Int
    let freq: Double
    let mag: Double
    var logFreq: Double { Foundation.log10(freq) }
}

struct FrequencyResponseChart: View {
    let frequencies: [Double]
    let magnitudes: [Double]

    private var chartData: [ChartPoint] {
        var points: [ChartPoint] = []
        var idx = 0
        for (i, pair) in zip(frequencies, magnitudes).enumerated() {
            if pair.0 >= 20 && pair.0 <= 20000 && i % 4 == 0 {
                points.append(ChartPoint(id: idx, freq: pair.0, mag: pair.1))
                idx += 1
            }
        }
        return points
    }

    var body: some View {
        Chart(chartData) { point in
            LineMark(
                x: .value("Frequency", point.logFreq),
                y: .value("dB", point.mag)
            )
            .foregroundStyle(.red)
        }
        .chartXAxis {
            AxisMarks(values: [2.0, 3.0, 4.0]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let logVal = value.as(Double.self) {
                        let freq = Int(pow(10.0, logVal))
                        Text(freq >= 1000 ? "\(freq / 1000)kHz" : "\(freq)Hz")
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartYAxisLabel("dB")
        .frame(height: 200)
    }
}
