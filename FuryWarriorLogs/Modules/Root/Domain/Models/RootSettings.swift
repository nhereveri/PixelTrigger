import Foundation

// The persisted subset of RootState — deliberately smaller than RootState itself. Excluded on
// purpose: `isActive` (must always start `false` on launch, see §4.3's safety rule in AGENTS.md),
// `isRecordingShortcut`/`recordingIconID` (transient UI state), `viewportPreviewImage`/
// `matchedIconPreviewImage`/`matchedIconID`/`captureErrorMessage` (not Codable / recomputed at
// runtime). `capturedIcons` mirrors `RootState.capturedIcons`, but with each `CGImage` swapped for
// its PNG-encoded `Data` (`CapturedIconRecord`) since `CGImage` itself isn't `Codable` — see
// `IconImageCodec` for the conversion, done only at this persistence boundary.
struct RootSettings: Codable, Equatable {
    var shortcut: KeyCombo
    var repeatIntervalMilliseconds: Int
    var capturedIcons: [CapturedIconRecord]
    var captureRegion: CaptureRegion?
    var matchThreshold: Double

    private enum CodingKeys: String, CodingKey {
        case shortcut, repeatIntervalMilliseconds, capturedIcons, captureRegion, matchThreshold
    }

    init(
        shortcut: KeyCombo,
        repeatIntervalMilliseconds: Int,
        capturedIcons: [CapturedIconRecord],
        captureRegion: CaptureRegion?,
        matchThreshold: Double
    ) {
        self.shortcut = shortcut
        self.repeatIntervalMilliseconds = repeatIntervalMilliseconds
        self.capturedIcons = capturedIcons
        self.captureRegion = captureRegion
        self.matchThreshold = matchThreshold
    }

    // Custom decoding so settings saved by an older build of this app (before `matchThreshold`
    // existed, before the now-removed `iconDirectoryPath`, or before `shortcutDisplayName` was
    // replaced by `shortcut`) still load instead of the whole blob failing to decode and silently
    // reverting every field to defaults — `Codable`'s synthesized initializer would throw on a
    // missing non-optional key, which `loadSettings()`'s `try?` would swallow into a hard, silent
    // settings loss. `matchThreshold` defaults to `0.5` (mirrors `RootState.matchThreshold`'s
    // default) when absent from older saved data; any other no-longer-declared key already still in
    // old JSON (`iconDirectoryPath`, `shortcutDisplayName`) is simply ignored.
    //
    // `shortcut` is a genuinely *breaking* format change, not just a rename: old data stored only a
    // display string ("⌘D"), with no keyCode/modifierFlags to recover, so there is no way to migrate
    // an old shortcut forward regardless of effort — it defaults to `.commandD` when absent, the
    // same one-time reset this control has always shown by default. (`CapturedIconRecord`'s own
    // `keyBinding` has the equivalent problem and the equivalent fix, at that narrower scope, in its
    // own custom decoder — see its file for why per-icon bindings drop instead of failing the whole
    // array.)
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        shortcut = try container.decodeIfPresent(KeyCombo.self, forKey: .shortcut) ?? .commandD
        repeatIntervalMilliseconds = try container.decode(Int.self, forKey: .repeatIntervalMilliseconds)
        capturedIcons = try container.decodeIfPresent([CapturedIconRecord].self, forKey: .capturedIcons) ?? []
        captureRegion = try container.decodeIfPresent(CaptureRegion.self, forKey: .captureRegion)
        matchThreshold = try container.decodeIfPresent(Double.self, forKey: .matchThreshold) ?? 0.5
    }
}
