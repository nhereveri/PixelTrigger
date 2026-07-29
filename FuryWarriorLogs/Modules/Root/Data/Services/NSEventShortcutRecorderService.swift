import AppKit

final class NSEventShortcutRecorderService: ShortcutRecorderServiceProtocol {
    private var monitor: Any?

    func beginRecording(onCaptured: @escaping (KeyCombo) -> Void) {
        cancelRecording()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            self.cancelRecording()
            onCaptured(Self.keyCombo(for: event))
            return nil
        }
    }

    func cancelRecording() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
    }

    // Captures the full, replayable `KeyCombo` (keyCode + modifierFlags) alongside the same
    // `displayString` this service has always formatted — the display formatting logic itself is
    // unchanged, just no longer the *only* thing kept from the event.
    private static func keyCombo(for event: NSEvent) -> KeyCombo {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        return KeyCombo(keyCode: event.keyCode, modifierFlags: flags.rawValue, displayString: displayString(for: event, flags: flags))
    }

    private static func displayString(for event: NSEvent, flags: NSEvent.ModifierFlags) -> String {
        var combo = ""
        if flags.contains(.control) { combo += "⌃" }
        if flags.contains(.option) { combo += "⌥" }
        if flags.contains(.shift) { combo += "⇧" }
        if flags.contains(.command) { combo += "⌘" }
        combo += keyLabel(for: event)
        return combo
    }

    private static func keyLabel(for event: NSEvent) -> String {
        if let label = specialKeyLabels[event.keyCode] {
            return label
        }
        if let characters = event.charactersIgnoringModifiers, !characters.isEmpty {
            return characters.uppercased()
        }
        return "Key\(event.keyCode)"
    }

    private static let specialKeyLabels: [UInt16: String] = [
        36: "↩",
        48: "⇥",
        49: "Space",
        51: "⌫",
        53: "⎋",
        123: "←",
        124: "→",
        125: "↓",
        126: "↑",
        122: "F1",
        120: "F2",
        99: "F3",
        118: "F4",
        96: "F5",
        97: "F6",
        98: "F7",
        100: "F8",
        101: "F9",
        109: "F10",
        103: "F11",
        111: "F12"
    ]
}
