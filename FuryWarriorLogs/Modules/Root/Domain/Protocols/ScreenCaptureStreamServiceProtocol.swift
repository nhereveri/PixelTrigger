import CoreGraphics

protocol ScreenCaptureStreamServiceProtocol {
    // `onFrame`/`onError` are typed `@MainActor` on purpose: the implementation's capture loop
    // runs off the MainActor (see ScreenCaptureKitStreamService), and hops back only to invoke
    // these — so callers (ViewModels touching `@Published` state) never need to hop themselves.
    func startStreaming(
        region: CaptureRegion,
        onFrame: @escaping @MainActor (CGImage) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    )
    func stopStreaming()
}
