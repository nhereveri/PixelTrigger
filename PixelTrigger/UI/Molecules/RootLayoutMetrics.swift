import CoreGraphics

enum RootLayoutMetrics {
    static let iconTileSide: CGFloat = 48
    static let iconGridSpacing: CGFloat = 8
    static let maxIconsPerRow = 8
    static let iconGalleryRowWidth: CGFloat = CGFloat(maxIconsPerRow) * iconTileSide + CGFloat(maxIconsPerRow - 1) * iconGridSpacing

    static let previewBoxSide: CGFloat = 96
    static let previewRowSpacing: CGFloat = 24

    static let mainRowWidth: CGFloat = previewBoxSide + previewRowSpacing + iconGalleryRowWidth

    static let indicatorWidth: CGFloat = mainRowWidth
}
