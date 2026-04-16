import SwiftUI
import SwiftData

struct RoomDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let room: Room
    @State private var showMeasure = false
    @State private var showDeleteMeasurement = false
    @State private var measurementToDelete: Measurement?

    private var sortedMeasurements: [Measurement] {
        room.measurements.sorted(by: { $0.createdAt > $1.createdAt })
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Room info
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(room.roomType.capitalized)
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                            if let w = room.widthFeet, let l = room.lengthFeet, let h = room.heightFeet {
                                Text("\(Int(w)) x \(Int(l)) x \(Int(h)) ft")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                        }
                        Spacer()
                        Text("\(room.measurements.count) measurements")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }

                    // Measure button
                    NavigationLink {
                        MeasureView(room: room)
                    } label: {
                        Label("New Measurement", systemImage: "waveform.badge.plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Compare button
                    if room.measurements.count >= 2 {
                        NavigationLink {
                            ComparisonView(room: room)
                        } label: {
                            Label("Compare Before/After", systemImage: "arrow.left.arrow.right")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Measurement history
                    if !sortedMeasurements.isEmpty {
                        Text("History")
                            .font(.headline)
                            .foregroundStyle(.white)

                        ForEach(sortedMeasurements) { measurement in
                            NavigationLink {
                                MeasurementDetailView(measurement: measurement, room: room)
                            } label: {
                                MeasurementRow(measurement: measurement)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            measurementToDelete = offsets.first.map { sortedMeasurements[$0] }
                            showDeleteMeasurement = true
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(room.name)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .alert("Delete Measurement?", isPresented: $showDeleteMeasurement) {
            Button("Delete", role: .destructive) {
                if let measurement = measurementToDelete {
                    modelContext.delete(measurement)
                }
                measurementToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                measurementToDelete = nil
            }
        } message: {
            Text("This measurement will be permanently deleted.")
        }
    }
}

struct MeasurementDetailView: View {
    let measurement: Measurement
    let room: Room
    @State private var pdfData: Data?
    @State private var showShareSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GradeView(grade: measurement.overallGrade, summary: measurement.summaryText)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Frequency Response")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    FrequencyResponseChart(
                        frequencies: measurement.frequencyBins,
                        magnitudes: measurement.frequencyResponse
                    )
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("RT60 by Octave Band")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    RT60BarChart(
                        bands: measurement.rt60Bands,
                        frequencies: measurement.rt60Frequencies,
                        roomType: room.roomType
                    )
                }

                if !measurement.problems.isEmpty {
                    NavigationLink {
                        TreatmentView(problems: measurement.problems, roomType: room.roomType)
                    } label: {
                        Label("What to Fix", systemImage: "wrench.and.screwdriver")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                // Share PDF report button
                Button {
                    let generator = PDFReportGenerator()
                    let data = generator.generateReport(measurement: measurement, room: room)
                    pdfData = data
                    showShareSheet = true
                } label: {
                    Label("Export PDF Report", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Results")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showShareSheet) {
            if let pdfData {
                ShareSheet(items: [pdfData])
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct MeasurementRow: View {
    let measurement: Measurement

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(measurement.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.white)
                Text("\(measurement.mode.capitalized) - \(measurement.problems.count) issues")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            Spacer()
            Text(measurement.overallGrade)
                .font(.title2.bold())
                .foregroundStyle(Theme.gradeColor(measurement.overallGrade))
        }
        .padding()
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
