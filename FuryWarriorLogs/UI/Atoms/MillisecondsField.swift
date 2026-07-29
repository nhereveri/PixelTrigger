import SwiftUI

// A `Slider`, not a text field — replaces an earlier `TextField`-based implementation. That
// TextField had two macOS-specific bugs, both now moot for this control since it doesn't parse or
// edit text anymore (still documented in AGENTS.md's "Bugs fixed" list, since the underlying
// lessons — never use `TextField(value:format:)` on macOS, watch for unwanted initial-first-
// responder assignment — remain valid for any *future* numeric text field added to this app):
// a `.number`-formatted `TextField` could trap first responder on invalid input, and macOS could
// silently assign initial first responder to whichever key-view-eligible control came first. A
// `Slider` has no parse/validation state to get stuck in.
//
// `focus` is still an externally-owned `@FocusState` binding (declared in `RootView`, threaded
// down through `MainControlsPanel`/`RepeatIntervalField`) rather than a private `@FocusState` local
// to this Atom — that earlier requirement (never hold default focus, always lose it when anything
// else in the window is selected) was about this control's behavior, not specifically about it
// being a text field, so it carries over unchanged onto the `Slider`.
struct MillisecondsField: View {
    @Binding var value: Int
    var focus: FocusState<Bool>.Binding

    // `Slider` only works with `BinaryFloatingPoint`, so this proxies the `Int` binding through a
    // `Double`, rounding back to `Int` on every write. `step: 10` below already keeps the raw
    // `Double` on exact multiples of 10 while dragging, so the `.rounded()` here is only a
    // belt-and-suspenders guard against floating-point drift, not the thing enforcing the step.
    private var doubleValue: Binding<Double> {
        Binding(
            get: { Double(value) },
            set: { value = Int($0.rounded()) }
        )
    }

    var body: some View {
        Slider(
            value: doubleValue,
            in: Double(RootState.repeatIntervalRange.lowerBound)...Double(RootState.repeatIntervalRange.upperBound),
            step: 10
        )
        .focused(focus)
    }
}

#Preview {
    MillisecondsFieldPreviewContainer()
}

// @FocusState can only live inside a View struct, so the preview needs this tiny wrapper to hand
// MillisecondsField a real `FocusState<Bool>.Binding` — `.constant`-style bindings don't exist for
// FocusState the way they do for `@State`/`@Binding`.
private struct MillisecondsFieldPreviewContainer: View {
    @State private var value = 120
    @FocusState private var isFocused: Bool

    var body: some View {
        MillisecondsField(value: $value, focus: $isFocused)
            .padding()
    }
}
