import Combine
import CoreGraphics
import Foundation

@MainActor
final class RootViewModel: ObservableObject {
    @Published var state: RootState

    private let shortcutRecorderService: ShortcutRecorderServiceProtocol
    private let globalShortcutService: GlobalShortcutServiceProtocol
    private let applicationLifecycleService: ApplicationLifecycleServiceProtocol
    private let regionSelectorService: RegionSelectorServiceProtocol
    private let settingsPersistenceService: SettingsPersistenceServiceProtocol
    private let iconMatchService: IconMatchServiceProtocol
    private let configFileService: ConfigFileServiceProtocol
    private let displayPickerService: DisplayPickerServiceProtocol
    private let displayPreviewStreamService: DisplayPreviewStreamServiceProtocol
    private let permissionsService: PermissionsServiceProtocol

    private let screenCaptureStreamServiceFactory: () -> ScreenCaptureStreamServiceProtocol
    private let autoClickEngineServiceFactory: () -> AutoClickEngineServiceProtocol
    private var streamServicesByBlockID: [String: ScreenCaptureStreamServiceProtocol] = [:]
    private var autoClickEnginesByBlockID: [String: AutoClickEngineServiceProtocol] = [:]
    private var latestFramesByBlockID: [String: CGImage] = [:]
    private var lastPreviewPublishByBlockID: [String: ContinuousClock.Instant] = [:]
    private var pendingPreviewFlushByBlockID: [String: Task<Void, Never>] = [:]

    private static let previewPublishInterval: Duration = .milliseconds(100)
    private static let minimumFrameIntervalMilliseconds = 33

    init(
        state: RootState = RootState(),
        shortcutRecorderService: ShortcutRecorderServiceProtocol = NSEventShortcutRecorderService(),
        globalShortcutService: GlobalShortcutServiceProtocol = NSEventGlobalShortcutService(),
        screenCaptureStreamServiceFactory: @escaping () -> ScreenCaptureStreamServiceProtocol = { ScreenCaptureKitStreamService() },
        autoClickEngineServiceFactory: @escaping () -> AutoClickEngineServiceProtocol = { CGEventAutoClickEngineService() },
        applicationLifecycleService: ApplicationLifecycleServiceProtocol = NSApplicationLifecycleService(),
        regionSelectorService: RegionSelectorServiceProtocol = ScreenRegionSelectorService(),
        settingsPersistenceService: SettingsPersistenceServiceProtocol = UserDefaultsSettingsPersistenceService(),
        iconMatchService: IconMatchServiceProtocol = CapturedIconMatchService(),
        configFileService: ConfigFileServiceProtocol = NSPanelConfigFileService(),
        displayPickerService: DisplayPickerServiceProtocol = SCKitDisplayPickerService(),
        displayPreviewStreamService: DisplayPreviewStreamServiceProtocol = SCKitDisplayPreviewStreamService(),
        permissionsService: PermissionsServiceProtocol = SystemPermissionsService()
    ) {
        self.state = Self.applyingSavedSettings(to: state, from: settingsPersistenceService)
        self.shortcutRecorderService = shortcutRecorderService
        self.globalShortcutService = globalShortcutService
        self.screenCaptureStreamServiceFactory = screenCaptureStreamServiceFactory
        self.autoClickEngineServiceFactory = autoClickEngineServiceFactory
        self.applicationLifecycleService = applicationLifecycleService
        self.regionSelectorService = regionSelectorService
        self.settingsPersistenceService = settingsPersistenceService
        self.iconMatchService = iconMatchService
        self.configFileService = configFileService
        self.displayPickerService = displayPickerService
        self.displayPreviewStreamService = displayPreviewStreamService
        self.permissionsService = permissionsService

        refreshPermissionStatus()
        for block in self.state.blocks {
            if let region = block.captureRegion {
                startViewportStreaming(for: block.id, region: region)
            }
        }
        if self.state.isScreenRecordingAuthorized {
            refreshAvailableDisplays(includingPreviews: false)
        }
    }

    private static func applyingSavedSettings(
        to state: RootState,
        from service: SettingsPersistenceServiceProtocol
    ) -> RootState {
        guard let saved = service.loadSettings() else { return state }
        var updated = state
        updated.shortcut = saved.shortcut
        if !saved.blocks.isEmpty {
            updated.blocks = Self.blocks(from: saved.blocks)
        }
        return updated
    }

