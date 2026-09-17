import CoreGraphics

struct CapturedIcon: Identifiable {
    let id: String
    var image: CGImage
    var keyBinding: KeyCombo?
}
