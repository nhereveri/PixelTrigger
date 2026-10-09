import CoreGraphics
import CoreMedia
import CoreVideo
import Dispatch
import ScreenCaptureKit

final class SCKitDisplayPreviewStreamService: DisplayPreviewStreamServiceProtocol {
    private nonisolated static let previewWidth = 240
    private nonisolated static let framesPerSecond: Int32 = 5

    private var supervisorTask: Task<Void, Never>?

    deinit {
        supervisorTask?.cancel()
    }

    func startStreaming(onFrame: @escaping @MainActor (CGDirectDisplayID, CGImage) -> Void) {
        stopStreaming()
        guard CGPreflightScreenCaptureAccess() else { return }
        supervisorTask = Task {
            await Self.run(onFrame: onFrame)
        }
    }

    func stopStreaming() {
        supervisorTask?.cancel()
        supervisorTask = nil
    }

    private nonisolated static func run(
        onFrame: @escaping @MainActor (CGDirectDisplayID, CGImage) -> Void
    ) async {
        guard let content = try? await SCShareableContent.excludingDesktopWindows(
            true,
            onScreenWindowsOnly: true
        ) else { return }
        await withTaskGroup(of: Void.self) { group in
            for display in content.displays {
                group.addTask {
                    await stream(display: display, onFrame: onFrame)
                }
            }
        }
    }

    private nonisolated static func stream(
        display: SCDisplay,
        onFrame: @escaping @MainActor (CGDirectDisplayID, CGImage) -> Void
    ) async {
        let aspect = Double(display.height) / Double(max(display.width, 1))
        let configuration = SCStreamConfiguration()
        configuration.width = previewWidth
        configuration.height = max(Int((Double(previewWidth) * aspect).rounded()), 1)
        configuration.showsCursor = false
        configuration.capturesAudio = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.queueDepth = 3
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: framesPerSecond)

        let output = ScreenCaptureStreamOutput()
        let captureStream = SCStream(
            filter: SCContentFilter(display: display, excludingWindows: []),
            configuration: configuration,
            delegate: output
        )
        do {
            try captureStream.addStreamOutput(
                output,
                type: .screen,
                sampleHandlerQueue: DispatchQueue(
                    label: "cl.hereveri.PixelTrigger.displayPreview.\(display.displayID)",
                    qos: .userInitiated
                )
            )
            try await captureStream.startCapture()
        } catch {
            output.finish()
            return
        }

        for await event in output.events {
            switch event {
            case .frame(let image):
                await onFrame(display.displayID, image)
            case .failure:
                break
            }
            if Task.isCancelled { break }
        }
        captureStream.stopCapture { _ in }
        output.finish()
    }
}
