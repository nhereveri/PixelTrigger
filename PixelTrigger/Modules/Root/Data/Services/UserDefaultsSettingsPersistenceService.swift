import Foundation

final class UserDefaultsSettingsPersistenceService: SettingsPersistenceServiceProtocol {
    private let defaults: UserDefaults
    private let key = "RootSettings"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadSettings() -> RootSettings? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(RootSettings.self, from: data)
    }

    func saveSettings(_ settings: RootSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: key)
    }
}
