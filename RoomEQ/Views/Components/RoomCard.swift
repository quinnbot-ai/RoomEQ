import SwiftUI

struct RoomCard: View {
    let room: Room

    private var typeIcon: String {
        switch room.roomType {
        case "studio": return "music.mic"
        case "podcast": return "mic.fill"
        case "theater": return "tv.fill"
        case "rehearsal": return "guitars.fill"
        default: return "waveform"
        }
    }

    private var latestGrade: String? {
        room.measurements.sorted(by: { $0.createdAt > $1.createdAt }).first?.overallGrade
    }

    private var lastMeasured: Date? {
        room.measurements.sorted(by: { $0.createdAt > $1.createdAt }).first?.createdAt
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: typeIcon)
                .font(.title2)
                .foregroundStyle(.gray)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(room.name)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(room.roomType.capitalized)
                    .font(.caption)
                    .foregroundStyle(.gray)
                if let date = lastMeasured {
                    Text("Last measured: \(date, style: .relative) ago")
                        .font(.caption2)
                        .foregroundStyle(.gray)
                }
            }

            Spacer()

            if let grade = latestGrade {
                Text(grade)
                    .font(.title.bold())
                    .foregroundStyle(Theme.gradeColor(grade))
            } else {
                Text("--")
                    .font(.title.bold())
                    .foregroundStyle(.gray)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
