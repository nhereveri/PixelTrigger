import CoreGraphics

// Shared column widths for `RepeatIntervalField` and `MatchThresholdField` — both are a
// `label / Slider / trailing value` row inside `MainControlsPanel`, and without a shared fixed
// width for the leading label and trailing value columns, an `HStack` sizes each `Text` to its own
// content ("Repeat every:" vs. "Match threshold:", "620 millisecond(s)" vs. "50%"), which pushes
// the two `Slider`s to different horizontal extents and makes them visually misaligned even though
// they're stacked directly on top of each other. Fixing both columns to the same width here — used
// by both rows — is what actually makes the sliders start and end at identical x-positions.
//
// Untested: these are estimated to comfortably fit the longest label ("Match threshold:") and the
// longest value text ("1200 millisecond(s)") at the system font, not measured against a running
// app (no compiler/simulator available in this sandbox) — widen either constant first if either
// column's text is seen clipping.
enum SliderRowLayout {
    static let labelWidth: CGFloat = 140
    static let valueWidth: CGFloat = 130
}
