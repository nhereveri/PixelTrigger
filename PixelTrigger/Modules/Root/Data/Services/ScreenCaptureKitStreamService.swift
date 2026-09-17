import CoreGraphics
import ScreenCaptureKit

final class ScreenCaptureKitStreamService: ScreenCaptureStreamServiceProtocol {
    private var pollingTask: Task<Void, Never>?

    func startStreaming(
        region: CaptureRegion,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) {
        stopStreaming()
        pollingTask = Task {
            await Self.poll(region: region, onFrame: onFrame, onError: onError)
        }
    }

    func stopStreaming() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    private nonisolated static func poll(
        region: CaptureRegion,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) async {
        while !Task.isCancelled {
            do {
                let content = try await SCShareableContent.excludingDesktopWindows(
                    false,
                    onScreenWindowsOnly: true
                )
                let matchedDisplay = content.displays.first(where: { $0.displayID == region.displayID })
                let fallbackDisplay = content.displays.count == 1 ? content.displays.first : nil
                guard let display = matchedDisplay ?? fallbackDisplay else {
                    throw ScreenCaptureStreamError.displayNotFound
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

                while !Task.isCancelled {
                    let image = try await SCScreenshotManager.captureImage(
                        contentFilter: filter,
                        configuration: configuration
                    )
                    await onFrame(image)
                    try? await Task.sleep(for: .milliseconds(20))
                }
            } catch {
                await onError(error)
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
    }
}
