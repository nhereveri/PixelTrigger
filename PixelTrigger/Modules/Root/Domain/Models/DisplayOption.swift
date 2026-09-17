import CoreGraphics

struct DisplayOption: Identifiable, Equatable {
    let id: CGDirectDisplayID
    let name: String
    let previewImage: CGImage?

    static func == (lhs: DisplayOption, rhs: DisplayOption) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name
    }
}
