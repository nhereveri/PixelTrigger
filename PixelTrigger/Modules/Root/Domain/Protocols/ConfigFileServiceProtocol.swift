protocol ConfigFileServiceProtocol {
    func exportConfiguration(_ settings: RootSettings, suggestedFileName: String) throws -> Bool
    func importConfiguration() throws -> RootSettings?
}
