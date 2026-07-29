import CoreGraphics

// Picks whichever candidate icon most closely resembles a captured viewport frame. Implementations
// own the similarity/distance metric internally, but must normalize whatever they compute into
// `IconMatchResult.similarity` (`0...1`) — callers apply their own acceptance threshold on top of
// that normalized score (see `RootViewModel.evaluateIconMatch(for:)`), so this always returns the
// single closest candidate found, even if it's a bad match; rejecting bad matches is the caller's
// job, not this method's.
protocol IconMatchServiceProtocol {
    func bestMatch(for viewportImage: CGImage, among candidates: [IconMatchCandidate]) -> IconMatchResult?
}
