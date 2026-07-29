import CoreGraphics

// One entry `IconMatchServiceProtocol.bestMatch(for:among:)` can score a viewport frame against.
// Deliberately just an id + image pair, decoupled from `CapturedIcon` itself (which also carries a
// `keyBinding` the matcher has no business looking at).
struct IconMatchCandidate {
    let id: String
    let image: CGImage
}
