import CoreGraphics

protocol ScreenSnapshotServiceProtocol {
    func captureImage(for region: CaptureRegion) async throws -> CGImage
}
