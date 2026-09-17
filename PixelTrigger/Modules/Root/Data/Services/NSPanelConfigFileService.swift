import AppKit
import Foundation
import UniformTypeIdentifiers

final class NSPanelConfigFileService: ConfigFileServiceProtocol {
    enum ConfigFileError: Error {
        case writeFailed
        case readFailed
    }

    func exportConfiguration(_ settings: RootSettings, suggestedFileName: String) throws -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = suggestedFileName
        panel.canCreateDirectories = true
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return false }

        let data: Data
        do {
            data = try JSONEncoder().encode(settings)
        } catch {
            throw ConfigFileError.writeFailed
        }
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw ConfigFileError.writeFailed
        }
        return true
    }

    func importConfiguration() throws -> RootSettings? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw ConfigFileError.readFailed
        }
        do {
            return try JSONDecoder().decode(RootSettings.self, from: data)
        } catch {
            throw ConfigFileError.readFailed
        }
    }
}
