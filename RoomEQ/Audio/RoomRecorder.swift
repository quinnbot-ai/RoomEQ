import AVFoundation
import Observation

enum RecorderState: Equatable {
    case idle
    case countdown(Int)
    case playing
    case listening
    case recording
    case analyzing
    case done
}

@MainActor
@Observable
final class RoomRecorder {
    var state: RecorderState = .idle
    var recordedSamples: [Float] = []
    var permissionError: String?

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private(set) var sampleRate: Double = 44100
    private var captureBuffer: [Float] = []

    /// Check and request microphone permission. Returns true if granted.
    private func ensureMicrophonePermission() async -> Bool {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            return true
        case .denied:
            permissionError = "Microphone access is required. Please enable it in Settings."
            return false
        case .undetermined:
            let granted = await withCheckedContinuation { continuation in
                AVAudioApplication.requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
            if !granted {
                permissionError = "Microphone access is required. Please enable it in Settings."
            }
            return granted
        @unknown default:
            permissionError = "Microphone access is required. Please enable it in Settings."
            return false
        }
    }

    func generateFilename(mode: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HHmm"
        return "\(mode)_\(formatter.string(from: Date())).m4a"
    }

    func startSweepMeasurement() async {
        guard await ensureMicrophonePermission() else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement)
            try session.setActive(true)
            sampleRate = session.sampleRate

            audioEngine = AVAudioEngine()
            playerNode = AVAudioPlayerNode()

            guard let engine = audioEngine, let player = playerNode else { return }
            engine.attach(player)

            let format = engine.mainMixerNode.outputFormat(forBus: 0)
            engine.connect(player, to: engine.mainMixerNode, format: format)

            captureBuffer = []
            let inputNode = engine.inputNode
            let inputFormat = inputNode.outputFormat(forBus: 0)

            inputNode.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { [weak self] buffer, _ in
                self?.appendBuffer(buffer)
            }

            try engine.start()

            for i in (1...3).reversed() {
                state = .countdown(i)
                try await Task.sleep(for: .seconds(1))
            }

            state = .playing
            let generator = SweepGenerator(sampleRate: sampleRate)
            let sweepSamples = generator.generateLogSweep(startFreq: 20, endFreq: 20000, duration: 3.0)
            guard let sweepBuffer = generator.createBuffer(samples: sweepSamples) else { return }

            player.scheduleBuffer(sweepBuffer) { [weak self] in
                Task { @MainActor in
                    self?.state = .recording
                }
            }
            player.play()

            try await Task.sleep(for: .seconds(5))

            inputNode.removeTap(onBus: 0)
            player.stop()
            engine.stop()
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

            state = .analyzing
            recordedSamples = captureBuffer
            state = .done
        } catch {
            if let engine = audioEngine {
                engine.inputNode.removeTap(onBus: 0)
                engine.stop()
            }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            state = .idle
        }
    }

    func startImpulseMeasurement() async {
        guard await ensureMicrophonePermission() else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement)
            try session.setActive(true)
            sampleRate = session.sampleRate

            audioEngine = AVAudioEngine()
            guard let engine = audioEngine else { return }

            captureBuffer = []
            let inputNode = engine.inputNode
            let inputFormat = inputNode.outputFormat(forBus: 0)

            var impulseDetected = false

            inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
                guard let channelData = buffer.floatChannelData?[0] else { return }
                let frameLength = Int(buffer.frameLength)

                var peak: Float = 0
                for i in 0..<frameLength {
                    let absVal = abs(channelData[i])
                    if absVal > peak { peak = absVal }
                }

                if peak > 0.3 && !impulseDetected {
                    impulseDetected = true
                    Task { @MainActor in
                        self?.state = .recording
                    }
                }

                if impulseDetected {
                    self?.appendBuffer(buffer)
                }
            }

            try engine.start()
            state = .listening

            for _ in 0..<130 {
                try await Task.sleep(for: .milliseconds(100))
                if impulseDetected { break }
            }

            if impulseDetected {
                try await Task.sleep(for: .seconds(3))
            }

            inputNode.removeTap(onBus: 0)
            engine.stop()
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

            state = .analyzing
            recordedSamples = captureBuffer
            state = .done
        } catch {
            if let engine = audioEngine {
                engine.inputNode.removeTap(onBus: 0)
                engine.stop()
            }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            state = .idle
        }
    }

    func reset() {
        state = .idle
        recordedSamples = []
        captureBuffer = []
    }

    nonisolated private func appendBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameLength = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: channelData, count: frameLength))
        Task { @MainActor [weak self] in
            self?.captureBuffer.append(contentsOf: samples)
        }
    }
}
