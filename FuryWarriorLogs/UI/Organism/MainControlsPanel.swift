import SwiftUI

struct MainControlsPanel: View {
    struct Copy {
        let shortcutLabel: String
        let changeShortcutButtonTitle: String
        let recordingPlaceholder: String
        let repeatIntervalLabel: String
        let millisecondsUnit: String
        let matchThresholdLabel: String
        let activeLabel: String
        let quitButtonTitle: String
    }

    struct Actions {
        let onChangeShortcutTapped: () -> Void
        let onQuitTapped: () -> Void
    }

    let copy: Copy
    let shortcutDisplayName: String
    let isRecordingShortcut: Bool
    @Binding var repeatIntervalMilliseconds: Int
    @Binding var isActive: Bool
    @Binding var matchThreshold: Double
    var millisecondsFieldFocus: FocusState<Bool>.Binding
    let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ShortcutRecorderField(
                label: copy.shortcutLabel,
                shortcutDisplayName: shortcutDisplayName,
                isRecording: isRecordingShortcut,
                changeButtonTitle: copy.changeShortcutButtonTitle,
                recordingPlaceholder: copy.recordingPlaceholder,
                onChangeTapped: actions.onChangeShortcutTapped
            )
            RepeatIntervalField(
                label: copy.repeatIntervalLabel,
                unit: copy.millisecondsUnit,
                milliseconds: $repeatIntervalMilliseconds,
                focus: millisecondsFieldFocus
            )
            Divider()
            MatchThresholdField(label: copy.matchThresholdLabel, threshold: $matchThreshold)
            Divider()
            ActiveToggleRow(label: copy.activeLabel, isActive: $isActive)
            ActionButtonRow(
                quitButtonTitle: copy.quitButtonTitle,
                onQuitTapped: actions.onQuitTapped
            )
        }
    }
}

#Preview {
    MainControlsPanelPreviewContainer()
}

private struct MainControlsPanelPreviewContainer: View {
    @State private var repeatIntervalMilliseconds = 120
    @State private var isActive = false
    @State private var matchThreshold = 0.5
    @FocusState private var isMillisecondsFieldFocused: Bool

    var body: some View {
        MainControlsPanel(
            copy: .init(
                shortcutLabel: "Start/stop shortcut:",
                changeShortcutButtonTitle: "Change...",
                recordingPlaceholder: "Press keys…",
                repeatIntervalLabel: "Repeat every:",
                millisecondsUnit: "millisecond(s)",
                matchThresholdLabel: "Match threshold:",
                activeLabel: "Active:",
                quitButtonTitle: "Quit"
            ),
            shortcutDisplayName: "⌘D",
            isRecordingShortcut: false,
            repeatIntervalMilliseconds: $repeatIntervalMilliseconds,
            isActive: $isActive,
            matchThreshold: $matchThreshold,
            millisecondsFieldFocus: $isMillisecondsFieldFocused,
            actions: .init(
                onChangeShortcutTapped: {},
                onQuitTapped: {}
            )
        )
        .padding()
        .frame(width: 420)
    }
}
