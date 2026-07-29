import CoreGraphics
import SwiftUI

struct LivePreviewPanel: View {
    let viewportTitle: String
    let matchedIconTitle: String
    let viewportImage: CGImage?
    let matchedIconImage: CGImage?
    let viewportPlaceholder: String?
    let isAutoClicking: Bool
    let onViewportTapped: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            CapturePreviewPane(
                title: viewportTitle,
                image: viewportImage,
                placeholder: viewportPlaceholder,
                side: 96,
                onTap: onViewportTapped
            )
            CapturePreviewPane(
                title: matchedIconTitle,
                image: matchedIconImage,
                placeholder: nil,
                side: 96,
                onTap: nil
            )
            // No title above this one (unlike its two siblings) — the blank, invisible `Text` below
            // reserves the exact same vertical space the siblings' `Text(title).font(.caption)` row
            // takes up, so this column ends up the same total height as them without hardcoding a
            // pixel value that would drift if the caption font ever changes. The box itself then
            // stretches to fill whatever horizontal space is left in the row.
            VStack(spacing: 6) {
                Text(" ")
                    .font(.caption)
                    .opacity(0)
                AutoClickIndicatorBox(isActive: isAutoClicking, side: 96)
            }
        }
    }
}

#Preview {
    LivePreviewPanel(
        viewportTitle: "Viewport",
        matchedIconTitle: "Matched Icon",
        viewportImage: nil,
        matchedIconImage: nil,
        viewportPlaceholder: "Select…",
        isAutoClicking: true,
        onViewportTapped: {}
    )
    .padding()
}
