import CoreGraphics

protocol IconMatchServiceProtocol {
    func bestMatch(for viewportImage: CGImage, among candidates: [IconMatchCandidate]) -> IconMatchResult?
}
