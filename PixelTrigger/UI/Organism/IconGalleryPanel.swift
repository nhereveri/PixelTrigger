import SwiftUI

struct IconGalleryPanel: View {
    let capturedIcons: [CapturedIcon]
    let iconSide: CGFloat
    let recordingIconID: String?
    let matchedIconID: String?
    let recordingPlaceholder: String
    let isAddEnabled: Bool
    let isLocked: Bool
    let onAddTapped: () -> Void
    let onIconTapped: (String) -> Void
    let onIconRightClicked: (String) -> Void
    let onIconDeleted: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: iconSide), spacing: RootLayoutMetrics.iconGridSpacing)], alignment: .leading, spacing: RootLayoutMetrics.iconGridSpacing) {
            AddIconTile(side: iconSide, isEnabled: isAddEnabled && !isLocked, showsDisabledStyle: !isAddEnabled, onTap: onAddTapped)
            ForEach(capturedIcons) { icon in
                CapturedIconThumbnail(
                    image: icon.image,
                    side: iconSide,
                    shortcutDisplayName: icon.keyBinding?.displayString,
                    isRecording: recordingIconID == icon.id,
                    isMatched: matchedIconID == icon.id,
                    recordingPlaceholder: recordingPlaceholder,
                    isLocked: isLocked,
                    onTap: { onIconTapped(icon.id) },
                    onClearShortcut: { onIconRightClicked(icon.id) },
                    onDelete: (icon.keyBinding == nil && !isLocked) ? { onIconDeleted(icon.id) } : nil
                )
            }
        }
    }
}

#Preview {
    IconGalleryPanel(
        capturedIcons: [],
        iconSide: 48,
        recordingIconID: nil,
        matchedIconID: nil,
        recordingPlaceholder: "…",
        isAddEnabled: true,
        isLocked: false,
        onAddTapped: {},
        onIconTapped: { _ in },
        onIconRightClicked: { _ in },
        onIconDeleted: { _ in }
    )
    .padding()
    .frame(width: 300)
}
