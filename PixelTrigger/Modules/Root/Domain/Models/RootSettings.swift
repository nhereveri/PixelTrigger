import Foundation

struct RootSettings: Codable, Equatable {
    var shortcut: KeyCombo
    var blocks: [AutoClickBlockRecord]

    private enum CodingKeys: String, CodingKey {
        case shortcut, blocks
        case repeatIntervalMilliseconds, capturedIcons, captureRegion, matchThreshold
    }

    init(shortcut: KeyCombo, blocks: [AutoClickBlockRecord]) {
        self.shortcut = shortcut
        self.blocks = blocks
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        shortcut = try container.decodeIfPresent(KeyCombo.self, forKey: .shortcut) ?? .commandD
        if let decodedBlocks = try container.decodeIfPresent([AutoClickBlockRecord].self, forKey: .blocks) {
            blocks = decodedBlocks
        } else {
            let repeatIntervalMilliseconds = try container.decodeIfPresent(Int.self, forKey: .repeatIntervalMilliseconds)
            let capturedIcons = try container.decodeIfPresent([CapturedIconRecord].self, forKey: .capturedIcons)
            let captureRegion = try container.decodeIfPresent(CaptureRegion.self, forKey: .captureRegion)
            let matchThreshold = try container.decodeIfPresent(Double.self, forKey: .matchThreshold)
            if repeatIntervalMilliseconds != nil || capturedIcons != nil || captureRegion != nil || matchThreshold != nil {
                blocks = [
                    AutoClickBlockRecord(
                        id: UUID().uuidString,
                        captureRegion: captureRegion,
                        capturedIcons: capturedIcons ?? [],
                        repeatIntervalMilliseconds: repeatIntervalMilliseconds ?? 120,
                        matchThreshold: matchThreshold ?? 0.5
                    )
                ]
            } else {
                blocks = []
            }
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(shortcut, forKey: .shortcut)
        try container.encode(blocks, forKey: .blocks)
    }
}
