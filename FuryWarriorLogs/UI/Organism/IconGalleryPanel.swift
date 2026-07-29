import SwiftUI

struct IconGalleryPanel: View {
    let capturedIcons: [CapturedIcon]
    let iconSide: CGFloat
    let recordingIconID: String?
    let recordingPlaceholder: String
    let isAddEnabled: Bool
    let onAddTapped: () -> Void
    let onIconTapped: (String) -> Void
    let onIconRightClicked: (String) -> Void
    let onIconDeleted: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: iconSide), spacing: 8)], alignment: .leading, spacing: 8) {
            AddIconTile(side: iconSide, isEnabled: isAddEnabled, onTap: onAddTapped)
            ForEach(capturedIcons) { icon in
                CapturedIconThumbnail(
                    image: icon.image,
                    side: iconSide,
                    shortcutDisplayName: icon.keyBinding?.displayString,
                    isRecording: recordingIconID == icon.id,
                    recordingPlaceholder: recordingPlaceholder,
                    onTap: { onIconTapped(icon.id) },
                    onClearShortcut: { onIconRightClicked(icon.id) },
                    // Only icons with no shortcut bound yet get a delete affordance — a bound icon
                    // can only have its binding cleared (right-click), not be removed outright.
                    onDelete: icon.keyBinding == nil ? { onIconDeleted(icon.id) } : nil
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
        recordingPlaceholder: "…",
        isAddEnabled: true,
        onAddTapped: {},
        onIconTapped: { _ in },
        onIconRightClicked: { _ in },
        onIconDeleted: { _ in }
    )
    .padding()
    .frame(width: 300)
}
