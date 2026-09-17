import SwiftUI

struct RecordingIndicatorBadge: View {
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    RecordingIndicatorBadge(label: "Recording screen")
        .padding()
}
