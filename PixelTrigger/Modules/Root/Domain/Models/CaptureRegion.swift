import CoreGraphics

struct CaptureRegion: Codable, Equatable {
    var originX: CGFloat
    var originY: CGFloat
    var side: CGFloat
    var displayID: CGDirectDisplayID
}
