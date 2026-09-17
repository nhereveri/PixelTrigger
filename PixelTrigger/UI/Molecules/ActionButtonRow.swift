import SwiftUI

struct ActionButtonRow: View {
    let quitButtonTitle: String
    let onQuitTapped: () -> Void

    var body: some View {
        HStack {
            Spacer()
            SecondaryButton(title: quitButtonTitle, action: onQuitTapped)
        }
    }
}

#Preview {
    ActionButtonRow(
        quitButtonTitle: "Quit",
        onQuitTapped: {}
    )
    .padding()
}
