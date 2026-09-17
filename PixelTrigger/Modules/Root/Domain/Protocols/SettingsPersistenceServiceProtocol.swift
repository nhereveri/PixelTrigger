protocol SettingsPersistenceServiceProtocol {
    func loadSettings() -> RootSettings?
    func saveSettings(_ settings: RootSettings)
}
