import SwiftUI

// Always the first tile in the icon gallery. Tapping it captures whatever the live viewport
// currently shows and stores it as a brand-new reference icon (see `RootViewModel.captureNewIcon()`).
// `isEnabled` reflects whether there's actually a live frame to capture (no region selected yet, or
// the stream hasn't delivered a first frame) — a dashed, dimmed tile rather than a silent no-op tap.
struct AddIconTile: View {
    let side: CGFloat
    let isEnabled: Bool
    let onTap: () -> Void

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .strokeBorder(Color.secondary.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.08)))
            .frame(width: side, height: side)
            .overlay(
                Image(systemName: "plus")
                    .font(.system(size: side * 0.4, weight: .medium))
                    .foregroundStyle(Color.secondary)
            )
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(Rectangle())
            .onTapGesture {
                guard isEnabled else { return }
                onTap()
            }
    }
}

#Preview {
    HStack(spacing: 8) {
        AddIconTile(side: 48, isEnabled: true, onTap: {})
        AddIconTile(side: 48, isEnabled: false, onTap: {})
    }
    .padding()
}
