import SwiftUI

struct ActiveToggleRow: View {
    let label: String
    @Binding var isActive: Bool

    var body: some View {
        HStack {
            Text(label)
                .fontWeight(.semibold)
            Spacer()
            ActiveToggleSwitch(isOn: $isActive)
        }
    }
}

#Preview {
    ActiveToggleRow(label: "Active:", isActive: .constant(false))
        .padding()
}
