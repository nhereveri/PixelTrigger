import CoreGraphics
import Foundation

struct RootState {
    // The start/stop global shortcut — real, replayable data (keyCode + modifierFlags), not just a
    // display label, since `RootViewModel.setActive(_:)` wires this to a real
    // `GlobalShortcutServiceProtocol` listener. See `KeyCombo`'s header comment for why this
    // replaced the old `String`-only `shortcutDisplayName`.
    var shortcut: KeyCombo = .commandD
    var isRecordingShortcut: Bool = false
    // Constrained to `repeatIntervalRange` (100ms...1200ms) — see the "Repeat every" slider.
    var repeatIntervalMilliseconds: Int = 120
    // The master switch: must be on for the start/stop shortcut to even be listened for at all (see
    // `RootViewModel.setActive(_:)`). Turning this off always force-stops the key-emitting engine
    // too, regardless of `isAutoClicking`'s state. Never persisted, always starts `false` on launch
    // (see the "never auto-start" safety rule in AGENTS.md §4.3).
    var isActive: Bool = false
    // Whether the key-emitting engine (`AutoClickEngineServiceProtocol`) is currently running.
    // Distinct from `isActive`: `isActive` only gates whether the start/stop shortcut is being
    // listened for; this is the thing that shortcut actually toggles once `isActive` is on (see
    // `RootViewModel.setActive(_:)`/`toggleAutoClicking()`). Never persisted, always starts `false`
    // on launch — same "never auto-start" rule as `isActive`.
    var isAutoClicking: Bool = false
    var captureRegion: CaptureRegion?
    var captureErrorMessage: String?
    var viewportPreviewImage: CGImage?
    var matchedIconPreviewImage: CGImage?
    var matchedIconID: String?
    // "La tecla activa": the shortcut bound to whichever captured icon currently matches the
    // viewport, if any. Defined here — set explicitly inside `RootViewModel.evaluateIconMatch(for:)`
    // (the viewport-update code path), never computed by the auto-click engine itself — so that
    // engine's independent timer loop only ever has to read this one already-decided value each
    // tick, per the explicit requirement that it "simplemente ejecuta la combinación cargada en
    // memoria por el paso previo." Never persisted, recomputed on every viewport frame.
    var activeKeyCombo: KeyCombo?
    var capturedIcons: [CapturedIcon] = []
    var recordingIconID: String?
    // Minimum similarity `IconMatchResult.similarity` must clear for a candidate to be accepted as
    // the Matched Icon — see `RootViewModel.evaluateIconMatch(for:)`. Constrained to
    // `matchThresholdRange` (50%...99%), not the full `0...1` a raw similarity score could take —
    // below 50% a match is arguably not "close" at all, and 100% would demand pixel-perfect
    // equality, which real captures (compression, minor lighting/scaling noise) will essentially
    // never hit. Untested default; raise it if obviously-wrong matches keep appearing, lower it if
    // the Matched Icon box goes empty too often for genuinely-close captures.
    var matchThreshold: Double = 0.5

    // Single source of truth for the allowed range, shared by the UI (`MatchThresholdField`'s
    // `Slider`) and by `RootViewModel.updateMatchThreshold(_:)`/`applyingSavedSettings(to:from:)`'s
    // clamping, so the bound can never be set (via the slider, persisted data, or any future call
    // site) to a value the slider itself couldn't produce.
    static let matchThresholdRange: ClosedRange<Double> = 0.5...0.99

    // Same pattern as `matchThresholdRange`, for the "Repeat every" slider (`MillisecondsField`) —
    // shared by the UI and by `RootViewModel.updateRepeatInterval(milliseconds:)`/
    // `applyingSavedSettings(to:from:)`'s clamping.
    static let repeatIntervalRange: ClosedRange<Int> = 100...1200
}
