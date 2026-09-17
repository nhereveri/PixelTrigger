import SwiftUI

struct MillisecondsField: View {
    @Binding var value: Int
    var focus: FocusState<Bool>.Binding

    private var doubleValue: Binding<Double> {
        Binding(
            get: { Double(value) },
            set: { newValue in value = Int((newValue / 10).rounded() * 10) }
        )
    }

    var body: some View {
        Slider(
            value: doubleValue,
            in: Double(RootState.repeatIntervalRange.lowerBound)...Double(RootState.repeatIntervalRange.upperBound)
        )
        .focused(focus)
    }
}

#Preview {
    MillisecondsFieldPreviewContainer()
}

private struct MillisecondsFieldPreviewContainer: View {
    @State private var value = 120
    @FocusState private var isFocused: Bool

    var body: some View {
        MillisecondsField(value: $value, focus: $isFocused)
            .padding()
    }
}
