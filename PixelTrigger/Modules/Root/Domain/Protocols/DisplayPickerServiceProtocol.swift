protocol DisplayPickerServiceProtocol {
    func listDisplays() async throws -> [DisplayOption]
}
