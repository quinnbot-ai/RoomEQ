import Foundation

struct Diagnosis {
    let grade: String
    let problems: [String]
    let summaryText: String
}

final class DiagnosisEngine {
    private let targetRT60: [String: [Double: ClosedRange<Double>]] = [
        "studio":    [125: 0.2...0.4, 250: 0.2...0.4, 500: 0.2...0.4, 1000: 0.2...0.4, 2000: 0.2...0.4, 4000: 0.2...0.4],
        "podcast":   [125: 0.2...0.3, 250: 0.2...0.3, 500: 0.2...0.3, 1000: 0.2...0.3, 2000: 0.2...0.3, 4000: 0.2...0.3],
        "theater":   [125: 0.3...0.5, 250: 0.3...0.5, 500: 0.3...0.5, 1000: 0.3...0.5, 2000: 0.3...0.5, 4000: 0.3...0.5],
        "rehearsal": [125: 0.4...0.8, 250: 0.4...0.8, 500: 0.4...0.8, 1000: 0.4...0.8, 2000: 0.4...0.8, 4000: 0.4...0.8],
        "other":     [125: 0.3...0.6, 250: 0.3...0.6, 500: 0.3...0.6, 1000: 0.3...0.6, 2000: 0.3...0.6, 4000: 0.3...0.6]
    ]

    func diagnose(rt60Bands: [Double: Double], fftResult: FFTResult, roomType: String) -> Diagnosis {
        var problems: [String] = []
        let targets = targetRT60[roomType] ?? targetRT60["other"]!

        if let rt60_125 = rt60Bands[125], let target = targets[125] {
            if rt60_125 > target.upperBound * 2 {
                problems.append("bass_buildup")
            }
        }

        let allAboveTarget = rt60Bands.allSatisfy { freq, rt60 in
            guard let target = targets[freq] else { return false }
            return rt60 > target.upperBound * 1.5
        }
        if allAboveTarget && !rt60Bands.isEmpty {
            problems.append("excessive_reverb")
        }

        let allBelowTarget = rt60Bands.allSatisfy { freq, rt60 in
            guard let target = targets[freq] else { return false }
            return rt60 < target.lowerBound * 0.5
        }
        if allBelowTarget && !rt60Bands.isEmpty {
            problems.append("dead_room")
        }

        let highFreqMagnitudes = zip(fftResult.frequencies, fftResult.magnitudes)
            .filter { $0.0 >= 4000 }
            .map { $0.1 }
        let midFreqMagnitudes = zip(fftResult.frequencies, fftResult.magnitudes)
            .filter { $0.0 >= 500 && $0.0 <= 2000 }
            .map { $0.1 }

        if !highFreqMagnitudes.isEmpty && !midFreqMagnitudes.isEmpty {
            let avgHigh = highFreqMagnitudes.reduce(0, +) / Double(highFreqMagnitudes.count)
            let avgMid = midFreqMagnitudes.reduce(0, +) / Double(midFreqMagnitudes.count)
            if avgHigh - avgMid > 6 {
                problems.append("high_freq_harshness")
            }
        }

        if !midFreqMagnitudes.isEmpty && !fftResult.magnitudes.isEmpty {
            let avgMid = midFreqMagnitudes.reduce(0, +) / Double(midFreqMagnitudes.count)
            let avgAll = fftResult.magnitudes.reduce(0, +) / Double(fftResult.magnitudes.count)
            if avgAll - avgMid > 6 {
                problems.append("mid_scoop")
            }
        }

        let lowBandFreqs: [Double] = [125, 250]
        let lowBands = lowBandFreqs.compactMap { rt60Bands[$0] }
        if lowBands.count >= 2 {
            let variance = (lowBands.max() ?? 0) - (lowBands.min() ?? 0)
            if variance > 0.3 {
                problems.append("uneven_bass")
            }
        }

        let highSeverity = Set(["bass_buildup", "flutter_echo", "excessive_reverb"])
        let majorCount = problems.filter { highSeverity.contains($0) }.count
        let minorCount = problems.count - majorCount

        let grade: String
        if problems.isEmpty {
            grade = "A"
        } else if majorCount >= 3 {
            grade = "F"
        } else if majorCount >= 2 {
            grade = "D"
        } else if majorCount == 1 && minorCount >= 3 {
            grade = "C"
        } else if majorCount == 1 || minorCount >= 2 {
            grade = "B"
        } else {
            // Single minor issue
            grade = "B"
        }

        let summaryText = generateSummary(problems: problems, grade: grade, roomType: roomType)
        return Diagnosis(grade: grade, problems: problems, summaryText: summaryText)
    }

    private func generateSummary(problems: [String], grade: String, roomType: String) -> String {
        if problems.isEmpty {
            return "Your \(roomType) room sounds great. All measurements are within target ranges."
        }

        let descriptions: [String: String] = [
            "bass_buildup": "excessive low-end reverb, likely from untreated corners",
            "flutter_echo": "flutter echo between parallel surfaces",
            "excessive_reverb": "too much reverb across all frequencies",
            "dead_room": "the room is over-treated and sounds unnaturally dead",
            "high_freq_harshness": "harsh high frequencies, likely from reflective surfaces",
            "comb_filtering": "comb filtering from closely spaced reflections",
            "uneven_bass": "uneven bass response across low frequencies",
            "mid_scoop": "a dip in the midrange frequencies"
        ]

        let issueList = problems.compactMap { descriptions[$0] }
        return "Your room has \(issueList.joined(separator: ", ")). Grade: \(grade)."
    }
}
