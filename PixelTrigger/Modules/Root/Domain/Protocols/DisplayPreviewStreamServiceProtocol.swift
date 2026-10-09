import CoreGraphics

protocol DisplayPreviewStreamServiceProtocol {
    func startStreaming(onFrame: @escaping @MainActor (CGDirectDisplayID, CGImage) -> Void)
    func stopStreaming()
}
