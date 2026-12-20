import CoreGraphics

enum ScreenCaptureStreamError: Error, Equatable {
    case displayNotFound
    case notAuthorized
    case interrupted
}

protocol ScreenCaptureStreamServiceProtocol {
    func startStreaming(
        region: CaptureRegion,
        frameIntervalMilliseconds: Int,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    )
    func stopStreaming()
}
