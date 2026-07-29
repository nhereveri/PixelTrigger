import CoreGraphics
import SwiftUI

// Renders one user-captured reference icon (`CapturedIcon.image`) — the gallery equivalent of the
// old asset-catalog-backed `AssetIconThumbnail`, but sourcing its artwork from an in-memory
// `CGImage` instead of a bundled asset name. Same tap-to-record / right-click-to-clear interaction.
struct CapturedIconThumbnail: View {
    let image: CGImage
    let side: CGFloat
    let shortcutDisplayName: String?
    let isRecording: Bool
    let recordingPlaceholder: String
    let onTap: () -> Void
    let onClearShortcut: () -> Void
    // Non-nil only for icons with no keyboard shortcut bound yet (see IconGalleryPanel) — deleting
    // a bound icon isn't offered here, only clearing its binding (right-click) is.
    let onDelete: (() -> Void)?

    var body: some View {
        ZStack(alignment: .bottom) {
            Image(decorative: image, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            if let badgeText {
                Text(badgeText)
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.black.opacity(0.55))
                    .clipShape(Capsule())
                    .padding(.bottom, 2)
            }
        }
        .frame(width: side, height: side)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(
                    isRecording ? Color.accentColor : Color.secondary.opacity(0.4),
                    lineWidth: isRecording ? 2 : 1
                )
        )
        .overlay(alignment: .topTrailing) {
            if let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.black.opacity(0.6))
                }
                .buttonStyle(.plain)
                .offset(x: 5, y: -5)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .onRightClick(perform: onClearShortcut)
    }

    private var badgeText: String? {
        if isRecording {
            return recordingPlaceholder
        }
        return shortcutDisplayName
    }
}

#Preview {
    HStack(spacing: 8) {
        CapturedIconThumbnail(
            image: CapturedIconThumbnail.previewImage,
            side: 48,
            shortcutDisplayName: "⇧B",
            isRecording: false,
            recordingPlaceholder: "…",
            onTap: {},
            onClearShortcut: {},
            onDelete: nil
        )
        CapturedIconThumbnail(
            image: CapturedIconThumbnail.previewImage,
            side: 48,
            shortcutDisplayName: nil,
            isRecording: false,
            recordingPlaceholder: "…",
            onTap: {},
            onClearShortcut: {},
            onDelete: {}
        )
    }
    .padding()
}

private extension CapturedIconThumbnail {
    // Solid-color placeholder for previewing only — real instances always come from a viewport
    // capture (see `RootViewModel.captureNewIcon()`), never a generated image like this.
    static var previewImage: CGImage {
        let context = CGContext(
            data: nil,
            width: 8,
            height: 8,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.setFillColor(CGColor(red: 0.6, green: 0.2, blue: 0.2, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        return context.makeImage()!
    }
}
