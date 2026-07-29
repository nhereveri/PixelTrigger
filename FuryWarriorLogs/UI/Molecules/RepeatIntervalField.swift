import SwiftUI

struct RepeatIntervalField: View {
    let label: String
    let unit: String
    @Binding var milliseconds: Int
    var focus: FocusState<Bool>.Binding

    var body: some View {
        HStack {
            Text(label)
                .frame(width: SliderRowLayout.labelWidth, alignment: .leading)
            MillisecondsField(value: $milliseconds, focus: focus)
            Text(valueText)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: SliderRowLayout.valueWidth, alignment: .trailing)
        }
    }

    private var valueText: String {
        "\(milliseconds) \(unit)"
    }
}

#Preview {
    RepeatIntervalFieldPreviewContainer()
}

private struct RepeatIntervalFieldPreviewContainer: View {
    @State private var milliseconds = 120
    @FocusState private var isFocused: Bool

    var body: some View {
        RepeatIntervalField(label: "Repeat every:", unit: "millisecond(s)", milliseconds: $milliseconds, focus: $isFocused)
            .padding()
    }
}
