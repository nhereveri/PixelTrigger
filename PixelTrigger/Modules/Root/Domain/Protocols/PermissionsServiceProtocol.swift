protocol PermissionsServiceProtocol {
    func isScreenRecordingAuthorized() -> Bool
    func isAccessibilityAuthorized() -> Bool
    func openScreenRecordingSettings()
    func openAccessibilitySettings()
}
