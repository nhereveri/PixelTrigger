import CoreGraphics
import SwiftUI

struct SquarePreviewBox: View {
    let image: CGImage?
    let placeholder: String?
    let side: CGFloat
    let isEnabled: Bool
    let onTap: (() -> Void)?

    init(image: CGImage?, placeholder: String?, side: CGFloat, isEnabled: Bool = true, onTap: (() -> Void)?) {
        self.image = image
        self.placeholder = placeholder
        self.side = side
        self.isEnabled = isEnabled
        self.onTap = onTap
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.25))
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(4)
            } else if let placeholder {
                Text(placeholder)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(8)
            }
        }
        .frame(width: side, height: side)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.secondary.opacity(0.4))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            guard isEnabled else { return }
            onTap?()
        }
    }
}

#Preview {
    HStack {
        SquarePreviewBox(image: nil, placeholder: "Select…", side: 96, onTap: {})
        SquarePreviewBox(image: nil, placeholder: "Select…", side: 96, isEnabled: false, onTap: {})
    }
    .padding()
}
