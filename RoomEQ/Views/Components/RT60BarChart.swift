import SwiftUI
import Charts

struct RT60BarChart: View {
    let bands: [Double]
    let frequencies: [Double]
    let roomType: String

    private let targetRT60: [String: Double] = [
        "studio": 0.3,
        "podcast": 0.25,
        "theater": 0.4,
        "rehearsal": 0.6,
        "other": 0.45
    ]

    private var target: Double {
        targetRT60[roomType] ?? 0.4
    }

    private var chartData: [(label: String, value: Double, color: Color)] {
        zip(frequencies, bands).map { freq, rt60 in
            let label = freq >= 1000 ? "\(Int(freq / 1000))k" : "\(Int(freq))"
            let color: Color = rt60 > target * 1.5 ? .red : (rt60 > target * 1.2 ? .yellow : .green)
            return (label: label, value: rt60, color: color)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Chart {
                ForEach(chartData, id: \.label) { item in
                    BarMark(
                        x: .value("Band", item.label),
                        y: .value("RT60", item.value)
                    )
                    .foregroundStyle(item.color)
                }

                RuleMark(y: .value("Target", target))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            }
            .chartYAxisLabel("seconds")
            .frame(height: 180)

            Text("Dashed line = target RT60 for \(roomType)")
                .font(.caption2)
                .foregroundStyle(.gray)
        }
    }
}
