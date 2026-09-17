import Foundation

struct AutoClickBlockRecord: Codable, Equatable {
    var id: String
    var captureRegion: CaptureRegion?
    var capturedIcons: [CapturedIconRecord]
    var repeatIntervalMilliseconds: Int
    var matchThreshold: Double

    private enum CodingKeys: String, CodingKey {
        case id, captureRegion, capturedIcons, repeatIntervalMilliseconds, matchThreshold
    }

    init(
        id: String,
        captureRegion: CaptureRegion?,
        capturedIcons: [CapturedIconRecord],
        repeatIntervalMilliseconds: Int,
        matchThreshold: Double
    ) {
        self.id = id
        self.captureRegion = captureRegion
        self.capturedIcons = capturedIcons
        self.repeatIntervalMilliseconds = repeatIntervalMilliseconds
        self.matchThreshold = matchThreshold
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        captureRegion = try container.decodeIfPresent(CaptureRegion.self, forKey: .captureRegion)
        capturedIcons = try container.decodeIfPresent([CapturedIconRecord].self, forKey: .capturedIcons) ?? []
        repeatIntervalMilliseconds = try container.decodeIfPresent(Int.self, forKey: .repeatIntervalMilliseconds) ?? 120
        matchThreshold = try container.decodeIfPresent(Double.self, forKey: .matchThreshold) ?? 0.5
    }
}
