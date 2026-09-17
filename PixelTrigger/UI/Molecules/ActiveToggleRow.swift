import SwiftUI

struct ActiveToggleRow: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(label)
                .fontWeight(.semibold)
            Spacer()
            ActiveToggleSwitch(isOn: $isOn)
        }
    }
}

#Preview {
    ActiveToggleRow(label: "Active:", isOn: .constant(false))
        .padding()
}
