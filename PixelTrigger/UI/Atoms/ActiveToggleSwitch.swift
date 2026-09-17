import SwiftUI

struct ActiveToggleSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle("", isOn: $isOn)
            .toggleStyle(.switch)
            .labelsHidden()
    }
}

#Preview {
    ActiveToggleSwitch(isOn: .constant(true))
        .padding()
}
