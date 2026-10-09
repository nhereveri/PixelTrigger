import CoreGraphics
import ScreenCaptureKit

final class SCKitDisplayPickerService: DisplayPickerServiceProtocol {
    private static let previewWidth = 160
    private static let previewHeight = 100

    private var previewCache: [CGDirectDisplayID: CGImage] = [:]

    func listDisplays(includingPreviews: Bool) async throws -> [DisplayOption] {
        let content = try await SCShareableContent.excludingDesktopWindows(
            true,
            onScreenWindowsOnly: true
        )
        var options: [DisplayOption] = []
        for (index, display) in content.displays.enumerated() {
            let previewImage = includingPreviews ? await preview(for: display) : previewCache[display.displayID]
            options.append(
                DisplayOption(
                    id: display.displayID,
                    name: "Display \(index + 1) — \(display.width)×\(display.height)",
                    previewImage: previewImage
                )
            )
        }
        return options
    }

    private func preview(for display: SCDisplay) async -> CGImage? {
        if let cached = previewCache[display.displayID] {
            return cached
        }
        guard CGPreflightScreenCaptureAccess() else { return nil }
        let configuration = SCStreamConfiguration()
        configuration.width = Self.previewWidth
        configuration.height = Self.previewHeight
        configuration.showsCursor = false
        let image = try? await SCScreenshotManager.captureImage(
            contentFilter: SCContentFilter(display: display, excludingWindows: []),
            configuration: configuration
        )
        if let image {
            previewCache[display.displayID] = image
        }
        return image
    }
}
