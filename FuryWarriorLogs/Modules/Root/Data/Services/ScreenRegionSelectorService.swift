import AppKit
import CoreGraphics

final class ScreenRegionSelectorService: RegionSelectorServiceProtocol {
    private var overlays: [RegionSelectionOverlayWindow] = []
    private var onSelected: ((CaptureRegion) -> Void)?
    private var onCancelled: (() -> Void)?

    func beginSelection(onSelected: @escaping (CaptureRegion) -> Void, onCancelled: @escaping () -> Void) {
        teardownOverlays()
        self.onSelected = onSelected
        self.onCancelled = onCancelled

        overlays = NSScreen.screens.map { screen in
            RegionSelectionOverlayWindow(
                screen: screen,
                onSelect: { [weak self] rect, selectedScreen in
                    self?.handleSelection(rect: rect, screen: selectedScreen)
                },
                onCancel: { [weak self] in
                    self?.handleCancellation()
                }
            )
        }

        NSApp.activate(ignoringOtherApps: true)
        overlays.forEach { $0.orderFrontRegardless() }
    }

    private func handleSelection(rect: CGRect, screen: NSScreen) {
        let localRect = Self.localDisplayRect(from: rect, on: screen)
        let region = CaptureRegion(
            originX: localRect.origin.x,
            originY: localRect.origin.y,
            side: localRect.width,
            displayID: Self.displayID(for: screen)
        )
        let callback = onSelected
        teardownOverlays()
        callback?(region)
    }

    // `rect` arrives in AppKit's global screen space (origin at the bottom-left of the overall
    // desktop, Y increasing upward). ScreenCaptureKit's `SCStreamConfiguration.sourceRect` instead
    // wants points local to the target `SCDisplay`'s own frame (origin at that display's top-left,
    // Y increasing downward — Quartz/CoreGraphics convention). Convert here, once, at selection
    // time, so `CaptureRegion` always stores values ready to hand to ScreenCaptureKit.
    private static func localDisplayRect(from rect: CGRect, on screen: NSScreen) -> CGRect {
        let localX = rect.origin.x - screen.frame.origin.x
        let localYBottomUp = rect.origin.y - screen.frame.origin.y
        let localYTopDown = screen.frame.height - localYBottomUp - rect.height
        return CGRect(x: localX, y: localYTopDown, width: rect.width, height: rect.height)
    }

    private func handleCancellation() {
        let callback = onCancelled
        teardownOverlays()
        callback?()
    }

    private func teardownOverlays() {
        overlays.forEach { $0.orderOut(nil) }
        overlays.removeAll()
        onSelected = nil
        onCancelled = nil
    }

    private static func displayID(for screen: NSScreen) -> CGDirectDisplayID {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        return (screen.deviceDescription[key] as? NSNumber)?.uint32Value ?? CGMainDisplayID()
    }
}

private final class RegionSelectionOverlayWindow: NSWindow {
    init(
        screen: NSScreen,
        onSelect: @escaping (CGRect, NSScreen) -> Void,
        onCancel: @escaping () -> Void
    ) {
        let view = RegionSelectionOverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        setFrame(screen.frame, display: false)
        isOpaque = false
        backgroundColor = .clear
        level = .screenSaver
        ignoresMouseEvents = false
        hasShadow = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        contentView = view

        view.onSelect = { [weak self, weak view] localRect in
            guard let self, let view else { return }
            let windowRect = view.convert(localRect, to: nil)
            let screenRect = self.convertToScreen(windowRect)
            onSelect(screenRect, screen)
        }
        view.onCancel = onCancel

        makeFirstResponder(view)
    }

    override var canBecomeKey: Bool { true }
}

private final class RegionSelectionOverlayView: NSView {
    var onSelect: ((CGRect) -> Void)?
    var onCancel: (() -> Void)?

    private var dragStart: NSPoint?
    private var currentRect: NSRect?

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        dragStart = convert(event.locationInWindow, from: nil)
        currentRect = nil
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let dragStart else { return }
        let point = convert(event.locationInWindow, from: nil)
        currentRect = Self.squareRect(from: dragStart, to: point)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        let rect = currentRect
        dragStart = nil
        currentRect = nil
        needsDisplay = true
        if let rect, rect.width > 2 {
            onSelect?(rect)
        }
    }

    override func keyDown(with event: NSEvent) {
        guard event.keyCode == 53 else {
            super.keyDown(with: event)
            return
        }
        dragStart = nil
        currentRect = nil
        needsDisplay = true
        onCancel?()
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.35).setFill()
        bounds.fill()

        guard let rect = currentRect else { return }
        NSColor.clear.setFill()
        rect.fill(using: .copy)

        NSColor.white.withAlphaComponent(0.9).setStroke()
        let border = NSBezierPath(rect: rect)
        border.lineWidth = 2
        border.stroke()
    }

    private static func squareRect(from start: NSPoint, to current: NSPoint) -> NSRect {
        let dx = current.x - start.x
        let dy = current.y - start.y
        let side = max(abs(dx), abs(dy))
        let endX = start.x + (dx >= 0 ? side : -side)
        let endY = start.y + (dy >= 0 ? side : -side)
        return NSRect(x: min(start.x, endX), y: min(start.y, endY), width: side, height: side)
    }
}
