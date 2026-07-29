import Combine
import CoreGraphics
import Foundation

@MainActor
final class RootViewModel: ObservableObject {
    @Published var state: RootState

    private let shortcutRecorderService: ShortcutRecorderServiceProtocol
    private let globalShortcutService: GlobalShortcutServiceProtocol
    private let autoClickEngineService: AutoClickEngineServiceProtocol
    private let applicationLifecycleService: ApplicationLifecycleServiceProtocol
    private let regionSelectorService: RegionSelectorServiceProtocol
    private let screenCaptureStreamService: ScreenCaptureStreamServiceProtocol
    private let settingsPersistenceService: SettingsPersistenceServiceProtocol
    private let iconMatchService: IconMatchServiceProtocol

    init(
        state: RootState = RootState(),
        shortcutRecorderService: ShortcutRecorderServiceProtocol = NSEventShortcutRecorderService(),
        globalShortcutService: GlobalShortcutServiceProtocol = NSEventGlobalShortcutService(),
        autoClickEngineService: AutoClickEngineServiceProtocol = CGEventAutoClickEngineService(),
        applicationLifecycleService: ApplicationLifecycleServiceProtocol = NSApplicationLifecycleService(),
        regionSelectorService: RegionSelectorServiceProtocol = ScreenRegionSelectorService(),
        screenCaptureStreamService: ScreenCaptureStreamServiceProtocol = ScreenCaptureKitStreamService(),
        settingsPersistenceService: SettingsPersistenceServiceProtocol = UserDefaultsSettingsPersistenceService(),
        iconMatchService: IconMatchServiceProtocol = CapturedIconMatchService()
    ) {
        self.state = Self.applyingSavedSettings(to: state, from: settingsPersistenceService)
        self.shortcutRecorderService = shortcutRecorderService
        self.globalShortcutService = globalShortcutService
        self.autoClickEngineService = autoClickEngineService
        self.applicationLifecycleService = applicationLifecycleService
        self.regionSelectorService = regionSelectorService
        self.screenCaptureStreamService = screenCaptureStreamService
        self.settingsPersistenceService = settingsPersistenceService
        self.iconMatchService = iconMatchService

        // Resume live capture for a previously-saved region automatically, so the region selector
        // "sticks" across launches instead of forcing the user to reselect it every time — this is
        // deliberately different from `isActive`/the global hotkey listener, which must always start
        // `false` (see the safety rule in AGENTS.md §4.3); the passive viewport/matching preview
        // isn't the auto-click engine, so restarting it isn't a "never auto-start" violation. If
        // Screen Recording permission hasn't been granted yet, this will trigger that TCC prompt
        // immediately on launch rather than waiting for a tap on the Viewport box — same permission
        // flow either way, just earlier.
        if let region = self.state.captureRegion {
            startViewportStreaming(for: region)
        }
    }

    private static func applyingSavedSettings(
        to state: RootState,
        from service: SettingsPersistenceServiceProtocol
    ) -> RootState {
        guard let saved = service.loadSettings() else { return state }
        var updated = state
        updated.shortcut = saved.shortcut
        // Clamped on load too, not just on write (see `updateRepeatInterval(milliseconds:)`) —
        // settings saved before the 100ms-1200ms limit existed (or by any future bug) could carry a
        // value outside it.
        updated.repeatIntervalMilliseconds = Self.clamped(saved.repeatIntervalMilliseconds, to: RootState.repeatIntervalRange)
        updated.capturedIcons = saved.capturedIcons.compactMap { record in
            guard let image = IconImageCodec.decode(record.imageData) else { return nil }
            return CapturedIcon(id: record.id, image: image, keyBinding: record.keyBinding)
        }
        updated.captureRegion = saved.captureRegion
        // Clamped on load too, not just on write (see `updateMatchThreshold(_:)`) — settings saved
        // before the 50%-99% limit existed (or by any future bug) could carry a value outside it.
        updated.matchThreshold = Self.clamped(saved.matchThreshold, to: RootState.matchThresholdRange)
        return updated
    }

