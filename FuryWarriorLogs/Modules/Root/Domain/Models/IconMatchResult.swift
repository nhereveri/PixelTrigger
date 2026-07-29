import CoreGraphics

// What `IconMatchServiceProtocol.bestMatch(for:among:)` returns for the single closest candidate:
// the candidate itself plus how close it actually was. `similarity` is normalized to `0...1` (`1`
// = identical signatures, `0` = maximally different) regardless of whatever raw distance metric an
// implementation uses internally, so callers (`RootViewModel`) can compare it against a
// user-configurable threshold (`RootState.matchThreshold`) without knowing anything about how the
// score was computed.
struct IconMatchResult {
    let candidate: IconMatchCandidate
    let similarity: Double
}
