import Foundation

// Codable, storage-facing counterpart to `CapturedIcon` — `CGImage` isn't `Codable`, so this
// carries a PNG-encoded `Data` blob instead (`Data` itself encodes as base64 inside the JSON blob
// `UserDefaultsSettingsPersistenceService` already stores under one `UserDefaults` key). Only used
// inside `RootSettings`; converted to/from `CapturedIcon` via `IconImageCodec` in
// `RootViewModel.persistSettings()` / `applyingSavedSettings(to:from:)`.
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

    // Custom decoding because `keyBinding` changed *type*, not just gained a default: older builds
    // stored it as a display-string `String` (e.g. "⇧B"), which carried no keyCode/modifierFlags —
    // genuinely unrecoverable, not a merely-missing-key situation `decodeIfPresent` alone would
    // handle. `try?` around the whole decode collapses either "key absent" or "key present but the
    // wrong shape" down to `nil` (flattened automatically, not double-optional, since Swift 5) —
    // the icon's `id`/`imageData` still decode normally, so the captured icon image itself survives
    // an upgrade from an older build; only its now-unrecoverable binding is dropped, and can simply
    // be re-recorded.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        imageData = try container.decode(Data.self, forKey: .imageData)
        keyBinding = try? container.decodeIfPresent(KeyCombo.self, forKey: .keyBinding)
    }
}
