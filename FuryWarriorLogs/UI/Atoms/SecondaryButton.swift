import SwiftUI

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.bordered)
    }
}

#Preview {
    SecondaryButton(title: "Change...", action: {})
        .padding()
}
