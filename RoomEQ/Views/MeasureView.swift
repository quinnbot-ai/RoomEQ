import SwiftUI

struct MeasureView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let room: Room
    @State private var recorder = RoomRecorder()
    @State private var selectedMode = "sweep"
    @State private var results: AnalysisResults?
    @State private var showResults = false
    @State private var showVolumeWarning = false
    @State private var showPermissionError = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 32) {
                switch recorder.state {
                case .idle:
                    modeSelection
                case .countdown(let count):
                    countdownView(count)
                case .playing:
                    statusView(icon: "speaker.wave.3.fill", text: "Playing sweep tone...", color: .red)
                case .listening:
                    statusView(icon: "hand.tap.fill", text: "Clap or pop a balloon now", color: .yellow)
                case .recording:
                    statusView(icon: "mic.fill", text: "Recording room response...", color: .red)
                case .analyzing:
                    statusView(icon: "waveform", text: "Analyzing...", color: .blue)
                case .done:
                    statusView(icon: "checkmark.circle.fill", text: "Done!", color: .green)
                }
            }
            .padding()
        }
        .navigationTitle("Measure")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onChange(of: recorder.state) { _, newState in
            if newState == .done {
                analyzeAndShowResults()
            }
        }
        .navigationDestination(isPresented: $showResults) {
            if let results {
                ResultsView(room: room, results: results, recorder: recorder)
            }
        }
        .alert("Volume Warning", isPresented: $showVolumeWarning) {
            Button("Continue") {
                Task {
                    await recorder.startSweepMeasurement()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("A test tone will play through your speaker. Lower your volume if wearing headphones.")
        }
        .alert("Microphone Access Required", isPresented: $showPermissionError) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(recorder.permissionError ?? "Microphone access is required.")
        }
        .onChange(of: recorder.permissionError) { _, newValue in
            if newValue != nil {
                showPermissionError = true
            }
        }
    }

    private var modeSelection: some View {
        VStack(spacing: 24) {
            Spacer()

            Text("Select Measurement Mode")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Picker("Mode", selection: $selectedMode) {
                Text("Sweep Tone").tag("sweep")
                Text("Impulse (Clap)").tag("impulse")
            }
            .pickerStyle(.segmented)

            Text(selectedMode == "sweep" ?
                 "Place phone at listening position. Step back 3 feet. The app will play a test tone and record the response." :
                 "Place phone at listening position. Step back 3 feet. Clap loudly once when prompted.")
                .font(.subheadline)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                if selectedMode == "sweep" {
                    showVolumeWarning = true
                } else {
                    Task {
                        await recorder.startImpulseMeasurement()
                    }
                }
            } label: {
                Text("Start Measurement")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.bottom, 40)
        }
    }

    private func countdownView(_ count: Int) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Text("\(count)")
                .font(.system(size: 96, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
            Text("Get ready...")
                .font(.title3)
                .foregroundStyle(.gray)
            Spacer()
        }
    }

    private func statusView(icon: String, text: String, color: Color) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(color)
                .symbolEffect(.pulse, isActive: recorder.state != .done)
            Text(text)
                .font(.title3)
                .foregroundStyle(.white)
            Spacer()
        }
    }

    private func analyzeAndShowResults() {
        let samples = recorder.recordedSamples
        guard !samples.isEmpty else { return }

        let sampleRate = recorder.sampleRate
        let fftAnalyzer = FFTAnalyzer(sampleRate: sampleRate)
        let rt60Calculator = RT60Calculator(sampleRate: sampleRate)
        let diagnosisEngine = DiagnosisEngine()

        let fftResult = fftAnalyzer.analyzeAveraged(samples: samples)
        let rt60Bands = rt60Calculator.calculateRT60PerBand(samples: samples)
        let diagnosis = diagnosisEngine.diagnose(
            rt60Bands: rt60Bands,
            fftResult: fftResult,
            roomType: room.roomType
        )

        let sortedBandKeys = rt60Bands.keys.sorted()
        let rt60Values = sortedBandKeys.map { rt60Bands[$0] ?? 0 }

        results = AnalysisResults(
            fftResult: fftResult,
            rt60Bands: rt60Values,
            rt60Frequencies: sortedBandKeys,
            diagnosis: diagnosis,
            mode: selectedMode
        )
        showResults = true
    }
}

struct AnalysisResults {
    let fftResult: FFTResult
    let rt60Bands: [Double]
    let rt60Frequencies: [Double]
    let diagnosis: Diagnosis
    let mode: String
}
