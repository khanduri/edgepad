import SliderCore

/// What sliding an edge changes. Levels run from 0 to 1.
struct EdgeControl {
    let name: String
    /// An SF Symbols name.
    let symbol: String
    let lowest: Double
    /// Returns nil when there is nothing to control, such as a display with no volume.
    let read: () -> Double?
    /// Returns false when the change was refused.
    let write: (Double) -> Bool

    static func on(_ edge: PadEdge) -> EdgeControl {
        switch edge {
        case .left:
            // Stops one step above zero, where the screen would go black.
            EdgeControl(
                name: "Brightness", symbol: "sun.max.fill", lowest: 1.0 / 16,
                read: ScreenBrightness.read, write: ScreenBrightness.write)
        case .right:
            EdgeControl(
                name: "Volume", symbol: "speaker.wave.2.fill", lowest: 0,
                read: SystemVolume.read, write: SystemVolume.write)
        }
    }
}