    private static func blocks(from records: [AutoClickBlockRecord]) -> [AutoClickBlock] {
        records.map { record in
            var block = AutoClickBlock(id: record.id)
            block.captureRegion = record.captureRegion
            block.capturedIcons = record.capturedIcons.compactMap { iconRecord in
                guard let image = IconImageCodec.decode(iconRecord.imageData) else { return nil }
                return CapturedIcon(id: iconRecord.id, image: image, keyBinding: iconRecord.keyBinding)
            }
            block.repeatIntervalMilliseconds = Self.clamped(record.repeatIntervalMilliseconds, to: RootState.repeatIntervalRange)
            block.matchThreshold = Self.clamped(record.matchThreshold, to: RootState.matchThresholdRange)
            return block
        }
    }

    private static func clamped<Value: Comparable>(_ value: Value, to range: ClosedRange<Value>) -> Value {
        min(max(value, range.lowerBound), range.upperBound)
    }

    private func currentSettings() -> RootSettings {
        RootSettings(
            shortcut: state.shortcut,
            blocks: state.blocks.map { block in
                AutoClickBlockRecord(
                    id: block.id,
                    captureRegion: block.captureRegion,
                    capturedIcons: block.capturedIcons.compactMap { icon in
                        guard let imageData = IconImageCodec.encode(icon.image) else { return nil }
                        return CapturedIconRecord(id: icon.id, imageData: imageData, keyBinding: icon.keyBinding)
                    },
                    repeatIntervalMilliseconds: block.repeatIntervalMilliseconds,
                    matchThreshold: block.matchThreshold
                )
            }
        )
    }

    private func persistSettings() {
        settingsPersistenceService.saveSettings(currentSettings())
    }

    private func streamService(for blockID: String) -> ScreenCaptureStreamServiceProtocol {
        if let existing = streamServicesByBlockID[blockID] { return existing }
        let created = screenCaptureStreamServiceFactory()
        streamServicesByBlockID[blockID] = created
        return created
    }

    private func autoClickEngine(for blockID: String) -> AutoClickEngineServiceProtocol {
        if let existing = autoClickEnginesByBlockID[blockID] { return existing }
        let created = autoClickEngineServiceFactory()
        autoClickEnginesByBlockID[blockID] = created
        return created
    }

    func viewportPlaceholderText(for block: AutoClickBlock) -> String {
        if let message = block.captureErrorMessage {
            return message
        }
        guard let region = block.captureRegion else {
            return RootConstants.selectRegionPlaceholder
        }
        let side = Int(region.side.rounded())
        let x = Int(region.originX.rounded())
        let y = Int(region.originY.rounded())
        let size = String(format: RootConstants.regionSizeFormat, side, side)
        let position = String(format: RootConstants.regionPositionFormat, x, y)
        return "\(size)\n\(position)"
    }

    func blockSummaryText(for block: AutoClickBlock) -> String {
        let thresholdPercentage = Int((block.matchThreshold * 100).rounded())
        return String(format: RootConstants.blockSummaryFormat, block.repeatIntervalMilliseconds, thresholdPercentage)
    }

    func beginRegionSelection(for blockID: String) {
        guard !state.isActive else { return }
        refreshPermissionStatus()
        regionSelectorService.beginSelection(
            onSelected: { [weak self] region in
                guard let self, let index = self.state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
                self.state.blocks[index].captureRegion = region
                self.state.blocks[index].captureErrorMessage = nil
                self.clearPreview(at: index, blockID: blockID)
                self.persistSettings()
                self.startViewportStreaming(for: blockID, region: region)
            },
            onCancelled: {}
        )
    }

    private static func frameIntervalMilliseconds(forRepeatInterval repeatInterval: Int) -> Int {
        max(repeatInterval / 2, minimumFrameIntervalMilliseconds)
    }

    private func clearPreview(at index: Int, blockID: String) {
        pendingPreviewFlushByBlockID[blockID]?.cancel()
        pendingPreviewFlushByBlockID.removeValue(forKey: blockID)
        latestFramesByBlockID.removeValue(forKey: blockID)
        lastPreviewPublishByBlockID.removeValue(forKey: blockID)
        state.blocks[index].viewportPreviewImage = nil
    }

