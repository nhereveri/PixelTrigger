import SwiftUI

struct PillBadgeView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(.body, design: .monospaced))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.secondary.opacity(0.15))
            .clipShape(Capsule())
    }
}

#Preview {
    PillBadgeView(text: "⌘D")
        .padding()
}
