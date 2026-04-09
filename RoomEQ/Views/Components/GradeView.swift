import SwiftUI

struct GradeView: View {
    let grade: String
    let summary: String

    var body: some View {
        VStack(spacing: 12) {
            Text(grade)
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(Theme.gradeColor(grade))

            Text(summary)
                .font(.subheadline)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
