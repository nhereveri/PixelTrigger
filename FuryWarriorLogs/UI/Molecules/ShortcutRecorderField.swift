import SwiftUI

struct ShortcutRecorderField: View {
    let label: String
    let shortcutDisplayName: String
    let isRecording: Bool
    let changeButtonTitle: String
    let recordingPlaceholder: String
    let onChangeTapped: () -> Void

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            PillBadgeView(text: isRecording ? recordingPlaceholder : shortcutDisplayName)
            SecondaryButton(title: changeButtonTitle, action: onChangeTapped)
        }
    }
}

#Preview {
    ShortcutRecorderField(
        label: "Start/stop shortcut:",
        shortcutDisplayName: "⌘D",
        isRecording: false,
        changeButtonTitle: "Change...",
        recordingPlaceholder: "Press keys…",
        onChangeTapped: {}
    )
    .padding()
}
