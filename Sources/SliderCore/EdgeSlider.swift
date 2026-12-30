/// One finger on the trackpad. `x` and `y` run from 0 (left, bottom) to 1 (right, top).
public struct Touch: Equatable, Sendable {
    public let id: Int32
    public let x: Double
    public let y: Double

    public init(id: Int32, x: Double, y: Double) {
        self.id = id
        self.x = x
        self.y = y
    }
}

/// Turns one finger sliding along the right edge into changes of level.
public struct EdgeSlider: Sendable {
    /// How much of the pad's width counts as the edge.
    public static let edgeWidth = 0.12
    /// Movement ignored at the start, so resting a finger or tapping changes nothing.
    public static let startDistance = 0.02

    private enum State {
        case noFingers
        /// Waiting for every finger to lift before a new slide can start.
        case ignoring
        case resting(id: Int32, startY: Double)
        case sliding(id: Int32, lastY: Double)
    }

    private var state = State.noFingers

    public init() {}

    /// True while a finger that started on the edge owns the slider.
    public var isEngaged: Bool {
        switch state {
        case .noFingers, .ignoring: false
        case .resting, .sliding: true
        }
    }

    /// Handles one frame of touches and returns how far to move the level, as a share of its range.
    public mutating func update(touches: [Touch], keyHeld: Bool) -> Double {
        guard let touch = touches.first else {
            state = .noFingers
            return 0
        }
        guard keyHeld, touches.count == 1 else {
            state = .ignoring
            return 0
        }
        switch state {
        case .noFingers where touch.x >= 1 - Self.edgeWidth:
            state = .resting(id: touch.id, startY: touch.y)
            return 0
        case .resting(touch.id, let startY):
            let moved = touch.y - startY
            guard abs(moved) >= Self.startDistance else { return 0 }
            state = .sliding(id: touch.id, lastY: touch.y)
            return moved > 0 ? moved - Self.startDistance : moved + Self.startDistance
        case .sliding(touch.id, let lastY):
            state = .sliding(id: touch.id, lastY: touch.y)
            return touch.y - lastY
        case .noFingers, .ignoring, .resting, .sliding:
            state = .ignoring
            return 0
        }
    }
}

/// The number of the step a level (0 to 1) falls on.
public func step(of level: Double, steps: Int) -> Int {
    Int((level * Double(steps)).rounded())
}
