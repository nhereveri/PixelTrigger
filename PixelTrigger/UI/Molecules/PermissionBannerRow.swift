import SwiftUI

struct PermissionBannerRow: View {
    let title: String
    let intro: String
    let steps: [String]
    let openSettingsTitle: String
    let recheckTitle: String
    let onOpenSettings: () -> Void
    let onRecheck: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                Text(title)
                    .font(.subheadline.bold())
            }
            Text(intro)
                .font(.caption)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 3) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                SecondaryButton(title: openSettingsTitle, action: onOpenSettings)
                SecondaryButton(title: recheckTitle, action: onRecheck)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.yellow.opacity(0.12)))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.yellow.opacity(0.4)))
    }
}

#Preview {
    PermissionBannerRow(
        title: "Screen Recording access needed",
        intro: "PixelTrigger captures the viewport area you select to match icons on screen.",
        steps: [
            "Click \"Open System Settings\" below.",
            "Go to Privacy & Security → Screen & System Audio Recording.",
            "Turn on the switch next to PixelTrigger.",
            "If asked, quit and reopen PixelTrigger."
        ],
        openSettingsTitle: "Open System Settings",
        recheckTitle: "Recheck",
        onOpenSettings: {},
        onRecheck: {}
    )
    .padding()
}
