import CoreGraphics
import SwiftUI

struct AutoClickBlockPanel: View {
    let title: String
    let isLocked: Bool
    let canRemove: Bool
    let removeButtonTitle: String
    let onRemoveTapped: () -> Void

    let displayPickerLabel: String
    let availableDisplays: [DisplayOption]
    let displayPreviewImages: [CGDirectDisplayID: CGImage]
    let selectedDisplayID: CGDirectDisplayID?
    let hasCaptureRegion: Bool
    let noRegionPlaceholder: String
    let unknownDisplayLabel: String
    let refreshDisplaysLabel: String
    let onDisplaySelected: (CGDirectDisplayID) -> Void
    let onRefreshDisplays: () -> Void
    let onDisplayPickerPresented: () -> Void
    let onDisplayPickerDismissed: () -> Void

    let viewportTitle: String
    let viewportImage: CGImage?
    let viewportPlaceholder: String
    let onViewportTapped: () -> Void

    let capturedIcons: [CapturedIcon]
    let iconSide: CGFloat
    let recordingIconID: String?
    let matchedIconID: String?
    let recordingPlaceholder: String
    let isAddEnabled: Bool
    let onAddTapped: () -> Void
    let onIconTapped: (String) -> Void
    let onIconRightClicked: (String) -> Void
    let onIconDeleted: (String) -> Void

    let repeatIntervalLabel: String
    let millisecondsUnit: String
    @Binding var repeatIntervalMilliseconds: Int
    var millisecondsFieldFocus: FocusState<Bool>.Binding

    let matchThresholdLabel: String
    @Binding var matchThreshold: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                if canRemove && !isLocked {
                    SecondaryButton(title: removeButtonTitle, action: onRemoveTapped)
                }
            }
            if !isLocked {
                DisplayPickerRow(
                    label: displayPickerLabel,
                    displays: availableDisplays,
                    livePreviews: displayPreviewImages,
                    selectedDisplayID: selectedDisplayID,
                    hasRegion: hasCaptureRegion,
                    noRegionPlaceholder: noRegionPlaceholder,
                    unknownDisplayLabel: unknownDisplayLabel,
                    refreshLabel: refreshDisplaysLabel,
                    isEnabled: hasCaptureRegion,
                    onSelect: onDisplaySelected,
                    onRefresh: onRefreshDisplays,
                    onPresented: onDisplayPickerPresented,
                    onDismissed: onDisplayPickerDismissed
                )
            }
            ViewportIconGalleryPanel(
                viewportTitle: viewportTitle,
                viewportImage: viewportImage,
                viewportPlaceholder: viewportPlaceholder,
                isViewportLocked: isLocked,
                onViewportTapped: onViewportTapped,
                capturedIcons: capturedIcons,
                iconSide: iconSide,
                recordingIconID: recordingIconID,
                matchedIconID: matchedIconID,
                recordingPlaceholder: recordingPlaceholder,
                isAddEnabled: isAddEnabled,
                isIconsLocked: isLocked,
                onAddTapped: onAddTapped,
                onIconTapped: onIconTapped,
                onIconRightClicked: onIconRightClicked,
                onIconDeleted: onIconDeleted
            )
            if !isLocked {
                Divider()
                RepeatIntervalField(
                    label: repeatIntervalLabel,
                    unit: millisecondsUnit,
                    milliseconds: $repeatIntervalMilliseconds,
                    focus: millisecondsFieldFocus
                )
                Divider()
                MatchThresholdField(
                    label: matchThresholdLabel,
                    threshold: $matchThreshold
                )
            }
        }
    }
}

#Preview {
    AutoClickBlockPanelPreviewContainer()
}

private struct AutoClickBlockPanelPreviewContainer: View {
    @State private var repeatIntervalMilliseconds = 120
    @State private var matchThreshold = 0.5
    @FocusState private var isMillisecondsFieldFocused: Bool

    var body: some View {
        AutoClickBlockPanel(
            title: "Autoclick block 1",
            isLocked: false,
            canRemove: true,
            removeButtonTitle: "Remove block",
            onRemoveTapped: {},
            displayPickerLabel: "Display:",
            availableDisplays: [],
            displayPreviewImages: [:],
            selectedDisplayID: nil,
            hasCaptureRegion: false,
            noRegionPlaceholder: "Select a region first",
            unknownDisplayLabel: "Not connected — pick one",
            refreshDisplaysLabel: "Refresh list",
            onDisplaySelected: { _ in },
            onRefreshDisplays: {},
            onDisplayPickerPresented: {},
            onDisplayPickerDismissed: {},
            viewportTitle: "Viewport",
            viewportImage: nil,
            viewportPlaceholder: "Select…",
            onViewportTapped: {},
            capturedIcons: [],
            iconSide: RootLayoutMetrics.iconTileSide,
            recordingIconID: nil,
            matchedIconID: nil,
            recordingPlaceholder: "…",
            isAddEnabled: true,
            onAddTapped: {},
            onIconTapped: { _ in },
            onIconRightClicked: { _ in },
            onIconDeleted: { _ in },
            repeatIntervalLabel: "Repeat every:",
            millisecondsUnit: "millisecond(s)",
            repeatIntervalMilliseconds: $repeatIntervalMilliseconds,
            millisecondsFieldFocus: $isMillisecondsFieldFocused,
            matchThresholdLabel: "Match threshold:",
            matchThreshold: $matchThreshold
        )
        .padding()
        .frame(width: RootLayoutMetrics.mainRowWidth + 48)
    }
}
