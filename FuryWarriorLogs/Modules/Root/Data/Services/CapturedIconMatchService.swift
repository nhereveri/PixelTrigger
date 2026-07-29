import CoreGraphics

// Picks whichever user-captured reference icon (see `CapturedIcon`) most closely resembles the
// current viewport frame.
//
// Earlier this compared live viewport captures against clean bundled `Assets.xcassets` artwork,
// and matches were poor in practice — the bundled art never has the in-game ability-frame
// decoration a live capture does, so any cheap similarity metric ended up comparing two very
// differently composed images no matter how it was tuned. Now that reference icons are themselves
// captured through the exact same viewport-capture pipeline as the live frame (same region, same
// scale, same decorative border baked in on both sides), a plain downsampled-signature comparison
// works without any special-cased cropping — there's nothing asymmetric left to compensate for.
//
// Both the live frame and every candidate are reduced to a `gridSize x gridSize` grid of averaged
// RGB values (drawn into a tiny `CGContext`, which forces CoreGraphics to do the averaging/
// downsampling) and compared by sum-of-squared differences — smallest distance wins. This always
// returns the single *closest* candidate, however close or far it actually is; deciding whether
// that candidate is close enough to accept is the caller's job (see `IconMatchResult`/
// `RootState.matchThreshold`), not this service's. Per-candidate signatures are cached by id, since
// a captured icon's image never changes after the moment it's captured (there is no
// "re-capture/edit an existing icon" flow).
final class CapturedIconMatchService: IconMatchServiceProtocol {
    private static let gridSize = 12
    // 3 channels (R, G, B) per grid cell — used to turn a raw sum-of-squared-differences into a
    // normalized `0...1` similarity score, independent of `gridSize`.
    private static let signatureDimensions = gridSize * gridSize * 3

    private var signatureCache: [String: [Float]] = [:]

    func bestMatch(for viewportImage: CGImage, among candidates: [IconMatchCandidate]) -> IconMatchResult? {
        guard !candidates.isEmpty else { return nil }
        guard let viewportSignature = Self.signature(for: viewportImage, gridSize: Self.gridSize) else { return nil }

        var best: IconMatchCandidate?
        var bestDistance = Float.greatestFiniteMagnitude

        for candidate in candidates {
            guard let candidateSignature = signature(for: candidate) else { continue }
            let distance = Self.squaredDistance(viewportSignature, candidateSignature)
            if distance < bestDistance {
                bestDistance = distance
                best = candidate
            }
        }

        guard let best else { return nil }
        // Each per-channel difference is itself in `0...1` (both signatures store normalized
        // `0...1` color components), so each squared difference is also in `0...1`; averaging
        // across all `signatureDimensions` terms (mean squared error) keeps that same `0...1`
        // range regardless of `gridSize`. `1 - meanSquaredError` turns "how different" into "how
        // similar" — `1` only when every channel matched exactly, `0` only when every channel was
        // maximally opposed (0 vs. 1) everywhere, which real captures should never actually hit.
        let meanSquaredError = Double(bestDistance) / Double(Self.signatureDimensions)
        let similarity = min(1, max(0, 1 - meanSquaredError))
        return IconMatchResult(candidate: best, similarity: similarity)
    }

    private func signature(for candidate: IconMatchCandidate) -> [Float]? {
        if let cached = signatureCache[candidate.id] { return cached }
        guard let signature = Self.signature(for: candidate.image, gridSize: Self.gridSize) else { return nil }
        signatureCache[candidate.id] = signature
        return signature
    }

    private static func signature(for image: CGImage, gridSize: Int) -> [Float]? {
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * gridSize
        var pixelData = [UInt8](repeating: 0, count: bytesPerRow * gridSize)

        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        guard let context = CGContext(
            data: &pixelData,
            width: gridSize,
            height: gridSize,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        context.interpolationQuality = .medium
        context.draw(image, in: CGRect(x: 0, y: 0, width: gridSize, height: gridSize))

        var signature: [Float] = []
        signature.reserveCapacity(gridSize * gridSize * 3)
        for pixelIndex in 0..<(gridSize * gridSize) {
            let offset = pixelIndex * bytesPerPixel
            signature.append(Float(pixelData[offset]) / 255)
            signature.append(Float(pixelData[offset + 1]) / 255)
            signature.append(Float(pixelData[offset + 2]) / 255)
        }
        return signature
    }

    private static func squaredDistance(_ lhs: [Float], _ rhs: [Float]) -> Float {
        guard lhs.count == rhs.count else { return .greatestFiniteMagnitude }
        var total: Float = 0
        for index in 0..<lhs.count {
            let diff = lhs[index] - rhs[index]
            total += diff * diff
        }
        return total
    }
}
