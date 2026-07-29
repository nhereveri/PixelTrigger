import CoreGraphics

// Real synthesized-keypress engine — replaces `NoOpAutoClickEngineService`. Runs an independent,
// cancellable timer loop (mirrors `ScreenCaptureKitStreamService`'s polling-loop pattern) that does
// exactly one thing per tick: read whatever `KeyCombo` is "loaded in memory" right now, via
// `activeKeyComboProvider`, and synthesize a keyDown+keyUp for it. It never looks at matched icons,
// `capturedIcons`, or any other app state directly — that separation is deliberate, per the
// explicit requirement that this thread only executes what a *different* thread (the viewport-
// update path, see `RootViewModel.evaluateIconMatch(for:)`) already decided and stored.
//
// This module defaults every type to `@MainActor` (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`).
// `run(...)` below is `nonisolated static`, same reasoning as `ScreenCaptureKitStreamService
// .poll(...)`: this loop's `Task.sleep`s shouldn't compete with the UI on the MainActor's serial
// executor. `activeKeyComboProvider` is typed `@MainActor` in `AutoClickEngineServiceProtocol`, so
// reading it here goes through `await`, which is the only point this loop touches the MainActor.
final class CGEventAutoClickEngineService: AutoClickEngineServiceProtocol {
    private var task: Task<Void, Never>?

    var isRunning: Bool { task != nil }

    func start(intervalMilliseconds: Int, activeKeyComboProvider: @escaping @MainActor () -> KeyCombo?) {
        stop()
        task = Task {
            await Self.run(intervalMilliseconds: intervalMilliseconds, activeKeyComboProvider: activeKeyComboProvider)
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    private nonisolated static func run(
        intervalMilliseconds: Int,
        activeKeyComboProvider: @escaping @MainActor () -> KeyCombo?
    ) async {
        while !Task.isCancelled {
            if let combo = await activeKeyComboProvider() {
                post(combo)
            }
            try? await Task.sleep(for: .milliseconds(intervalMilliseconds))
        }
    }

    // Synthesizes one full press: a keyDown immediately followed by a keyUp, both carrying the
    // combo's modifier flags. IMPORTANT, documented rather than worked around (mirrors the
    // Accessibility-permission note on `NSEventGlobalShortcutService`): `CGEvent.post(tap:)` is
    // silently dropped by the system unless this app is trusted for Accessibility — same
    // permission, no separate prompt/check built here.
    private nonisolated static func post(_ combo: KeyCombo) {
        let source = CGEventSource(stateID: .hidSystemState)
        let flags = CGEventFlags(rawValue: UInt64(combo.modifierFlags))

        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: combo.keyCode, keyDown: true) else { return }
        keyDown.flags = flags
        keyDown.post(tap: .cghidEventTap)

        guard let keyUp = CGEvent(keyboardEventSource: source, virtualKey: combo.keyCode, keyDown: false) else { return }
        keyUp.flags = flags
        keyUp.post(tap: .cghidEventTap)
    }
}