    private func publishPreviewIfDue(_ image: CGImage, at index: Int, blockID: String) {
        let now = ContinuousClock.now
        if state.blocks[index].viewportPreviewImage == nil
            || lastPreviewPublishByBlockID[blockID].map({ now - $0 >= Self.previewPublishInterval }) ?? true {
            pendingPreviewFlushByBlockID[blockID]?.cancel()
            pendingPreviewFlushByBlockID.removeValue(forKey: blockID)
            lastPreviewPublishByBlockID[blockID] = now
            state.blocks[index].viewportPreviewImage = image
            return
        }
        guard pendingPreviewFlushByBlockID[blockID] == nil else { return }
        pendingPreviewFlushByBlockID[blockID] = Task { [weak self] in
            try? await Task.sleep(for: Self.previewPublishInterval)
            guard let self, !Task.isCancelled else { return }
            self.pendingPreviewFlushByBlockID.removeValue(forKey: blockID)
            guard let latest = self.latestFramesByBlockID[blockID],
                  let currentIndex = self.state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
            self.lastPreviewPublishByBlockID[blockID] = ContinuousClock.now
            self.state.blocks[currentIndex].viewportPreviewImage = latest
        }
    }

    private func startViewportStreaming(for blockID: String, region: CaptureRegion) {
        let repeatInterval = state.blocks.first(where: { $0.id == blockID })?.repeatIntervalMilliseconds
            ?? RootState.repeatIntervalRange.lowerBound
        streamService(for: blockID).startStreaming(
            region: region,
            frameIntervalMilliseconds: Self.frameIntervalMilliseconds(forRepeatInterval: repeatInterval),
            onFrame: { [weak self] image in
                guard let self,
                      let index = self.state.blocks.firstIndex(where: { $0.id == blockID }),
                      self.state.blocks[index].captureRegion == region else { return }
                self.latestFramesByBlockID[blockID] = image
                self.publishPreviewIfDue(image, at: index, blockID: blockID)
                if self.state.blocks[index].captureErrorMessage != nil {
                    self.state.blocks[index].captureErrorMessage = nil
                }
                self.evaluateIconMatch(for: blockID, viewportImage: image)
            },
            onError: { [weak self] error in
                guard let self,
                      let index = self.state.blocks.firstIndex(where: { $0.id == blockID }),
                      self.state.blocks[index].captureRegion == region else { return }
                self.state.blocks[index].captureErrorMessage = Self.captureErrorMessage(for: error)
                self.applyMatch(iconID: nil, keyCombo: nil, at: index)
            }
        )
    }

    private static func captureErrorMessage(for error: Error) -> String {
        switch error as? ScreenCaptureStreamError {
        case .displayNotFound:
            return RootConstants.displayNotFoundMessage
        case .interrupted:
            return RootConstants.captureInterruptedMessage
        case .notAuthorized, .none:
            return RootConstants.screenRecordingPermissionNeeded
        }
    }

    func refreshAvailableDisplays(includingPreviews: Bool = true) {
        Task { [weak self] in
            guard let self else { return }
            guard let displays = try? await self.displayPickerService.listDisplays(
                includingPreviews: includingPreviews
            ) else { return }
            self.state.availableDisplays = displays
        }
    }

    func beginDisplayPreviews() {
        refreshAvailableDisplays(includingPreviews: false)
        displayPreviewStreamService.startStreaming { [weak self] displayID, image in
            self?.state.displayPreviewImages[displayID] = image
        }
    }

    func endDisplayPreviews() {
        displayPreviewStreamService.stopStreaming()
        state.displayPreviewImages = [:]
    }

    func refreshPermissionStatus() {
        state.isScreenRecordingAuthorized = permissionsService.isScreenRecordingAuthorized()
        state.isAccessibilityAuthorized = permissionsService.isAccessibilityAuthorized()
    }

    func openScreenRecordingSettings() {
        permissionsService.openScreenRecordingSettings()
    }

    func openAccessibilitySettings() {
        permissionsService.openAccessibilitySettings()
    }

    func reassignDisplay(_ displayID: CGDirectDisplayID, for blockID: String) {
        guard !state.isActive,
              let index = state.blocks.firstIndex(where: { $0.id == blockID }),
              let region = state.blocks[index].captureRegion else { return }
        let updatedRegion = CaptureRegion(
            originX: region.originX,
            originY: region.originY,
            side: region.side,
            displayID: displayID
        )
        state.blocks[index].captureRegion = updatedRegion
        state.blocks[index].captureErrorMessage = nil
        clearPreview(at: index, blockID: blockID)
        persistSettings()
        startViewportStreaming(for: blockID, region: updatedRegion)
    }

