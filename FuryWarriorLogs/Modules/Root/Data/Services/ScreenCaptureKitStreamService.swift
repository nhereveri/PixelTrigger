import CoreGraphics
import ScreenCaptureKit

enum ScreenCaptureKitStreamServiceError: Error {
    case displayNotFound
}

// Continuous "streaming" implemented as a cancellable polling loop over the one-shot
// SCScreenshotManager API, not a real SCStream/SCStreamOutput push pipeline (see the API note in
// AGENTS.md §4 for why: a real SCStream delegate is invoked on a background queue ScreenCaptureKit
// owns, which needs `nonisolated`/`nonisolated(unsafe)` delegate plumbing that's easy to get subtly
// wrong without a compiler to check it against).
//
// This module defaults every type to `@MainActor` (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`),
// which would otherwise pull the whole loop — including every `SCScreenshotManager.captureImage`
// await and every `Task.sleep` — onto the same serial executor as the UI, competing with it for
// every wake-up. `poll(...)` below is explicitly `nonisolated static`, so it runs on the
// cooperative background thread pool instead; the only two points that touch the MainActor are the
// `await onFrame(...)`/`await onError(...)` calls, because those closures are typed `@MainActor` in
// the protocol — the compiler inserts the hop there and nowhere else.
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
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(
                false,
                onScreenWindowsOnly: true
            )
            guard let display = content.displays.first(where: { $0.displayID == region.displayID }) else {
                await onError(ScreenCaptureKitStreamServiceError.displayNotFound)
                return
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
                do {
                    let image = try await SCScreenshotManager.captureImage(
                        contentFilter: filter,
                        configuration: configuration
                    )
                    await onFrame(image)
                } catch {
                    await onError(error)
                    return
                }
                try? await Task.sleep(for: .milliseconds(20))
            }
        } catch {
            await onError(error)
        }
    }
}
