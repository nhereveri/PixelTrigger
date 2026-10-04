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
        let flags = CGEventFlags(rawValue: UInt64(combo.modifierFlags)).union(heldLeftModifierFlags())

        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: combo.keyCode, keyDown: true) else { return }
        keyDown.flags = flags
        keyDown.post(tap: .cghidEventTap)

        guard let keyUp = CGEvent(keyboardEventSource: source, virtualKey: combo.keyCode, keyDown: false) else { return }
        keyUp.flags = flags
        keyUp.post(tap: .cghidEventTap)
    }

    private nonisolated static let leftShiftKeyCode: CGKeyCode = 0x38
    private nonisolated static let leftControlKeyCode: CGKeyCode = 0x3B
    private nonisolated static let leftOptionKeyCode: CGKeyCode = 0x3A

    private nonisolated static let deviceLeftControlMask: UInt64 = 0x0000_0001
    private nonisolated static let deviceLeftShiftMask: UInt64 = 0x0000_0002
    private nonisolated static let deviceLeftOptionMask: UInt64 = 0x0000_0020

    private nonisolated static func heldLeftModifierFlags() -> CGEventFlags {
        var flags: CGEventFlags = []
        if CGEventSource.keyState(.hidSystemState, key: leftShiftKeyCode) {
            flags.insert(.maskShift)
            flags.insert(CGEventFlags(rawValue: deviceLeftShiftMask))
        }
        if CGEventSource.keyState(.hidSystemState, key: leftControlKeyCode) {
            flags.insert(.maskControl)
            flags.insert(CGEventFlags(rawValue: deviceLeftControlMask))
        }
        if CGEventSource.keyState(.hidSystemState, key: leftOptionKeyCode) {
            flags.insert(.maskAlternate)
            flags.insert(CGEventFlags(rawValue: deviceLeftOptionMask))
        }
        return flags
    }
}
