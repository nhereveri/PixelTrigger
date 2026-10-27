import Foundation

enum RootConstants {
    static let shortcutLabel = "Start/stop shortcut:"
    static let changeShortcutButton = "Change..."
    static let recordingPlaceholder = "Press keys…"

    static let repeatIntervalLabel = "Repeat every:"
    static let millisecondsUnit = "millisecond(s)"

    static let activeLabel = "Active:"
    static let collapseToIndicatorLabel = "Minimize to indicator:"

    static let matchThresholdLabel = "Match threshold:"

    static let quitButton = "Quit"

    static let viewportTitle = "Viewport"

    static let selectRegionPlaceholder = "Select…"
    static let regionSizeFormat = "%d × %d"
    static let regionPositionFormat = "@ (%d, %d)"
    static let screenRecordingPermissionNeeded = "Screen Recording permission needed"
    static let displayNotFoundMessage = "That display isn't connected — select the region again"
    static let captureInterruptedMessage = "Capture interrupted — reconnecting…"

    static let displayPickerLabel = "Display:"
    static let displayPickerRefreshLabel = "Refresh list"
    static let displayPickerNoRegionPlaceholder = "Select a region first"
    static let displayPickerUnknownDisplay = "Not connected — pick one"

    static let iconRecordingPlaceholder = "…"

    static let addBlockButton = "Add block"
    static let removeBlockButton = "Remove"
    static let removeBlockHelp = "Remove this block"
    static let editBlockButton = "Edit"
    static let doneEditingBlockButton = "Done"
    static let editBlockHelp = "Show this block's display, repeat interval and match threshold"
    static let blockSummaryFormat = "Every %d ms · Match ≥ %d%%"

    static let exportConfigButton = "Export configuration..."
    static let importConfigButton = "Import configuration..."
    static let exportConfigSuggestedFileName = "PixelTriggerConfig.json"
    static let exportConfigFailedMessage = "Couldn't save configuration file"
    static let importConfigFailedMessage = "Couldn't load configuration file"
    static let importConfigEmptyMessage = "That file has no autoclick blocks to import"

    static let recordingIndicatorLabel = "Recording screen"

    static let screenRecordingBannerTitle = "Screen Recording access needed"
    static let screenRecordingBannerIntro = "PixelTrigger captures the viewport area you select to match icons on screen."
    static let screenRecordingBannerSteps = [
        "Click \"Open System Settings\" below.",
        "Go to Privacy & Security → Screen & System Audio Recording.",
        "Turn on the switch next to PixelTrigger.",
        "If asked, quit and reopen PixelTrigger."
    ]
    static let accessibilityBannerTitle = "Accessibility access needed"
    static let accessibilityBannerIntro = "PixelTrigger listens for your start/stop shortcut and sends the matched key press system-wide."
    static var accessibilityBannerSteps: [String] {
        [
            "Click \"Open System Settings\" below.",
            isGoldenGateOrLater ? accessibilityPaneStepGoldenGate : accessibilityPaneStepLegacy,
            "Turn on the switch next to PixelTrigger."
        ]
    }
    private static let accessibilityPaneStepGoldenGate = "Go to Privacy & Security → Device Control and Data Access (on macOS Golden Gate this pane replaced the one called Accessibility)."
    private static let accessibilityPaneStepLegacy = "Go to Privacy & Security → Accessibility."
    private static var isGoldenGateOrLater: Bool {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 27
    }
    static let openSystemSettingsButton = "Open System Settings"
    static let recheckPermissionButton = "Recheck"
}
