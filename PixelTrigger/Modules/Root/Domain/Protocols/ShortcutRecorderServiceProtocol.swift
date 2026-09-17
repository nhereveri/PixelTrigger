protocol ShortcutRecorderServiceProtocol {
    func beginRecording(onCaptured: @escaping (KeyCombo) -> Void)
    func cancelRecording()
}
