import AppKit

// Real global-hotkey listening for the start/stop shortcut — replaces `NoOpGlobalShortcutService`
// now that `RootViewModel` actually needs the shortcut to toggle the auto-click engine (see
// AGENTS.md §4.6 and `RootViewModel.setActive(_:)`).
//
// Installs BOTH a local and a global `NSEvent` monitor at once: `addLocalMonitorForEvents` only
// fires while this app is key/frontmost, `addGlobalMonitorForEvents` only fires while it is NOT —
// together they cover "the shortcut works no matter which app is focused", which is the entire
// point of a start/stop hotkey for a background auto-clicker the user will be tabbed away from
// (into the game) while it runs.
//
// IMPORTANT, documented rather than worked around (see AGENTS.md §4.6): `addGlobalMonitorForEvents`
// silently never invokes its handler unless this app has been granted Accessibility permission
// (System Settings → Privacy & Security → Accessibility) — registering the monitor always
// "succeeds" either way, so there is no error here to surface to the user. No in-app
// permission-request UI is built for this yet, the same scope decision already made for Screen
// Recording permission earlier in this project (documented as a requirement, not proactively
// requested from within the app).
//
// This module defaults every type to `@MainActor` (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`).
// AppKit's `NSEvent` monitor callback closures are plain, not `@MainActor`-typed by Apple, and both
// kinds of monitor are documented to invoke their handler on the main run loop in practice — but
// rather than lean on that undocumented-to-the-compiler guarantee, `onTriggered` (typed
// `@MainActor` in `GlobalShortcutServiceProtocol`) is only ever invoked via `Task { @MainActor in
// ... }`, which hops correctly regardless of what isolation the monitor callback itself happens to
// run under. `matches(_:_:)` is `nonisolated`, so it can be called directly from that ambient
// callback context without needing a hop just to compare two plain value types.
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
