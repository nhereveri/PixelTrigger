import CoreGraphics
import Foundation

struct AutoClickBlock: Identifiable {
    let id: String

    var captureRegion: CaptureRegion?
    var capturedIcons: [CapturedIcon] = []
    var repeatIntervalMilliseconds: Int = 120
    var matchThreshold: Double = 0.5

    var captureErrorMessage: String?
    var viewportPreviewImage: CGImage?
    var matchedIconID: String?
    var activeKeyCombo: KeyCombo?
    var recordingIconID: String?

    init(id: String = UUID().uuidString) {
        self.id = id
    }
}
