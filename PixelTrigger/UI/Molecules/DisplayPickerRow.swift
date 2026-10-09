import CoreGraphics
import SwiftUI

struct DisplayPickerRow: View {
    let label: String
    let displays: [DisplayOption]
    let livePreviews: [CGDirectDisplayID: CGImage]
    let selectedDisplayID: CGDirectDisplayID?
    let hasRegion: Bool
    let noRegionPlaceholder: String
    let unknownDisplayLabel: String
    let refreshLabel: String
    let isEnabled: Bool
    let onSelect: (CGDirectDisplayID) -> Void
    let onRefresh: () -> Void
    let onPresented: () -> Void
    let onDismissed: () -> Void

    @State private var isPresented = false

    private static let previewSize = CGSize(width: 200, height: 125)

    private var currentDisplayName: String {
        guard hasRegion else { return noRegionPlaceholder }
        guard let selectedDisplayID else { return unknownDisplayLabel }
        return displays.first(where: { $0.id == selectedDisplayID })?.name ?? unknownDisplayLabel
    }

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
            Spacer()
            Button {
                isPresented = true
            } label: {
                HStack(spacing: 4) {
                    Text(currentDisplayName)
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                }
            }
            .disabled(!isEnabled)
            .popover(isPresented: $isPresented, arrowEdge: .bottom) {
                popoverContent
            }
            .onChange(of: isPresented) { _, presented in
                if presented {
                    onPresented()
                } else {
                    onDismissed()
                }
            }
        }
    }

    private var popoverContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(displays) { display in
                Button {
                    onSelect(display.id)
                    isPresented = false
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        preview(for: display)
                            .frame(width: Self.previewSize.width, height: Self.previewSize.height)
                            .background(Color.black.opacity(0.25))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(
                                        display.id == selectedDisplayID ? Color.accentColor : Color.secondary.opacity(0.4),
                                        lineWidth: display.id == selectedDisplayID ? 2 : 1
                                    )
                            )
                        Text(display.name)
                            .font(.caption)
                    }
                }
                .buttonStyle(.plain)
            }
            Divider()
            Button(refreshLabel, action: onRefresh)
        }
        .padding(12)
    }

    @ViewBuilder
    private func preview(for display: DisplayOption) -> some View {
        if let image = livePreviews[display.id] ?? display.previewImage {
            Image(decorative: image, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            ProgressView()
                .controlSize(.small)
        }
    }
}

#Preview {
    DisplayPickerRow(
        label: "Display:",
        displays: [],
        livePreviews: [:],
        selectedDisplayID: nil,
        hasRegion: true,
        noRegionPlaceholder: "Select a region first",
        unknownDisplayLabel: "Not connected — pick one",
        refreshLabel: "Refresh list",
        isEnabled: true,
        onSelect: { _ in },
        onRefresh: {},
        onPresented: {},
        onDismissed: {}
    )
    .padding()
}
