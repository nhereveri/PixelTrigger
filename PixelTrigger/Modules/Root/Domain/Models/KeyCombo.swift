import Foundation

struct KeyCombo: Codable, Equatable {
    var keyCode: UInt16
    var modifierFlags: UInt
    var displayString: String
}

extension KeyCombo {
    static let commandD = KeyCombo(keyCode: 2, modifierFlags: 1 << 20, displayString: "⌘D")
}
