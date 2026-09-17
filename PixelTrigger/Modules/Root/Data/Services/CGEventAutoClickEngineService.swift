import CoreGraphics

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
