import Foundation

struct Treatment: Codable {
    let problemId: String
    let name: String
    let description: String
    let location: String
    let solutions: [TreatmentSolution]
    let roomTypes: [String]
}

struct TreatmentSolution: Codable {
    let description: String
    let material: String
    let placement: String
    let effectiveness: String
}

final class TreatmentDatabase: Sendable {
    static let shared = TreatmentDatabase()

    let treatments: [Treatment]

    private init() {
        guard let url = Bundle.main.url(forResource: "treatments", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Treatment].self, from: data) else {
            treatments = []
            return
        }
        treatments = decoded
    }

    func treatmentsFor(problems: [String], roomType: String) -> [Treatment] {
        treatments.filter { treatment in
            problems.contains(treatment.problemId) &&
            treatment.roomTypes.contains(roomType)
        }
    }
}
