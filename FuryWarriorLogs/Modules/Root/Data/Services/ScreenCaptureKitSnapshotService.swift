import CoreGraphics
import ScreenCaptureKit

enum ScreenCaptureKitSnapshotServiceError: Error {
    case displayNotFound
}

final class ScreenCaptureKitSnapshotService: ScreenSnapshotServiceProtocol {
    func captureImage(for region: CaptureRegion) async throws -> CGImage {
        let content = try await SCShareableContent.excludingDesktopWindows(
            false,
            onScreenWindowsOnly: true
        )
        guard let display = content.displays.first(where: { $0.displayID == region.displayID }) else {
            throw ScreenCaptureKitSnapshotServiceError.displayNotFound
        }

        let filter = SCContentFilter(display: display, excludingWindows: [])
        let configuration = SCStreamConfiguration()
        let side = max(Int(region.side.rounded()), 1)
        configuration.sourceRect = CGRect(
            x: region.originX,
            y: region.originY,
            width: region.side,
            height: region.side
        )
        configuration.width = side
        configuration.height = side
        configuration.showsCursor = false

        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
    }
}
