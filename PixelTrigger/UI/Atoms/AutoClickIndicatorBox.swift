import SwiftUI

struct AutoClickIndicatorBox: View {
    let isActive: Bool
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(isActive ? Color.autoClickIndicatorActive : Color.black.opacity(0.25))
            .frame(width: width, height: height)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.secondary.opacity(0.4))
            )
            .animation(.easeInOut(duration: 0.1), value: isActive)
    }
}

private extension Color {
    static let autoClickIndicatorActive = Color(red: 0.2, green: 1.0, blue: 0.2)
}

#Preview {
    HStack(spacing: 24) {
        AutoClickIndicatorBox(isActive: false, width: RootLayoutMetrics.indicatorWidth, height: 96)
        AutoClickIndicatorBox(isActive: true, width: RootLayoutMetrics.indicatorWidth, height: 96)
    }
    .padding()
}
