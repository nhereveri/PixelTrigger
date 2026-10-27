import CoreGraphics
import SwiftUI

struct AutoClickBlockPanel: View {
    let summaryText: String
    let isLocked: Bool
    let isEditing: Bool
    let editButtonTitle: String
    let doneEditingButtonTitle: String
    let editButtonHelp: String
    let onEditTapped: () -> Void
    let canRemove: Bool
    let removeButtonTitle: String
    let removeButtonHelp: String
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

    private var showsDetails: Bool {
        isEditing && !isLocked
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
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
                onIconDeleted: onIconDeleted,
                viewportFooter: { viewportFooter },
                galleryHeader: { galleryHeader }
            )
            if showsDetails {
                detailsEditor
            }
        }
    }

    @ViewBuilder
    private var viewportFooter: some View {
        if canRemove && showsDetails {
            Button(role: .destructive, action: onRemoveTapped) {
                Label(removeButtonTitle, systemImage: "trash")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help(removeButtonHelp)
        }
    }

    private var galleryHeader: some View {
        HStack(spacing: 8) {
            Text(summaryText)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
            if !isLocked {
                Button(action: onEditTapped) {
                    Label(
                        isEditing ? doneEditingButtonTitle : editButtonTitle,
                        systemImage: isEditing ? "checkmark.circle.fill" : "slider.horizontal.3"
                    )
                    .font(.caption)
                }
                .buttonStyle(.borderless)
                .help(editButtonHelp)
            }
        }
    }

    private var detailsEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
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
            RepeatIntervalField(
                label: repeatIntervalLabel,
                unit: millisecondsUnit,
                milliseconds: $repeatIntervalMilliseconds,
                focus: millisecondsFieldFocus
            )
            MatchThresholdField(
                label: matchThresholdLabel,
                threshold: $matchThreshold
            )
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.secondary.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.secondary.opacity(0.25))
        )
    }
}

#Preview {
    AutoClickBlockPanelPreviewContainer()
}

private struct AutoClickBlockPanelPreviewContainer: View {
    @State private var repeatIntervalMilliseconds = 120
    @State private var matchThreshold = 0.5
    @State private var isEditing = true
    @FocusState private var isMillisecondsFieldFocused: Bool

    var body: some View {
        AutoClickBlockPanel(
            summaryText: "Every 120 ms · Match ≥ 50%",
            isLocked: false,
            isEditing: isEditing,
            editButtonTitle: "Edit",
            doneEditingButtonTitle: "Done",
            editButtonHelp: "Show this block's settings",
            onEditTapped: { isEditing.toggle() },
            canRemove: true,
            removeButtonTitle: "Remove",
            removeButtonHelp: "Remove this block",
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
