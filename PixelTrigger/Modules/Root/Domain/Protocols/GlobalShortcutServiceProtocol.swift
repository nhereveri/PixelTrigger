protocol GlobalShortcutServiceProtocol {
    func startListening(for shortcut: KeyCombo, onTriggered: @escaping @MainActor () -> Void)
    func stopListening()
}
