import AppKit

final class NSApplicationLifecycleService: ApplicationLifecycleServiceProtocol {
    func quit() {
        NSApplication.shared.terminate(nil)
    }
}