    private func evaluateIconMatch(for blockID: String, viewportImage: CGImage) {
        guard let index = state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
        let candidates = state.blocks[index].capturedIcons.map { IconMatchCandidate(id: $0.id, image: $0.image) }
        guard let result = iconMatchService.bestMatch(for: viewportImage, among: candidates),
              result.similarity >= state.blocks[index].matchThreshold else {
            applyMatch(iconID: nil, keyCombo: nil, at: index)
            return
        }
        let keyCombo = state.blocks[index].capturedIcons.first(where: { $0.id == result.candidate.id })?.keyBinding
        applyMatch(iconID: result.candidate.id, keyCombo: keyCombo, at: index)
    }

    private func applyMatch(iconID: String?, keyCombo: KeyCombo?, at index: Int) {
        if state.blocks[index].matchedIconID != iconID {
            state.blocks[index].matchedIconID = iconID
        }
        if state.blocks[index].activeKeyCombo != keyCombo {
            state.blocks[index].activeKeyCombo = keyCombo
        }
    }

    func updateMatchThreshold(_ threshold: Double, for blockID: String) {
        guard !state.isActive, let index = state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
        state.blocks[index].matchThreshold = Self.clamped(threshold, to: RootState.matchThresholdRange)
        persistSettings()
    }

    func captureNewIcon(for blockID: String) {
        guard !state.isActive,
              let index = state.blocks.firstIndex(where: { $0.id == blockID }),
              let image = latestFramesByBlockID[blockID] ?? state.blocks[index].viewportPreviewImage else { return }
        let icon = CapturedIcon(id: UUID().uuidString, image: image, keyBinding: nil)
        state.blocks[index].capturedIcons.append(icon)
        persistSettings()
    }

    func beginShortcutRecording() {
        guard !state.isActive else { return }
        state.isRecordingShortcut = true
        shortcutRecorderService.beginRecording { [weak self] capturedCombo in
            guard let self else { return }
            self.state.shortcut = capturedCombo
            self.state.isRecordingShortcut = false
            self.persistSettings()
            self.refreshGlobalShortcutListenerIfActive()
        }
    }

    func cancelShortcutRecording() {
        shortcutRecorderService.cancelRecording()
        state.isRecordingShortcut = false
    }

    func beginIconShortcutRecording(for iconID: String, in blockID: String) {
        guard !state.isActive, let index = state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
        for otherIndex in state.blocks.indices where otherIndex != index {
            state.blocks[otherIndex].recordingIconID = nil
        }
        state.blocks[index].recordingIconID = iconID
        shortcutRecorderService.beginRecording { [weak self] capturedCombo in
            guard let self, let index = self.state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
            if let iconIndex = self.state.blocks[index].capturedIcons.firstIndex(where: { $0.id == iconID }) {
                self.state.blocks[index].capturedIcons[iconIndex].keyBinding = capturedCombo
            }
            if self.state.blocks[index].recordingIconID == iconID {
                self.state.blocks[index].recordingIconID = nil
            }
            self.persistSettings()
        }
    }

    func clearIconShortcut(for iconID: String, in blockID: String) {
        guard !state.isActive, let index = state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
        if state.blocks[index].recordingIconID == iconID {
            shortcutRecorderService.cancelRecording()
            state.blocks[index].recordingIconID = nil
        }
        guard let iconIndex = state.blocks[index].capturedIcons.firstIndex(where: { $0.id == iconID }),
              state.blocks[index].capturedIcons[iconIndex].keyBinding != nil else { return }
        state.blocks[index].capturedIcons[iconIndex].keyBinding = nil
        persistSettings()
    }

    func deleteCapturedIcon(for iconID: String, in blockID: String) {
        guard !state.isActive, let index = state.blocks.firstIndex(where: { $0.id == blockID }),
              let iconIndex = state.blocks[index].capturedIcons.firstIndex(where: { $0.id == iconID }),
              state.blocks[index].capturedIcons[iconIndex].keyBinding == nil else { return }
        if state.blocks[index].recordingIconID == iconID {
            shortcutRecorderService.cancelRecording()
            state.blocks[index].recordingIconID = nil
        }
        state.blocks[index].capturedIcons.remove(at: iconIndex)
        persistSettings()
    }

    func updateRepeatInterval(milliseconds: Int, for blockID: String) {
        guard !state.isActive, let index = state.blocks.firstIndex(where: { $0.id == blockID }) else { return }
        let previousInterval = state.blocks[index].repeatIntervalMilliseconds
        state.blocks[index].repeatIntervalMilliseconds = Self.clamped(milliseconds, to: RootState.repeatIntervalRange)
        persistSettings()
        if state.blocks[index].repeatIntervalMilliseconds != previousInterval,
           let region = state.blocks[index].captureRegion {
            startViewportStreaming(for: blockID, region: region)
        }
        guard state.isAutoClicking else { return }
        startAutoClickEngine(for: blockID)
    }

