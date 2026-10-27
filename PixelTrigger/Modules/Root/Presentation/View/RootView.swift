import SwiftUI

struct RootView: View {
    @StateObject private var viewModel = RootViewModel()
    @FocusState private var isMillisecondsFieldFocused: Bool

    @State private var isCollapsedToIndicator = false
    @State private var editingBlockID: String?

    private let windowPadding: CGFloat = 20
    private let sectionSpacing: CGFloat = 12

    var body: some View {
        Group {
            if isCollapsedToIndicator {
                collapsedContent
            } else {
                extendedContent
            }
        }
        .onChange(of: viewModel.state.isActive) { _, newValue in
            if newValue {
                editingBlockID = nil
            }
            viewModel.setActive(newValue)
        }
    }

    private var extendedContent: some View {
        VStack(alignment: .leading, spacing: sectionSpacing) {
            AutoClickIndicatorBox(
                isActive: viewModel.state.isAutoClicking,
                width: RootLayoutMetrics.indicatorWidth,
                height: RootLayoutMetrics.previewBoxSide
            )
            if isRecordingScreen {
                RecordingIndicatorBadge(label: RootConstants.recordingIndicatorLabel)
            }
            if !viewModel.state.isScreenRecordingAuthorized {
                PermissionBannerRow(
                    title: RootConstants.screenRecordingBannerTitle,
                    intro: RootConstants.screenRecordingBannerIntro,
                    steps: RootConstants.screenRecordingBannerSteps,
                    openSettingsTitle: RootConstants.openSystemSettingsButton,
                    recheckTitle: RootConstants.recheckPermissionButton,
                    onOpenSettings: { [weak viewModel] in
                        viewModel?.openScreenRecordingSettings()
                    },
                    onRecheck: { [weak viewModel] in
                        viewModel?.refreshPermissionStatus()
                    }
                )
            }
            if !viewModel.state.isAccessibilityAuthorized {
                PermissionBannerRow(
                    title: RootConstants.accessibilityBannerTitle,
                    intro: RootConstants.accessibilityBannerIntro,
                    steps: RootConstants.accessibilityBannerSteps,
                    openSettingsTitle: RootConstants.openSystemSettingsButton,
                    recheckTitle: RootConstants.recheckPermissionButton,
                    onOpenSettings: { [weak viewModel] in
                        viewModel?.openAccessibilitySettings()
                    },
                    onRecheck: { [weak viewModel] in
                        viewModel?.refreshPermissionStatus()
                    }
                )
            }
            ShortcutRecorderField(
                label: RootConstants.shortcutLabel,
                shortcutDisplayName: viewModel.state.shortcut.displayString,
                isRecording: viewModel.state.isRecordingShortcut,
                changeButtonTitle: RootConstants.changeShortcutButton,
                recordingPlaceholder: RootConstants.recordingPlaceholder,
                onChangeTapped: { [weak viewModel] in
                    isMillisecondsFieldFocused = false
                    viewModel?.beginShortcutRecording()
                }
            )
            .disabled(viewModel.state.isActive)
            HStack(spacing: 32) {
                ActiveToggleRow(label: RootConstants.activeLabel, isOn: $viewModel.state.isActive)
                ActiveToggleRow(label: RootConstants.collapseToIndicatorLabel, isOn: $isCollapsedToIndicator)
            }

            Divider()

            VStack(alignment: .leading, spacing: sectionSpacing) {
                ForEach(viewModel.state.blocks) { block in
                    AutoClickBlockPanel(
                        summaryText: viewModel.blockSummaryText(for: block),
                        isLocked: viewModel.state.isActive,
                        isEditing: editingBlockID == block.id,
                        editButtonTitle: RootConstants.editBlockButton,
                        doneEditingButtonTitle: RootConstants.doneEditingBlockButton,
                        editButtonHelp: RootConstants.editBlockHelp,
                        onEditTapped: {
                            isMillisecondsFieldFocused = false
                            editingBlockID = editingBlockID == block.id ? nil : block.id
                        },
                        canRemove: viewModel.state.blocks.count > 1,
                        removeButtonTitle: RootConstants.removeBlockButton,
                        removeButtonHelp: RootConstants.removeBlockHelp,
                        onRemoveTapped: { [weak viewModel] in
                            isMillisecondsFieldFocused = false
                            if editingBlockID == block.id {
                                editingBlockID = nil
                            }
                            viewModel?.removeBlock(id: block.id)
                        },
                        displayPickerLabel: RootConstants.displayPickerLabel,
                        availableDisplays: viewModel.state.availableDisplays,
                        displayPreviewImages: viewModel.state.displayPreviewImages,
                        selectedDisplayID: block.captureRegion?.displayID,
                        hasCaptureRegion: block.captureRegion != nil,
                        noRegionPlaceholder: RootConstants.displayPickerNoRegionPlaceholder,
                        unknownDisplayLabel: RootConstants.displayPickerUnknownDisplay,
                        refreshDisplaysLabel: RootConstants.displayPickerRefreshLabel,
                        onDisplaySelected: { [weak viewModel] displayID in
                            viewModel?.reassignDisplay(displayID, for: block.id)
                        },
                        onRefreshDisplays: { [weak viewModel] in
                            viewModel?.refreshAvailableDisplays(includingPreviews: false)
                        },
                        onDisplayPickerPresented: { [weak viewModel] in
                            viewModel?.beginDisplayPreviews()
                        },
                        onDisplayPickerDismissed: { [weak viewModel] in
                            viewModel?.endDisplayPreviews()
                        },
                        viewportTitle: RootConstants.viewportTitle,
                        viewportImage: block.viewportPreviewImage,
                        viewportPlaceholder: viewModel.viewportPlaceholderText(for: block),
                        onViewportTapped: { [weak viewModel] in
                            isMillisecondsFieldFocused = false
                            viewModel?.beginRegionSelection(for: block.id)
                        },
                        capturedIcons: block.capturedIcons,
                        iconSide: RootLayoutMetrics.iconTileSide,
                        recordingIconID: block.recordingIconID,
                        matchedIconID: block.matchedIconID,
                        recordingPlaceholder: RootConstants.iconRecordingPlaceholder,
                        isAddEnabled: block.viewportPreviewImage != nil,
                        onAddTapped: { [weak viewModel] in
                            isMillisecondsFieldFocused = false
                            viewModel?.captureNewIcon(for: block.id)
                        },
                        onIconTapped: { [weak viewModel] iconID in
                            isMillisecondsFieldFocused = false
                            viewModel?.beginIconShortcutRecording(for: iconID, in: block.id)
                        },
                        onIconRightClicked: { [weak viewModel] iconID in
                            isMillisecondsFieldFocused = false
                            viewModel?.clearIconShortcut(for: iconID, in: block.id)
                        },
                        onIconDeleted: { [weak viewModel] iconID in
                            isMillisecondsFieldFocused = false
                            viewModel?.deleteCapturedIcon(for: iconID, in: block.id)
                        },
                        repeatIntervalLabel: RootConstants.repeatIntervalLabel,
                        millisecondsUnit: RootConstants.millisecondsUnit,
                        repeatIntervalMilliseconds: Binding(
                            get: { block.repeatIntervalMilliseconds },
                            set: { [weak viewModel] newValue in
                                viewModel?.updateRepeatInterval(milliseconds: newValue, for: block.id)
                            }
                        ),
                        millisecondsFieldFocus: $isMillisecondsFieldFocused,
                        matchThresholdLabel: RootConstants.matchThresholdLabel,
                        matchThreshold: Binding(
                            get: { block.matchThreshold },
                            set: { [weak viewModel] newValue in
                                viewModel?.updateMatchThreshold(newValue, for: block.id)
                            }
                        )
                    )
                    Divider()
                }
            }

            if let message = viewModel.state.configFileErrorMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            HStack {
                if !viewModel.state.isActive {
                    SecondaryButton(title: RootConstants.addBlockButton, action: { [weak viewModel] in
                        viewModel?.addBlock()
                    })
                    SecondaryButton(title: RootConstants.exportConfigButton, action: { [weak viewModel] in
                        viewModel?.exportConfiguration()
                    })
                    SecondaryButton(title: RootConstants.importConfigButton, action: { [weak viewModel] in
                        isMillisecondsFieldFocused = false
                        editingBlockID = nil
                        viewModel?.importConfiguration()
                    })
                }
                ActionButtonRow(
                    quitButtonTitle: RootConstants.quitButton,
                    onQuitTapped: { [weak viewModel] in
                        viewModel?.quit()
                    }
                )
            }
        }
        .padding(windowPadding)
        .frame(width: RootLayoutMetrics.mainRowWidth + windowPadding * 2)
    }

    private var isRecordingScreen: Bool {
        viewModel.state.blocks.contains(where: { $0.captureRegion != nil })
    }

    private var collapsedContent: some View {
        AutoClickIndicatorBox(
            isActive: viewModel.state.isAutoClicking,
            width: RootLayoutMetrics.indicatorWidth,
            height: RootLayoutMetrics.previewBoxSide
        )
        .contentShape(Rectangle())
        .onTapGesture {
            isCollapsedToIndicator = false
        }
        .padding(windowPadding)
        .frame(width: RootLayoutMetrics.indicatorWidth + windowPadding * 2)
    }
}

#Preview {
    RootView()
}
