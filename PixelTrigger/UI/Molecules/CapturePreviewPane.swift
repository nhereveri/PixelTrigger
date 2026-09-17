import CoreGraphics
import SwiftUI

struct CapturePreviewPane: View {
    let title: String
    let image: CGImage?
    let placeholder: String?
    let side: CGFloat
    let isEnabled: Bool
    let onTap: (() -> Void)?

    init(title: String, image: CGImage?, placeholder: String?, side: CGFloat, isEnabled: Bool = true, onTap: (() -> Void)?) {
        self.title = title
        self.image = image
        self.placeholder = placeholder
        self.side = side
        self.isEnabled = isEnabled
        self.onTap = onTap
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            SquarePreviewBox(image: image, placeholder: placeholder, side: side, isEnabled: isEnabled, onTap: onTap)
        }
    }
}

#Preview {
    CapturePreviewPane(title: "Viewport", image: nil, placeholder: "Select…", side: 96, onTap: {})
        .padding()
}
