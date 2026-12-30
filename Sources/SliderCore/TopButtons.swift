/// Turns a quick one-finger tap along the top of the trackpad into a button press.
public struct TopButtons: Sendable {
    public static let count = 3
    /// How much of the pad's height counts as the top row.
    public static let rowHeight = 0.19
    /// A longer touch is a rest, not a tap.
    static let longestTap = 0.6
    /// A finger that travels further than this is moving, not tapping.
    static let furthestDrift = 0.04

    private enum State {
        case noFingers
        /// Waiting for every finger to lift before a new tap can start.
        case ignoring
        case pressing(button: Int, touch: Touch, since: Double)
    }

    private var state = State.noFingers

    public init() {}

    /// The button under the finger, counted from the left, while it could still become a tap.
    public var pressedButton: Int? {
        if case .pressing(let button, _, _) = state { button } else { nil }
    }

    /// Handles one frame of touches, `time` in seconds, and returns the button that was just tapped.
    public mutating func update(touches: [Touch], keyHeld: Bool, time: Double) -> Int? {
        guard let touch = touches.first else {
            defer { state = .noFingers }
            guard keyHeld, case .pressing(let button, _, let since) = state else { return nil }
            return time - since <= Self.longestTap ? button : nil
        }
        guard keyHeld, touches.count == 1 else {
            state = .ignoring
            return nil
        }
        switch state {
        case .noFingers:
            state = Self.button(at: touch).map { .pressing(button: $0, touch: touch, since: time) } ?? .ignoring
        case .pressing(_, let start, let since):
            let hasDrifted = abs(touch.x - start.x) > Self.furthestDrift || abs(touch.y - start.y) > Self.furthestDrift
            if touch.id != start.id || hasDrifted || time - since > Self.longestTap { state = .ignoring }
        case .ignoring:
            break
        }
        return nil
    }

    /// The row sits between the two edge sliders, which keep the corners.
    private static func button(at touch: Touch) -> Int? {
        let row = EdgeSlider.edgeWidth..<(1 - EdgeSlider.edgeWidth)
        guard touch.y >= 1 - rowHeight, row.contains(touch.x), touch.x > row.lowerBound else { return nil }
        let share = (touch.x - row.lowerBound) / (row.upperBound - row.lowerBound)
        return min(Int(share * Double(count)), count - 1)
    }
}
