import AppKit
import CoreGraphics

// Tiny CGImage <-> Data (PNG) conversion helper shared by the "capture a new reference icon" flow
// and by settings persistence — both need to move between `CapturedIcon.image` (in-memory
// `CGImage`) and `CapturedIconRecord.imageData` (`Codable` `Data`), and should do it identically.
enum IconImageCodec {
    static func encode(_ image: CGImage) -> Data? {
        let representation = NSBitmapImageRep(cgImage: image)
        return representation.representation(using: .png, properties: [:])
    }

    static func decode(_ data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}
