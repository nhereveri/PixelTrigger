protocol AutoClickEngineServiceProtocol {
    var isRunning: Bool { get }
    // `activeKeyComboProvider` is called once per tick, *not* captured once at `start(...)` time —
    // the engine only ever executes "whatever combo is currently loaded in memory" (see
    // `RootViewModel.evaluateIconMatch(for:)`, which is what actually updates that combo, on its own
    // independent viewport-driven cadence). This closure is the engine's only way to read it; the
    // engine itself never looks at matched icons, capturedIcons, or anything else app-state-related.
    func start(intervalMilliseconds: Int, activeKeyComboProvider: @escaping @MainActor () -> KeyCombo?)
    func stop()
}
