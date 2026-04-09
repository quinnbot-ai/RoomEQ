import SwiftUI
import Charts

struct ComparisonView: View {
    let room: Room

    @State private var selectedBefore: Measurement?
    @State private var selectedAfter: Measurement?

    private var sortedMeasurements: [Measurement] {
        room.measurements.sorted(by: { $0.createdAt < $1.createdAt })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Pickers
                VStack(alignment: .leading, spacing: 8) {
                    Text("Before")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    Picker("Before", selection: $selectedBefore) {
                        Text("Select...").tag(nil as Measurement?)
                        ForEach(sortedMeasurements) { m in
                            Text("\(m.createdAt.formatted(date: .abbreviated, time: .shortened)) (\(m.overallGrade))")
                                .tag(m as Measurement?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("After")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    Picker("After", selection: $selectedAfter) {
                        Text("Select...").tag(nil as Measurement?)
                        ForEach(sortedMeasurements) { m in
                            Text("\(m.createdAt.formatted(date: .abbreviated, time: .shortened)) (\(m.overallGrade))")
                                .tag(m as Measurement?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if let before = selectedBefore, let after = selectedAfter {
                    // Grade comparison
                    HStack {
                        VStack {
                            Text(before.overallGrade)
                                .font(.system(size: 48, weight: .bold))
                                .foregroundStyle(Theme.gradeColor(before.overallGrade))
                            Text("Before")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)

                        Image(systemName: "arrow.right")
                            .font(.title)
                            .foregroundStyle(.gray)

                        VStack {
                            Text(after.overallGrade)
                                .font(.system(size: 48, weight: .bold))
                                .foregroundStyle(Theme.gradeColor(after.overallGrade))
                            Text("After")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    // Overlay frequency response
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Frequency Response Comparison")
                            .font(.subheadline.bold())
                            .foregroundStyle(.gray)

                        ComparisonChart(
                            beforeFreqs: before.frequencyBins,
                            beforeMags: before.frequencyResponse,
                            afterFreqs: after.frequencyBins,
                            afterMags: after.frequencyResponse
                        )
                    }

                    // RT60 comparison
                    VStack(alignment: .leading, spacing: 8) {
                        Text("RT60 Comparison")
                            .font(.subheadline.bold())
                            .foregroundStyle(.gray)

                        RT60ComparisonChart(
                            beforeBands: before.rt60Bands,
                            afterBands: after.rt60Bands,
                            frequencies: before.rt60Frequencies
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Compare")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            if sortedMeasurements.count >= 2 {
                selectedBefore = sortedMeasurements.first
                selectedAfter = sortedMeasurements.last
            }
        }
    }
}

struct ComparisonSeriesPoint: Identifiable {
    let id: Int
    let logFreq: Double
    let mag: Double
    let series: String
}

struct ComparisonChart: View {
    let beforeFreqs: [Double]
    let beforeMags: [Double]
    let afterFreqs: [Double]
    let afterMags: [Double]

    private var points: [ComparisonSeriesPoint] {
        var result: [ComparisonSeriesPoint] = []
        var idx = 0
        for (i, pair) in zip(beforeFreqs, beforeMags).enumerated() {
            if pair.0 >= 20 && pair.0 <= 20000 && i % 8 == 0 {
                result.append(ComparisonSeriesPoint(id: idx, logFreq: Foundation.log10(pair.0), mag: pair.1, series: "Before"))
                idx += 1
            }
        }
        for (i, pair) in zip(afterFreqs, afterMags).enumerated() {
            if pair.0 >= 20 && pair.0 <= 20000 && i % 8 == 0 {
                result.append(ComparisonSeriesPoint(id: idx, logFreq: Foundation.log10(pair.0), mag: pair.1, series: "After"))
                idx += 1
            }
        }
        return result
    }

    var body: some View {
        Chart(points) { point in
            LineMark(
                x: .value("Freq", point.logFreq),
                y: .value("dB", point.mag),
                series: .value("Series", point.series)
            )
            .foregroundStyle(point.series == "Before" ? Color.gray : Color.green)
        }
        .frame(height: 200)
    }
}

struct RT60BandPoint: Identifiable {
    let id: Int
    let label: String
    let value: Double
    let series: String
}

struct RT60ComparisonChart: View {
    let beforeBands: [Double]
    let afterBands: [Double]
    let frequencies: [Double]

    private var points: [RT60BandPoint] {
        var result: [RT60BandPoint] = []
        var idx = 0
        for (i, freq) in frequencies.enumerated() {
            let label = freq >= 1000 ? "\(Int(freq / 1000))k" : "\(Int(freq))"
            if i < beforeBands.count {
                result.append(RT60BandPoint(id: idx, label: label, value: beforeBands[i], series: "Before"))
                idx += 1
            }
            if i < afterBands.count {
                result.append(RT60BandPoint(id: idx, label: label, value: afterBands[i], series: "After"))
                idx += 1
            }
        }
        return result
    }

    var body: some View {
        Chart(points) { point in
            BarMark(
                x: .value("Band", point.label),
                y: .value("RT60", point.value)
            )
            .foregroundStyle(point.series == "Before" ? Color.gray.opacity(0.5) : Color.green)
            .position(by: .value("Series", point.series))
        }
        .frame(height: 180)
    }
}
