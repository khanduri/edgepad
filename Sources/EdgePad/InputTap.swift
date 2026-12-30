import CoreGraphics
import Foundation

/// Watches for the right Command key, and holds back the pointer and clicks while EdgePad is in use.
@MainActor
final class InputTap {
    private(set) var isKeyHeld = false {
        didSet {
            if isKeyHeld != oldValue { onKeyChange(isKeyHeld) }
        }
    }
    var onKeyChange: (Bool) -> Void = { _ in }
    private var port: CFMachPort?
    private var blocksClicksUntil = Date.distantPast
    /// True after blocking a mouse-down, so its mouse-up is blocked too.
    private var isBlockingClick = false

    var holdsPointer = false {
        didSet {
            guard holdsPointer != oldValue else { return }
            CGAssociateMouseAndMouseCursorPosition(holdsPointer ? 0 : 1)
        }
    }

    /// Keeps a tap on a button from also clicking whatever is under the pointer. macOS sends the
    /// click of a "tap to click" shortly after the finger lifts.
    func blockClicks(for seconds: Double) {
        blocksClicksUntil = Date(timeIntervalSinceNow: seconds)
    }

    /// Returns false until the app has the Accessibility permission.
    func start() -> Bool {
        let kinds: [CGEventType] = [.flagsChanged, .mouseMoved, .leftMouseDown, .leftMouseUp, .leftMouseDragged]
        let mask = kinds.reduce(CGEventMask(0)) { $0 | (1 << CGEventMask($1.rawValue)) }
        port = CGEvent.tapCreate(
            tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask,
            callback: { _, type, event, context in
                guard let context else { return Unmanaged.passUnretained(event) }
                let flags = event.flags.rawValue
                let tap = Unmanaged<InputTap>.fromOpaque(context)
                // The tap is on the main run loop, so this always runs on the main thread.
                let keep = MainActor.assumeIsolated { tap.takeUnretainedValue().handle(type, flags: flags) }
                return keep ? Unmanaged.passUnretained(event) : nil
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        guard let port else { return false }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
        return true
    }

    /// Returns whether the event should carry on to other apps.
    private func handle(_ type: CGEventType, flags: UInt64) -> Bool {
        switch type {
        case .flagsChanged:
            isKeyHeld = flags & UInt64(NX_DEVICERCMDKEYMASK) != 0
            return true
        case .mouseMoved:
            return !holdsPointer
        case .leftMouseDown:
            isBlockingClick = Date.now < blocksClicksUntil
            return !isBlockingClick
        case .leftMouseDragged:
            return !isBlockingClick
        case .leftMouseUp:
            defer { isBlockingClick = false }
            return !isBlockingClick
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            // The key may have been released while macOS had the tap switched off.
            isKeyHeld = false
            holdsPointer = false
            isBlockingClick = false
            if let port { CGEvent.tapEnable(tap: port, enable: true) }
            return true
        default:
            return true
        }
    }
}
