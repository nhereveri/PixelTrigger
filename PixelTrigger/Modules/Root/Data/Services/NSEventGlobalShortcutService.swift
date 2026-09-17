import AppKit

final class NSEventGlobalShortcutService: GlobalShortcutServiceProtocol {
    private var localMonitor: Any?
    private var globalMonitor: Any?

    func startListening(for shortcut: KeyCombo, onTriggered: @escaping @MainActor () -> Void) {
        stopListening()
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard Self.matches(event, shortcut) else { return event }
            Task { @MainActor in onTriggered() }
            return nil
        }
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            guard Self.matches(event, shortcut) else { return }
            Task { @MainActor in onTriggered() }
        }
    }

    func stopListening() {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        if let globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
    }

    private nonisolated static func matches(_ event: NSEvent, _ shortcut: KeyCombo) -> Bool {
        event.keyCode == shortcut.keyCode
            && event.modifierFlags.intersection(.deviceIndependentFlagsMask).rawValue == shortcut.modifierFlags
    }
}
