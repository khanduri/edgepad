import CoreGraphics
import Foundation

/// The brightness of the built-in screen, from 0 to 1. Apple does not document this framework.
enum ScreenBrightness {
    private typealias Getter = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias Setter = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private static let getter = function("DisplayServicesGetBrightness", as: Getter.self)
    private static let setter = function("DisplayServicesSetBrightness", as: Setter.self)

    static func read() -> Double? {
        guard let getter, let screen = builtInScreen() else { return nil }
        var brightness: Float = 0
        return getter(screen, &brightness) == 0 ? Double(brightness) : nil
    }

    static func write(_ level: Double) -> Bool {
        guard let setter, let screen = builtInScreen() else { return false }
        return setter(screen, Float(level)) == 0
    }

    private static func function<T>(_ name: String, as type: T.Type) -> T? {
        let path = "/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices"
        guard let library = dlopen(path, RTLD_NOW), let symbol = dlsym(library, name) else { return nil }
        return unsafeBitCast(symbol, to: type)
    }

    private static func builtInScreen() -> CGDirectDisplayID? {
        var screens = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(UInt32(screens.count), &screens, &count) == .success else { return nil }
        return screens.prefix(Int(count)).first { CGDisplayIsBuiltin($0) != 0 }
    }
}
