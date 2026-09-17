import Foundation

struct CapturedIconRecord: Codable, Equatable {
    var id: String
    var imageData: Data
    var keyBinding: KeyCombo?

    private enum CodingKeys: String, CodingKey {
        case id, imageData, keyBinding
    }

    init(id: String, imageData: Data, keyBinding: KeyCombo?) {
        self.id = id
        self.imageData = imageData
        self.keyBinding = keyBinding
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        imageData = try container.decode(Data.self, forKey: .imageData)
        keyBinding = try? container.decodeIfPresent(KeyCombo.self, forKey: .keyBinding)
    }
}
