import AppKit
import ApplicationServices
import CoreGraphics

final class SystemPermissionsService: PermissionsServiceProtocol {
    func isScreenRecordingAuthorized() -> Bool {
        CGPreflightScreenCaptureAccess()
    }

    func isAccessibilityAuthorized() -> Bool {
        AXIsProcessTrusted()
    }

    func openScreenRecordingSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") else { return }
        NSWorkspace.shared.open(url)
    }

    func openAccessibilitySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else { return }
        NSWorkspace.shared.open(url)
    }
}
