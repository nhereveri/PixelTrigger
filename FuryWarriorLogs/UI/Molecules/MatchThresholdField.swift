import SwiftUI

// Lets the user tune how strict icon matching is. Backed by `RootState.matchThreshold`, compared
// against `IconMatchResult.similarity` in `RootViewModel.evaluateIconMatch(for:)` — raising it
// makes the Matched Icon box go empty more readily (fewer, more confident matches), lowering it
// makes it more willing to show an imperfect match. The `Slider` range is `RootState
// .matchThresholdRange` (50%...99%), not `0...1` — this is the only place the value can be set
// from, so constraining the range here is what actually enforces the 50%-99% limit end to end.
struct MatchThresholdField: View {
    let label: String
    @Binding var threshold: Double

    var body: some View {
        HStack {
            Text(label)
                .frame(width: SliderRowLayout.labelWidth, alignment: .leading)
            Slider(value: $threshold, in: RootState.matchThresholdRange)
            Text(percentageText)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: SliderRowLayout.valueWidth, alignment: .trailing)
        }
    }

    private var percentageText: String {
        "\(Int((threshold * 100).rounded()))%"
    }
}

#Preview {
    MatchThresholdField(label: "Match threshold:", threshold: .constant(0.5))
        .padding()
}
