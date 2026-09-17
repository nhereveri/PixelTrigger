import SwiftUI

struct AddIconTile: View {
    let side: CGFloat
    let isEnabled: Bool
    let showsDisabledStyle: Bool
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
            .opacity(showsDisabledStyle ? 0.4 : 1)
            .contentShape(Rectangle())
            .onTapGesture {
                guard isEnabled else { return }
                onTap()
            }
    }
}

#Preview {
    HStack(spacing: 8) {
        AddIconTile(side: 48, isEnabled: true, showsDisabledStyle: false, onTap: {})
        AddIconTile(side: 48, isEnabled: false, showsDisabledStyle: true, onTap: {})
    }
    .padding()
}
