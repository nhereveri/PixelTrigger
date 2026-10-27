import CoreGraphics
import SwiftUI

struct ViewportIconGalleryPanel<ViewportFooter: View, GalleryHeader: View>: View {
    let viewportTitle: String
    let viewportImage: CGImage?
    let viewportPlaceholder: String?
    let isViewportLocked: Bool
    let onViewportTapped: () -> Void

    let capturedIcons: [CapturedIcon]
    let iconSide: CGFloat
    let recordingIconID: String?
    let matchedIconID: String?
    let recordingPlaceholder: String
    let isAddEnabled: Bool
    let isIconsLocked: Bool
    let onAddTapped: () -> Void
    let onIconTapped: (String) -> Void
    let onIconRightClicked: (String) -> Void
    let onIconDeleted: (String) -> Void

    @ViewBuilder let viewportFooter: () -> ViewportFooter
    @ViewBuilder let galleryHeader: () -> GalleryHeader

    var body: some View {
        HStack(alignment: .top, spacing: RootLayoutMetrics.previewRowSpacing) {
            VStack(spacing: 6) {
                CapturePreviewPane(
                    title: viewportTitle,
                    image: viewportImage,
                    placeholder: viewportPlaceholder,
                    side: RootLayoutMetrics.previewBoxSide,
                    isEnabled: !isViewportLocked,
                    onTap: onViewportTapped
                )
                viewportFooter()
            }
            .frame(width: RootLayoutMetrics.previewBoxSide)
            VStack(alignment: .leading, spacing: 6) {
                Text(" ")
                    .font(.caption)
                    .opacity(0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .leading) {
                        galleryHeader()
                    }
                IconGalleryPanel(
                    capturedIcons: capturedIcons,
                    iconSide: iconSide,
                    recordingIconID: recordingIconID,
                    matchedIconID: matchedIconID,
                    recordingPlaceholder: recordingPlaceholder,
                    isAddEnabled: isAddEnabled,
                    isLocked: isIconsLocked,
                    onAddTapped: onAddTapped,
                    onIconTapped: onIconTapped,
                    onIconRightClicked: onIconRightClicked,
                    onIconDeleted: onIconDeleted
                )
                .frame(width: RootLayoutMetrics.iconGalleryRowWidth, alignment: .leading)
            }
            .frame(width: RootLayoutMetrics.iconGalleryRowWidth, alignment: .leading)
        }
    }
}

#Preview {
    ViewportIconGalleryPanel(
        viewportTitle: "Viewport",
        viewportImage: nil,
        viewportPlaceholder: "Select…",
        isViewportLocked: false,
        onViewportTapped: {},
        capturedIcons: [],
        iconSide: RootLayoutMetrics.iconTileSide,
        recordingIconID: nil,
        matchedIconID: nil,
        recordingPlaceholder: "…",
        isAddEnabled: true,
        isIconsLocked: false,
        onAddTapped: {},
        onIconTapped: { _ in },
        onIconRightClicked: { _ in },
        onIconDeleted: { _ in },
        viewportFooter: { EmptyView() },
        galleryHeader: { EmptyView() }
    )
    .padding()
}
