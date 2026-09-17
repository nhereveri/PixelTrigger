import CoreGraphics

enum ScreenCaptureStreamError: Error, Equatable {
    case displayNotFound
}

protocol ScreenCaptureStreamServiceProtocol {
    func startStreaming(
        region: CaptureRegion,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    )
    func stopStreaming()
}
