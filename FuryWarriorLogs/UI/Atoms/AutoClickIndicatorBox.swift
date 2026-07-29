import SwiftUI

// The peripheral-vision "clicks are firing" indicator, placed to the right of the Matched Icon box
// in `LivePreviewPanel`. Unlike the two square capture boxes it sits beside, this one deliberately
// isn't square — it stretches (`maxWidth: .infinity`) to fill the rest of that row, so it reads as
// one large block out of the corner of the eye rather than something the player has to look
// straight at. Same rounded-rect background as `SquarePreviewBox` while idle; the instant
// `RootState.isAutoClicking` goes true it flips to a loud, fully-saturated green — closer to a
// highlighter than SwiftUI's semantic `.green` — specifically so a player whose attention is on the
// game (not this panel) can still notice, peripherally, that keypresses are actually being
// dispatched.
struct AutoClickIndicatorBox: View {
    let isActive: Bool
    let side: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(isActive ? Color.autoClickIndicatorActive : Color.black.opacity(0.25))
            .frame(maxWidth: .infinity)
            .frame(height: side)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.secondary.opacity(0.4))
            )
            .animation(.easeInOut(duration: 0.1), value: isActive)
    }
}

private extension Color {
    // Untested against a real display — picked for maximum saturation/brightness rather than
    // measured; nudge these components first if it doesn't read as "impossible to miss" in practice.
    static let autoClickIndicatorActive = Color(red: 0.2, green: 1.0, blue: 0.2)
}

#Preview {
    HStack(spacing: 24) {
        AutoClickIndicatorBox(isActive: false, side: 96)
        AutoClickIndicatorBox(isActive: true, side: 96)
    }
    .padding()
}
