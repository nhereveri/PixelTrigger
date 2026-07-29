import CoreGraphics

// A user-captured reference icon: a still frame grabbed from the live viewport the moment the "+"
// tile in the icon gallery was tapped, plus whatever keyboard shortcut has since been bound to it.
// This replaces the earlier bundled-`Assets.xcassets`-icon approach entirely for matching purposes
// (see AGENTS.md §4.4) — captured icons come from the exact same capture pipeline as the live
// viewport, so they share the same composition (including whatever decorative arrow/frame the
// in-game UI draws around the ability icon), which is what makes comparing them directly against
// live frames actually work.
//
// `image` is only ever held in memory (`RootState`, not `Codable`) — the persisted counterpart is
// `CapturedIconRecord`, converted via `IconImageCodec` at the persistence boundary.
struct CapturedIcon: Identifiable {
    let id: String
    var image: CGImage
    // Real, replayable shortcut data (keyCode + modifierFlags), not just a display label — see
    // `KeyCombo`'s header comment. `nil` means unbound.
    var keyBinding: KeyCombo?
}
