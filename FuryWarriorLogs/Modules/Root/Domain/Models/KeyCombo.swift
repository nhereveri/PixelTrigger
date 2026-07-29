import Foundation

// A keyboard shortcut captured as real, replayable data — not just a formatted label. Introduced
// to replace the old `String`-only shortcut representation (`shortcutDisplayName`/`keyBinding:
// String?`), which stored *only* a display string like "⌘D" and threw away the original keyCode
// and modifier flags the moment it was formatted. That was fine while shortcuts were purely
// decorative (no real global-hotkey listening, no real key synthesis existed yet), but is useless
// for either of those once they become real: you can't match a live keydown against a display
// string, and you can't synthesize a keypress from one either. `KeyCombo` carries everything both
// directions need — `keyCode`/`modifierFlags` for matching and synthesizing, `displayString` for
// the UI badge — captured once, together, at record time (see `NSEventShortcutRecorderService`).
struct KeyCombo: Codable, Equatable {
    // Raw `NSEvent.keyCode` (a.k.a. the Carbon/HIToolbox virtual keycode) of the recorded key.
    var keyCode: UInt16
    // Raw `NSEvent.ModifierFlags` value, already masked to `.deviceIndependentFlagsMask` by whoever
    // captured it (see `NSEventShortcutRecorderService`) — kept as a plain `UInt` here rather than
    // importing AppKit into this Domain model, since `NSEvent.ModifierFlags` and `CGEventFlags`
    // share the same bit layout for the standard modifiers (control/option/shift/command), which is
    // what lets this one value round-trip cleanly between "was this combo pressed"
    // (`NSEventGlobalShortcutService`, reads `NSEvent.modifierFlags.rawValue`) and "synthesize this
    // combo" (`CGEventAutoClickEngineService`, writes `CGEventFlags(rawValue:)`) without this
    // Domain-layer model needing an AppKit dependency of its own.
    var modifierFlags: UInt
    // Human-readable label for the UI (e.g. "⌘D", "⇧B") — formatted once at capture time by
    // `NSEventShortcutRecorderService`, stored alongside the raw values rather than recomputed from
    // them, so the exact same formatting logic that already existed for this (special-key labels,
    // modifier-symbol ordering) keeps being the single source of truth for how a combo is displayed.
    var displayString: String
}

extension KeyCombo {
    // Default for `RootState.shortcut` — kVK_ANSI_D (virtual keycode 0x02) + the Command modifier's
    // raw bit (`NSEvent.ModifierFlags.command.rawValue`, 1 << 20). Both are fixed, long-standing
    // platform constants (unrelated to keyboard layout — "ANSI_D" names the physical key position,
    // not a character), not values derived at runtime, so hardcoding them here doesn't need AppKit
    // imported into this file either. Exists purely so the app always shows *some* concrete
    // start/stop shortcut on first launch rather than an unset one, matching the "⌘D" default this
    // control has always shown even before it was wired to a real key.
    static let commandD = KeyCombo(keyCode: 2, modifierFlags: 1 << 20, displayString: "⌘D")
}
