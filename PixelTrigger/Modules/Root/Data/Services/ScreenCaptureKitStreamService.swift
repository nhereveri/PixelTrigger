import CoreGraphics
import CoreMedia
import CoreVideo
import Dispatch
import ScreenCaptureKit
import VideoToolbox

final class ScreenCaptureKitStreamService: ScreenCaptureStreamServiceProtocol {
    private var supervisorTask: Task<Void, Never>?
    private var activityToken: NSObjectProtocol?

    deinit {
        if let activityToken {
            ProcessInfo.processInfo.endActivity(activityToken)
        }
    }

    func startStreaming(
        region: CaptureRegion,
        frameIntervalMilliseconds: Int,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) {
        stopStreaming()
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Live screen region capture"
        )
        supervisorTask = Task {
            await Self.supervise(
                region: region,
                frameIntervalMilliseconds: frameIntervalMilliseconds,
                onFrame: onFrame,
                onError: onError
            )
        }
    }

    func stopStreaming() {
        supervisorTask?.cancel()
        supervisorTask = nil
        if let activityToken {
            ProcessInfo.processInfo.endActivity(activityToken)
            self.activityToken = nil
        }
    }

    private nonisolated static func supervise(
        region: CaptureRegion,
        frameIntervalMilliseconds: Int,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) async {
        var retryMilliseconds = 250
        while !Task.isCancelled {
            do {
                try await runStream(
                    region: region,
                    frameIntervalMilliseconds: frameIntervalMilliseconds,
                    onFrame: onFrame
                )
                return
            } catch {
                guard !Task.isCancelled else { return }
                let isAuthorized = CGPreflightScreenCaptureAccess()
                await onError(isAuthorized ? error : ScreenCaptureStreamError.notAuthorized)
                retryMilliseconds = isAuthorized ? min(retryMilliseconds * 2, 10_000) : 30_000
                try? await Task.sleep(for: .milliseconds(retryMilliseconds))
            }
        }
    }

    private nonisolated static func runStream(
        region: CaptureRegion,
        frameIntervalMilliseconds: Int,
        onFrame: @escaping @MainActor (CGImage) -> Void
    ) async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(
            true,
            onScreenWindowsOnly: true
        )
        let matchedDisplay = content.displays.first(where: { $0.displayID == region.displayID })
        let fallbackDisplay = content.displays.count == 1 ? content.displays.first : nil
        guard let display = matchedDisplay ?? fallbackDisplay else {
            throw ScreenCaptureStreamError.displayNotFound
        }

        let side = max(Int(region.side.rounded()), 1)
        let configuration = SCStreamConfiguration()
        configuration.sourceRect = CGRect(
            x: region.originX,
            y: region.originY,
            width: region.side,
            height: region.side
        )
        configuration.width = side
        configuration.height = side
        configuration.showsCursor = false
        configuration.capturesAudio = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.colorSpaceName = CGColorSpace.sRGB
        configuration.queueDepth = 3
        configuration.minimumFrameInterval = CMTime(value: Int64(max(frameIntervalMilliseconds, 1)), timescale: 1000)

        let output = ScreenCaptureStreamOutput()
        let stream = SCStream(
            filter: SCContentFilter(display: display, excludingWindows: []),
            configuration: configuration,
            delegate: output
        )
        try stream.addStreamOutput(
            output,
            type: .screen,
            sampleHandlerQueue: DispatchQueue(
                label: "cl.hereveri.PixelTrigger.capture",
                qos: .userInitiated
            )
        )
        try await stream.startCapture()

        var failure: (any Error)?
        for await event in output.events {
            switch event {
            case .frame(let image):
                await onFrame(image)
            case .failure(let error):
                failure = error
            }
            if failure != nil { break }
        }
        stream.stopCapture { _ in }
        output.finish()

        if let failure {
            throw failure
        }
        if !Task.isCancelled {
            throw ScreenCaptureStreamError.interrupted
        }
    }
}

enum ScreenCaptureStreamEvent: @unchecked Sendable {
    case frame(CGImage)
    case failure(any Error)
}

final class ScreenCaptureStreamOutput: NSObject, SCStreamOutput, SCStreamDelegate {
    let events: AsyncStream<ScreenCaptureStreamEvent>
    private let continuation: AsyncStream<ScreenCaptureStreamEvent>.Continuation

    nonisolated override init() {
        var storedContinuation: AsyncStream<ScreenCaptureStreamEvent>.Continuation?
        events = AsyncStream(bufferingPolicy: .bufferingNewest(4)) { storedContinuation = $0 }
        continuation = storedContinuation!
        super.init()
    }

    deinit {
        continuation.finish()
    }

    nonisolated func finish() {
        continuation.finish()
    }

    nonisolated func stream(
        _ stream: SCStream,
        didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
        of type: SCStreamOutputType
    ) {
        guard type == .screen, let image = Self.image(from: sampleBuffer) else { return }
        continuation.yield(.frame(image))
    }

    nonisolated func stream(_ stream: SCStream, didStopWithError error: any Error) {
        continuation.yield(.failure(error))
        continuation.finish()
    }

    private nonisolated static func image(from sampleBuffer: CMSampleBuffer) -> CGImage? {
        guard sampleBuffer.isValid,
              let attachments = CMSampleBufferGetSampleAttachmentsArray(
                sampleBuffer,
                createIfNecessary: false
              ) as? [[SCStreamFrameInfo: Any]],
              let statusValue = attachments.first?[.status] as? Int,
              let status = SCFrameStatus(rawValue: statusValue),
              status == .complete,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }
        var image: CGImage?
        guard VTCreateCGImageFromCVPixelBuffer(pixelBuffer, options: nil, imageOut: &image) == noErr,
              let image else {
            return nil
        }
        return detachedCopy(of: image)
    }

    private nonisolated static func detachedCopy(of image: CGImage) -> CGImage? {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
              ) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return context.makeImage()
    }
}
