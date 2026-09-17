import CoreGraphics

final class CapturedIconMatchService: IconMatchServiceProtocol {
    private static let gridSize = 12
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
