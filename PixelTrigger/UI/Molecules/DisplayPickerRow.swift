import CoreGraphics
import SwiftUI

struct DisplayPickerRow: View {
    let label: String
    let displays: [DisplayOption]
    let selectedDisplayID: CGDirectDisplayID?
    let hasRegion: Bool
    let noRegionPlaceholder: String
    let unknownDisplayLabel: String
    let refreshLabel: String
    let isEnabled: Bool
    let onSelect: (CGDirectDisplayID) -> Void
    let onRefresh: () -> Void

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
            Menu {
                ForEach(displays) { display in
                    Button {
                        onSelect(display.id)
                    } label: {
                        if let previewImage = display.previewImage {
                            Label {
                                Text(display.name)
                            } icon: {
                                Image(decorative: previewImage, scale: 1)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 40, height: 25)
                            }
                        } else {
                            Text(display.name)
                        }
                    }
                }
                if !displays.isEmpty {
                    Divider()
                }
                Button(refreshLabel, action: onRefresh)
            } label: {
                Text(currentDisplayName)
                    .lineLimit(1)
            }
            .disabled(!isEnabled)
        }
    }
}

#Preview {
    DisplayPickerRow(
        label: "Display:",
        displays: [],
        selectedDisplayID: nil,
        hasRegion: true,
        noRegionPlaceholder: "Select a region first",
        unknownDisplayLabel: "Not connected — pick one",
        refreshLabel: "Refresh list",
        isEnabled: true,
        onSelect: { _ in },
        onRefresh: {}
    )
    .padding()
}
