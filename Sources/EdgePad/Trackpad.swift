import CMultitouch
import Foundation
import SliderCore

/// Reads finger positions from the main trackpad.
@MainActor
enum Trackpad {
    /// Called with every finger on the pad, and with an empty list when the last one lifts.
    static var onFrame: ([Touch]) -> Void = { _ in }

    /// Returns false when macOS offers no trackpad to read.
    static func start() -> Bool {
        CMultitouchStart(receiveFrame)
    }
}

/// Runs on the framework's own thread, so it must stay outside the main actor.
private func receiveFrame(
    device: UnsafeMutableRawPointer?, touches: UnsafePointer<MTTouch>?, count: Int32, timestamp: Double, frame: Int32
) {
    let fingers = UnsafeBufferPointer(start: touches, count: Int(count))
        .filter(isTouching)
        .map { Touch(id: $0.identifier, x: Double($0.normalized.x), y: Double($0.normalized.y)) }
    DispatchQueue.main.async {
        MainActor.assumeIsolated { Trackpad.onFrame(fingers) }
    }
}

/// States 3 and 4 are landing and touching. The others are hovering or lifting off.
private func isTouching(_ touch: MTTouch) -> Bool {
    touch.state == 3 || touch.state == 4
}
