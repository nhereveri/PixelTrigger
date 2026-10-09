protocol DisplayPickerServiceProtocol {
    func listDisplays(includingPreviews: Bool) async throws -> [DisplayOption]
}
