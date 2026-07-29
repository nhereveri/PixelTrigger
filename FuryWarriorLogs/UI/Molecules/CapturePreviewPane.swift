import CoreGraphics
import SwiftUI

struct CapturePreviewPane: View {
    let title: String
    let image: CGImage?
    let placeholder: String?
    let side: CGFloat
    let onTap: (() -> Void)?

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            SquarePreviewBox(image: image, placeholder: placeholder, side: side, onTap: onTap)
        }
    }
}

#Preview {
    CapturePreviewPane(title: "Viewport", image: nil, placeholder: "Select…", side: 96, onTap: {})
        .padding()
}
