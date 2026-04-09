import SwiftUI

enum Theme {
    static let background = Color.black
    static let cardBackground = Color(white: 0.12)
    static let accent = Color.red
    static let textPrimary = Color.white
    static let textSecondary = Color.gray

    static func gradeColor(_ grade: String) -> Color {
        switch grade {
        case "A": return .green
        case "B": return .mint
        case "C": return .yellow
        case "D": return .orange
        case "F": return .red
        default: return .gray
        }
    }

    static func dbColor(for db: Double) -> Color {
        if db >= 80 { return .red }
        if db >= 60 { return .yellow }
        return .green
    }
}
