import SwiftUI

struct ResultsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let room: Room
    let results: AnalysisResults
    let recorder: RoomRecorder

    @State private var saved = false
    @State private var showShareSheet = false
    @State private var pdfData: Data?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Grade card
                GradeView(grade: results.diagnosis.grade, summary: results.diagnosis.summaryText)

                // Frequency response chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("Frequency Response")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    FrequencyResponseChart(
                        frequencies: results.fftResult.frequencies,
                        magnitudes: results.fftResult.magnitudes
                    )
                }

                // RT60 bar chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("RT60 by Octave Band")
                        .font(.subheadline.bold())
                        .foregroundStyle(.gray)
                    RT60BarChart(
                        bands: results.rt60Bands,
                        frequencies: results.rt60Frequencies,
                        roomType: room.roomType
                    )
                }

                // Actions
                if !results.diagnosis.problems.isEmpty {
                    NavigationLink {
                        TreatmentView(problems: results.diagnosis.problems, roomType: room.roomType)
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

                Button {
                    saveMeasurement()
                } label: {
                    Label(saved ? "Saved" : "Save Measurement", systemImage: saved ? "checkmark" : "square.and.arrow.down")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(saved ? Color.green : Color.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(saved)

                // Export PDF report
                Button {
                    let measurement = Measurement(
                        mode: results.mode,
                        overallGrade: results.diagnosis.grade,
                        frequencyResponse: results.fftResult.magnitudes,
                        frequencyBins: results.fftResult.frequencies,
                        rt60Bands: results.rt60Bands,
                        rt60Frequencies: results.rt60Frequencies,
                        problems: results.diagnosis.problems,
                        summaryText: results.diagnosis.summaryText,
                        audioFilename: ""
                    )
                    let generator = PDFReportGenerator()
                    pdfData = generator.generateReport(measurement: measurement, room: room)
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

    private func saveMeasurement() {
        let filename = recorder.generateFilename(mode: results.mode)

        let measurement = Measurement(
            mode: results.mode,
            overallGrade: results.diagnosis.grade,
            frequencyResponse: results.fftResult.magnitudes,
            frequencyBins: results.fftResult.frequencies,
            rt60Bands: results.rt60Bands,
            rt60Frequencies: results.rt60Frequencies,
            problems: results.diagnosis.problems,
            summaryText: results.diagnosis.summaryText,
            audioFilename: filename
        )
        measurement.room = room
        modelContext.insert(measurement)
        saved = true
    }
}
