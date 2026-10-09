import CoreGraphics
import Foundation

struct RootState {
    var shortcut: KeyCombo = .commandD
    var isRecordingShortcut: Bool = false
    var isActive: Bool = false
    var isAutoClicking: Bool = false
    var configFileErrorMessage: String?

    var blocks: [AutoClickBlock] = [AutoClickBlock()]
    var availableDisplays: [DisplayOption] = []
    var displayPreviewImages: [CGDirectDisplayID: CGImage] = [:]

    var isScreenRecordingAuthorized: Bool = true
    var isAccessibilityAuthorized: Bool = true

    static let matchThresholdRange: ClosedRange<Double> = 0.5...0.99

    static let repeatIntervalRange: ClosedRange<Int> = 100...1200
}