    // Generic over `Comparable` so this one helper covers both `Double` (`matchThreshold`) and
    // `Int` (`repeatIntervalMilliseconds`) clamping — same belt-and-suspenders pattern applied to
    // both settings, since both now have a `Slider`-backed control whose `in:` range should already
    // keep values in bounds, but persisted/loaded data doesn't go through the `Slider` at all.
    private static func clamped<Value: Comparable>(_ value: Value, to range: ClosedRange<Value>) -> Value {
        min(max(value, range.lowerBound), range.upperBound)
    }

    private func persistSettings() {
        let settings = RootSettings(
            shortcut: state.shortcut,
            repeatIntervalMilliseconds: state.repeatIntervalMilliseconds,
            capturedIcons: state.capturedIcons.compactMap { icon in
                guard let imageData = IconImageCodec.encode(icon.image) else { return nil }
                return CapturedIconRecord(id: icon.id, imageData: imageData, keyBinding: icon.keyBinding)
            },
            captureRegion: state.captureRegion,
            matchThreshold: state.matchThreshold
        )
        settingsPersistenceService.saveSettings(settings)
    }

    var viewportPlaceholderText: String {
        if let message = state.captureErrorMessage {
            return message
        }
        guard let region = state.captureRegion else {
            return RootConstants.selectRegionPlaceholder
        }
        let side = Int(region.side.rounded())
        let x = Int(region.originX.rounded())
        let y = Int(region.originY.rounded())
        let size = String(format: RootConstants.regionSizeFormat, side, side)
        let position = String(format: RootConstants.regionPositionFormat, x, y)
        return "\(size)\n\(position)"
    }

    func beginRegionSelection() {
        regionSelectorService.beginSelection(
            onSelected: { [weak self] region in
                guard let self else { return }
                self.state.captureRegion = region
                self.state.captureErrorMessage = nil
                self.state.viewportPreviewImage = nil
                self.persistSettings()
                self.startViewportStreaming(for: region)
            },
            onCancelled: {}
        )
    }

    private func startViewportStreaming(for region: CaptureRegion) {
        screenCaptureStreamService.startStreaming(
            region: region,
            onFrame: { [weak self] image in
                guard let self, self.state.captureRegion == region else { return }
                self.state.viewportPreviewImage = image
                self.state.captureErrorMessage = nil
                // Evaluated right here, synchronously, in the same @MainActor hop `onFrame` already
                // uses to publish the viewport frame itself — not on a separate timer/queue — per the
                // explicit requirement that matching run "in the same thread" the viewport updates on.
                self.evaluateIconMatch(for: image)
            },
            onError: { [weak self] _ in
                guard let self, self.state.captureRegion == region else { return }
                self.state.captureErrorMessage = RootConstants.screenRecordingPermissionNeeded
            }
        )
    }

    private func evaluateIconMatch(for viewportImage: CGImage) {
        let candidates = state.capturedIcons.map { IconMatchCandidate(id: $0.id, image: $0.image) }
        guard let result = iconMatchService.bestMatch(for: viewportImage, among: candidates),
              result.similarity >= state.matchThreshold else {
            state.matchedIconID = nil
            state.matchedIconPreviewImage = nil
            state.activeKeyCombo = nil
            return
        }
        state.matchedIconID = result.candidate.id
        state.matchedIconPreviewImage = result.candidate.image
        // "Se debe definir la tecla activa de acuerdo al matched icon": done right here, in the
        // same viewport-update pass that just decided the match — see `RootState.activeKeyCombo`'s
        // header comment. `startAutoClicking()`'s timer loop only ever reads this field; it never
        // looks up `capturedIcons`/`matchedIconID` itself.
        state.activeKeyCombo = state.capturedIcons.first(where: { $0.id == result.candidate.id })?.keyBinding
    }

    // Bound to the "Match threshold" slider. Clamped defensively to `RootState.matchThresholdRange`
    // (50%...99%) even though the Slider's own `in:` range already matches it — same
    // belt-and-suspenders pattern as `updateRepeatInterval(milliseconds:)` below.
    func updateMatchThreshold(_ threshold: Double) {
        state.matchThreshold = Self.clamped(threshold, to: RootState.matchThresholdRange)
        persistSettings()
    }