    func addBlock() {
        guard !state.isActive else { return }
        let block = AutoClickBlock()
        state.blocks.append(block)
        persistSettings()
        if state.isAutoClicking {
            startAutoClickEngine(for: block.id)
        }
    }

    func removeBlock(id: String) {
        guard !state.isActive, state.blocks.count > 1,
              let index = state.blocks.firstIndex(where: { $0.id == id }) else { return }
        streamServicesByBlockID[id]?.stopStreaming()
        streamServicesByBlockID.removeValue(forKey: id)
        autoClickEnginesByBlockID[id]?.stop()
        autoClickEnginesByBlockID.removeValue(forKey: id)
        clearPreview(at: index, blockID: id)
        state.blocks.remove(at: index)
        persistSettings()
    }

    func setActive(_ isActive: Bool) {
        state.isActive = isActive
        if isActive {
            refreshPermissionStatus()
            globalShortcutService.startListening(for: state.shortcut) { [weak self] in
                self?.toggleAutoClicking()
            }
        } else {
            globalShortcutService.stopListening()
            stopAutoClicking()
        }
    }

    private func refreshGlobalShortcutListenerIfActive() {
        guard state.isActive else { return }
        globalShortcutService.stopListening()
        globalShortcutService.startListening(for: state.shortcut) { [weak self] in
            self?.toggleAutoClicking()
        }
    }

    private func toggleAutoClicking() {
        if state.isAutoClicking {
            stopAutoClicking()
        } else {
            startAutoClicking()
        }
    }

    private func startAutoClicking() {
        restartFailedViewportStreams()
        state.isAutoClicking = true
        for block in state.blocks {
            startAutoClickEngine(for: block.id)
        }
    }

    private func startAutoClickEngine(for blockID: String) {
        guard let block = state.blocks.first(where: { $0.id == blockID }) else { return }
        autoClickEngine(for: blockID).start(intervalMilliseconds: block.repeatIntervalMilliseconds) { [weak self] in
            self?.state.blocks.first(where: { $0.id == blockID })?.activeKeyCombo
        }
    }

    private func stopAutoClicking() {
        state.isAutoClicking = false
        for block in state.blocks {
            autoClickEnginesByBlockID[block.id]?.stop()
        }
        restartFailedViewportStreams()
    }

    private func restartFailedViewportStreams() {
        for block in state.blocks {
            guard let region = block.captureRegion, block.captureErrorMessage != nil else { continue }
            startViewportStreaming(for: block.id, region: region)
        }
    }

    func exportConfiguration() {
        state.configFileErrorMessage = nil
        do {
            _ = try configFileService.exportConfiguration(
                currentSettings(),
                suggestedFileName: RootConstants.exportConfigSuggestedFileName
            )
        } catch {
            state.configFileErrorMessage = RootConstants.exportConfigFailedMessage
        }
    }

    func importConfiguration() {
        guard !state.isActive else { return }
        state.configFileErrorMessage = nil

        let imported: RootSettings?
        do {
            imported = try configFileService.importConfiguration()
        } catch {
            state.configFileErrorMessage = RootConstants.importConfigFailedMessage
            return
        }
        guard let imported else { return }
        guard !imported.blocks.isEmpty else {
            state.configFileErrorMessage = RootConstants.importConfigEmptyMessage
            return
        }

        for block in state.blocks {
            streamServicesByBlockID[block.id]?.stopStreaming()
            autoClickEnginesByBlockID[block.id]?.stop()
        }
        streamServicesByBlockID.removeAll()
        autoClickEnginesByBlockID.removeAll()
        for task in pendingPreviewFlushByBlockID.values { task.cancel() }
        pendingPreviewFlushByBlockID.removeAll()
        latestFramesByBlockID.removeAll()
        lastPreviewPublishByBlockID.removeAll()

        state.shortcut = imported.shortcut
        state.blocks = Self.blocks(from: imported.blocks)
        persistSettings()

        for block in state.blocks {
            if let region = block.captureRegion {
                startViewportStreaming(for: block.id, region: region)
            }
        }
    }

    func quit() {
        applicationLifecycleService.quit()
    }
}
