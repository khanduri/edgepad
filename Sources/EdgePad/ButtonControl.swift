import AppKit

/// What tapping a button in the top row does.
struct ButtonControl {
    let name: String
    /// An SF Symbols name.
    let symbol: String
    let press: @MainActor () -> Void

    /// From left to right. There must be `TopButtons.count` of them.
    static let row = [
        ButtonControl(name: "Previous", symbol: "backward.fill") { MediaKey.press(NX_KEYTYPE_PREVIOUS) },
        ButtonControl(name: "Play or pause", symbol: "playpause.fill") { MediaKey.press(NX_KEYTYPE_PLAY) },
        ButtonControl(name: "Next", symbol: "forward.fill") { MediaKey.press(NX_KEYTYPE_NEXT) },
    ]
}

/// Presses the media keys found on a Mac keyboard, so whichever app is playing responds.
@MainActor
private enum MediaKey {
    static func press(_ key: Int32) {
        for state in [NX_KEYDOWN, NX_KEYUP] {
            let event = NSEvent.otherEvent(
                with: .systemDefined, location: .zero, modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(state) << 8),
                timestamp: 0, windowNumber: 0, context: nil, subtype: Int16(NX_SUBTYPE_AUX_CONTROL_BUTTONS),
                data1: Int(key) << 16 | Int(state) << 8, data2: -1)
            event?.cgEvent?.post(tap: .cgSessionEventTap)
        }
    }
}
