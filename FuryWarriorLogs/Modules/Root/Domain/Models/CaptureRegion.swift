import CoreGraphics

// originX/originY are local to `displayID`'s own frame, top-left origin, Y increasing downward —
// the same convention ScreenCaptureKit's SCStreamConfiguration.sourceRect expects. Not AppKit's
// bottom-left-origin screen space.
struct CaptureRegion: Codable, Equatable {
    var originX: CGFloat
    var originY: CGFloat
    var side: CGFloat
    var displayID: CGDirectDisplayID
}
