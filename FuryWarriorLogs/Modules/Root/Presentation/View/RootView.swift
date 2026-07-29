import SwiftUI

struct RootView: View {
    @StateObject private var viewModel = RootViewModel()
    // Owned here, not inside `MillisecondsField` itself — see that file's header comment for why.
    // Starts `false` (no default focus) and is explicitly cleared to `false` at the top of every
    // other action closure below, so selecting anything else in the window — an icon, the region
    // selector, the global shortcut recorder — always takes focus away from this field first.
    @FocusState private var isMillisecondsFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            LivePreviewPanel(
                viewportTitle: RootConstants.viewportTitle,
                matchedIconTitle: RootConstants.matchedIconTitle,
                viewportImage: viewModel.state.viewportPreviewImage,
                matchedIconImage: viewModel.state.matchedIconPreviewImage,
                viewportPlaceholder: viewModel.viewportPlaceholderText,
                isAutoClicking: viewModel.state.isAutoClicking,
                onViewportTapped: { [weak viewModel] in
                    isMillisecondsFieldFocused = false
                    viewModel?.beginRegionSelection()
                }
            )
            Divider()
            IconGalleryPanel(
                capturedIcons: viewModel.state.capturedIcons,
                iconSide: 48,
                recordingIconID: viewModel.state.recordingIconID,
                recordingPlaceholder: RootConstants.iconRecordingPlaceholder,
                isAddEnabled: viewModel.state.viewportPreviewImage != nil,
                onAddTapped: { [weak viewModel] in
                    isMillisecondsFieldFocused = false
                    viewModel?.captureNewIcon()
                },
                onIconTapped: { [weak viewModel] iconID in
                    isMillisecondsFieldFocused = false
                    viewModel?.beginIconShortcutRecording(for: iconID)
                },
                onIconRightClicked: { [weak viewModel] iconID in
                    isMillisecondsFieldFocused = false
                    viewModel?.clearIconShortcut(for: iconID)
                },
                onIconDeleted: { [weak viewModel] iconID in
                    isMillisecondsFieldFocused = false
                    viewModel?.deleteCapturedIcon(for: iconID)
                }
            )
            Divider()
            MainControlsPanel(
                copy: MainControlsPanel.Copy(
                    shortcutLabel: RootConstants.shortcutLabel,
                    changeShortcutButtonTitle: RootConstants.changeShortcutButton,
                    recordingPlaceholder: RootConstants.recordingPlaceholder,
                    repeatIntervalLabel: RootConstants.repeatIntervalLabel,
                    millisecondsUnit: RootConstants.millisecondsUnit,
                    matchThresholdLabel: RootConstants.matchThresholdLabel,
                    activeLabel: RootConstants.activeLabel,
                    quitButtonTitle: RootConstants.quitButton
                ),
                shortcutDisplayName: viewModel.state.shortcut.displayString,
                isRecordingShortcut: viewModel.state.isRecordingShortcut,
                repeatIntervalMilliseconds: $viewModel.state.repeatIntervalMilliseconds,
                isActive: $viewModel.state.isActive,
                matchThreshold: $viewModel.state.matchThreshold,
                millisecondsFieldFocus: $isMillisecondsFieldFocused,
                actions: MainControlsPanel.Actions(
                    onChangeShortcutTapped: { [weak viewModel] in
                        isMillisecondsFieldFocused = false
                        viewModel?.beginShortcutRecording()
                    },
                    onQuitTapped: { [weak viewModel] in
                        viewModel?.quit()
                    }
                )
            )
        }
        .padding(24)
        .frame(minWidth: 420, minHeight: 480)
        .onChange(of: viewModel.state.isActive) { _, newValue in
            viewModel.setActive(newValue)
        }
        .onChange(of: viewModel.state.repeatIntervalMilliseconds) { _, newValue in
            viewModel.updateRepeatInterval(milliseconds: newValue)
        }
        .onChange(of: viewModel.state.matchThreshold) { _, newValue in
            viewModel.updateMatchThreshold(newValue)
        }
    }
}

#Preview {
    RootView()
}
