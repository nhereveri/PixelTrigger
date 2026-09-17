import CoreGraphics
import ScreenCaptureKit

final class SCKitDisplayPickerService: DisplayPickerServiceProtocol {
    private static let previewWidth = 160
    private static let previewHeight = 100

    func listDisplays() async throws -> [DisplayOption] {
        let content = try await SCShareableContent.excludingDesktopWindows(
            false,
            onScreenWindowsOnly: true
        )
        var options: [DisplayOption] = []
        for (index, display) in content.displays.enumerated() {
            let filter = SCContentFilter(display: display, excludingWindows: [])
            let configuration = SCStreamConfiguration()
            configuration.width = Self.previewWidth
            configuration.height = Self.previewHeight
            configuration.showsCursor = false
            let previewImage = try? await SCScreenshotManager.captureImage(
                contentFilter: filter,
                configuration: configuration
            )
            let name = "Display \(index + 1) — \(display.width)×\(display.height)"
            options.append(DisplayOption(id: display.displayID, name: name, previewImage: previewImage))
        }
        return options
    }
}