    // Called by the "+" tile in the icon gallery: snapshots whatever the viewport currently shows
    // and stores it as a brand-new reference icon. No-op if there's no live frame yet (no region
    // selected, or the stream hasn't delivered a first frame) — `AddIconTile` also reflects that as
    // a disabled state so this is a belt-and-suspenders guard, not the only line of defense.
    func captureNewIcon() {
        guard let image = state.viewportPreviewImage else { return }
        let icon = CapturedIcon(id: UUID().uuidString, image: image, keyBinding: nil)
        state.capturedIcons.append(icon)
        persistSettings()
    }

    func beginShortcutRecording() {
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

    func beginIconShortcutRecording(for iconID: String) {
        state.recordingIconID = iconID
        shortcutRecorderService.beginRecording { [weak self] capturedCombo in
            guard let self else { return }
            if let index = self.state.capturedIcons.firstIndex(where: { $0.id == iconID }) {
                self.state.capturedIcons[index].keyBinding = capturedCombo
            }
            if self.state.recordingIconID == iconID {
                self.state.recordingIconID = nil
            }
            self.persistSettings()
        }
    }

    func clearIconShortcut(for iconID: String) {
        if state.recordingIconID == iconID {
            shortcutRecorderService.cancelRecording()
            state.recordingIconID = nil
        }
        guard let index = state.capturedIcons.firstIndex(where: { $0.id == iconID }),
              state.capturedIcons[index].keyBinding != nil else { return }
        state.capturedIcons[index].keyBinding = nil
        persistSettings()
    }

    // Deletes a captured icon outright. Only offered in the UI (and re-checked here) for icons
    // that have no shortcut bound yet — a bound icon can only have its binding cleared, never be
    // removed outright, so there's no way to lose a working binding by mis-tapping.
    func deleteCapturedIcon(for iconID: String) {
        guard let index = state.capturedIcons.firstIndex(where: { $0.id == iconID }),
              state.capturedIcons[index].keyBinding == nil else { return }
        if state.recordingIconID == iconID {
            shortcutRecorderService.cancelRecording()
            state.recordingIconID = nil
        }
        state.capturedIcons.remove(at: index)
        persistSettings()
    }

    // Bound to the "Repeat every" slider. Clamps to `RootState.repeatIntervalRange` (100ms-1200ms)
    // defensively, same belt-and-suspenders pattern as `updateMatchThreshold(_:)` above. Only
    // restarts the engine if it's already running (`isAutoClicking`) — moving this slider must never
    // be what starts the engine, only the start/stop shortcut does that (see `setActive(_:)`); if
    // it's already running, restarting it applies the new interval immediately instead of waiting
    // for the old one to finish its current tick.
    func updateRepeatInterval(milliseconds: Int) {
        state.repeatIntervalMilliseconds = Self.clamped(milliseconds, to: RootState.repeatIntervalRange)
        persistSettings()
        guard state.isAutoClicking else { return }
        startAutoClicking()
    }

    // The "Active" master switch. Only gates whether the start/stop shortcut is being listened for
    // at all — it does NOT itself start or stop the key-emitting engine. Turning it off, however,
    // always force-stops the engine regardless of `isAutoClicking`'s current state, per the explicit
    // requirement: "Si se desactiva ese switch 'active' siempre se debe detener el emisor de
    // eventos."
    func setActive(_ isActive: Bool) {
        state.isActive = isActive
        if isActive {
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

    // The ONLY thing that starts/stops the key-emitting engine — invoked exclusively by the
    // start/stop shortcut (see `setActive(_:)`/`refreshGlobalShortcutListenerIfActive()` above),
    // never called directly by the "Active" switch itself or by any other control.
    private func toggleAutoClicking() {
        if state.isAutoClicking {
            stopAutoClicking()
        } else {
            startAutoClicking()
        }
    }

    private func startAutoClicking() {
        state.isAutoClicking = true
        autoClickEngineService.start(intervalMilliseconds: state.repeatIntervalMilliseconds) { [weak self] in
            self?.state.activeKeyCombo
        }
    }

    private func stopAutoClicking() {
        state.isAutoClicking = false
        autoClickEngineService.stop()
    }

    func quit() {
        applicationLifecycleService.quit()
    }
}
