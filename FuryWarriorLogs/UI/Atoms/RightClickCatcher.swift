import AppKit
import SwiftUI

// SwiftUI has no built-in secondary-click gesture on macOS (TapGesture/LongPressGesture/DragGesture
// are all primary-button-only). This overlays a transparent NSView that only overrides
// `rightMouseDown`. Just not overriding `mouseDown` is NOT enough to let left-clicks through on its
// own — AppKit hit-tests by view region, not by event type, so this view would otherwise become the
// hit-test target for every click in its bounds and silently swallow left-clicks meant for whatever
// SwiftUI gesture (e.g. `.onTapGesture`) sits underneath. `hitTest(_:)` is overridden to return `nil`
// for anything that isn't a right-click, which tells AppKit to keep looking further down the view
// stack for that event instead — that's what actually makes left-clicks pass through.
private final class RightClickCatcherView: NSView {
    var onRightClick: (() -> Void)?

    override func rightMouseDown(with event: NSEvent) {
        onRightClick?()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        guard let event = NSApp.currentEvent, event.type == .rightMouseDown || event.type == .rightMouseUp else {
            return nil
        }
        return super.hitTest(point)
    }
}

private struct RightClickCatcher: NSViewRepresentable {
    let onRightClick: () -> Void

    func makeNSView(context: Context) -> RightClickCatcherView {
        let view = RightClickCatcherView()
        view.onRightClick = onRightClick
        return view
    }

    func updateNSView(_ nsView: RightClickCatcherView, context: Context) {
        nsView.onRightClick = onRightClick
    }
}

extension View {
    func onRightClick(perform action: @escaping () -> Void) -> some View {
        overlay(RightClickCatcher(onRightClick: action))
    }
}
