protocol AutoClickEngineServiceProtocol {
    var isRunning: Bool { get }
    func start(intervalMilliseconds: Int, activeKeyComboProvider: @escaping @MainActor () -> KeyCombo?)
    func stop()
}
