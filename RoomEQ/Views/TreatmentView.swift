import SwiftUI

struct TreatmentView: View {
    let problems: [String]
    let roomType: String

    private var treatments: [Treatment] {
        TreatmentDatabase.shared.treatmentsFor(problems: problems, roomType: roomType)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(treatments, id: \.problemId) { treatment in
                    ProblemCard(treatment: treatment)
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("What to Fix")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct ProblemCard: View {
    let treatment: Treatment
    @State private var expanded = false

    private var severityColor: Color {
        let highSeverity = Set(["bass_buildup", "flutter_echo", "excessive_reverb"])
        return highSeverity.contains(treatment.problemId) ? .red : .orange
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation { expanded.toggle() }
            } label: {
                HStack {
                    Circle()
                        .fill(severityColor)
                        .frame(width: 10, height: 10)
                    Text(treatment.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.gray)
                }
            }

            Text(treatment.description)
                .font(.subheadline)
                .foregroundStyle(.gray)

            if expanded {
                VStack(alignment: .leading, spacing: 8) {
                    Label(treatment.location, systemImage: "mappin")
                        .font(.caption)
                        .foregroundStyle(.gray)

                    ForEach(treatment.solutions, id: \.description) { solution in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: solution.effectiveness == "high" ? "star.fill" : "star.leadinghalf.filled")
                                    .foregroundStyle(solution.effectiveness == "high" ? .yellow : .gray)
                                    .font(.caption)
                                Text(solution.description)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                            }
                            Text("Material: \(solution.material)")
                                .font(.caption)
                                .foregroundStyle(.gray)
                            Text("Placement: \(solution.placement)")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                        .padding(10)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
