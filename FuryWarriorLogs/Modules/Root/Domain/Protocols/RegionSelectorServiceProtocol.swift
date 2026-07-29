protocol RegionSelectorServiceProtocol {
    func beginSelection(onSelected: @escaping (CaptureRegion) -> Void, onCancelled: @escaping () -> Void)
}
