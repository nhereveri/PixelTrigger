import CoreGraphics
import SwiftUI

struct CapturedIconThumbnail: View {
    let image: CGImage
    let side: CGFloat
    let shortcutDisplayName: String?
    let isRecording: Bool
    let isMatched: Bool
    let recordingPlaceholder: String
    let isLocked: Bool
    let onTap: () -> Void
    let onClearShortcut: () -> Void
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
                    isRecording ? Color.accentColor : (isMatched ? Color.matchedIconHighlight : Color.secondary.opacity(0.4)),
                    lineWidth: (isRecording || isMatched) ? 2 : 1
                )
        )
        .shadow(color: isMatched && !isRecording ? Color.matchedIconHighlight.opacity(0.6) : .clear, radius: 4)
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
        .onTapGesture {
            guard !isLocked else { return }
            onTap()
        }
        .onRightClick {
            guard !isLocked else { return }
            onClearShortcut()
        }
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
            isMatched: false,
            recordingPlaceholder: "…",
            isLocked: false,
            onTap: {},
            onClearShortcut: {},
            onDelete: nil
        )
        CapturedIconThumbnail(
            image: CapturedIconThumbnail.previewImage,
            side: 48,
            shortcutDisplayName: nil,
            isRecording: false,
            isMatched: false,
            recordingPlaceholder: "…",
            isLocked: false,
            onTap: {},
            onClearShortcut: {},
            onDelete: {}
        )
        CapturedIconThumbnail(
            image: CapturedIconThumbnail.previewImage,
            side: 48,
            shortcutDisplayName: "⌘K",
            isRecording: false,
            isMatched: true,
            recordingPlaceholder: "…",
            isLocked: false,
            onTap: {},
            onClearShortcut: {},
            onDelete: nil
        )
    }
    .padding()
}

private extension Color {
    static let matchedIconHighlight = Color(red: 0.3, green: 0.75, blue: 1.0)
}

private extension CapturedIconThumbnail {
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
