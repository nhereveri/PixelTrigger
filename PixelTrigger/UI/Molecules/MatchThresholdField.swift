import SwiftUI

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
